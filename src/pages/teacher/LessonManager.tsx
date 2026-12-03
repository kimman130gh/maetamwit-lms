import { useEffect, useState } from 'react';
import { Lock, Plus, Save, Unlock } from 'lucide-react';
import { LMS_SUBJECTS, type SubjectCode } from '../../lib/subjects.ts';
import { supabase } from '../../lib/supabase.ts';
import type { LmsLesson, LmsLessonTopic } from '../../types/lms.ts';

export function LessonManager() {
  const [subject, setSubject] = useState<SubjectCode>('TECH');
  const [grade, setGrade] = useState('ม.1');
  const [lessons, setLessons] = useState<LmsLesson[]>([]);
  const [topics, setTopics] = useState<LmsLessonTopic[]>([]);
  const [editing, setEditing] = useState<LmsLesson | null>(null);
  const [msg, setMsg] = useState('');

  const effectiveGrade = subject === 'TECH' ? grade : 'ทุกระดับ';

  const load = async () => {
    const [{ data: lData }, { data: tData }] = await Promise.all([
      supabase
        .from('lms_lessons')
        .select('*')
        .eq('subject_code', subject)
        .eq('grade', effectiveGrade)
        .order('unit_no', { ascending: true })
        .order('lesson_no', { ascending: true }),
      supabase.from('lms_lesson_topics').select('*').order('topic_no', { ascending: true }),
    ]);
    setLessons((lData || []) as LmsLesson[]);
    setTopics((tData || []) as LmsLessonTopic[]);
  };

  useEffect(() => {
    load();
  }, [subject, grade]);

  const togglePublish = async (lesson: LmsLesson) => {
    const next = !lesson.published;
    await Promise.all([
      supabase.from('lms_lessons').update({ published: next, updated_at: new Date().toISOString() }).eq('id', lesson.id),
      supabase.from('lms_worksheets').update({ published: next, updated_at: new Date().toISOString() }).eq('lesson_id', lesson.id),
    ]);
    await load();
  };

  const createBlankLesson = () => {
    const nextNo = lessons.length + 1;
    const prefix = subject === 'TECH' ? grade.replace('ม.', 'M') : subject;
    setEditing({
      id: `${prefix}_L${String(nextNo).padStart(2, '0')}`,
      subject_code: subject,
      grade: effectiveGrade,
      unit_no: 1,
      unit_title: 'หน่วยการเรียนรู้เพิ่มเติม',
      lesson_no: nextNo,
      title: '',
      indicators: '',
      summary_md: '',
      cover_image_url: '',
      resources_json: [],
      slide_url: '',
      video_url: '',
      pre_exam_id: null,
      post_exam_id: null,
      published: false,
      published_rooms: ['ทั้งหมด'],
      require_worksheet_for_post: false,
    });
  };

  const saveLesson = async () => {
    if (!editing || !editing.title.trim()) return;
    setMsg('');
    const { error } = await supabase.from('lms_lessons').upsert(
      { ...editing, updated_at: new Date().toISOString() },
      { onConflict: 'id' }
    );
    if (error) {
      setMsg(`บันทึกไม่สำเร็จ: ${error.message}`);
      return;
    }
    setMsg(`บันทึกบทเรียน ${editing.id} เรียบร้อยแล้ว`);
    setEditing(null);
    await load();
  };

  const updateTopicPassScore = async (topicId: string, passScore: number) => {
    await supabase
      .from('lms_lesson_topics')
      .update({ pass_score: passScore, updated_at: new Date().toISOString() })
      .eq('id', topicId);
    await load();
  };

  return (
    <div className="space-y-5">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <div className="flex flex-wrap items-center gap-2">
          <label className="text-sm font-bold text-slate-700">รายวิชา:</label>
          <select
            value={subject}
            onChange={(e) => setSubject(e.target.value as SubjectCode)}
            className="rounded-xl border border-slate-300 bg-white px-3 py-1.5 text-sm font-semibold"
          >
            {LMS_SUBJECTS.map((s) => (
              <option key={s.code} value={s.code}>
                {s.shortName}
              </option>
            ))}
          </select>
          {subject === 'TECH' && (
            <>
              <label className="text-sm font-bold text-slate-700">ระดับชั้น:</label>
              <select
                value={grade}
                onChange={(e) => setGrade(e.target.value)}
                className="rounded-xl border border-slate-300 bg-white px-3 py-1.5 text-sm font-semibold"
              >
                <option value="ม.1">ม.1</option>
                <option value="ม.2">ม.2</option>
                <option value="ม.3">ม.3</option>
              </select>
            </>
          )}
        </div>
        <button
          type="button"
          onClick={createBlankLesson}
          className="inline-flex items-center gap-1.5 rounded-xl bg-blue-700 px-4 py-2 text-xs font-bold text-white hover:bg-blue-800"
        >
          <Plus className="h-4 w-4" /> เพิ่มบทเรียนใหม่
        </button>
      </div>

      {msg && <div className="rounded-xl bg-emerald-50 px-4 py-2 text-xs font-semibold text-emerald-800">{msg}</div>}

      {editing && (
        <div className="rounded-2xl border-2 border-blue-300 bg-white p-5 space-y-3 shadow-sm">
          <h3 className="font-bold text-blue-950">แก้ไข / สร้างบทเรียน ({editing.id})</h3>
          <div className="grid gap-3 sm:grid-cols-3">
            <input
              type="text"
              value={editing.id}
              onChange={(e) => setEditing({ ...editing, id: e.target.value })}
              placeholder="รหัสบทเรียน เช่น M1_L11"
              className="rounded-lg border border-slate-300 px-3 py-2 text-sm"
            />
            <input
              type="number"
              value={editing.lesson_no}
              onChange={(e) => setEditing({ ...editing, lesson_no: Number(e.target.value) })}
              placeholder="ลำดับแผน"
              className="rounded-lg border border-slate-300 px-3 py-2 text-sm"
            />
            <input
              type="text"
              value={editing.indicators}
              onChange={(e) => setEditing({ ...editing, indicators: e.target.value })}
              placeholder="ตัวชี้วัด เช่น ว 4.2 ม.1/1"
              className="rounded-lg border border-slate-300 px-3 py-2 text-sm"
            />
          </div>
          <input
            type="text"
            value={editing.title}
            onChange={(e) => setEditing({ ...editing, title: e.target.value })}
            placeholder="ชื่อบทเรียน..."
            className="w-full rounded-lg border border-slate-300 px-3 py-2 text-sm"
          />
          <textarea
            rows={4}
            value={editing.summary_md}
            onChange={(e) => setEditing({ ...editing, summary_md: e.target.value })}
            placeholder="เนื้อหาสรุปบทเรียน (Markdown)..."
            className="w-full rounded-lg border border-slate-300 px-3 py-2 text-sm"
          />
          <div className="grid gap-3 sm:grid-cols-2">
            <input
              type="text"
              value={editing.slide_url}
              onChange={(e) => setEditing({ ...editing, slide_url: e.target.value })}
              placeholder="ลิงก์สไลด์ (Drive/Canva/PDF)"
              className="rounded-lg border border-slate-300 px-3 py-2 text-sm"
            />
            <input
              type="text"
              value={(editing.published_rooms || []).join(', ')}
              onChange={(e) =>
                setEditing({
                  ...editing,
                  published_rooms: e.target.value.split(',').map((x) => x.trim()).filter(Boolean),
                })
              }
              placeholder="ห้องที่เปิด เช่น ทั้งหมด หรือ ม.1/1, ม.1/2"
              className="rounded-lg border border-slate-300 px-3 py-2 text-sm"
            />
          </div>
          <label className="inline-flex items-center gap-2 text-sm text-slate-700">
            <input
              type="checkbox"
              checked={editing.require_worksheet_for_post}
              onChange={(e) => setEditing({ ...editing, require_worksheet_for_post: e.target.checked })}
            />
            บังคับให้ส่งใบงานก่อนปลดล็อกแบบทดสอบหลังเรียน (Post-Test)
          </label>
          <div className="flex justify-end gap-2">
            <button
              type="button"
              onClick={() => setEditing(null)}
              className="rounded-xl border border-slate-300 px-4 py-2 text-xs font-semibold text-slate-700"
            >
              ยกเลิก
            </button>
            <button
              type="button"
              onClick={saveLesson}
              className="inline-flex items-center gap-1 rounded-xl bg-blue-700 px-4 py-2 text-xs font-bold text-white"
            >
              <Save className="h-3.5 w-3.5" /> บันทึกบทเรียน
            </button>
          </div>
        </div>
      )}

      <div className="space-y-3">
        {lessons.map((l) => {
          const lTopics = topics.filter((t) => t.lesson_id === l.id);
          return (
            <div key={l.id} className="rounded-2xl border border-slate-200 bg-white p-4 shadow-xs">
              <div className="flex flex-wrap items-center justify-between gap-3">
                <div>
                  <div className="flex flex-wrap items-center gap-2">
                    <span className="rounded-full bg-blue-100 px-2.5 py-0.5 text-xs font-bold text-blue-800">
                      แผนที่ {l.lesson_no}
                    </span>
                    <span className="font-bold text-slate-900">{l.title}</span>
                  </div>
                  <div className="mt-1 text-xs text-slate-500">
                    {l.indicators} • ห้อง: {(l.published_rooms || []).join(', ')} • ด่านย่อย: {lTopics.length} หัวข้อ
                  </div>
                </div>
                <div className="flex items-center gap-2">
                  <button
                    type="button"
                    onClick={() => setEditing(l)}
                    className="rounded-lg border border-slate-300 px-3 py-1.5 text-xs font-semibold text-slate-700 hover:bg-slate-50"
                  >
                    แก้ไขเนื้อหา
                  </button>
                  <button
                    type="button"
                    onClick={() => togglePublish(l)}
                    className={`inline-flex items-center gap-1 rounded-lg px-3 py-1.5 text-xs font-bold text-white ${
                      l.published ? 'bg-emerald-600 hover:bg-emerald-700' : 'bg-slate-500 hover:bg-slate-600'
                    }`}
                  >
                    {l.published ? <Unlock className="h-3.5 w-3.5" /> : <Lock className="h-3.5 w-3.5" />}
                    {l.published ? 'เปิดเรียนแล้ว' : 'ซ่อนอยู่'}
                  </button>
                </div>
              </div>

              {lTopics.length > 0 && (
                <div className="mt-3 grid gap-2 border-t border-slate-100 pt-3 sm:grid-cols-2">
                  {lTopics.map((t) => (
                    <div
                      key={t.id}
                      className="flex items-center justify-between rounded-xl bg-slate-50 px-3 py-2 text-xs"
                    >
                      <span className="truncate font-medium text-slate-800">{t.title}</span>
                      <label className="ml-2 flex shrink-0 items-center gap-1 text-slate-600">
                        ผ่าน ≥
                        <select
                          value={t.pass_score}
                          onChange={(e) => updateTopicPassScore(t.id, Number(e.target.value))}
                          className="rounded border border-slate-300 bg-white px-1.5 py-0.5 font-bold"
                        >
                          {[3, 4, 5].map((n) => (
                            <option key={n} value={n}>
                              {n}/5
                            </option>
                          ))}
                        </select>
                      </label>
                    </div>
                  ))}
                </div>
              )}
            </div>
          );
        })}
      </div>
    </div>
  );
}
