import { useMemo, useState } from 'react';
import {
  ArrowLeft,
  CheckCircle2,
  ClipboardCheck,
  ExternalLink,
  FileText,
  Lock,
  Sparkles,
} from 'lucide-react';
import { InteractiveTopicLab } from '../components/InteractiveTopicLab.tsx';
import { MarkdownBlock } from '../components/MarkdownBlock.tsx';
import { PrintableWorksheet } from '../components/PrintableWorksheet.tsx';
import { ResourceCards } from '../components/ResourceCards.tsx';
import { TopicCheckpointQuiz } from '../components/TopicCheckpointQuiz.tsx';
import { WorksheetRenderer } from '../components/WorksheetRenderer.tsx';
import { EXAM_APP_URL } from '../lib/supabase.ts';
import type { StudentDashboardPayload, TopicQuizSubmitResponse } from '../lib/studentApi.ts';
import type { LmsLesson, LmsSubmission, StudentProfile } from '../types/lms.ts';

interface Props {
  token: string;
  student: StudentProfile;
  lesson: LmsLesson;
  data: StudentDashboardPayload;
  onBack: () => void;
  onRefresh: () => void;
  onSubmissionUpdated: (sub: LmsSubmission) => void;
  onTopicAttemptUpdated: (res: TopicQuizSubmitResponse) => void;
}

