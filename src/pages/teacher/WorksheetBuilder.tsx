import { useEffect, useState } from 'react';
import { Plus, RefreshCw, Save, Trash2 } from 'lucide-react';
import { LMS_SUBJECTS, type SubjectCode } from '../../lib/subjects.ts';
import { supabase } from '../../lib/supabase.ts';
import { gradeObjectiveAnswers } from '../../lib/worksheetGrading.ts';
import type { LmsWorksheet, WorksheetBlock, WorksheetBlockType } from '../../types/lms.ts';

const BLOCK_TYPES: Array<{ type: WorksheetBlockType; label: string }> = [
  { type: 'section_header', label: 'หัวข้อตอน' },
  { type: 'choice_single', label: 'เลือกตอบ 1 ข้อ (ตรวจอัตโนมัติ)' },
  { type: 'choice_multi', label: 'เลือกหลายข้อ (ตรวจอัตโนมัติ)' },
  { type: 'short_text', label: 'เติมคำสั้น' },
  { type: 'long_text', label: 'ข้อเขียนบรรยาย (AI ตรวจ)' },
  { type: 'table_fill', label: 'ตารางพิมพ์คำตอบ' },
  { type: 'artifact_link', label: 'แนบลิงก์ชิ้นงาน' },
  { type: 'image_upload', label: 'อัปโหลดภาพชิ้นงาน' },
];

