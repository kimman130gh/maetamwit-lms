import { useEffect, useState } from 'react';
import {
  CheckCircle2,
  Clock,
  ExternalLink,
  ImagePlus,
  Printer,
  RotateCcw,
  Save,
  Send,
} from 'lucide-react';
import { clearLocalDraft, loadLocalDraft, saveLocalDraft } from '../lib/draftStorage.ts';
import { compressImageForUpload } from '../lib/imageCompress.ts';
import { studentApi } from '../lib/studentApi.ts';
import type { LmsSubmission, LmsWorksheet, WorksheetBlock } from '../types/lms.ts';

interface Props {
  token: string;
  studentCode: string;
  worksheet: LmsWorksheet;
  submission: LmsSubmission | null;
  onSubmissionUpdated: (sub: LmsSubmission) => void;
  onRequestPrint: () => void;
}

const LOCKED = new Set(['pending_ai_grade', 'ai_grading', 'ai_graded', 'approved']);

function buildInitialAnswers(
  worksheet: LmsWorksheet,
  submission: LmsSubmission | null,
  studentCode: string
): Record<string, unknown> {
  const defaults: Record<string, unknown> = {};
  for (const b of worksheet.schema_json) {
    if (b.type === 'table_fill') {
      defaults[b.id] = b.presetRows
        ? b.presetRows.map((r) => ({ ...r }))
        : [Object.fromEntries((b.columns || []).map((c) => [c.key, '']))];
    } else if (b.type === 'choice_multi') {
      defaults[b.id] = [];
    }
  }
  const serverAns = submission?.answers_json || {};
  const localDraft =
    !submission || !LOCKED.has(submission.status) ? loadLocalDraft(studentCode, worksheet.id) : null;
  return { ...defaults, ...serverAns, ...(localDraft || {}) };
}

