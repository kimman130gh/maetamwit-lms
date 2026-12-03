export const LMS_CORS_ALLOW_HEADERS =
  'authorization, x-client-info, apikey, content-type, x-lms-token';

export function isSafeStudentStoragePath(studentCode: string, storagePath: string): boolean {
  if (!studentCode || !storagePath || storagePath.includes('..') || storagePath.includes('\\')) {
    return false;
  }
  const escapedCode = studentCode.replace(/[^0-9A-Za-z_-]/g, '');
  if (!escapedCode || escapedCode !== studentCode) return false;
  const re = new RegExp(
    `^students/${escapedCode}/[A-Za-z0-9_-]+/[A-Za-z0-9_-]+\\.(jpg|jpeg|png|webp)$`,
    'i'
  );
  return re.test(storagePath);
}

export type SubmissionStatus =
  | 'draft'
  | 'pending_ai_grade'
  | 'ai_grading'
  | 'ai_graded'
  | 'approved'
  | 'revision_requested';

const LOCKED_STATUSES = new Set<SubmissionStatus>([
  'pending_ai_grade',
  'ai_grading',
  'ai_graded',
  'approved',
]);

export interface TransitionInput {
  currentStatus: SubmissionStatus | null;
  maxWrittenScore: number;
  dueAt: string | null;
  nowMs: number;
  currentRevisionCount: number;
}

export type TransitionDecision =
  | { allowed: false; httpStatus: 409; reason: string }
  | {
      allowed: true;
      nextStatus: 'approved' | 'pending_ai_grade';
      isLate: boolean;
      nextRevisionCount: number;
    };

export function isSubmissionEditable(status: SubmissionStatus | null): boolean {
  if (!status) return true;
  return !LOCKED_STATUSES.has(status);
}

export function decideSubmissionTransition(input: TransitionInput): TransitionDecision {
  if (input.currentStatus && LOCKED_STATUSES.has(input.currentStatus)) {
    return {
      allowed: false,
      httpStatus: 409,
      reason: 'ใบงานนี้ถูกส่งแล้ว ไม่สามารถแก้ไขได้จนกว่าครูจะส่งกลับแก้ไข',
    };
  }

  const isLate = Boolean(input.dueAt && input.nowMs > Date.parse(input.dueAt));
  const nextStatus = input.maxWrittenScore <= 0 ? 'approved' : 'pending_ai_grade';
  const nextRevisionCount =
    input.currentStatus === 'revision_requested'
      ? input.currentRevisionCount + 1
      : input.currentRevisionCount;

  return {
    allowed: true,
    nextStatus,
    isLate,
    nextRevisionCount,
  };
}

export interface TopicQuizKeyEntry {
  correct_index: number;
  explanation?: string;
}

export interface TopicQuizGradeResult {
  score: number;
  maxScore: number;
  passScore: number;
  passed: boolean;
  explanations: Record<string, string>;
}

export function gradeTopicQuizAnswers(
  answerKey: Record<string, TopicQuizKeyEntry>,
  studentAnswers: Record<string, number>,
  passScore: number
): TopicQuizGradeResult {
  const qIds = Object.keys(answerKey);
  const maxScore = qIds.length;
  let score = 0;

  for (const qid of qIds) {
    const expected = Number(answerKey[qid]?.correct_index);
    const raw = studentAnswers?.[qid];
    if (typeof raw === 'number' && Number.isInteger(raw) && raw === expected) {
      score++;
    }
  }

  const effectivePass = Math.min(maxScore, Math.max(0, Number(passScore ?? 4)));
  const passed = score >= effectivePass;

  const explanations: Record<string, string> = {};
  if (passed) {
    for (const qid of qIds) {
      if (answerKey[qid]?.explanation) {
        explanations[qid] = answerKey[qid].explanation!;
      }
    }
  }

  return { score, maxScore, passScore: effectivePass, passed, explanations };
}

function round2(v: number): number {
  return Math.round(v * 100) / 100;
}

function norm(v: unknown): string {
  return String(v ?? '').trim().replace(/\s+/g, ' ').toLowerCase();
}

export interface WorksheetBlockLite {
  id: string;
  type: string;
  points?: number;
  grading?: string;
}

export function gradeObjectiveBlocks(
  schema: WorksheetBlockLite[],
  answerKey: Record<string, unknown>,
  answers: Record<string, unknown>
): { autoScore: number; maxAutoScore: number; breakdown: Record<string, { score: number; max: number; correct: boolean }> } {
  let autoScore = 0;
  let maxAutoScore = 0;
  const breakdown: Record<string, { score: number; max: number; correct: boolean }> = {};

  for (const block of schema) {
    const pts = Number(block.points ?? 0);
    if (pts <= 0) continue;

    if (block.type === 'choice_single' && block.grading === 'auto') {
      maxAutoScore += pts;
      const expected = norm(answerKey[block.id]);
      const actual = norm(answers[block.id]);
      const correct = expected.length > 0 && actual === expected;
      const earned = correct ? pts : 0;
      autoScore += earned;
      breakdown[block.id] = { score: earned, max: pts, correct };
    } else if (block.type === 'choice_multi' && block.grading === 'auto') {
      maxAutoScore += pts;
      const expSet = new Set(
        Array.isArray(answerKey[block.id]) ? (answerKey[block.id] as unknown[]).map(norm).filter(Boolean) : []
      );
      const actSet = new Set(
        Array.isArray(answers[block.id]) ? (answers[block.id] as unknown[]).map(norm).filter(Boolean) : []
      );
      if (expSet.size === 0) {
        breakdown[block.id] = { score: 0, max: pts, correct: false };
        continue;
      }
      let matched = 0;
      let wrong = 0;
      for (const a of actSet) {
        if (expSet.has(a)) matched++;
        else wrong++;
      }
      const earned = round2(Math.min(pts, Math.max(0, (matched - wrong * 0.5) / expSet.size) * pts));
      autoScore += earned;
      breakdown[block.id] = { score: earned, max: pts, correct: matched === expSet.size && wrong === 0 };
    } else if (block.type === 'short_text' && block.grading === 'auto_exact') {
      maxAutoScore += pts;
      const raw = answerKey[block.id];
      const accepted = Array.isArray(raw) ? raw.map(norm).filter(Boolean) : [norm(raw)].filter(Boolean);
      const actual = norm(answers[block.id]);
      const correct = actual.length > 0 && accepted.includes(actual);
      const earned = correct ? pts : 0;
      autoScore += earned;
      breakdown[block.id] = { score: earned, max: pts, correct };
    }
  }

  return { autoScore: round2(autoScore), maxAutoScore: round2(maxAutoScore), breakdown };
}
