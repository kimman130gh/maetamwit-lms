import test from 'node:test';
import assert from 'node:assert/strict';
import {
  gradeObjectiveAnswers,
  computeFinalWorksheetScore,
} from '../src/lib/worksheetGrading.ts';

test('grades choice_single, choice_multi (partial credit), and normalized short_exact', () => {
  const schema = [
    { id: 'q1', type: 'choice_single', label: 'Q1', points: 2, grading: 'auto', options: ['A', 'B'] },
    { id: 'q2', type: 'choice_multi', label: 'Q2', points: 2, grading: 'auto', options: ['X', 'Y', 'Z'] },
    { id: 'q3', type: 'short_text', label: 'Q3', points: 1, grading: 'auto_exact' },
    { id: 'q4', type: 'long_text', label: 'Q4', points: 5, grading: 'ai_rubric' },
  ] as const;

  const key = { q1: 'B', q2: ['X', 'Z'], q3: ['insert', 'แทรก'] };
  const res = gradeObjectiveAnswers(schema as never, key, {
    q1: 'B',
    q2: ['X'],
    q3: '  INSERT ',
    q4: 'เขียนอธิบาย',
  });

  assert.equal(res.autoScore, 4);
  assert.equal(res.maxAutoScore, 5);
  assert.equal(res.breakdown.q1.correct, true);
  assert.equal(res.breakdown.q2.score, 1);
  assert.equal(res.breakdown.q3.correct, true);
});

test('choice_multi ignores wrong picks without dropping below zero', () => {
  const schema = [
    { id: 'q2', type: 'choice_multi', label: 'Q2', points: 2, grading: 'auto', options: ['X', 'Y', 'Z'] },
  ] as const;
  const res = gradeObjectiveAnswers(schema as never, { q2: ['X', 'Z'] }, { q2: ['Y'] });
  assert.equal(res.autoScore, 0);
});

test('computeFinalWorksheetScore clamps to [0, maxTotalScore] and handles null written score', () => {
  assert.equal(computeFinalWorksheetScore(4, 7, 10), 10);
  assert.equal(computeFinalWorksheetScore(4, null, 10), 4);
  assert.equal(computeFinalWorksheetScore(4, -2, 10), 4);
  assert.equal(computeFinalWorksheetScore(3.5, 4.5, 10), 8);
});