export function WorksheetRenderer({
  token,
  studentCode,
  worksheet,
  submission,
  onSubmissionUpdated,
  onRequestPrint,
}: Props) {
  const [answers, setAnswers] = useState<Record<string, unknown>>(() =>
    buildInitialAnswers(worksheet, submission, studentCode)
  );
  const [saving, setSaving] = useState(false);
  const [submitting, setSubmitting] = useState(false);
  const [uploadingBlock, setUploadingBlock] = useState<string | null>(null);
  const [notice, setNotice] = useState('');
  const [error, setError] = useState('');
  const [imageUrls, setImageUrls] = useState<Record<string, string>>({});

  const isLocked = Boolean(submission && LOCKED.has(submission.status));

  useEffect(() => {
    setAnswers(buildInitialAnswers(worksheet, submission, studentCode));
  }, [worksheet.id, submission?.status, submission?.updated_at]);

  // Fetch signed preview URLs for any uploaded images
  useEffect(() => {
    const imgBlocks = worksheet.schema_json.filter((b) => b.type === 'image_upload');
    for (const b of imgBlocks) {
      const storagePath = String(answers[b.id] || '');
      if (storagePath && !storagePath.startsWith('http') && !imageUrls[storagePath]) {
        studentApi
          .signReadUrl(token, storagePath)
          .then((res) => setImageUrls((prev) => ({ ...prev, [storagePath]: res.signedUrl })))
          .catch(() => {});
      }
    }
  }, [answers, token, worksheet.schema_json]);

  const updateAnswer = (blockId: string, value: unknown) => {
    if (isLocked) return;
    setAnswers((prev) => {
      const next = { ...prev, [blockId]: value };
      saveLocalDraft(studentCode, worksheet.id, next);
      return next;
    });
  };

  const handleSaveDraft = async () => {
    setSaving(true);
    setError('');
    setNotice('');
    try {
      const res = await studentApi.saveDraft(token, worksheet.id, answers);
      onSubmissionUpdated(res.submission);
      setNotice('บันทึกร่างขึ้นระบบเรียบร้อยแล้ว');
    } catch (e) {
      setError(e instanceof Error ? e.message : 'บันทึกร่างไม่สำเร็จ');
    } finally {
      setSaving(false);
    }
  };

  const handleSubmit = async () => {
    const missingRequired = worksheet.schema_json.filter((b) => {
      if (!b.required || b.type === 'section_header') return false;
      const val = answers[b.id];
      if (b.type === 'choice_multi') return !Array.isArray(val) || val.length === 0;
      if (b.type === 'table_fill') {
        if (!Array.isArray(val)) return true;
        return val.every((row) =>
          (b.columns || []).every((c) => c.readOnly || !String((row as Record<string, string>)[c.key] || '').trim())
        );
      }
      return !String(val || '').trim();
    });

    if (missingRequired.length > 0) {
      const ok = window.confirm(
        `ยังมีคำถามที่ยังไม่ได้กรอกอีก ${missingRequired.length} ช่อง ต้องการส่งใบงานเลยหรือไม่?`
      );
      if (!ok) return;
    }

    setSubmitting(true);
    setError('');
    setNotice('');
    try {
      const res = await studentApi.submitWorksheet(token, worksheet.id, answers);
      clearLocalDraft(studentCode, worksheet.id);
      onSubmissionUpdated(res.submission);
      setNotice(
        res.submission.status === 'approved'
          ? `ส่งใบงานสำเร็จ! ได้คะแนนอัตโนมัติ ${res.submission.final_score}/${worksheet.max_total_score}`
          : `ส่งใบงานสำเร็จ! คะแนนส่วนปรนัยอัตโนมัติ ${res.autoScore}/${res.maxAutoScore} — ส่วนข้อเขียนเข้าคิวรอ AI/ครูตรวจแล้ว`
      );
    } catch (e) {
      setError(e instanceof Error ? e.message : 'ส่งใบงานไม่สำเร็จ');
    } finally {
      setSubmitting(false);
    }
  };

  const handleImageSelect = async (block: WorksheetBlock, file: File | null) => {
    if (!file || isLocked) return;
    setUploadingBlock(block.id);
    setError('');
    try {
      const compressed = await compressImageForUpload(file);
      const { storagePath, signedUrl } = await studentApi.createUploadUrl(
        token,
        worksheet.id,
        'image/jpeg',
        compressed.size
      );
      const upRes = await fetch(signedUrl, {
        method: 'PUT',
        headers: { 'Content-Type': 'image/jpeg' },
        body: compressed,
      });
      if (!upRes.ok) throw new Error('อัปโหลดภาพขึ้นระบบไม่สำเร็จ');
      updateAnswer(block.id, storagePath);
      const localUrl = URL.createObjectURL(compressed);
      setImageUrls((prev) => ({ ...prev, [storagePath]: localUrl }));
      setNotice(`อัปโหลดภาพเรียบร้อย (${Math.round(compressed.size / 1024)} KB)`);
    } catch (e) {
      setError(e instanceof Error ? e.message : 'อัปโหลดภาพไม่สำเร็จ');
    } finally {
      setUploadingBlock(null);
    }
  };

  const renderStatusBanner = () => {
    if (!submission) return null;
    if (submission.status === 'approved') {
      return (
        <div className="rounded-xl border border-emerald-300 bg-emerald-50 p-4 text-sm text-emerald-950">
          <div className="flex flex-wrap items-center justify-between gap-2">
            <div className="flex items-center gap-2 font-bold">
              <CheckCircle2 className="h-5 w-5 text-emerald-600" />
              ตรวจอนุมัติแล้ว — คะแนนสุทธิ {submission.final_score ?? 0} / {worksheet.max_total_score} คะแนน
              {submission.is_late && (
                <span className="rounded bg-amber-100 px-2 py-0.5 text-xs text-amber-800">ส่งหลังกำหนด</span>
              )}
            </div>
            <button
              type="button"
              onClick={onRequestPrint}
              className="inline-flex items-center gap-1.5 rounded-lg bg-emerald-700 px-3 py-1.5 text-xs font-bold text-white hover:bg-emerald-800"
            >
              <Printer className="h-3.5 w-3.5" /> พิมพ์ใบงาน (A4)
            </button>
          </div>
          {(submission.teacher_feedback || submission.ai_feedback) && (
            <div className="mt-2 rounded-lg bg-white/80 p-2.5 text-slate-800">
              <strong>ข้อเสนอแนะจากครู:</strong> {submission.teacher_feedback || submission.ai_feedback}
            </div>
          )}
        </div>
      );
    }
    if (submission.status === 'revision_requested') {
      return (
        <div className="rounded-xl border border-rose-300 bg-rose-50 p-4 text-sm text-rose-950">
          <div className="flex items-center gap-2 font-bold">
            <RotateCcw className="h-5 w-5 text-rose-600" />
            ครูส่งกลับให้แก้ไขเพิ่มเติม (ส่งครั้งที่ {submission.revision_count + 1})
          </div>
          {submission.teacher_feedback && (
            <p className="mt-1 text-rose-900">หมายเหตุครู: {submission.teacher_feedback}</p>
          )}
        </div>
      );
    }
    if (submission.status !== 'draft') {
      return (
        <div className="rounded-xl border border-blue-200 bg-blue-50 p-4 text-sm text-blue-950">
          <div className="flex items-center gap-2 font-bold">
            <Clock className="h-5 w-5 text-blue-600" />
            ส่งใบงานแล้ว — คะแนนปรนัยอัตโนมัติ {submission.auto_score}/{worksheet.max_auto_score} | ส่วนข้อเขียนกำลังรอ AI/ครูตรวจ
          </div>
        </div>
      );
    }
    return null;
  };

  return (
    <div className="space-y-5">
      <div className="rounded-2xl border border-slate-200 bg-white p-5 shadow-xs">
        <div className="flex flex-wrap items-start justify-between gap-2">
          <div>
            <h3 className="text-lg font-bold text-slate-900">{worksheet.title}</h3>
            <p className="mt-1 text-sm text-slate-600">{worksheet.instructions}</p>
          </div>
          <div className="rounded-xl bg-slate-100 px-3 py-1.5 text-xs font-semibold text-slate-700">
            คะแนนเต็ม {worksheet.max_total_score} (อัตโนมัติ {worksheet.max_auto_score} + ข้อเขียน/ปฏิบัติ {worksheet.max_written_score})
          </div>
        </div>

        <div className="mt-4 space-y-3">
          {renderStatusBanner()}
          {notice && (
            <div className="rounded-lg border border-emerald-200 bg-emerald-50 px-3 py-2 text-sm text-emerald-800">
              {notice}
            </div>
          )}
          {error && (
            <div className="rounded-lg border border-rose-200 bg-rose-50 px-3 py-2 text-sm text-rose-700">
              {error}
            </div>
          )}
        </div>

        <div className="mt-6 space-y-5">
          {worksheet.schema_json.map((block) => {
            if (block.type === 'section_header') {
              return (
                <div key={block.id} className="border-l-4 border-blue-600 bg-blue-50/70 px-4 py-2.5 rounded-r-xl">
                  <div className="font-bold text-blue-950">{block.label}</div>
                  {block.description && <div className="text-xs text-slate-600 mt-0.5">{block.description}</div>}
                </div>
              );
            }

            const autoInfo = submission?.auto_breakdown_json?.[block.id];

            return (
              <div key={block.id} className="rounded-xl border border-slate-200 bg-slate-50/40 p-4">
                <div className="flex flex-wrap items-center justify-between gap-2">
                  <label className="text-sm font-semibold text-slate-900">
                    {block.label}
                    {block.required && <span className="ml-1 text-rose-600">*</span>}
                  </label>
                  <div className="flex items-center gap-2 text-xs">
                    {block.points ? (
                      <span className="rounded-full bg-slate-200 px-2 py-0.5 font-semibold text-slate-700">
                        {block.points} คะแนน
                      </span>
                    ) : null}
                    {autoInfo && submission?.status !== 'draft' && (
                      <span
                        className={`rounded-full px-2 py-0.5 font-bold ${
                          autoInfo.correct ? 'bg-emerald-100 text-emerald-800' : 'bg-amber-100 text-amber-800'
                        }`}
                      >
                        ได้ {autoInfo.score}/{autoInfo.max}
                      </span>
                    )}
                  </div>
                </div>

                {block.type === 'choice_single' && (
                  <div className="mt-2.5 space-y-2">
                    {(block.options || []).map((opt) => (
                      <label
                        key={opt}
                        className={`flex cursor-pointer items-center gap-2.5 rounded-lg border px-3 py-2 text-sm ${
                          answers[block.id] === opt
                            ? 'border-blue-500 bg-blue-50 font-medium text-blue-950'
                            : 'border-slate-200 bg-white hover:bg-slate-50'
                        }`}
                      >
                        <input
                          type="radio"
                          disabled={isLocked}
                          checked={answers[block.id] === opt}
                          onChange={() => updateAnswer(block.id, opt)}
                          className="accent-blue-600"
                        />
                        <span>{opt}</span>
                      </label>
                    ))}
                  </div>
                )}

                {block.type === 'choice_multi' && (
                  <div className="mt-2.5 space-y-2">
                    {(block.options || []).map((opt) => {
                      const list = Array.isArray(answers[block.id]) ? (answers[block.id] as string[]) : [];
                      const checked = list.includes(opt);
                      return (
                        <label
                          key={opt}
                          className={`flex cursor-pointer items-center gap-2.5 rounded-lg border px-3 py-2 text-sm ${
                            checked
                              ? 'border-blue-500 bg-blue-50 font-medium text-blue-950'
                              : 'border-slate-200 bg-white hover:bg-slate-50'
                          }`}
                        >
                          <input
                            type="checkbox"
                            disabled={isLocked}
                            checked={checked}
                            onChange={(e) => {
                              const next = e.target.checked
                                ? [...list, opt]
                                : list.filter((x) => x !== opt);
                              updateAnswer(block.id, next);
                            }}
                            className="accent-blue-600"
                          />
                          <span>{opt}</span>
                        </label>
                      );
                    })}
                  </div>
                )}

                {block.type === 'short_text' && (
                  <input
                    type="text"
                    disabled={isLocked}
                    value={String(answers[block.id] || '')}
                    onChange={(e) => updateAnswer(block.id, e.target.value)}
                    placeholder={block.placeholder || 'พิมพ์คำตอบที่นี่...'}
                    className="mt-2.5 w-full rounded-lg border border-slate-300 bg-white px-3.5 py-2 text-sm focus:border-blue-500 focus:outline-none disabled:bg-slate-100"
                  />
                )}

                {block.type === 'long_text' && (
                  <textarea
                    rows={3}
                    disabled={isLocked}
                    value={String(answers[block.id] || '')}
                    onChange={(e) => updateAnswer(block.id, e.target.value)}
                    placeholder={block.placeholder || 'พิมพ์คำอธิบายของคุณที่นี่...'}
                    className="mt-2.5 w-full rounded-lg border border-slate-300 bg-white px-3.5 py-2 text-sm focus:border-blue-500 focus:outline-none disabled:bg-slate-100"
                  />
                )}

                {block.type === 'table_fill' && (
                  <div className="mt-2.5 overflow-x-auto">
                    <table className="w-full min-w-[540px] border-collapse overflow-hidden rounded-lg border border-slate-300 bg-white text-sm">
                      <thead className="bg-slate-100 text-left text-xs font-bold text-slate-700">
                        <tr>
                          {(block.columns || []).map((col) => (
                            <th key={col.key} className="border border-slate-300 px-3 py-2">
                              {col.label}
                            </th>
                          ))}
                        </tr>
                      </thead>
                      <tbody>
                        {(Array.isArray(answers[block.id])
                          ? (answers[block.id] as Array<Record<string, string>>)
                          : []
                        ).map((row, rIdx) => (
                          <tr key={rIdx}>
                            {(block.columns || []).map((col) => (
                              <td key={col.key} className="border border-slate-300 p-1.5 align-top">
                                {col.readOnly ? (
                                  <div className="px-2 py-1.5 font-medium text-slate-800">{row[col.key]}</div>
                                ) : (
                                  <textarea
                                    rows={2}
                                    disabled={isLocked}
                                    value={row[col.key] || ''}
                                    placeholder={col.placeholder || 'พิมพ์คำตอบ...'}
                                    onChange={(e) => {
                                      const rows = [
                                        ...(answers[block.id] as Array<Record<string, string>>),
                                      ];
                                      rows[rIdx] = { ...rows[rIdx], [col.key]: e.target.value };
                                      updateAnswer(block.id, rows);
                                    }}
                                    className="w-full rounded border border-slate-200 px-2 py-1 text-sm focus:border-blue-500 focus:outline-none disabled:bg-slate-100"
                                  />
                                )}
                              </td>
                            ))}
                          </tr>
                        ))}
                      </tbody>
                    </table>
                  </div>
                )}

                {block.type === 'artifact_link' && (
                  <div className="mt-2.5 flex gap-2">
                    <input
                      type="url"
                      disabled={isLocked}
                      value={String(answers[block.id] || '')}
                      onChange={(e) => updateAnswer(block.id, e.target.value)}
                      placeholder={block.placeholder || 'https://...'}
                      className="flex-1 rounded-lg border border-slate-300 bg-white px-3.5 py-2 text-sm focus:border-blue-500 focus:outline-none disabled:bg-slate-100"
                    />
                    {String(answers[block.id] || '').startsWith('http') && (
                      <a
                        href={String(answers[block.id])}
                        target="_blank"
                        rel="noopener noreferrer"
                        className="inline-flex items-center gap-1 rounded-lg border border-slate-300 bg-white px-3 text-xs font-semibold text-blue-700 hover:bg-blue-50"
                      >
                        เปิดลิงก์ <ExternalLink className="h-3.5 w-3.5" />
                      </a>
                    )}
                  </div>
                )}

                {block.type === 'image_upload' && (
                  <div className="mt-2.5 space-y-2">
                    {!isLocked && (
                      <label className="inline-flex cursor-pointer items-center gap-2 rounded-lg border border-dashed border-blue-400 bg-white px-4 py-2 text-xs font-semibold text-blue-700 hover:bg-blue-50">
                        <ImagePlus className="h-4 w-4" />
                        {uploadingBlock === block.id ? 'กำลังย่อขนาดและอัปโหลด...' : 'เลือกรูปภาพชิ้นงาน (ย่ออัตโนมัติ <= 300 KB)'}
                        <input
                          type="file"
                          accept="image/jpeg,image/png,image/webp"
                          className="hidden"
                          onChange={(e) => handleImageSelect(block, e.target.files?.[0] || null)}
                        />
                      </label>
                    )}
                    {Boolean(answers[block.id]) && imageUrls[String(answers[block.id])] && (
                      <img
                        src={imageUrls[String(answers[block.id])]}
                        alt="ชิ้นงานนักเรียน"
                        className="max-h-56 rounded-xl border border-slate-200 object-contain"
                      />
                    )}
                  </div>
                )}
              </div>
            );
          })}
        </div>

        {!isLocked && (
          <div className="mt-6 flex flex-wrap items-center justify-between gap-3 border-t border-slate-200 pt-4">
            <span className="text-xs text-slate-500">
              ระบบบันทึกร่างในเครื่องให้อัตโนมัติทุกครั้งที่พิมพ์
            </span>
            <div className="flex flex-wrap gap-2">
              <button
                type="button"
                disabled={saving || submitting}
                onClick={handleSaveDraft}
                className="inline-flex items-center gap-1.5 rounded-xl border border-slate-300 bg-white px-4 py-2.5 text-sm font-semibold text-slate-700 hover:bg-slate-50 disabled:opacity-50"
              >
                <Save className="h-4 w-4" />
                {saving ? 'กำลังบันทึก...' : 'บันทึกร่างขึ้นระบบ'}
              </button>
              <button
                type="button"
                disabled={saving || submitting}
                onClick={handleSubmit}
                className="inline-flex items-center gap-1.5 rounded-xl bg-blue-600 px-5 py-2.5 text-sm font-bold text-white shadow-sm hover:bg-blue-700 disabled:opacity-50"
              >
                <Send className="h-4 w-4" />
                {submitting ? 'กำลังส่งใบงาน...' : 'ส่งใบงานให้ระบบตรวจ'}
              </button>
            </div>
          </div>
        )}
      </div>
    </div>
  );
}
