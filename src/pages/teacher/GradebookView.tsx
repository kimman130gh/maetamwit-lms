import { useEffect, useMemo, useState } from 'react';
import { Download, Printer, Save, Settings } from 'lucide-react';
import { PrintableGradebook } from '../../components/PrintableGradebook.tsx';
import { buildHybridGradebook, exportGradebookCsv } from '../../lib/gradebook.ts';
import {
  buildIndicatorSummary,
  buildProgressMatrix,
  exportIndicatorSummaryCsv,
  type BubbleState,
} from '../../lib/progressMatrix.ts';
import { extractGradeFromText, extractRoomFromStudent } from '../../lib/roster.ts';
import { getSubjectMeta, LMS_SUBJECTS, type SubjectCode } from '../../lib/subjects.ts';
import { supabase } from '../../lib/supabase.ts';
import type {
  ExamRef,
  GradebookConfig,
  LmsLesson,
  LmsLessonTopic,
  LmsStudentCourse,
  LmsSubmission,
  LmsTopicAttempt,
  LmsWorksheet,
  ScoreLite,
  StudentRosterRow,
} from '../../types/lms.ts';

const DEFAULT_CONFIG: GradebookConfig = {
  grade: 'ม.1',
  academic_year: '2569',
  term: '1',
  weights_json: { worksheets: 30, post_tests: 10, unit_tests: 10, midterm: 20, final: 30 },
  include_standalone_worksheets: true,
  grade_cutoffs_json: [
    { grade: '4', min: 80 },
    { grade: '3.5', min: 75 },
    { grade: '3', min: 70 },
    { grade: '2.5', min: 65 },
    { grade: '2', min: 60 },
    { grade: '1.5', min: 55 },
    { grade: '1', min: 50 },
    { grade: '0', min: 0 },
  ],
  school_name: 'โรงเรียนแม่ต๋ำตาดควันวิทยาคม',
  subject_name: 'การออกแบบและเทคโนโลยี & วิทยาการคำนวณ',
  teacher_name: 'นายนิรุด ไชยเกษม',
};

function bubbleClass(state: BubbleState): string {
  if (state === 'passed') return 'bg-emerald-500 border-emerald-600 text-white';
  if (state === 'pending') return 'bg-sky-500 border-sky-600 text-white';
  if (state === 'attempted') return 'bg-amber-400 border-amber-500 text-amber-950';
  if (state === 'revision') return 'bg-orange-500 border-orange-600 text-white';
  return 'bg-slate-100 border-slate-300 text-slate-400';
}