export function WorksheetBuilder() {
  const [subject, setSubject] = useState<SubjectCode>('TECH');
  const [grade, setGrade] = useState('ม.1');
  const [worksheets, setWorksheets] = useState<LmsWorksheet[]>([]);
  const [selected, setSelected] = useState<LmsWorksheet | null>(null);
  const [answerKeyText, setAnswerKeyText] = useState('{}');
  const [rubricText, setRubricText] = useState('[]');
  const [msg, setMsg] = useState('');

  const effectiveGrade = subject === 'TECH' ? grade : 'ทุกระดับ';

  const load = async () => {
    const { data } = await supabase
      .from('lms_worksheets')
      .select('*')
      .eq('subject_code', subject)
      .eq('grade', effectiveGrade)
      .order('id', { ascending: true });
    setWorksheets((data || []) as LmsWorksheet[]);
  };

  useEffect(() => {
    load();
  }, [subject, grade]);

  const openWorksheet = async (ws: LmsWorksheet) => {
    setSelected(ws);
    setRubricText(JSON.stringify(ws.rubric_json || [], null, 2));
    const { data: keyRow } = await supabase
      .from('lms_worksheet_keys')
      .select('answer_key_json')
      .eq('worksheet_id', ws.id)
      .maybeSingle();
    setAnswerKeyText(JSON.stringify(keyRow?.answer_key_json || {}, null, 2));
    setMsg('');
  };

  const createExtraWorksheet = () => {
    const prefix = subject === 'TECH' ? grade.replace('ม.', 'M') : subject;
    const id = `${prefix}_EXTRA_${Date.now().toString().slice(-4)}`;
    setSelected({
      id,
      subject_code: subject,
      grade: effectiveGrade,
      lesson_id: null,
      title: 'ใบงานเสริมใหม่',
      instructions: 'พิมพ์คำตอบลงในช่องที่กำหนดให้ครบถ้วนแล้วกดส่ง',
      published: true,
      published_rooms: ['ทั้งหมด'],
      max_auto_score: 0,
      max_written_score: 10,
      max_total_score: 10,
      schema_json: [],
      rubric_json: [],
      due_at: null,
    });
    setAnswerKeyText('{}');
    setRubricText('[]');
  };

  const addBlock = (type: WorksheetBlockType) => {
    if (!selected) return;
    const id = `b_${Date.now().toString(36)}`;
    const block: WorksheetBlock = {
      id,
      type,
      label: type === 'section_header' ? 'ตอนที่ ...' : 'คำถามใหม่',
      required: type !== 'section_header',
      points: type === 'section_header' ? 0 : 2,
      grading:
        type === 'choice_single' || type === 'choice_multi'
          ? 'auto'
          : type === 'artifact_link' || type === 'image_upload'
            ? 'teacher'
            : 'ai_rubric',
      options: type === 'choice_single' || type === 'choice_multi' ? ['ตัวเลือกที่ 1', 'ตัวเลือกที่ 2'] : undefined,
      columns:
        type === 'table_fill'
          ? [
              { key: 'c1', label: 'หัวข้อ' },
              { key: 'c2', label: 'คำอธิบาย' },
            ]
          : undefined,
      presetRows: type === 'table_fill' ? [{ c1: '', c2: '' }] : undefined,
    };
    setSelected({ ...selected, schema_json: [...selected.schema_json, block] });
  };

  const saveWorksheet = async () => {
    if (!selected) return;
    setMsg('');
    try {
      const parsedKey = JSON.parse(answerKeyText);
      const parsedRubric = JSON.parse(rubricText);
      const { error: wErr } = await supabase.from('lms_worksheets').upsert(
        {
          ...selected,
          rubric_json: parsedRubric,
          updated_at: new Date().toISOString(),
        },
        { onConflict: 'id' }
      );
      if (wErr) throw wErr;

      const { error: kErr } = await supabase.from('lms_worksheet_keys').upsert(
        {
          worksheet_id: selected.id,
          answer_key_json: parsedKey,
          updated_at: new Date().toISOString(),
        },
        { onConflict: 'worksheet_id' }
      );
      if (kErr) throw kErr;

      setMsg(`บันทึกใบงาน ${selected.id} และเฉลยเรียบร้อยแล้ว`);
      await load();
    } catch (e) {
      setMsg(`ผิดพลาด: ${e instanceof Error ? e.message : 'JSON ไม่ถูกต้อง'}`);
    }
  };

  const regradeUnapproved = async () => {
    if (!selected) return;
    try {
      const parsedKey = JSON.parse(answerKeyText) as Record<string, unknown>;
      const { data: subs } = await supabase
        .from('lms_submissions')
        .select('id, answers_json, status')
        .eq('worksheet_id', selected.id)
        .in('status', ['pending_ai_grade', 'ai_graded', 'revision_requested']);
      let updated = 0;
      for (const s of subs || []) {
        const res = gradeObjectiveAnswers(
          selected.schema_json,
          parsedKey,
          (s.answers_json || {}) as Record<string, unknown>
        );
        await supabase
          .from('lms_submissions')
          .update({
            auto_score: res.autoScore,
            auto_breakdown_json: res.breakdown,
            updated_at: new Date().toISOString(),
          })
          .eq('id', s.id);
        updated++;
      }
      setMsg(`คำนวณคะแนนข้อปรนัยใหม่เรียบร้อย ${updated} รายการ (งานที่อนุมัติแล้วคงเดิม)`);
    } catch (e) {
      setMsg(e instanceof Error ? e.message : 'คำนวณใหม่ไม่สำเร็จ');
    }
  };

  return (
    <div className="grid gap-5 lg:grid-cols-3">
      <div className="space-y-3">
        <div className="flex flex-wrap items-center justify-between gap-2">
          <div className="flex flex-wrap items-center gap-1.5">
            <select
              value={subject}
              onChange={(e) => {
                setSubject(e.target.value as SubjectCode);
                setSelected(null);
              }}
              className="rounded-xl border border-slate-300 bg-white px-2.5 py-1.5 text-xs font-semibold"
            >
              {LMS_SUBJECTS.map((s) => (
                <option key={s.code} value={s.code}>
                  {s.shortName}
                </option>
              ))}
            </select>
            {subject === 'TECH' && (
              <select
                value={grade}
                onChange={(e) => {
                  setGrade(e.target.value);
                  setSelected(null);
                }}
                className="rounded-xl border border-slate-300 bg-white px-2.5 py-1.5 text-xs font-semibold"
              >
                <option value="ม.1">ม.1</option>
                <option value="ม.2">ม.2</option>
                <option value="ม.3">ม.3</option>
              </select>
            )}
          </div>
          <button
            type="button"
            onClick={createExtraWorksheet}
            className="inline-flex items-center gap-1 rounded-xl bg-blue-700 px-3 py-1.5 text-xs font-bold text-white hover:bg-blue-800"
          >
            <Plus className="h-3.5 w-3.5" /> สร้างใบงานใหม่
          </button>
        </div>

        <div className="space-y-2">
          {worksheets.map((ws) => (
            <button
              key={ws.id}
              type="button"
              onClick={() => openWorksheet(ws)}
              className={`w-full rounded-xl border p-3 text-left transition ${
                selected?.id === ws.id
                  ? 'border-blue-500 bg-blue-50'
                  : 'border-slate-200 bg-white hover:bg-slate-50'
              }`}
            >
              <div className="text-xs font-bold text-blue-700">
                {ws.id} {ws.lesson_id ? `• ${ws.lesson_id}` : '• ใบงานเสริม'}
              </div>
              <div className="mt-0.5 text-sm font-semibold text-slate-900">{ws.title}</div>
              <div className="mt-1 text-xs text-slate-500">
                เต็ม {ws.max_total_score} (อัตโนมัติ {ws.max_auto_score} / ข้อเขียน {ws.max_written_score})
              </div>
            </button>
          ))}
        </div>
      </div>

      <div className="lg:col-span-2">
        {!selected ? (
          <div className="rounded-2xl border border-dashed border-slate-300 bg-white p-10 text-center text-sm text-slate-500">
            เลือกใบงานทางซ้ายเพื่อแก้ไข หรือกด "สร้างใบงานใหม่"
          </div>
        ) : (
          <div className="space-y-4 rounded-2xl border border-slate-200 bg-white p-5 shadow-xs">
            <div className="flex flex-wrap items-center justify-between gap-2">
              <h3 className="font-bold text-slate-900">ตัวสร้างใบงานไร้กระดาษ ({selected.id})</h3>
              <div className="flex gap-2">
                <button
                  type="button"
                  onClick={regradeUnapproved}
                  className="inline-flex items-center gap-1 rounded-lg border border-amber-300 bg-amber-50 px-3 py-1.5 text-xs font-semibold text-amber-900 hover:bg-amber-100"
                >
                  <RefreshCw className="h-3.5 w-3.5" /> คำนวณปรนัยใหม่
                </button>
                <button
                  type="button"
                  onClick={saveWorksheet}
                  className="inline-flex items-center gap-1 rounded-lg bg-blue-700 px-4 py-1.5 text-xs font-bold text-white hover:bg-blue-800"
                >
                  <Save className="h-3.5 w-3.5" /> บันทึกใบงาน
                </button>
              </div>
            </div>

            {msg && <div className="rounded-lg bg-emerald-50 px-3 py-2 text-xs font-semibold text-emerald-800">{msg}</div>}

            <input
              type="text"
              value={selected.title}
              onChange={(e) => setSelected({ ...selected, title: e.target.value })}
              className="w-full rounded-lg border border-slate-300 px-3 py-2 text-sm font-semibold"
            />
            <textarea
              rows={2}
              value={selected.instructions}
              onChange={(e) => setSelected({ ...selected, instructions: e.target.value })}
              className="w-full rounded-lg border border-slate-300 px-3 py-2 text-xs"
            />

            <div className="grid gap-3 sm:grid-cols-3">
              <label className="text-xs font-semibold text-slate-700">
                คะแนนปรนัยอัตโนมัติ
                <input
                  type="number"
                  value={selected.max_auto_score}
                  onChange={(e) =>
                    setSelected({
                      ...selected,
                      max_auto_score: Number(e.target.value),
                      max_total_score: Number(e.target.value) + Number(selected.max_written_score),
                    })
                  }
                  className="mt-1 w-full rounded-lg border border-slate-300 px-2.5 py-1.5 text-sm"
                />
              </label>
              <label className="text-xs font-semibold text-slate-700">
                คะแนนข้อเขียน/ปฏิบัติ
                <input
                  type="number"
                  value={selected.max_written_score}
                  onChange={(e) =>
                    setSelected({
                      ...selected,
                      max_written_score: Number(e.target.value),
                      max_total_score: Number(selected.max_auto_score) + Number(e.target.value),
                    })
                  }
                  className="mt-1 w-full rounded-lg border border-slate-300 px-2.5 py-1.5 text-sm"
                />
              </label>
              <label className="text-xs font-semibold text-slate-700">
                กำหนดส่ง (Soft Deadline)
                <input
                  type="datetime-local"
                  value={selected.due_at ? selected.due_at.slice(0, 16) : ''}
                  onChange={(e) =>
                    setSelected({ ...selected, due_at: e.target.value ? new Date(e.target.value).toISOString() : null })
                  }
                  className="mt-1 w-full rounded-lg border border-slate-300 px-2.5 py-1.5 text-xs"
                />
              </label>
            </div>

            {/* Add block palette */}
            <div className="flex flex-wrap gap-1.5 border-y border-slate-200 py-3">
              {BLOCK_TYPES.map((bt) => (
                <button
                  key={bt.type}
                  type="button"
                  onClick={() => addBlock(bt.type)}
                  className="rounded-lg bg-slate-100 px-2.5 py-1 text-xs font-semibold text-slate-700 hover:bg-blue-100 hover:text-blue-800"
                >
                  + {bt.label}
                </button>
              ))}
            </div>

            {/* Block list */}
            <div className="space-y-2.5">
              {selected.schema_json.map((b, idx) => (
                <div key={b.id} className="rounded-xl border border-slate-200 bg-slate-50 p-3 space-y-2">
                  <div className="flex items-center justify-between gap-2">
                    <span className="rounded bg-blue-100 px-2 py-0.5 text-[11px] font-bold text-blue-800">
                      {b.type} ({b.id})
                    </span>
                    <button
                      type="button"
                      onClick={() =>
                        setSelected({
                          ...selected,
                          schema_json: selected.schema_json.filter((_, i) => i !== idx),
                        })
                      }
                      className="text-rose-600 hover:text-rose-800"
                    >
                      <Trash2 className="h-4 w-4" />
                    </button>
                  </div>
                  <div className="grid gap-2 sm:grid-cols-4">
                    <input
                      type="text"
                      value={b.label}
                      onChange={(e) => {
                        const next = [...selected.schema_json];
                        next[idx] = { ...b, label: e.target.value };
                        setSelected({ ...selected, schema_json: next });
                      }}
                      className="rounded border border-slate-300 bg-white px-2.5 py-1 text-xs sm:col-span-3"
                    />
                    <input
                      type="number"
                      value={b.points ?? 0}
                      onChange={(e) => {
                        const next = [...selected.schema_json];
                        next[idx] = { ...b, points: Number(e.target.value) };
                        setSelected({ ...selected, schema_json: next });
                      }}
                      className="rounded border border-slate-300 bg-white px-2.5 py-1 text-xs"
                      placeholder="คะแนน"
                    />
                  </div>
                </div>
              ))}
            </div>

            <div className="grid gap-3 md:grid-cols-2">
              <label className="text-xs font-bold text-slate-700">
                เฉลยข้อปรนัย &amp; แนวคำตอบ AI (lms_worksheet_keys JSON)
                <textarea
                  rows={6}
                  value={answerKeyText}
                  onChange={(e) => setAnswerKeyText(e.target.value)}
                  className="mt-1 w-full rounded-lg border border-slate-300 font-mono text-xs p-2"
                />
              </label>
              <label className="text-xs font-bold text-slate-700">
                เกณฑ์รูบริก KPA (rubric_json)
                <textarea
                  rows={6}
                  value={rubricText}
                  onChange={(e) => setRubricText(e.target.value)}
                  className="mt-1 w-full rounded-lg border border-slate-300 font-mono text-xs p-2"
                />
              </label>
            </div>
          </div>
        )}
      </div>
    </div>
  );
}
