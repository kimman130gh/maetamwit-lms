import type { WorksheetBlock } from '../types/lms.ts';

export interface ObjectiveBreakdownItem {
  score: number;
  max: number;
  correct: boolean;
}

export interface ObjectiveGradeResult {
  autoScore: number;
  maxAutoScore: number;
  breakdown: Record<string, ObjectiveBreakdownItem>;
}

function round2(val: number): number {
  return Math.round(val * 100) / 100;
}

function normalizeText(value: unknown): string {
  return String(value ?? '')
    .trim()
    .replace(/\s+/g, ' ')
    .toLowerCase();
}

export function gradeObjectiveAnswers(
  schema: WorksheetBlock[],
  answerKey: Record<string, unknown>,
  answers: Record<string, unknown>
): ObjectiveGradeResult {
  let autoScore = 0;
  let maxAutoScore = 0;
  const breakdown: Record<string, ObjectiveBreakdownItem> = {};

  for (const block of schema) {
    const pts = Number(block.points ?? 0);
    if (pts <= 0) continue;

    if (block.type === 'choice_single' && block.grading === 'auto') {
      maxAutoScore += pts;
      const expected = normalizeText(answerKey[block.id]);
      const actual = normalizeText(answers[block.id]);
      const correct = expected.length > 0 && actual === expected;
      const earned = correct ? pts : 0;
      autoScore += earned;
      breakdown[block.id] = { score: earned, max: pts, correct };
      continue;
    }

    if (block.type === 'choice_multi' && block.grading === 'auto') {
      maxAutoScore += pts;
      const expectedList = Array.isArray(answerKey[block.id])
        ? (answerKey[block.id] as unknown[]).map(normalizeText).filter(Boolean)
        : [];
      const actualList = Array.isArray(answers[block.id])
        ? (answers[block.id] as unknown[]).map(normalizeText).filter(Boolean)
        : [];
      const expectedSet = new Set(expectedList);
      const actualSet = new Set(actualList);

      if (expectedSet.size === 0) {
        breakdown[block.id] = { score: 0, max: pts, correct: false };
        continue;
      }

      let matched = 0;
      let wrong = 0;
      for (const pick of actualSet) {
        if (expectedSet.has(pick)) matched++;
        else wrong++;
      }

      const rawRatio = Math.max(0, (matched - wrong * 0.5) / expectedSet.size);
      const earned = round2(Math.min(pts, rawRatio * pts));
      const correct = matched === expectedSet.size && wrong === 0;
      autoScore += earned;
      breakdown[block.id] = { score: earned, max: pts, correct };
      continue;
    }

    if (block.type === 'short_text' && block.grading === 'auto_exact') {
      maxAutoScore += pts;
      const rawKey = answerKey[block.id];
      const accepted = Array.isArray(rawKey)
        ? rawKey.map(normalizeText).filter(Boolean)
        : [normalizeText(rawKey)].filter(Boolean);
      const actual = normalizeText(answers[block.id]);
      const correct = actual.length > 0 && accepted.includes(actual);
      const earned = correct ? pts : 0;
      autoScore += earned;
      breakdown[block.id] = { score: earned, max: pts, correct };
    }
  }

  return {
    autoScore: round2(autoScore),
    maxAutoScore: round2(maxAutoScore),
    breakdown,
  };
}

export function computeFinalWorksheetScore(
  autoScore: number,
  teacherOrAiScore: number | null | undefined,
  maxTotalScore: number
): number {
  const safeAuto = Number.isFinite(autoScore) ? Math.max(0, autoScore) : 0;
  const safeWritten =
    teacherOrAiScore != null && Number.isFinite(teacherOrAiScore)
      ? Math.max(0, teacherOrAiScore)
      : 0;
  const safeMax = Number.isFinite(maxTotalScore) ? Math.max(0, maxTotalScore) : 0;
  return round2(Math.min(safeMax, safeAuto + safeWritten));
}
