import { useMemo, useState } from 'react';
import {
  Award,
  BookOpen,
  CheckCircle2,
  ChevronRight,
  Clock,
  ExternalLink,
  FileText,
  LogOut,
  Megaphone,
  Pin,
  RefreshCw,
} from 'lucide-react';
import { MarkdownBlock } from '../components/MarkdownBlock.tsx';
import { studentApi, type StudentDashboardPayload } from '../lib/studentApi.ts';
import { getSubjectMeta, LMS_SUBJECTS, type SubjectCode } from '../lib/subjects.ts';
import type { LmsLesson, LmsStudentCourse, LmsWorksheet, StudentProfile } from '../types/lms.ts';

interface Props {
  token: string;
  student: StudentProfile;
  data: StudentDashboardPayload;
  loading: boolean;
  onRefresh: () => void;
  onCourseEnrolled: (enrollment: LmsStudentCourse) => void;
  onOpenLesson: (lesson: LmsLesson) => void;
  onOpenStandaloneWorksheet: (worksheet: LmsWorksheet) => void;
  onLogout: () => void;
}

export function StudentDashboardPage({
  token,
  student,
  data,
  loading,
  onRefresh,
  onCourseEnrolled,
  onOpenLesson,
  onOpenStandaloneWorksheet,
  onLogout,
}: Props) {
  const [tab, setTab] = useState<'lessons' | 'stream' | 'scores'>('lessons');
  const [selectedSubject, setSelectedSubject] = useState<SubjectCode>('TECH');
  const [enrolling, setEnrolling] = useState(false);
  const [enrollErr, setEnrollErr] = useState('');

  const subjectMeta = getSubjectMeta(selectedSubject);

  const enrolledSet = useMemo(() => {
    const set = new Set<string>(['TECH']);
    for (const e of data.enrollments || []) set.add(e.subject_code);
    return set;
  }, [data.enrollments]);

  const isEnrolled = enrolledSet.has(selectedSubject);

  const subjectLessons = useMemo(
    () => data.lessons.filter((l) => (l.subject_code || 'TECH') === selectedSubject),
    [data.lessons, selectedSubject]
  );

  const subjectWorksheets = useMemo(
    () => data.worksheets.filter((w) => (w.subject_code || 'TECH') === selectedSubject),
    [data.worksheets, selectedSubject]
  );

  const subjectAnnouncements = useMemo(
    () =>
      data.announcements.filter(
        (a) => !a.subject_code || a.subject_code === 'ALL' || a.subject_code === selectedSubject
      ),
    [data.announcements, selectedSubject]
  );

  const subjectExams = useMemo(() => {
    const targetGrade = subjectMeta.examGradeKey || student.grade;
    return data.exams.filter((e) => e.grade === targetGrade);
  }, [data.exams, subjectMeta.examGradeKey, student.grade]);

  const handleEnroll = async (code: SubjectCode) => {
    setEnrolling(true);
    setEnrollErr('');
    try {
      const res = await studentApi.enrollCourse(token, code);
      onCourseEnrolled(res.enrollment);
    } catch (e) {
      setEnrollErr(e instanceof Error ? e.message : 'ลงทะเบียนเรียนไม่สำเร็จ');
    } finally {
      setEnrolling(false);
    }
  };

  const bestExamScore = useMemo(() => {
    const map = new Map<string, { score: number; max: number }>();
    for (const s of data.scores) {
      const prev = map.get(s.exam_id);
      if (!prev || s.score > prev.score) {
        map.set(s.exam_id, { score: s.score, max: s.max_score });
      }
    }
    return map;
  }, [data.scores]);

  const submissionByWs = useMemo(
    () => new Map(data.submissions.map((s) => [s.worksheet_id, s])),
    [data.submissions]
  );

  const attemptByTopic = useMemo(
    () => new Map(data.topicAttempts.map((a) => [a.topic_id, a])),
    [data.topicAttempts]
  );

  const lessonsByUnit = useMemo(() => {
    const groups = new Map<string, LmsLesson[]>();
    for (const l of subjectLessons) {
      const key = l.unit_title || `หน่วยที่ ${l.unit_no}`;
      const list = groups.get(key) || [];
      list.push(l);
      groups.set(key, list);
    }
    return Array.from(groups.entries());
  }, [subjectLessons]);

  const completedLessons = useMemo(() => {
    return subjectLessons.filter((l) => {
      const ws = subjectWorksheets.find((w) => w.lesson_id === l.id);
      const sub = ws ? submissionByWs.get(ws.id) : null;
      return sub && sub.status !== 'draft' && sub.status !== 'revision_requested';
    }).length;
  }, [subjectLessons, subjectWorksheets, submissionByWs]);

  const standaloneWorksheets = useMemo(
    () => subjectWorksheets.filter((w) => !w.lesson_id),
    [subjectWorksheets]
  );

  return (
    <div className="min-h-screen bg-slate-50 pb-12">
      <header className="sticky top-0 z-20 border-b border-slate-200 bg-blue-950 text-white shadow-sm">
        <div className="mx-auto flex max-w-5xl items-center justify-between gap-3 px-4 py-3">
          <div>
            <div className="text-base font-bold leading-tight">Maetamwit LMS</div>
            <div className="text-xs text-blue-200">
              {student.fullName} • {student.room} (รหัส {student.studentCode})
            </div>
          </div>
          <div className="flex items-center gap-2">
            <button
              type="button"
              onClick={onRefresh}
              disabled={loading}
              className="rounded-lg bg-white/10 p-2 text-blue-100 hover:bg-white/20"
              title="รีเฟรชข้อมูล"
            >
              <RefreshCw className={`h-4 w-4 ${loading ? 'animate-spin' : ''}`} />
            </button>
            <button
              type="button"
              onClick={onLogout}
              className="inline-flex items-center gap-1 rounded-lg bg-white/10 px-3 py-1.5 text-xs font-semibold text-white hover:bg-rose-600"
            >
              <LogOut className="h-3.5 w-3.5" /> ออก
            </button>
          </div>
        </div>

        <div className="mx-auto flex max-w-5xl gap-1 px-4">
          {[
            { id: 'lessons', label: `ด่านบทเรียน (${subjectLessons.length})`, Icon: BookOpen },
            { id: 'stream', label: `ประกาศ (${subjectAnnouncements.length})`, Icon: Megaphone },
            { id: 'scores', label: 'สมุดพกของฉัน', Icon: Award },
          ].map(({ id, label, Icon }) => (
            <button
              key={id}
              type="button"
              onClick={() => setTab(id as typeof tab)}
              className={`inline-flex items-center gap-1.5 border-b-2 px-4 py-2.5 text-sm font-semibold transition ${
                tab === id
                  ? 'border-amber-400 text-amber-300'
                  : 'border-transparent text-blue-200 hover:text-white'
              }`}
            >
              <Icon className="h-4 w-4" />
              {label}
            </button>
          ))}
        </div>
      </header>

      <main className="mx-auto mt-6 max-w-5xl space-y-6 px-4">
        {/* Subject / Course Switcher (Separated by Subject) */}
        <section aria-label="เลือกรายวิชา">
          <div className="mb-2 flex items-center justify-between">
            <h2 className="text-sm font-bold text-slate-700">เลือกรายวิชาที่ต้องการเรียน (แยกรายวิชาชัดเจน)</h2>
            <span className="text-xs text-slate-500">ลงทะเบียนแล้ว {enrolledSet.size}/4 วิชา</span>
          </div>
          <div className="grid gap-2.5 sm:grid-cols-2 lg:grid-cols-4">
            {LMS_SUBJECTS.map((subj) => {
              const count = data.lessons.filter((l) => (l.subject_code || 'TECH') === subj.code).length;
              const active = selectedSubject === subj.code;
              const enrolled = enrolledSet.has(subj.code);
              return (
                <button
                  key={subj.code}
                  type="button"
                  onClick={() => {
                    setSelectedSubject(subj.code);
                    setEnrollErr('');
                  }}
                  className={`flex flex-col rounded-2xl border-2 p-3.5 text-left transition ${
                    active
                      ? 'border-blue-600 bg-blue-50 shadow-sm'
                      : 'border-slate-200 bg-white hover:border-blue-300'
                  }`}
                >
                  <div className="flex items-center justify-between gap-2">
                    <span className="text-xs font-bold text-blue-700">{subj.badgeText}</span>
                    <span
                      className={`rounded-full px-2 py-0.5 text-[11px] font-bold ${
                        enrolled ? 'bg-emerald-100 text-emerald-800' : 'bg-amber-100 text-amber-800'
                      }`}
                    >
                      {enrolled ? 'ลงทะเบียนแล้ว' : 'ยังไม่ลงทะเบียน'}
                    </span>
                  </div>
                  <div className="mt-1.5 text-sm font-extrabold text-slate-900">{subj.shortName}</div>
                  <div className="mt-1 text-xs text-slate-500">เปิดเรียน {count} แผน</div>
                </button>
              );
            })}
          </div>
        </section>

        {/* Progress Hero */}
        <section className={`rounded-2xl bg-gradient-to-r ${subjectMeta.accentClass} p-5 text-white shadow-md`}>
          <div className="flex flex-wrap items-center justify-between gap-4">
            <div>
              <span className="rounded-full bg-white/20 px-2.5 py-0.5 text-xs font-semibold">
                {student.grade} • {subjectMeta.fullName}
              </span>
              <h2 className="mt-2 text-xl font-bold">เส้นทางการเรียนรู้แบบผ่านด่าน (Mastery Path)</h2>
              <p className="mt-0.5 text-xs text-white/90">{subjectMeta.description}</p>
              {subjectMeta.extraUrl && (
                <a
                  href={subjectMeta.extraUrl}
                  target="_blank"
                  rel="noopener noreferrer"
                  className="mt-3 inline-flex items-center gap-1.5 rounded-xl bg-amber-400 px-3.5 py-1.5 text-xs font-extrabold text-slate-950 hover:bg-amber-300"
                >
                  {subjectMeta.extraLabel} <ExternalLink className="h-3.5 w-3.5" />
                </a>
              )}
            </div>
            <div className="rounded-2xl bg-white/15 px-4 py-3 text-right">
              <div className="text-xs text-white/90">ส่งใบงานวิชานี้แล้ว</div>
              <div className="text-2xl font-extrabold">
                {completedLessons} / {subjectLessons.length}
              </div>
            </div>
          </div>
        </section>

        {/* Self-Enrollment Gate for Elective Office Courses */}
        {!isEnrolled && (
          <section className="rounded-2xl border-2 border-blue-300 bg-white p-6 text-center shadow-sm">
            <h3 className="text-lg font-extrabold text-blue-950">
              ลงทะเบียนเข้าเรียน: {subjectMeta.fullName}
            </h3>
            <p className="mt-1 text-sm text-slate-600">
              กดปุ่มด้านล่าง 1 ครั้ง เพื่อลงทะเบียนชื่อของนักเรียน ({student.fullName} {student.room}) เข้าสู่รายวิชานี้ให้ครูตรวจสอบความคืบหน้าและคะแนนแยกวิชาได้ทันที
            </p>
            {enrollErr && <div className="mt-2 text-xs font-bold text-rose-600">{enrollErr}</div>}
            <button
              type="button"
              disabled={enrolling}
              onClick={() => handleEnroll(selectedSubject)}
              className="mt-4 inline-flex items-center gap-2 rounded-xl bg-blue-700 px-6 py-2.5 text-sm font-bold text-white hover:bg-blue-800 disabled:opacity-60"
            >
              {enrolling ? 'กำลังลงทะเบียน...' : `✅ ยืนยันลงทะเบียนเรียน ${subjectMeta.shortName}`}
            </button>
          </section>
        )}

        {/* Tab 1: Lessons */}
        {isEnrolled && tab === 'lessons' && (
          <div className="space-y-6">
            {subjectAnnouncements.some((a) => a.pinned) && (
              <div className="rounded-2xl border border-amber-200 bg-amber-50 p-4">
                {subjectAnnouncements
                  .filter((a) => a.pinned)
                  .slice(0, 1)
                  .map((ann) => (
                    <div key={ann.id}>
                      <div className="flex items-center gap-1.5 text-sm font-bold text-amber-900">
                        <Pin className="h-4 w-4 text-amber-600" /> {ann.title}
                      </div>
                      <div className="mt-1.5">
                        <MarkdownBlock content={ann.body_md} />
                      </div>
                    </div>
                  ))}
              </div>
            )}

            {lessonsByUnit.length === 0 ? (
              <div className="rounded-2xl border border-slate-200 bg-white p-8 text-center text-slate-500">
                ยังไม่มีบทเรียนวิชานี้ที่เปิดให้ห้อง {student.room} เข้าเรียนในขณะนี้
              </div>
            ) : (
              lessonsByUnit.map(([unitTitle, lessons]) => (
                <section key={unitTitle} className="space-y-3">
                  <h3 className="text-base font-bold text-slate-800">{unitTitle}</h3>
                  <div className="grid gap-4 md:grid-cols-2">
                    {lessons.map((lesson) => {
                      const topics = data.topics.filter((t) => t.lesson_id === lesson.id);
                      const passedTopics = topics.filter((t) => attemptByTopic.get(t.id)?.passed).length;
                      const ws = subjectWorksheets.find((w) => w.lesson_id === lesson.id);
                      const sub = ws ? submissionByWs.get(ws.id) : null;
                      const pre = lesson.pre_exam_id ? bestExamScore.get(lesson.pre_exam_id) : null;
                      const post = lesson.post_exam_id ? bestExamScore.get(lesson.post_exam_id) : null;

                      return (
                        <button
                          key={lesson.id}
                          type="button"
                          onClick={() => onOpenLesson(lesson)}
                          className="group flex flex-col overflow-hidden rounded-2xl border border-slate-200 bg-white text-left shadow-xs transition hover:border-blue-400 hover:shadow-md"
                        >
                          {lesson.cover_image_url && (
                            <img
                              src={`./${lesson.cover_image_url}`}
                              alt={lesson.title}
                              className="h-36 w-full object-cover"
                            />
                          )}
                          <div className="flex flex-1 flex-col p-4">
                            <div className="flex items-center justify-between gap-2">
                              <span className="rounded-full bg-blue-100 px-2.5 py-0.5 text-xs font-bold text-blue-800">
                                แผนที่ {lesson.lesson_no}
                              </span>
                              <span className="text-xs text-slate-500">{lesson.indicators}</span>
                            </div>
                            <h4 className="mt-2 font-bold text-slate-900 group-hover:text-blue-700">
                              {lesson.title}
                            </h4>
                            <div className="mt-3 flex flex-wrap gap-1.5 text-xs">
                              <span className="rounded-md bg-slate-100 px-2 py-0.5 text-slate-700">
                                ด่านย่อย {passedTopics}/{topics.length}
                              </span>
                              {pre && (
                                <span className="rounded-md bg-sky-50 px-2 py-0.5 text-sky-800">
                                  Pre {pre.score}/{pre.max}
                                </span>
                              )}
                              {post && (
                                <span className="rounded-md bg-emerald-50 px-2 py-0.5 text-emerald-800">
                                  Post {post.score}/{post.max}
                                </span>
                              )}
                              {sub?.status === 'approved' ? (
                                <span className="inline-flex items-center gap-1 rounded-md bg-emerald-100 px-2 py-0.5 font-semibold text-emerald-800">
                                  <CheckCircle2 className="h-3 w-3" /> ใบงาน {sub.final_score}/{ws?.max_total_score}
                                </span>
                              ) : sub?.status === 'revision_requested' ? (
                                <span className="inline-flex items-center gap-1 rounded-md bg-rose-100 px-2 py-0.5 font-semibold text-rose-800">
                                  ส่งกลับแก้ไข
                                </span>
                              ) : sub && sub.status !== 'draft' ? (
                                <span className="inline-flex items-center gap-1 rounded-md bg-amber-100 px-2 py-0.5 font-semibold text-amber-800">
                                  <Clock className="h-3 w-3" /> รอตรวจข้อเขียน
                                </span>
                              ) : (
                                <span className="rounded-md bg-slate-100 px-2 py-0.5 text-slate-500">
                                  ยังไม่ส่งใบงาน
                                </span>
                              )}
                            </div>
                            <div className="mt-auto flex items-center justify-end pt-3 text-xs font-bold text-blue-700">
                              เข้าเรียนและทำใบงาน <ChevronRight className="h-4 w-4" />
                            </div>
                          </div>
                        </button>
                      );
                    })}
                  </div>
                </section>
              ))
            )}

            {standaloneWorksheets.length > 0 && (
              <section className="space-y-3">
                <h3 className="text-base font-bold text-slate-800">ใบงานเสริม / งานเพิ่มเติม</h3>
                <div className="grid gap-3 md:grid-cols-2">
                  {standaloneWorksheets.map((ws) => {
                    const sub = submissionByWs.get(ws.id);
                    return (
                      <button
                        key={ws.id}
                        type="button"
                        onClick={() => onOpenStandaloneWorksheet(ws)}
                        className="flex items-center justify-between rounded-xl border border-slate-200 bg-white p-4 text-left transition hover:border-blue-400 hover:shadow-sm"
                      >
                        <div className="flex items-center gap-3">
                          <FileText className="h-5 w-5 text-blue-600" />
                          <div>
                            <div className="font-semibold text-slate-900">{ws.title}</div>
                            <div className="text-xs text-slate-500">
                              สถานะ: {sub ? sub.status : 'ยังไม่เริ่มทำ'}
                            </div>
                          </div>
                        </div>
                        <ChevronRight className="h-4 w-4 text-blue-700" />
                      </button>
                    );
                  })}
                </div>
              </section>
            )}
          </div>
        )}

        {/* Tab 2: Announcements Stream */}
        {tab === 'stream' && (
          <div className="space-y-4">
            {subjectAnnouncements.length === 0 ? (
              <div className="rounded-2xl border border-slate-200 bg-white p-8 text-center text-slate-500">
                ยังไม่มีประกาศในรายวิชานี้
              </div>
            ) : (
              subjectAnnouncements.map((ann) => (
                <article
                  key={ann.id}
                  className="rounded-2xl border border-slate-200 bg-white p-5 shadow-xs"
                >
                  <div className="flex flex-wrap items-center justify-between gap-2">
                    <div className="flex items-center gap-2">
                      {ann.pinned && (
                        <span className="inline-flex items-center gap-1 rounded-full bg-amber-100 px-2.5 py-0.5 text-xs font-bold text-amber-800">
                          <Pin className="h-3 w-3" /> ปักหมุด
                        </span>
                      )}
                      <h3 className="text-base font-bold text-slate-900">{ann.title}</h3>
                    </div>
                    <span className="text-xs text-slate-400">
                      {new Date(ann.created_at).toLocaleDateString('th-TH', {
                        dateStyle: 'medium',
                      })}
                    </span>
                  </div>
                  <div className="mt-3">
                    <MarkdownBlock content={ann.body_md} />
                  </div>
                  {ann.attachments_json?.length > 0 && (
                    <div className="mt-3 flex flex-wrap gap-2">
                      {ann.attachments_json.map((att, idx) => (
                        <a
                          key={idx}
                          href={att.url}
                          target="_blank"
                          rel="noopener noreferrer"
                          className="inline-flex items-center gap-1.5 rounded-lg border border-blue-200 bg-blue-50 px-3 py-1.5 text-xs font-semibold text-blue-800 hover:bg-blue-100"
                        >
                          {att.label || att.url} <ExternalLink className="h-3.5 w-3.5" />
                        </a>
                      ))}
                    </div>
                  )}
                </article>
              ))
            )}
          </div>
        )}

        {/* Tab 3: Personal Scores */}
        {tab === 'scores' && (
          <div className="space-y-5">
            <div className="overflow-x-auto rounded-2xl border border-slate-200 bg-white shadow-xs">
              <table className="w-full min-w-[600px] text-left text-sm">
                <thead className="bg-slate-100 text-xs font-bold text-slate-700">
                  <tr>
                    <th className="px-4 py-3">แผนการสอน ({subjectMeta.shortName})</th>
                    <th className="px-3 py-3 text-center">ด่านย่อย</th>
                    <th className="px-3 py-3 text-center">ก่อนเรียน</th>
                    <th className="px-3 py-3 text-center">ใบงาน</th>
                    <th className="px-3 py-3 text-center">หลังเรียน</th>
                    <th className="px-3 py-3 text-center">พัฒนาการ</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-slate-200">
                  {subjectLessons.map((l) => {
                    const topics = data.topics.filter((t) => t.lesson_id === l.id);
                    const passed = topics.filter((t) => attemptByTopic.get(t.id)?.passed).length;
                    const ws = subjectWorksheets.find((w) => w.lesson_id === l.id);
                    const sub = ws ? submissionByWs.get(ws.id) : null;
                    const pre = l.pre_exam_id ? bestExamScore.get(l.pre_exam_id) : null;
                    const post = l.post_exam_id ? bestExamScore.get(l.post_exam_id) : null;
                    const gain = pre && post ? post.score - pre.score : null;
                    return (
                      <tr key={l.id} className="hover:bg-slate-50">
                        <td className="px-4 py-3 font-medium text-slate-900">
                          แผนที่ {l.lesson_no}: {l.title}
                        </td>
                        <td className="px-3 py-3 text-center">
                          {passed}/{topics.length}
                        </td>
                        <td className="px-3 py-3 text-center">
                          {pre ? `${pre.score}/${pre.max}` : '-'}
                        </td>
                        <td className="px-3 py-3 text-center font-semibold">
                          {sub?.status === 'approved'
                            ? `${sub.final_score}/${ws?.max_total_score}`
                            : sub && sub.status !== 'draft'
                              ? 'รอตรวจ'
                              : '-'}
                        </td>
                        <td className="px-3 py-3 text-center">
                          {post ? `${post.score}/${post.max}` : '-'}
                        </td>
                        <td className="px-3 py-3 text-center font-bold">
                          {gain != null ? (
                            <span className={gain >= 0 ? 'text-emerald-700' : 'text-rose-600'}>
                              {gain >= 0 ? `+${gain}` : gain}
                            </span>
                          ) : (
                            '-'
                          )}
                        </td>
                      </tr>
                    );
                  })}
                </tbody>
              </table>
            </div>

            {/* Unit / Midterm / Final Exams Summary for this Subject */}
            {subjectExams.filter((e) => !e.id.includes('_PRE') && !e.id.includes('_POST')).length > 0 && (
              <div className="rounded-2xl border border-slate-200 bg-white p-5 shadow-xs">
                <h3 className="mb-3 text-sm font-bold text-slate-800">
                  แบบทดสอบท้ายหน่วย กลางภาค และปลายภาค ({subjectMeta.shortName})
                </h3>
                <div className="grid gap-2.5 sm:grid-cols-2">
                  {subjectExams
                    .filter((e) => !e.id.includes('_PRE') && !e.id.includes('_POST'))
                    .map((ex) => {
                      const sc = bestExamScore.get(ex.id);
                      return (
                        <div
                          key={ex.id}
                          className="flex items-center justify-between rounded-xl border border-slate-200 px-3.5 py-2.5 text-xs"
                        >
                          <div>
                            <div className="font-bold text-slate-800">{ex.title}</div>
                            <div className="text-slate-500">{ex.category}</div>
                          </div>
                          <span
                            className={`rounded-full px-2.5 py-1 font-bold ${
                              sc ? 'bg-emerald-100 text-emerald-800' : 'bg-slate-100 text-slate-500'
                            }`}
                          >
                            {sc ? `${sc.score}/${sc.max}` : 'ยังไม่สอบ'}
                          </span>
                        </div>
                      );
                    })}
                </div>
              </div>
            )}
          </div>
        )}
      </main>
    </div>
  );
}
