import test from 'node:test';
import assert from 'node:assert/strict';
import {
  extractJsonObject,
  parseAndValidateGeminiResponse,
  resolveAiRubric,
} from '../supabase/functions/lms-api/aiGrader.ts';

test('resolveAiRubric falls back to non-auto scored schema blocks when rubric_json is empty', () => {
  const rubric = resolveAiRubric([], [
    { id: 'q1', type: 'choice_single', points: 2, grading: 'auto' },
    { id: 'q2', type: 'long_text', label: 'อธิบายระบบ IPO', points: 4, grading: 'ai' },
    { id: 'q3', type: 'image_upload', label: 'อัปโหลดภาพชิ้นงาน', points: 2, grading: 'teacher' },
  ]);
  assert.equal(rubric.length, 2);
  assert.equal(rubric[0].block_id, 'q2');
  assert.equal(rubric[0].max_score, 4);
  assert.equal(rubric[1].block_id, 'q3');
  assert.equal(rubric[1].kpa_dim, 'P');
});

test('extractJsonObject strips markdown code fences cleanly', () => {
  const obj = extractJsonObject('```json\n{"rubric":[],"overall_feedback":"เยี่ยมมาก"}\n```');
  assert.equal(obj.overall_feedback, 'เยี่ยมมาก');
});

test('parseAndValidateGeminiResponse clamps out-of-range scores and normalizes KPA levels', () => {
  const raw = JSON.stringify({
    rubric: [
      { block_id: 'w1', kpa_dim: 'K', score: 99, max_score: 4, level: 'invalid', comment: 'ครบถ้วนมาก' },
      { block_id: 'w2', kpa_dim: 'P', score: -5, max_score: 2, level: '', comment: '' },
    ],
    overall_feedback: 'ตอบตรงประเด็นและมีเหตุผลดีมาก',
  });
  const res = parseAndValidateGeminiResponse(
    raw,
    [
      { block_id: 'w1', kpa_dim: 'K', max_score: 4 },
      { block_id: 'w2', kpa_dim: 'P', max_score: 2 },
    ],
    5
  );
  assert.equal(res.ai_rubric_json[0].score, 4);
  assert.equal(res.ai_rubric_json[0].level, 'ดีมาก');
  assert.equal(res.ai_rubric_json[1].score, 0);
  assert.equal(res.ai_rubric_json[1].level, 'ปรับปรุง');
  assert.equal(res.ai_score, 4);
  assert.equal(res.ai_graded_by, 'gemini-2.5-flash');
});
