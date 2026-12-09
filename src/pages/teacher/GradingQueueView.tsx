import { useEffect, useState } from 'react';
import { CheckCheck, CheckCircle2, ExternalLink, RefreshCw, RotateCcw, Sparkles } from 'lucide-react';
import { LMS_SUBJECTS, type SubjectCode } from '../../lib/subjects.ts';
import { SUPABASE_PUBLISHABLE_KEY, SUPABASE_URL, supabase } from '../../lib/supabase.ts';
import { computeFinalWorksheetScore } from '../../lib/worksheetGrading.ts';
import type { LmsSubmission, LmsWorksheet, SubmissionStatus } from '../../types/lms.ts';

export function GradingQueueView() {
  const [subject, setSubject] = useState<SubjectCode>('TECH');
  const [grade, setGrade] = useState('ม.1');
  const [statusFilter, setStatusFilter] = useState<string>('all_pending');
  const [submissions, setSubmissions] = useState<LmsSubmission[]>([]);
  const [worksheets, setWorksheets] = useState<Map<string, LmsWorksheet>>(new Map());
  const [edits, setEdits] = useState<Record<string, { score: string; feedback: string }>>({});
  const [signedUrls, setSignedUrls] = useState<Record<string, string>>({});
  const [loading, setLoading] = useState(false);
  const [aiGradingId, setAiGradingId] = useState<string | null>(null);
  const [msg, setMsg] = useState('');

  const load = async () => {
    setLoading(true);
    const wsGradeFilter = subject === 'TECH' ? grade : 'ทุกระดับ';
    const [{ data: wsData }, { data: subData }] = await Promise.all([
      supabase.from('lms_worksheets').select('*').eq('subject_code', subject).eq('grade', wsGradeFilter),
      supabase
        .from('lms_submissions')
        .select('*')
        .eq('grade', grade)
        .neq('status', 'draft')
        .order('submitted_at', { ascending: false })
        .limit(200),
    ]);
    const wsMap = new Map<string, LmsWorksheet>();
    for (const w of (wsData || []) as LmsWorksheet[]) wsMap.set(w.id, w);
    setWorksheets(wsMap);

    const list = ((subData || []) as LmsSubmission[]).filter((s) => wsMap.has(s.worksheet_id));
    setSubmissions(list);

    const initEdits: Record<string, { score: string; feedback: string }> = {};
    for (const s of list) {
      initEdits[s.id] = {
        score: String(s.teacher_score ?? s.ai_score ?? ''),
        feedback: s.teacher_feedback ?? s.ai_feedback ?? '',
      };
      // Sign any uploaded craft image paths for teacher preview
      const ws = wsMap.get(s.worksheet_id);
      for (const b of ws?.schema_json || []) {
        if (b.type === 'image_upload') {
          const path = String((s.answers_json || {})[b.id] || '');
          if (path && !path.startsWith('http') && !signedUrls[path]) {
            supabase.storage
              .from('lms-artifacts')
              .createSignedUrl(path, 3600)
              .then(({ data }) => {
                if (data?.signedUrl) setSignedUrls((p) => ({ ...p, [path]: data.signedUrl }));
              });
          }
        }
      }
    }
    setEdits(initEdits);
    setLoading(false);
  };

  useEffect(() => {
    load();
  }, [subject, grade]);

  const filtered = submissions.filter((s) => {
    if (statusFilter === 'all_pending') {
      return ['pending_ai_grade', 'ai_grading', 'ai_graded'].includes(s.status);
    }
    if (statusFilter === 'all') return true;
    return s.status === statusFilter;
  });

  const approveOne = async (sub: LmsSubmission, skipReload = false) => {
    const ws = worksheets.get(sub.worksheet_id);
    const edit = edits[sub.id] || { score: '', feedback: '' };
    const maxWritten = Number(ws?.max_written_score ?? 10);
    const parsedWritten =
      edit.score.trim() !== '' ? Number(edit.score) : Number(sub.ai_score ?? 0);
    const writtenScore = Number.isFinite(parsedWritten)
      ? Math.min(maxWritten, Math.max(0, parsedWritten))
      : 0;
    const maxTotal = Number(ws?.max_total_score ?? 10);
    const finalScore = computeFinalWorksheetScore(Number(sub.auto_score || 0), writtenScore, maxTotal);

    const { error } = await supabase
      .from('lms_submissions')
      .update({
        teacher_score: writtenScore,
        teacher_feedback: edit.feedback.trim() || sub.ai_feedback || 'ผ่านเกณฑ์การประเมิน',
        final_score: finalScore,
        status: 'approved' as SubmissionStatus,
        ai_claim_token: null,
        ai_claimed_at: null,
        approved_at: new Date().toISOString(),
        updated_at: new Date().toISOString(),
      })
      .eq('id', sub.id);

    if (error) setMsg(`ผิดพลาด: ${error.message}`);
    else if (!skipReload) {
      setMsg(`อนุมัติใบงานของ ${sub.student_name} (${finalScore}/${maxTotal}) เรียบร้อย`);
      await load();
    }
  };

  const aiGradeOne = async (sub: LmsSubmission, skipReload = false) => {
    setAiGradingId(sub.id);
    try {
      const { data: sessionData } = await supabase.auth.getSession();
      const jwt = sessionData.session?.access_token || '';
      const res = await fetch(`${SUPABASE_URL}/functions/v1/lms-api`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          apikey: SUPABASE_PUBLISHABLE_KEY,
          Authorization: `Bearer ${jwt}`,
        },
        body: JSON.stringify({ action: 'teacher_ai_grade', submissionId: sub.id }),
      });
      const json = (await res.json()) as { error?: string; aiResult?: { ai_score: number } };
      if (!res.ok) throw new Error(json.error || `HTTP ${res.status}`);
      if (!skipReload) {
        setMsg(`Gemini AI ตรวจข้ออัตนัยของ ${sub.student_name} เรียบร้อย (${json.aiResult?.ai_score ?? 0} คะแนน)`);
        await load();
      }
    } catch (err) {
      setMsg(err instanceof Error ? err.message : 'ไม่สามารถเรียก AI ตรวจใบงานได้');
    } finally {
      setAiGradingId(null);
    }
  };

  const aiGradeAllPending = async () => {
    const targets = submissions.filter((s) => s.status === 'pending_ai_grade');
    if (targets.length === 0) return;
    setMsg(`กำลังให้ Gemini AI ตรวจข้ออัตนัย ${targets.length} รายการ...`);
    for (const sub of targets) {
      await aiGradeOne(sub, true);
    }
    setMsg(`Gemini AI ตรวจข้ออัตนัยครบ ${targets.length} รายการแล้ว พร้อมให้ครูตรวจสอบและอนุมัติ`);
    await load();
  };

  const approveAllAiGraded = async () => {
    const targets = submissions.filter((s) => s.status === 'ai_graded');
    if (targets.length === 0) return;
    if (!window.confirm(`ยืนยันอนุมัติคะแนนที่ AI ตรวจแล้วทั้งหมด ${targets.length} รายการ?`)) return;
    for (const sub of targets) {
      await approveOne(sub, true);
    }
    setMsg(`อนุมัติคะแนนที่ AI ตรวจแล้วครบ ${targets.length} รายการเรียบร้อย`);
    await load();
  };

  const sendBackRevision = async (sub: LmsSubmission) => {
    const edit = edits[sub.id] || { score: '', feedback: '' };
    const feedback =
      edit.feedback.trim() || window.prompt('ระบุคำแนะนำที่อยากให้นักเรียนแก้ไขเพิ่มเติม:') || '';
    if (!feedback.trim()) return;
    await supabase
      .from('lms_submissions')
      .update({
        status: 'revision_requested',
        teacher_feedback: feedback.trim(),
        ai_claim_token: null,
        ai_claimed_at: null,
        updated_at: new Date().toISOString(),
      })
      .eq('id', sub.id);
    setMsg(`ส่งกลับแก้ไขให้ ${sub.student_name} แล้ว`);
    await load();
  };

  const aiGradedCount = submissions.filter((s) => s.status === 'ai_graded').length;
  const pendingCount = submissions.filter((s) => s.status === 'pending_ai_grade').length;

  return (
    <div className="space-y-4">
      <div className="flex flex-wrap items-center justify-between gap-3 rounded-2xl border border-slate-200 bg-white p-4">
        <div className="flex flex-wrap items-center gap-2">
          <select
            value={subject}
            onChange={(e) => setSubject(e.target.value as SubjectCode)}
            className="rounded-xl border border-slate-300 px-3 py-1.5 text-sm font-semibold"
          >
            {LMS_SUBJECTS.map((s) => (
              <option key={s.code} value={s.code}>
                {s.shortName}
              </option>
            ))}
          </select>
          <select
            value={grade}
            onChange={(e) => setGrade(e.target.value)}
            className="rounded-xl border border-slate-300 px-3 py-1.5 text-sm font-semibold"
          >
            <option value="ม.1">ม.1</option>
            <option value="ม.2">ม.2</option>
            <option value="ม.3">ม.3</option>
          </select>
          <select
            value={statusFilter}
            onChange={(e) => setStatusFilter(e.target.value)}
            className="rounded-xl border border-slate-300 px-3 py-1.5 text-sm"
          >
            <option value="all_pending">รอตรวจ + AI ตรวจแล้ว ({pendingCount + aiGradedCount})</option>
            <option value="ai_graded">AI ตรวจแล้ว รออนุมัติ ({aiGradedCount})</option>
            <option value="pending_ai_grade">รอ AI/Cyrus ตรวจ ({pendingCount})</option>
            <option value="approved">อนุมัติแล้ว</option>
            <option value="revision_requested">ส่งกลับแก้ไข</option>
            <option value="all">ทั้งหมด</option>
          </select>
          <button
            type="button"
            onClick={load}
            className="rounded-xl border border-slate-300 p-2 text-slate-600 hover:bg-slate-50"
          >
            <RefreshCw className={`h-4 w-4 ${loading ? 'animate-spin' : ''}`} />
          </button>
        </div>

        <div className="flex flex-wrap gap-2">
          <button
            type="button"
            disabled={pendingCount === 0 || aiGradingId !== null}
            onClick={aiGradeAllPending}
            className="inline-flex items-center gap-1.5 rounded-xl bg-indigo-600 px-4 py-2 text-xs font-bold text-white hover:bg-indigo-700 disabled:bg-slate-300"
          >
            <Sparkles className="h-4 w-4" /> ให้ Gemini AI ตรวจที่รอ ({pendingCount})
          </button>
          <button
            type="button"
            disabled={aiGradedCount === 0}
            onClick={approveAllAiGraded}
            className="inline-flex items-center gap-1.5 rounded-xl bg-emerald-600 px-4 py-2 text-xs font-bold text-white hover:bg-emerald-700 disabled:bg-slate-300"
          >
            <CheckCheck className="h-4 w-4" /> อนุมัติทั้งหมดที่ AI ตรวจแล้ว ({aiGradedCount})
          </button>
        </div>
      </div>

      {msg && <div className="rounded-xl bg-emerald-50 px-4 py-2 text-xs font-semibold text-emerald-800">{msg}</div>}

      {filtered.length === 0 ? (
        <div className="rounded-2xl border border-slate-200 bg-white p-10 text-center text-sm text-slate-500">
          ไม่มีใบงานในหมวดสถานะนี้ (เมื่อมีงานสถานะรอตรวจ สามารถสั่งผมตรวจหรือเปิด Cyrus Worker ได้ทันที)
        </div>
      ) : (
        <div className="space-y-4">
          {filtered.map((sub) => {
            const ws = worksheets.get(sub.worksheet_id);
            const edit = edits[sub.id] || { score: '', feedback: '' };
            return (
              <div key={sub.id} className="rounded-2xl border border-slate-200 bg-white p-5 shadow-xs space-y-3">
                <div className="flex flex-wrap items-center justify-between gap-2">
                  <div>
                    <div className="font-bold text-slate-900">
                      {sub.student_name} ({sub.student_room} • {sub.student_code})
                    </div>
                    <div className="text-xs text-slate-500">
                      {ws?.title || sub.worksheet_id} • ปรนัยอัตโนมัติ {sub.auto_score}/{ws?.max_auto_score ?? 0}
                      {sub.is_late && <span className="ml-2 text-amber-700 font-semibold">[ส่งช้า]</span>}
                    </div>
                  </div>
                  <span className="rounded-full bg-indigo-100 px-3 py-1 text-xs font-bold text-indigo-800">
                    {sub.status} {sub.ai_graded_by ? `(${sub.ai_graded_by})` : ''}
                  </span>
                </div>

                {/* Student answers summary */}
                <div className="space-y-2 rounded-xl bg-slate-50 p-3 text-xs">
                  {(ws?.schema_json || [])
                    .filter((b) => b.type !== 'section_header')
                    .map((b) => {
                      const val = (sub.answers_json || {})[b.id];
                      return (
                        <div key={b.id} className="border-b border-slate-200 pb-2 last:border-none last:pb-0">
                          <div className="font-semibold text-slate-700">{b.label}</div>
                          {b.type === 'artifact_link' && String(val || '').startsWith('http') ? (
                            <a
                              href={String(val)}
                              target="_blank"
                              rel="noopener noreferrer"
                              className="inline-flex items-center gap-1 text-blue-700 underline"
                            >
                              {String(val)} <ExternalLink className="h-3 w-3" />
                            </a>
                          ) : b.type === 'image_upload' && signedUrls[String(val || '')] ? (
                            <img
                              src={signedUrls[String(val)]}
                              alt="ชิ้นงาน"
                              className="mt-1 max-h-40 rounded-lg border border-slate-200"
                            />
                          ) : (
                            <div className="mt-0.5 whitespace-pre-wrap text-slate-900">
                              {typeof val === 'object' ? JSON.stringify(val) : String(val || '-')}
                            </div>
                          )}
                        </div>
                      );
                    })}
                </div>

                {/* AI KPA rubric breakdown */}
                {Array.isArray(sub.ai_rubric_json) && sub.ai_rubric_json.length > 0 && (
                  <div className="rounded-xl border border-indigo-200 bg-indigo-50/70 p-3 text-xs space-y-1">
                    <div className="font-bold text-indigo-950">
                      ผลการประเมินข้อเขียนเบื้องต้นจาก AI ({sub.ai_score}/{ws?.max_written_score})
                    </div>
                    {sub.ai_rubric_json.map((r, i) => (
                      <div key={i} className="flex flex-wrap justify-between gap-2 text-indigo-900">
                        <span>
                          [{r.kpa_dim}] {r.block_id} — {r.level}: {r.comment}
                        </span>
                        <strong>
                          {r.score}/{r.max_score}
                        </strong>
                      </div>
                    ))}
                  </div>
                )}

                {/* Teacher 1-click KPA quick rating + score/feedback + Approve/Revise */}
                <div className="grid gap-3 pt-1 sm:grid-cols-4">
                  <label className="text-xs font-semibold text-slate-700">
                    คะแนนส่วนข้อเขียน/ปฏิบัติ (เต็ม {ws?.max_written_score ?? 6})
                    <input
                      type="number"
                      step="0.5"
                      value={edit.score}
                      onChange={(e) =>
                        setEdits((p) => ({ ...p, [sub.id]: { ...edit, score: e.target.value } }))
                      }
                      className="mt-1 w-full rounded-lg border border-slate-300 px-2.5 py-1.5 text-sm font-bold"
                    />
                  </label>
                  <label className="text-xs font-semibold text-slate-700 sm:col-span-3">
                    ข้อเสนอแนะถึงนักเรียน
                    <input
                      type="text"
                      value={edit.feedback}
                      onChange={(e) =>
                        setEdits((p) => ({ ...p, [sub.id]: { ...edit, feedback: e.target.value } }))
                      }
                      className="mt-1 w-full rounded-lg border border-slate-300 px-3 py-1.5 text-sm"
                    />
                  </label>
                </div>

                <div className="flex flex-wrap items-center justify-between gap-2 pt-1">
                  <div className="flex flex-wrap gap-1.5 text-xs">
                    {[
                      { label: 'ดีมาก (เต็ม)', ratio: 1 },
                      { label: 'ดี (80%)', ratio: 0.8 },
                      { label: 'ผ่านเกณฑ์ (60%)', ratio: 0.6 },
                    ].map((preset) => (
                      <button
                        key={preset.label}
                        type="button"
                        onClick={() => {
                          const v = Math.round((ws?.max_written_score ?? 6) * preset.ratio * 2) / 2;
                          setEdits((p) => ({ ...p, [sub.id]: { ...edit, score: String(v) } }));
                        }}
                        className="rounded-lg bg-slate-100 px-2.5 py-1 font-semibold text-slate-700 hover:bg-blue-100"
                      >
                        {preset.label}
                      </button>
                    ))}
                  </div>
                  <div className="flex flex-wrap gap-2">
                    <button
                      type="button"
                      disabled={aiGradingId === sub.id}
                      onClick={() => aiGradeOne(sub)}
                      className="inline-flex items-center gap-1 rounded-xl border border-indigo-300 bg-indigo-50 px-3.5 py-2 text-xs font-bold text-indigo-700 hover:bg-indigo-100 disabled:opacity-50"
                    >
                      <Sparkles className="h-3.5 w-3.5" />
                      {aiGradingId === sub.id ? 'กำลังตรวจ...' : 'ให้ AI ตรวจ'}
                    </button>
                    <button
                      type="button"
                      onClick={() => sendBackRevision(sub)}
                      className="inline-flex items-center gap-1 rounded-xl border border-rose-300 bg-rose-50 px-3.5 py-2 text-xs font-bold text-rose-700 hover:bg-rose-100"
                    >
                      <RotateCcw className="h-3.5 w-3.5" /> ส่งกลับแก้ไข
                    </button>
                    <button
                      type="button"
                      onClick={() => approveOne(sub)}
                      className="inline-flex items-center gap-1 rounded-xl bg-emerald-600 px-4 py-2 text-xs font-bold text-white hover:bg-emerald-700"
                    >
                      <CheckCircle2 className="h-3.5 w-3.5" /> อนุมัติคะแนน
                    </button>
                  </div>
                </div>
              </div>
            );
          })}
        </div>
      )}
    </div>
  );
}