export function GradebookView() {
  const [subject, setSubject] = useState<SubjectCode>('TECH');
  const [grade, setGrade] = useState('ม.1');
  const [roomFilter, setRoomFilter] = useState('ทั้งหมด');
  const [enrolledOnly, setEnrolledOnly] = useState(false);
  const [mode, setMode] = useState<'progress' | 'indicators' | 'hybrid' | 'raw'>('progress');
  const [showSettings, setShowSettings] = useState(false);

  const [roster, setRoster] = useState<StudentRosterRow[]>([]);
  const [enrollments, setEnrollments] = useState<LmsStudentCourse[]>([]);
  const [lessons, setLessons] = useState<LmsLesson[]>([]);
  const [topics, setTopics] = useState<LmsLessonTopic[]>([]);
  const [topicAttempts, setTopicAttempts] = useState<LmsTopicAttempt[]>([]);
  const [worksheets, setWorksheets] = useState<LmsWorksheet[]>([]);
  const [submissions, setSubmissions] = useState<LmsSubmission[]>([]);
  const [exams, setExams] = useState<ExamRef[]>([]);
  const [scores, setScores] = useState<ScoreLite[]>([]);
  const [config, setConfig] = useState<GradebookConfig>(DEFAULT_CONFIG);
  const [msg, setMsg] = useState('');

  const subjectMeta = getSubjectMeta(subject);

  const load = async () => {
    const wsGrade = subject === 'TECH' ? grade : 'ทุกระดับ';
    const examGrade = subjectMeta.examGradeKey || grade;

    const fetchAllPaged = async <T,>(
      table: 'scores' | 'lms_submissions' | 'lms_topic_attempts',
      columns: string,
      filterGrade?: string
    ): Promise<T[]> => {
      const pageSize = 1000;
      const acc: T[] = [];
      for (let from = 0; ; from += pageSize) {
        let q = supabase.from(table).select(columns);
        if (filterGrade) q = q.eq('grade', filterGrade);
        const { data } = await q.range(from, from + pageSize - 1);
        const batch = (data || []) as T[];
        acc.push(...batch);
        if (batch.length < pageSize) break;
      }
      return acc;
    };

    const [rRes, enrollRes, lRes, tRes, allAttempts, wRes, allSubs, eRes, allScores, cRes] =
      await Promise.all([
        supabase
          .from('students')
          .select('id, student_id, title_prefix, name, classroom_id, grade_level, seat_number, status')
          .range(0, 2999),
        supabase.from('lms_student_courses').select('*').eq('subject_code', subject).eq('grade', grade),
        supabase
          .from('lms_lessons')
          .select('*')
          .eq('subject_code', subject)
          .eq('grade', wsGrade)
          .order('unit_no', { ascending: true })
          .order('lesson_no', { ascending: true }),
        supabase.from('lms_lesson_topics').select('*').order('topic_no', { ascending: true }),
        fetchAllPaged<LmsTopicAttempt>('lms_topic_attempts', '*'),
        supabase
          .from('lms_worksheets')
          .select('*')
          .eq('subject_code', subject)
          .eq('grade', wsGrade)
          .order('id', { ascending: true }),
        fetchAllPaged<LmsSubmission>('lms_submissions', '*', grade),
        supabase
          .from('exams')
          .select('id, category, order_no, title, approved, question_count')
          .eq('grade', examGrade)
          .order('order_no'),
        fetchAllPaged<ScoreLite>('scores', 'exam_id, student_code, score, max_score', grade),
        supabase
          .from('lms_gradebook_configs')
          .select('*')
          .eq('grade', grade)
          .eq('subject_code', subject)
          .limit(1)
          .maybeSingle(),
      ]);

    const gradeRoster = ((rRes.data || []) as StudentRosterRow[]).filter(
      (s) => extractGradeFromText(s.grade_level || s.classroom_id) === grade
    );
    const lessonList = (lRes.data || []) as LmsLesson[];
    const lessonIds = new Set(lessonList.map((l) => l.id));
    const topicList = ((tRes.data || []) as LmsLessonTopic[]).filter((t) => lessonIds.has(t.lesson_id));
    const topicIds = new Set(topicList.map((t) => t.id));
    const wsList = (wRes.data || []) as LmsWorksheet[];
    const wsIds = new Set(wsList.map((w) => w.id));

    setRoster(gradeRoster);
    setEnrollments((enrollRes.data || []) as LmsStudentCourse[]);
    setLessons(lessonList);
    setTopics(topicList);
    setTopicAttempts(allAttempts.filter((a) => topicIds.has(a.topic_id)));
    setWorksheets(wsList);
    setSubmissions(allSubs.filter((s) => wsIds.has(s.worksheet_id)));
    setExams((eRes.data || []) as ExamRef[]);
    setScores(allScores);
    setConfig(
      (cRes.data as GradebookConfig) || {
        ...DEFAULT_CONFIG,
        grade,
        subject_code: subject,
        subject_name: `${subjectMeta.fullName} (${grade})`,
      }
    );
  };

  useEffect(() => {
    load();
  }, [subject, grade]);

  const rooms = useMemo(() => {
    const set = new Set<string>();
    for (const s of roster) {
      const r = extractRoomFromStudent(s);
      if (r) set.add(r);
    }
    return ['ทั้งหมด', ...Array.from(set).sort((a, b) => a.localeCompare(b, 'th', { numeric: true }))];
  }, [roster]);

  const enrolledCodes = useMemo(() => new Set(enrollments.map((e) => e.student_code)), [enrollments]);

  const filteredRoster = useMemo(() => {
    const byRoom =
      roomFilter === 'ทั้งหมด'
        ? roster
        : roster.filter((s) => extractRoomFromStudent(s) === roomFilter);
    if (!enrolledOnly || subject === 'TECH') return byRoom;
    return byRoom.filter((s) => enrolledCodes.has(s.student_id));
  }, [roster, roomFilter, enrolledOnly, subject, enrolledCodes]);

  const rows = useMemo(
    () =>
      buildHybridGradebook({
        roster: filteredRoster,
        worksheets,
        submissions,
        exams,
        scores,
        config,
      }),
    [filteredRoster, worksheets, submissions, exams, scores, config]
  );

  const progressRows = useMemo(
    () =>
      buildProgressMatrix({
        lessons,
        topics,
        topicAttempts,
        worksheets,
        submissions,
        scores,
        gradebookRows: rows,
      }),
    [lessons, topics, topicAttempts, worksheets, submissions, scores, rows]
  );

  const indicatorSummary = useMemo(
    () =>
      buildIndicatorSummary({
        lessons,
        topics,
        topicAttempts,
        worksheets,
        submissions,
        scores,
        gradebookRows: rows,
      }),
    [lessons, topics, topicAttempts, worksheets, submissions, scores, rows]
  );

  const saveConfig = async () => {
    setMsg('');
    const { error } = await supabase
      .from('lms_gradebook_configs')
      .upsert(
        { ...config, grade, subject_code: subject, updated_at: new Date().toISOString() },
        { onConflict: 'grade,subject_code,academic_year,term' }
      );
    if (error) setMsg(`บันทึกตั้งค่าไม่สำเร็จ: ${error.message}`);
    else {
      setMsg('บันทึกสัดส่วนคะแนนและหัวกระดาษ ปพ.5 เรียบร้อยแล้ว');
      setShowSettings(false);
    }
  };

  const handleDownloadCsv = () => {
    const csv =
      mode === 'indicators'
        ? exportIndicatorSummaryCsv(indicatorSummary)
        : exportGradebookCsv(rows, { grade, room: roomFilter, worksheets });
    const blob = new Blob([csv], { type: 'text/csv;charset=utf-8;' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download =
      mode === 'indicators'
        ? `indicators_${subject}_${grade}_${roomFilter}.csv`
        : `gradebook_${subject}_${grade}_${roomFilter}.csv`;
    a.click();
    URL.revokeObjectURL(url);
  };

  const weightSum =
    (config.weights_json.worksheets || 0) +
    (config.weights_json.post_tests || 0) +
    (config.weights_json.unit_tests || 0) +
    (config.weights_json.midterm || 0) +
    (config.weights_json.final || 0);

  return (
    <div className="space-y-4">
      <div className="no-print space-y-4">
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
              onChange={(e) => {
                setGrade(e.target.value);
                setRoomFilter('ทั้งหมด');
              }}
              className="rounded-xl border border-slate-300 px-3 py-1.5 text-sm font-semibold"
            >
              <option value="ม.1">ม.1</option>
              <option value="ม.2">ม.2</option>
              <option value="ม.3">ม.3</option>
            </select>
            <select
              value={roomFilter}
              onChange={(e) => setRoomFilter(e.target.value)}
              className="rounded-xl border border-slate-300 px-3 py-1.5 text-sm"
            >
              {rooms.map((r) => (
                <option key={r} value={r}>
                  ห้อง: {r}
                </option>
              ))}
            </select>
            {subject !== 'TECH' && (
              <label className="inline-flex items-center gap-1.5 rounded-xl border border-blue-200 bg-blue-50 px-3 py-1.5 text-xs font-bold text-blue-900">
                <input
                  type="checkbox"
                  checked={enrolledOnly}
                  onChange={(e) => setEnrolledOnly(e.target.checked)}
                />
                เฉพาะผู้ลงทะเบียนวิชานี้ ({enrollments.length} คน)
              </label>
            )}
            <div className="inline-flex flex-wrap rounded-xl bg-slate-100 p-1 text-xs font-bold">
              <button
                type="button"
                onClick={() => setMode('progress')}
                className={`rounded-lg px-3 py-1 ${mode === 'progress' ? 'bg-white text-emerald-700 shadow-xs' : 'text-slate-600'}`}
              >
                ความคืบหน้า (Code.org)
              </button>
              <button
                type="button"
                onClick={() => setMode('indicators')}
                className={`rounded-lg px-3 py-1 ${mode === 'indicators' ? 'bg-white text-indigo-700 shadow-xs' : 'text-slate-600'}`}
              >
                สรุปแยกตัวชี้วัด + เกรด
              </button>
              <button
                type="button"
                onClick={() => setMode('hybrid')}
                className={`rounded-lg px-3 py-1 ${mode === 'hybrid' ? 'bg-white text-blue-800 shadow-xs' : 'text-slate-600'}`}
              >
                ตัดเกรด 0–4 (B)
              </button>
              <button
                type="button"
                onClick={() => setMode('raw')}
                className={`rounded-lg px-3 py-1 ${mode === 'raw' ? 'bg-white text-blue-800 shadow-xs' : 'text-slate-600'}`}
              >
                คะแนนดิบรายใบงาน (A)
              </button>
            </div>
          </div>

          <div className="flex flex-wrap gap-2">
            <button
              type="button"
              onClick={() => setShowSettings((s) => !s)}
              className="inline-flex items-center gap-1 rounded-xl border border-slate-300 px-3 py-1.5 text-xs font-bold text-slate-700 hover:bg-slate-50"
            >
              <Settings className="h-3.5 w-3.5" /> ตั้งค่าน้ำหนัก/ปพ.5
            </button>
            <button
              type="button"
              onClick={handleDownloadCsv}
              className="inline-flex items-center gap-1 rounded-xl bg-emerald-600 px-3.5 py-1.5 text-xs font-bold text-white hover:bg-emerald-700"
            >
              <Download className="h-3.5 w-3.5" /> ส่งออก Excel (CSV)
            </button>
            <button
              type="button"
              onClick={() => window.print()}
              className="inline-flex items-center gap-1 rounded-xl bg-blue-700 px-3.5 py-1.5 text-xs font-bold text-white hover:bg-blue-800"
            >
              <Printer className="h-3.5 w-3.5" /> พิมพ์ ปพ.5 (A4)
            </button>
          </div>
        </div>

        {msg && <div className="rounded-xl bg-emerald-50 px-4 py-2 text-xs font-semibold text-emerald-800">{msg}</div>}

        {showSettings && (
          <div className="rounded-2xl border-2 border-blue-200 bg-white p-5 space-y-4">
            <div className="flex items-center justify-between">
              <h3 className="font-bold text-slate-900">ตั้งค่าน้ำหนักคะแนน (รวมปัจจุบัน: {weightSum}/100)</h3>
              <button
                type="button"
                onClick={saveConfig}
                className="inline-flex items-center gap-1 rounded-xl bg-blue-700 px-4 py-1.5 text-xs font-bold text-white"
              >
                <Save className="h-3.5 w-3.5" /> บันทึกตั้งค่า
              </button>
            </div>
            <div className="grid gap-3 sm:grid-cols-5">
              {(
                [
                  ['worksheets', 'ใบงาน'],
                  ['post_tests', 'หลังเรียน'],
                  ['unit_tests', 'ท้ายหน่วย'],
                  ['midterm', 'กลางภาค'],
                  ['final', 'ปลายภาค'],
                ] as const
              ).map(([k, label]) => (
                <label key={k} className="text-xs font-semibold text-slate-700">
                  {label}
                  <input
                    type="number"
                    value={config.weights_json[k]}
                    onChange={(e) =>
                      setConfig({
                        ...config,
                        weights_json: { ...config.weights_json, [k]: Number(e.target.value) },
                      })
                    }
                    className="mt-1 w-full rounded-lg border border-slate-300 px-2.5 py-1.5 text-sm font-bold"
                  />
                </label>
              ))}
            </div>
            <div className="grid gap-3 sm:grid-cols-3">
              <input
                type="text"
                value={config.teacher_name || ''}
                onChange={(e) => setConfig({ ...config, teacher_name: e.target.value })}
                placeholder="ชื่อครูผู้สอน"
                className="rounded-lg border border-slate-300 px-3 py-1.5 text-xs"
              />
              <input
                type="text"
                value={config.head_dept_name || ''}
                onChange={(e) => setConfig({ ...config, head_dept_name: e.target.value })}
                placeholder="ชื่อหัวหน้ากลุ่มสาระฯ"
                className="rounded-lg border border-slate-300 px-3 py-1.5 text-xs"
              />
              <input
                type="text"
                value={config.director_name || ''}
                onChange={(e) => setConfig({ ...config, director_name: e.target.value })}
                placeholder="ชื่อผู้อำนวยการสถานศึกษา"
                className="rounded-lg border border-slate-300 px-3 py-1.5 text-xs"
              />
            </div>
          </div>
        )}

        {mode === 'progress' && (
          <div className="space-y-3">
            <div className="flex flex-wrap items-center gap-3 rounded-xl border border-slate-200 bg-slate-50 px-4 py-2 text-[11px] font-semibold text-slate-700">
              <span className="font-bold text-slate-900">สัญลักษณ์สถานะ (ชี้เมาส์ที่วงกลมเพื่อดูคะแนนรายด่าน):</span>
              <span className="inline-flex items-center gap-1.5">
                <span className="inline-block h-3 w-3 rounded-full border border-emerald-600 bg-emerald-500" />
                ผ่านด่าน / อนุมัติแล้ว
              </span>
              <span className="inline-flex items-center gap-1.5">
                <span className="inline-block h-3 w-3 rounded-full border border-sky-600 bg-sky-500" />
                ส่งใบงานแล้ว (รอตรวจ/AI)
              </span>
              <span className="inline-flex items-center gap-1.5">
                <span className="inline-block h-3 w-3 rounded-full border border-amber-500 bg-amber-400" />
                กำลังเรียน / ยังไม่ผ่านเกณฑ์
              </span>
              <span className="inline-flex items-center gap-1.5">
                <span className="inline-block h-3 w-3 rounded-full border border-orange-600 bg-orange-500" />
                ส่งกลับแก้ไข
              </span>
              <span className="inline-flex items-center gap-1.5">
                <span className="inline-block h-3 w-3 rounded-full border border-slate-300 bg-slate-100" />
                ยังไม่เริ่ม
              </span>
              <span className="ml-auto text-slate-500">ลำดับในแต่ละแผน: Pre • T1 • T2 • ใบงาน • Post</span>
            </div>

            <div className="overflow-x-auto rounded-2xl border border-slate-200 bg-white shadow-xs">
              <table className="w-full min-w-[920px] text-left text-xs">
                <thead className="bg-slate-100 font-bold text-slate-700">
                  <tr>
                    <th className="px-3 py-3">รหัส</th>
                    <th className="px-3 py-3">ห้อง</th>
                    <th className="px-3 py-3">ชื่อ-นามสกุล</th>
                    <th className="px-3 py-3 text-center">ความคืบหน้า</th>
                    {lessons.map((l) => (
                      <th key={l.id} title={l.title} className="px-2 py-3 text-center whitespace-nowrap">
                        แผน {l.lesson_no}
                      </th>
                    ))}
                    <th className="px-3 py-3 text-center">เกรด</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-slate-200">
                  {progressRows.map((r) => (
                    <tr key={r.studentCode} className="hover:bg-slate-50">
                      <td className="px-3 py-2.5 font-mono">{r.studentCode}</td>
                      <td className="px-3 py-2.5">{r.room}</td>
                      <td className="px-3 py-2.5 font-medium text-slate-900 whitespace-nowrap">{r.fullName}</td>
                      <td className="px-3 py-2.5">
                        <div className="flex items-center gap-2 min-w-[110px]">
                          <div className="h-2 flex-1 overflow-hidden rounded-full bg-slate-200">
                            <div
                              className="h-full rounded-full bg-emerald-500 transition-all"
                              style={{ width: `${r.progressPct}%` }}
                            />
                          </div>
                          <span className="w-9 text-right font-bold text-slate-700">{r.progressPct}%</span>
                        </div>
                      </td>
                      {r.cells.map((cell) => (
                        <td key={cell.lessonId} className="px-2 py-2.5">
                          <div className="flex items-center justify-center gap-1">
                            <span
                              title={`${cell.title}\n${cell.pre.label}`}
                              className={`inline-flex h-5 w-5 items-center justify-center rounded-full border text-[9px] font-bold ${bubbleClass(cell.pre.state)}`}
                            >
                              P
                            </span>
                            {cell.topics.map((t) => (
                              <span
                                key={t.topicId}
                                title={`${cell.title}\n${t.label}`}
                                className={`inline-flex h-5 w-5 items-center justify-center rounded-full border text-[9px] font-bold ${bubbleClass(t.state)}`}
                              >
                                {t.topicNo}
                              </span>
                            ))}
                            <span
                              title={`${cell.title}\n${cell.worksheet.label}`}
                              className={`inline-flex h-5 w-5 items-center justify-center rounded-md border text-[9px] font-bold ${bubbleClass(cell.worksheet.state)}`}
                            >
                              W
                            </span>
                            <span
                              title={`${cell.title}\n${cell.post.label}`}
                              className={`inline-flex h-5 w-5 items-center justify-center rounded-full border text-[9px] font-bold ${bubbleClass(cell.post.state)}`}
                            >
                              ✓
                            </span>
                          </div>
                        </td>
                      ))}
                      <td className="px-3 py-2.5 text-center font-extrabold text-blue-800">{r.thaiGrade}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </div>
        )}

        {mode === 'indicators' && (
          <div className="overflow-x-auto rounded-2xl border border-slate-200 bg-white shadow-xs">
            <table className="w-full min-w-[820px] text-left text-xs">
              <thead className="bg-indigo-50 font-bold text-indigo-950">
                <tr>
                  <th className="px-3 py-3">รหัส</th>
                  <th className="px-3 py-3">ห้อง</th>
                  <th className="px-3 py-3">ชื่อ-นามสกุล</th>
                  {indicatorSummary.indicatorCodes.map((ind) => (
                    <th key={ind} className="px-2 py-3 text-center whitespace-nowrap">
                      {ind}
                    </th>
                  ))}
                  <th className="px-3 py-3 text-center whitespace-nowrap">ผ่านตัวชี้วัด</th>
                  <th className="px-3 py-3 text-center">รวม 100</th>
                  <th className="px-3 py-3 text-center">เกรด</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-200">
                {indicatorSummary.rows.map((r) => (
                  <tr key={r.studentCode} className="hover:bg-slate-50">
                    <td className="px-3 py-2.5 font-mono">{r.studentCode}</td>
                    <td className="px-3 py-2.5">{r.room}</td>
                    <td className="px-3 py-2.5 font-medium text-slate-900 whitespace-nowrap">{r.fullName}</td>
                    {indicatorSummary.indicatorCodes.map((ind) => {
                      const c = r.indicators[ind];
                      return (
                        <td
                          key={ind}
                          title={c ? `${ind}: ${c.earned}/${c.max} คะแนน` : ''}
                          className="px-2 py-2.5 text-center"
                        >
                          {c?.pct == null ? (
                            <span className="text-slate-300">-</span>
                          ) : (
                            <span
                              className={`inline-block rounded-full px-2 py-0.5 text-[11px] font-bold ${
                                c.passed
                                  ? 'bg-emerald-100 text-emerald-800'
                                  : 'bg-rose-100 text-rose-700'
                              }`}
                            >
                              {c.pct}%
                            </span>
                          )}
                        </td>
                      );
                    })}
                    <td className="px-3 py-2.5 text-center font-bold text-indigo-700">
                      {r.passedCount}/{r.totalIndicators}
                    </td>
                    <td className="px-3 py-2.5 text-center font-bold text-slate-900">{r.weightedTotal}</td>
                    <td className="px-3 py-2.5 text-center font-extrabold text-blue-800">{r.thaiGrade}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}

        {(mode === 'hybrid' || mode === 'raw') && (
        <div className="overflow-x-auto rounded-2xl border border-slate-200 bg-white shadow-xs">
          <table className="w-full min-w-[780px] text-left text-xs">
            <thead className="bg-slate-100 font-bold text-slate-700">
              <tr>
                <th className="px-3 py-3">รหัส</th>
                <th className="px-3 py-3">ห้อง</th>
                <th className="px-3 py-3">ชื่อ-นามสกุล</th>
                {mode === 'raw' ? (
                  worksheets.map((w) => (
                    <th key={w.id} className="px-2 py-3 text-center">
                      {w.id.replace(/^M\d_/, '')}
                    </th>
                  ))
                ) : (
                  <>
                    <th className="px-2 py-3 text-center">Pre%</th>
                    <th className="px-2 py-3 text-center">Post%</th>
                    <th className="px-2 py-3 text-center">ใบงาน ({config.weights_json.worksheets})</th>
                    <th className="px-2 py-3 text-center">หลังเรียน ({config.weights_json.post_tests})</th>
                    <th className="px-2 py-3 text-center">ท้ายหน่วย ({config.weights_json.unit_tests})</th>
                    <th className="px-2 py-3 text-center">กลางภาค ({config.weights_json.midterm})</th>
                    <th className="px-2 py-3 text-center">ปลายภาค ({config.weights_json.final})</th>
                  </>
                )}
                <th className="px-3 py-3 text-center">รวม 100</th>
                <th className="px-3 py-3 text-center">เกรด</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-200">
              {rows.map((r) => (
                <tr key={r.studentCode} className="hover:bg-slate-50">
                  <td className="px-3 py-2.5 font-mono">{r.studentCode}</td>
                  <td className="px-3 py-2.5">{r.room}</td>
                  <td className="px-3 py-2.5 font-medium text-slate-900">{r.fullName}</td>
                  {mode === 'raw' ? (
                    worksheets.map((w) => {
                      const val = r.worksheetScores[w.id];
                      const st = r.worksheetStatuses[w.id];
                      return (
                        <td key={w.id} className="px-2 py-2.5 text-center">
                          {val != null ? (
                            <span className="font-bold text-emerald-700">{val}</span>
                          ) : st === 'not_submitted' ? (
                            <span className="text-slate-300">-</span>
                          ) : (
                            <span className="rounded bg-amber-100 px-1.5 py-0.5 text-[10px] text-amber-800">
                              รอ
                            </span>
                          )}
                        </td>
                      );
                    })
                  ) : (
                    <>
                      <td className="px-2 py-2.5 text-center text-slate-500">{r.preAvgPct ?? '-'}</td>
                      <td className="px-2 py-2.5 text-center text-sky-700">{r.postAvgPct ?? '-'}</td>
                      <td className="px-2 py-2.5 text-center">{r.categoryWeighted.worksheets}</td>
                      <td className="px-2 py-2.5 text-center">{r.categoryWeighted.post_tests}</td>
                      <td className="px-2 py-2.5 text-center">{r.categoryWeighted.unit_tests}</td>
                      <td className="px-2 py-2.5 text-center">{r.categoryWeighted.midterm}</td>
                      <td className="px-2 py-2.5 text-center">{r.categoryWeighted.final}</td>
                    </>
                  )}
                  <td className="px-3 py-2.5 text-center font-bold text-slate-900">{r.weightedTotal}</td>
                  <td className="px-3 py-2.5 text-center font-extrabold text-blue-800">{r.thaiGrade}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
        )}
      </div>

      <PrintableGradebook
        config={config}
        roomLabel={roomFilter}
        worksheets={worksheets}
        rows={rows}
      />
    </div>
  );
}
