import test from 'node:test';
import assert from 'node:assert/strict';
import {
  validateSchoolCredentials,
  signStudentToken,
  verifyStudentToken,
} from '../supabase/functions/lms-api/auth.ts';
import {
  decideSubmissionTransition,
  gradeTopicQuizAnswers,
  isSafeStudentStoragePath,
  LMS_CORS_ALLOW_HEADERS,
} from '../supabase/functions/lms-api/grading.ts';

test('validateSchoolCredentials enforces mt00000@maetamwit.ac.th and Mtwit00000', () => {
  assert.equal(validateSchoolCredentials('mt12345@maetamwit.ac.th', 'Mtwit12345'), '12345');
  assert.equal(validateSchoolCredentials('MT00123@MAETAMWIT.AC.TH', 'Mtwit00123'), '00123');
  assert.equal(validateSchoolCredentials('mt12345@maetamwit.ac.th', 'Mtwit99999'), null);
  assert.equal(validateSchoolCredentials('student@gmail.com', 'Mtwit12345'), null);
});

test('HMAC student token rejects forged signatures and expired payloads', async () => {
  const token = await signStudentToken(
    { studentCode: '12345', grade: 'ม.1', room: 'ม.1/1', exp: Date.now() + 60_000 },
    'test-secret'
  );
  const ok = await verifyStudentToken(token, 'test-secret');
  assert.equal(ok?.studentCode, '12345');
  assert.equal(ok?.room, 'ม.1/1');

  assert.equal(await verifyStudentToken(`${token}tamper`, 'test-secret'), null);
  assert.equal(await verifyStudentToken(token, 'wrong-secret'), null);

  const expired = await signStudentToken(
    { studentCode: '12345', grade: 'ม.1', room: 'ม.1/1', exp: Date.now() - 1000 },
    'test-secret'
  );
  assert.equal(await verifyStudentToken(expired, 'test-secret'), null);
});

test('decideSubmissionTransition blocks locked status with 409 and flags late submissions without blocking', () => {
  const locked = decideSubmissionTransition({
    currentStatus: 'pending_ai_grade',
    maxWrittenScore: 6,
    dueAt: null,
    nowMs: 1000,
    currentRevisionCount: 0,
  });
  assert.equal(locked.allowed, false);
  assert.equal(locked.httpStatus, 409);

  const late = decideSubmissionTransition({
    currentStatus: 'draft',
    maxWrittenScore: 6,
    dueAt: '2026-01-01T00:00:00Z',
    nowMs: Date.parse('2026-02-01T00:00:00Z'),
    currentRevisionCount: 0,
  });
  assert.equal(late.allowed, true);
  assert.equal(late.nextStatus, 'pending_ai_grade');
  assert.equal(late.isLate, true);
  assert.equal(late.nextRevisionCount, 0);

  const revision = decideSubmissionTransition({
    currentStatus: 'revision_requested',
    maxWrittenScore: 0,
    dueAt: null,
    nowMs: 1000,
    currentRevisionCount: 1,
  });
  assert.equal(revision.allowed, true);
  assert.equal(revision.nextStatus, 'approved');
  assert.equal(revision.nextRevisionCount, 2);
});

test('gradeTopicQuizAnswers enforces >= 4/5 mastery gate and hides explanations until passed', () => {
  const key = {
    q1: { correct_index: 0, explanation: 'คำอธิบาย 1' },
    q2: { correct_index: 1, explanation: 'คำอธิบาย 2' },
    q3: { correct_index: 2, explanation: 'คำอธิบาย 3' },
    q4: { correct_index: 3, explanation: 'คำอธิบาย 4' },
    q5: { correct_index: 0, explanation: 'คำอธิบาย 5' },
  };
  const failRes = gradeTopicQuizAnswers(key, { q1: 0, q2: 1, q3: 2, q4: 0, q5: 1 }, 4);
  assert.equal(failRes.score, 3);
  assert.equal(failRes.maxScore, 5);
  assert.equal(failRes.passed, false);
  assert.deepEqual(failRes.explanations, {});

  const passRes = gradeTopicQuizAnswers(key, { q1: 0, q2: 1, q3: 2, q4: 3, q5: 1 }, 4);
  assert.equal(passRes.score, 4);
  assert.equal(passRes.passed, true);
  assert.equal(passRes.explanations.q1, 'คำอธิบาย 1');
});

test('gradeTopicQuizAnswers does NOT coerce null, empty string, or false to index 0', () => {
  const key = {
    q1: { correct_index: 0 },
    q2: { correct_index: 0 },
    q3: { correct_index: 0 },
    q4: { correct_index: 0 },
    q5: { correct_index: 0 },
  };
  const coerced = gradeTopicQuizAnswers(
    key,
    { q1: null as unknown as number, q2: '' as unknown as number, q3: false as unknown as number },
    4
  );
  assert.equal(coerced.score, 0);
  assert.equal(coerced.passed, false);
});

test('LMS_CORS_ALLOW_HEADERS includes x-lms-token and storage path blocks traversal', () => {
  assert.ok(LMS_CORS_ALLOW_HEADERS.toLowerCase().includes('x-lms-token'));
  assert.equal(
    isSafeStudentStoragePath('12345', 'students/12345/M1_W05/550e8400-e29b-41d4-a716-446655440000.jpg'),
    true
  );
  assert.equal(isSafeStudentStoragePath('12345', 'students/12345/../99999/secret.jpg'), false);
  assert.equal(isSafeStudentStoragePath('12345', 'students/99999/M1_W05/a.jpg'), false);
});
