import { useMemo, useState } from 'react';
import { CheckCircle2, RotateCcw, ShieldAlert, Trophy } from 'lucide-react';
import { studentApi, type TopicQuizSubmitResponse } from '../lib/studentApi.ts';
import type { LmsLessonTopic, LmsTopicAttempt } from '../types/lms.ts';

interface Props {
  token: string;
  topic: LmsLessonTopic;
  attempt: LmsTopicAttempt | null;
  onUpdated: (res: TopicQuizSubmitResponse) => void;
}

function deterministicShuffle(indices: number[], seed: number): number[] {
  const arr = [...indices];
  let s = seed + 1;
  for (let i = arr.length - 1; i > 0; i--) {
    s = (s * 1664525 + 1013904223) % 4294967296;
    const j = s % (i + 1);
    [arr[i], arr[j]] = [arr[j], arr[i]];
  }
  return arr;
}

export function TopicCheckpointQuiz({ token, topic, attempt, onUpdated }: Props) {
  const [answers, setAnswers] = useState<Record<string, number>>({});
  const [submitting, setSubmitting] = useState(false);
  const [error, setError] = useState('');
  const [lastResult, setLastResult] = useState<TopicQuizSubmitResponse | null>(null);
  const [shuffleRound, setShuffleRound] = useState(() => (attempt?.attempt_count || 0) + 1);

  const questions = topic.quiz_questions_json || [];

  const shuffledMap = useMemo(() => {
    const map: Record<string, number[]> = {};
    questions.forEach((q, idx) => {
      map[q.id] = deterministicShuffle(
        q.choices.map((_, ci) => ci),
        shuffleRound * 37 + idx * 13 + topic.topic_no * 7
      );
    });
    return map;
  }, [questions, shuffleRound, topic.topic_no]);

  const allAnswered = questions.length > 0 && questions.every((q) => answers[q.id] !== undefined);
  const alreadyPassed = Boolean(attempt?.passed || lastResult?.passed);

  const handleSubmit = async () => {
    setSubmitting(true);
    setError('');
    try {
      const res = await studentApi.submitTopicQuiz(token, topic.id, answers);
      setLastResult(res);
      onUpdated(res);
    } catch (e) {
      setError(e instanceof Error ? e.message : 'ส่งแบบทดสอบไม่สำเร็จ');
    } finally {
      setSubmitting(false);
    }
  };

  const handleRetry = () => {
    setAnswers({});
    setLastResult(null);
    setError('');
    setShuffleRound((r) => r + 1);
  };

  if (questions.length === 0) return null;

  return (
    <div className="rounded-2xl border-2 border-indigo-200 bg-indigo-50/50 p-4 sm:p-5">
      <div className="flex flex-wrap items-center justify-between gap-2">
        <div>
          <h4 className="text-base font-bold text-indigo-950">
            ด่านทดสอบประจำหัวข้อ ({questions.length} ข้อ — ต้องผ่าน ≥ {topic.pass_score}/{questions.length} ข้อ)
          </h4>
          <p className="text-xs text-indigo-800">
            ทำผ่านเกณฑ์เพื่อปลดล็อกหัวข้อถัดไป (หากยังไม่ผ่าน ให้ทบทวนเนื้อหาด้านบนแล้วลองใหม่ได้)
          </p>
        </div>
        {alreadyPassed && (
          <span className="inline-flex items-center gap-1.5 rounded-full bg-emerald-100 px-3 py-1 text-xs font-bold text-emerald-800">
            <CheckCircle2 className="h-4 w-4" />
            ผ่านด่านแล้ว (ดีที่สุด {attempt?.best_score ?? lastResult?.score}/{questions.length})
          </span>
        )}
      </div>

      {lastResult && (
        <div
          className={`mt-4 rounded-xl border p-3.5 text-sm ${
            lastResult.passed
              ? 'border-emerald-300 bg-emerald-50 text-emerald-900'
              : 'border-amber-300 bg-amber-50 text-amber-950'
          }`}
        >
          <div className="flex items-center gap-2 font-bold">
            {lastResult.passed ? (
              <>
                <Trophy className="h-5 w-5 text-emerald-600" />
                ยอดเยี่ยม! ได้ {lastResult.score}/{lastResult.maxScore} ข้อ — ปลดล็อกด่านถัดไปเรียบร้อยแล้ว
              </>
            ) : (
              <>
                <ShieldAlert className="h-5 w-5 text-amber-600" />
                ได้ {lastResult.score}/{lastResult.maxScore} ข้อ (เกณฑ์ผ่าน {lastResult.passScore}/{lastResult.maxScore} ข้อ) — กรุณาเลื่อนขึ้นไปทบทวนเนื้อหาแล้วลองทำใหม่อีกครั้ง
              </>
            )}
          </div>
          {!lastResult.passed && (
            <button
              type="button"
              onClick={handleRetry}
              className="mt-2.5 inline-flex items-center gap-1.5 rounded-lg bg-amber-600 px-3 py-1.5 text-xs font-semibold text-white hover:bg-amber-700"
            >
              <RotateCcw className="h-3.5 w-3.5" /> ทบทวนแล้ว ลองทำใหม่อีกครั้ง (สลับตัวเลือก)
            </button>
          )}
        </div>
      )}

      {error && (
        <div className="mt-3 rounded-lg border border-rose-200 bg-rose-50 px-3 py-2 text-sm text-rose-700">
          {error}
        </div>
      )}

      <div className="mt-4 space-y-4">
        {questions.map((q, qIdx) => {
          const order = shuffledMap[q.id] || q.choices.map((_, i) => i);
          const exp = lastResult?.passed ? lastResult.explanations[q.id] : undefined;
          return (
            <div key={q.id} className="rounded-xl border border-slate-200 bg-white p-4">
              <div className="font-semibold text-slate-900">
                ข้อ {qIdx + 1}. {q.question}
              </div>
              <div className="mt-2.5 space-y-2">
                {order.map((origIdx, dispIdx) => {
                  const selected = answers[q.id] === origIdx;
                  const letter = ['ก', 'ข', 'ค', 'ง'][dispIdx] || `${dispIdx + 1}`;
                  return (
                    <label
                      key={origIdx}
                      className={`flex cursor-pointer items-start gap-2.5 rounded-xl border p-2.5 text-sm transition ${
                        selected
                          ? 'border-indigo-500 bg-indigo-50 text-indigo-950'
                          : 'border-slate-200 hover:border-slate-300 hover:bg-slate-50'
                      }`}
                    >
                      <input
                        type="radio"
                        name={`${topic.id}-${q.id}`}
                        checked={selected}
                        onChange={() => setAnswers((prev) => ({ ...prev, [q.id]: origIdx }))}
                        className="mt-1 accent-indigo-600"
                      />
                      <span>
                        <strong className="mr-1">{letter}.</strong>
                        {q.choices[origIdx]}
                      </span>
                    </label>
                  );
                })}
              </div>
              {exp && (
                <div className="mt-2.5 rounded-lg bg-emerald-50 px-3 py-2 text-xs text-emerald-900">
                  <strong>เฉลยอธิบาย:</strong> {exp}
                </div>
              )}
            </div>
          );
        })}
      </div>

      <div className="mt-4 flex flex-wrap items-center justify-between gap-3">
        <span className="text-xs text-slate-600">
          ตอบแล้ว {Object.keys(answers).length} / {questions.length} ข้อ
        </span>
        <button
          type="button"
          disabled={!allAnswered || submitting}
          onClick={handleSubmit}
          className="rounded-xl bg-indigo-600 px-5 py-2.5 text-sm font-bold text-white shadow-sm transition hover:bg-indigo-700 disabled:cursor-not-allowed disabled:bg-slate-300"
        >
          {submitting ? 'กำลังตรวจคำตอบ...' : 'ส่งคำตอบตรวจผ่านด่าน'}
        </button>
      </div>
    </div>
  );
}