export function StudentLessonPage({
  token,
  student,
  lesson,
  data,
  onBack,
  onSubmissionUpdated,
  onTopicAttemptUpdated,
}: Props) {
  const topics = useMemo(
    () =>
      data.topics
        .filter((t) => t.lesson_id === lesson.id)
        .sort((a, b) => a.topic_no - b.topic_no),
    [data.topics, lesson.id]
  );

  const attemptMap = useMemo(
    () => new Map(data.topicAttempts.map((a) => [a.topic_id, a])),
    [data.topicAttempts]
  );

  const allReferences = useMemo(() => {
    const seen = new Set<string>();
    const list: Array<{ title: string; url: string; provider: string; description?: string; scope: string }> = [];
    for (const r of lesson.resources_json || []) {
      if (r.url && !seen.has(r.url)) {
        seen.add(r.url);
        list.push({ ...r, scope: 'ภาพรวมบทเรียน' });
      }
    }
    for (const t of topics) {
      for (const r of t.resources_json || []) {
        if (r.url && !seen.has(r.url)) {
          seen.add(r.url);
          list.push({ ...r, scope: `หัวข้อที่ ${t.topic_no}` });
        }
      }
    }
    return list;
  }, [lesson.resources_json, topics]);

  const worksheet = useMemo(
    () => data.worksheets.find((w) => w.lesson_id === lesson.id) || null,
    [data.worksheets, lesson.id]
  );

  const submission = useMemo(
    () => (worksheet ? data.submissions.find((s) => s.worksheet_id === worksheet.id) || null : null),
    [data.submissions, worksheet]
  );

  const bestScore = (examId: string | null) => {
    if (!examId) return null;
    const rows = data.scores.filter((s) => s.exam_id === examId);
    if (rows.length === 0) return null;
    const top = rows.reduce((a, b) => (b.score > a.score ? b : a));
    return { score: top.score, max: top.max_score };
  };

  const preScore = bestScore(lesson.pre_exam_id);
  const postScore = bestScore(lesson.post_exam_id);

  const isTeacherPreviewAccount = ['99001', '99002', '99003'].includes(student.studentCode);

  // Mastery Gate logic: Topic 1 always unlocked; Topic N unlocks when Topic N-1 passed >= 4/5
  // Teacher preview accounts (99001-99003) unlock all tabs for effortless curriculum inspection.
  const isTopicUnlocked = (idx: number): boolean => {
    if (isTeacherPreviewAccount || idx === 0) return true;
    const prevTopic = topics[idx - 1];
    return Boolean(prevTopic && attemptMap.get(prevTopic.id)?.passed);
  };

  const allTopicsPassed =
    isTeacherPreviewAccount ||
    topics.length === 0 ||
    topics.every((t) => Boolean(attemptMap.get(t.id)?.passed));

  const worksheetSubmitted = Boolean(
    submission &&
      ['pending_ai_grade', 'ai_grading', 'ai_graded', 'approved'].includes(submission.status)
  );

  const postUnlocked =
    isTeacherPreviewAccount ||
    (allTopicsPassed && (!lesson.require_worksheet_for_post || worksheetSubmitted));

  const [activeStep, setActiveStep] = useState<string>('pre');

  return (
    <div className="min-h-screen bg-slate-50 pb-14">
      <div className="no-print">
        <header className="sticky top-0 z-20 border-b border-slate-200 bg-white shadow-xs">
          <div className="mx-auto flex max-w-4xl items-center gap-3 px-4 py-3">
            <button
              type="button"
              onClick={onBack}
              className="inline-flex items-center gap-1 rounded-xl border border-slate-200 px-3 py-1.5 text-xs font-bold text-slate-700 hover:bg-slate-100"
            >
              <ArrowLeft className="h-4 w-4" /> กลับหน้าหลัก
            </button>
            <div className="min-w-0 flex-1">
              <div className="flex flex-wrap items-center gap-2 text-xs font-semibold text-blue-700">
                <span>แผนการสอนที่ {lesson.lesson_no} • {lesson.indicators}</span>
                {isTeacherPreviewAccount && (
                  <span className="rounded-full bg-amber-100 px-2.5 py-0.5 text-[11px] font-bold text-amber-900">
                    👁️ โหมดตรวจงานครู (ปลดล็อกทุกหัวข้อ)
                  </span>
                )}
              </div>
              <h1 className="truncate text-base font-bold text-slate-900">{lesson.title}</h1>
            </div>
          </div>

          {/* Mastery Path Stepper */}
          <div className="mx-auto flex max-w-4xl gap-2 overflow-x-auto px-4 pb-3">
            <button
              type="button"
              onClick={() => setActiveStep('pre')}
              className={`shrink-0 rounded-full px-3.5 py-1.5 text-xs font-bold transition ${
                activeStep === 'pre'
                  ? 'bg-blue-700 text-white'
                  : 'bg-slate-100 text-slate-700 hover:bg-slate-200'
              }`}
            >
              1. ก่อนเรียน {preScore ? `(${preScore.score}/${preScore.max})` : ''}
            </button>

            {topics.map((t, idx) => {
              const unlocked = isTopicUnlocked(idx);
              const passed = Boolean(attemptMap.get(t.id)?.passed);
              return (
                <button
                  key={t.id}
                  type="button"
                  disabled={!unlocked}
                  onClick={() => setActiveStep(t.id)}
                  className={`inline-flex shrink-0 items-center gap-1 rounded-full px-3.5 py-1.5 text-xs font-bold transition ${
                    activeStep === t.id
                      ? 'bg-indigo-700 text-white'
                      : passed
                        ? 'bg-emerald-100 text-emerald-800'
                        : unlocked
                          ? 'bg-slate-100 text-slate-800 hover:bg-slate-200'
                          : 'cursor-not-allowed bg-slate-100 text-slate-400'
                  }`}
                >
                  {!unlocked ? <Lock className="h-3 w-3" /> : passed ? <CheckCircle2 className="h-3 w-3" /> : null}
                  2.{idx + 1} หัวข้อที่ {t.topic_no}
                </button>
              );
            })}

            {worksheet && (
              <button
                type="button"
                disabled={!allTopicsPassed}
                onClick={() => setActiveStep('worksheet')}
                className={`inline-flex shrink-0 items-center gap-1 rounded-full px-3.5 py-1.5 text-xs font-bold transition ${
                  activeStep === 'worksheet'
                    ? 'bg-blue-700 text-white'
                    : allTopicsPassed
                      ? 'bg-amber-100 text-amber-900 hover:bg-amber-200'
                      : 'cursor-not-allowed bg-slate-100 text-slate-400'
                }`}
              >
                {!allTopicsPassed ? <Lock className="h-3 w-3" /> : <FileText className="h-3 w-3" />}
                3. ใบงานไร้กระดาษ
              </button>
            )}

            <button
              type="button"
              disabled={!postUnlocked}
              onClick={() => setActiveStep('post')}
              className={`inline-flex shrink-0 items-center gap-1 rounded-full px-3.5 py-1.5 text-xs font-bold transition ${
                activeStep === 'post'
                  ? 'bg-emerald-700 text-white'
                  : postUnlocked
                    ? 'bg-emerald-100 text-emerald-900 hover:bg-emerald-200'
                    : 'cursor-not-allowed bg-slate-100 text-slate-400'
              }`}
            >
              {!postUnlocked ? <Lock className="h-3 w-3" /> : <ClipboardCheck className="h-3 w-3" />}
              4. หลังเรียน {postScore ? `(${postScore.score}/${postScore.max})` : ''}
            </button>
          </div>
        </header>

        <main className="mx-auto mt-6 max-w-4xl space-y-5 px-4">
          {/* Step 1: Pre-Test & Lesson Overview */}
          {activeStep === 'pre' && (
            <div className="space-y-5">
              {lesson.cover_image_url && (
                <img
                  src={`./${lesson.cover_image_url}`}
                  alt={lesson.title}
                  className="w-full rounded-2xl border border-slate-200 shadow-sm"
                />
              )}

              <div className="rounded-2xl border border-slate-200 bg-white p-5 shadow-xs">
                <h2 className="text-lg font-bold text-slate-900">ขั้นที่ 1 : แบบทดสอบก่อนเรียน (Pre-Test)</h2>
                <p className="mt-1 text-sm text-slate-600">
                  วัดความรู้พื้นฐานก่อนเริ่มเรียน (คะแนน Pre-Test ใช้ดูพัฒนาการ ไม่นำมาหักคะแนนเกรด)
                </p>
                <div className="mt-4 flex flex-wrap items-center gap-3">
                  <a
                    href={EXAM_APP_URL}
                    target="_blank"
                    rel="noopener noreferrer"
                    className="inline-flex items-center gap-2 rounded-xl bg-blue-700 px-5 py-2.5 text-sm font-bold text-white shadow-sm hover:bg-blue-800"
                  >
                    เปิดห้องสอบ Pre-Test ({lesson.pre_exam_id || 'O-NET CBT'}) <ExternalLink className="h-4 w-4" />
                  </a>
                  {preScore && (
                    <span className="rounded-xl bg-sky-50 px-3.5 py-2 text-sm font-bold text-sky-900">
                      คะแนนก่อนเรียนล่าสุด: {preScore.score} / {preScore.max}
                    </span>
                  )}
                </div>
              </div>

              <div className="rounded-2xl border border-slate-200 bg-white p-5 shadow-xs space-y-4">
                <MarkdownBlock content={lesson.summary_md} />
                <ResourceCards resources={lesson.resources_json || []} />
                {topics.length > 0 && (
                  <div className="pt-2">
                    <button
                      type="button"
                      onClick={() => setActiveStep(topics[0].id)}
                      className="inline-flex items-center gap-2 rounded-xl bg-indigo-600 px-5 py-2.5 text-sm font-bold text-white hover:bg-indigo-700"
                    >
                      <Sparkles className="h-4 w-4" /> เริ่มศึกษาหัวข้อที่ 1 และพิชิตด่าน 4/5
                    </button>
                  </div>
                )}
              </div>
            </div>
          )}

          {/* Step 2.x: Sub-Topic Content + Mastery Checkpoint Quiz */}
          {topics.map((topic, idx) => {
            if (activeStep !== topic.id) return null;
            const attempt = attemptMap.get(topic.id) || null;
            const nextTopic = topics[idx + 1];
            return (
              <div key={topic.id} className="space-y-5">
                <div className="rounded-2xl border border-slate-200 bg-white p-5 shadow-xs space-y-4">
                  <div className="flex flex-wrap items-center justify-between gap-2">
                    <span className="rounded-full bg-indigo-100 px-3 py-0.5 text-xs font-bold text-indigo-800">
                      หัวข้อย่อยที่ {topic.topic_no} จาก {topics.length}
                    </span>
                    <span className="text-xs text-slate-500">
                      ต้องสอบผ่าน ≥ {topic.pass_score}/{topic.quiz_questions_json.length} ข้อ เพื่อไปต่อ
                    </span>
                  </div>
                  <h2 className="text-xl font-bold text-slate-900">{topic.title}</h2>
                  {topic.image_url && (
                    <img
                      src={`./${topic.image_url}`}
                      alt={topic.title}
                      className="w-full rounded-xl border border-slate-200"
                    />
                  )}
                  <MarkdownBlock content={topic.content_md} />
                  <InteractiveTopicLab topicId={topic.id} topicTitle={topic.title} />
                  <ResourceCards resources={topic.resources_json || []} />
                </div>

                <TopicCheckpointQuiz
                  token={token}
                  topic={topic}
                  attempt={attempt}
                  onUpdated={onTopicAttemptUpdated}
                />

                {attempt?.passed && (
                  <div className="flex justify-end">
                    <button
                      type="button"
                      onClick={() => setActiveStep(nextTopic ? nextTopic.id : worksheet ? 'worksheet' : 'post')}
                      className="rounded-xl bg-emerald-600 px-5 py-2.5 text-sm font-bold text-white shadow-sm hover:bg-emerald-700"
                    >
                      {nextTopic
                        ? `ผ่านด่านแล้ว! ไปต่อหัวข้อที่ ${nextTopic.topic_no} →`
                        : 'ผ่านครบทุกหัวข้อแล้ว! ไปทำใบงานออนไลน์ไร้กระดาษ →'}
                    </button>
                  </div>
                )}
              </div>
            );
          })}

          {/* Step 3: Paperless Interactive Worksheet */}
          {activeStep === 'worksheet' && worksheet && (
            <WorksheetRenderer
              token={token}
              studentCode={student.studentCode}
              worksheet={worksheet}
              submission={submission}
              onSubmissionUpdated={onSubmissionUpdated}
              onRequestPrint={() => window.print()}
            />
          )}

          {/* Step 4: Post-Test */}
          {activeStep === 'post' && (
            <div className="rounded-2xl border border-emerald-200 bg-white p-6 shadow-xs">
              <h2 className="text-lg font-bold text-slate-900">ขั้นที่ 4 : แบบทดสอบหลังเรียน (Post-Test)</h2>
              <p className="mt-1 text-sm text-slate-600">
                ยินดีด้วย! นักเรียนผ่านด่านครบทุกหัวข้อย่อยแล้ว กดปุ่มด้านล่างเพื่อเข้าทำแบบทดสอบหลังเรียน ({lesson.post_exam_id})
              </p>
              <div className="mt-4 flex flex-wrap items-center gap-3">
                <a
                  href={EXAM_APP_URL}
                  target="_blank"
                  rel="noopener noreferrer"
                  className="inline-flex items-center gap-2 rounded-xl bg-emerald-600 px-5 py-2.5 text-sm font-bold text-white shadow-sm hover:bg-emerald-700"
                >
                  เปิดห้องสอบ Post-Test ({lesson.post_exam_id || 'O-NET CBT'}) <ExternalLink className="h-4 w-4" />
                </a>
                {postScore && (
                  <span className="rounded-xl bg-emerald-50 px-3.5 py-2 text-sm font-bold text-emerald-900">
                    คะแนนหลังเรียน: {postScore.score} / {postScore.max}
                    {preScore ? ` (พัฒนาการ ${postScore.score - preScore.score >= 0 ? '+' : ''}${postScore.score - preScore.score})` : ''}
                  </span>
                )}
              </div>
            </div>
          )}

          {/* Bottom Page References Footer (shown on every step of the lesson) */}
          {allReferences.length > 0 && (
            <footer className="rounded-2xl border border-slate-200 bg-slate-50 p-5 shadow-xs">
              <div className="flex flex-wrap items-center justify-between gap-2 border-b border-slate-200 pb-2.5">
                <h3 className="text-sm font-bold text-slate-900">
                  📚 แหล่งอ้างอิงเนื้อหาและสื่อเรียนรู้ตรงบท ({allReferences.length} รายการ)
                </h3>
                <span className="text-[11px] font-medium text-slate-500">
                  อ้างอิงหลักสูตร สสวท. / Microsoft / แหล่งเรียนรู้มาตรฐาน
                </span>
              </div>
              <ol className="mt-3 space-y-2 text-xs text-slate-700 list-decimal pl-5">
                {allReferences.map((ref) => (
                  <li key={ref.url} className="leading-relaxed">
                    <span className="font-semibold text-slate-900">{ref.provider}</span>
                    {' — '}
                    <a
                      href={ref.url}
                      target="_blank"
                      rel="noopener noreferrer"
                      className="font-semibold text-blue-700 underline decoration-blue-300 underline-offset-2 hover:text-blue-900"
                    >
                      {ref.title}
                    </a>
                    <span className="ml-1.5 rounded bg-slate-200 px-1.5 py-0.5 text-[10px] font-semibold text-slate-600">
                      {ref.scope}
                    </span>
                    {ref.description && (
                      <span className="block text-[11px] text-slate-500">{ref.description}</span>
                    )}
                    <span className="block break-all font-mono text-[10px] text-slate-400">
                      {ref.url}
                    </span>
                  </li>
                ))}
              </ol>
            </footer>
          )}
        </main>
      </div>

      {/* Official A4 Printable Portfolio Sheet (TH SarabunPSK 16pt) */}
      {worksheet && submission && (
        <PrintableWorksheet
          student={student}
          lesson={lesson}
          worksheet={worksheet}
          submission={submission}
          preScore={preScore}
          postScore={postScore}
        />
      )}
    </div>
  );
}
