import test from 'node:test';
import assert from 'node:assert/strict';
import {
  calculateThaiGrade,
  buildHybridGradebook,
  exportGradebookCsv,
} from '../src/lib/gradebook.ts';

const STANDARD_CUTOFFS = [
  { grade: '4', min: 80 },
  { grade: '3.5', min: 75 },
  { grade: '3', min: 70 },
  { grade: '2.5', min: 65 },
  { grade: '2', min: 60 },
  { grade: '1.5', min: 55 },
  { grade: '1', min: 50 },
  { grade: '0', min: 0 },
];

test('calculateThaiGrade handles exact Thai 8-level boundaries without NaN', () => {
  assert.equal(calculateThaiGrade(80, STANDARD_CUTOFFS), '4');
  assert.equal(calculateThaiGrade(79.99, STANDARD_CUTOFFS), '3.5');
  assert.equal(calculateThaiGrade(50, STANDARD_CUTOFFS), '1');
  assert.equal(calculateThaiGrade(49.5, STANDARD_CUTOFFS), '0');
  assert.equal(calculateThaiGrade(Number.NaN, STANDARD_CUTOFFS), '0');
});

test('buildHybridGradebook excludes Pre-Test and unapproved worksheets from weighted total and includes missing roster students', () => {
  const rows = buildHybridGradebook({
    roster: [
      {
        id: '1',
        student_id: '10001',
        title_prefix: 'เด็กชาย',
        name: 'กิตติ ทดสอบ',
        classroom_id: 'CLS_M1_1',
        grade_level: 'ม.1/1',
        seat_number: 1,
        status: 'active',
      },
      {
        id: '2',
        student_id: '10002',
        title_prefix: 'เด็กหญิง',
        name: 'มานี ทดสอบ',
        classroom_id: 'CLS_M1_1',
        grade_level: 'ม.1/1',
        seat_number: 2,
        status: 'active',
      },
    ],
    worksheets: [{ id: 'M1_W01', lesson_id: 'M1_L01', title: 'ใบงาน 1', max_total_score: 10 }],
    submissions: [
      { worksheet_id: 'M1_W01', student_code: '10001', status: 'approved', final_score: 8, auto_score: 3 },
      { worksheet_id: 'M1_W01', student_code: '10002', status: 'pending_ai_grade', final_score: null, auto_score: 3 },
    ],
    exams: [
      { id: 'M1_P01_PRE', category: 'Pre-test (ก่อนเรียน)', order_no: 101 },
      { id: 'M1_P01_POST', category: 'Post-test (หลังเรียนสุ่ม)', order_no: 102 },
      { id: 'M1_FINAL', category: 'ปลายภาคเรียน (Final)', order_no: 127 },
    ],
    scores: [
      { exam_id: 'M1_P01_PRE', student_code: '10001', score: 10, max_score: 10 },
      { exam_id: 'M1_P01_POST', student_code: '10001', score: 8, max_score: 10 },
      { exam_id: 'M1_FINAL', student_code: '10001', score: 30, max_score: 40 },
    ],
    config: {
      weights_json: { worksheets: 40, post_tests: 20, unit_tests: 0, midterm: 0, final: 40 },
      include_standalone_worksheets: true,
      grade_cutoffs_json: STANDARD_CUTOFFS,
    },
  });

  assert.equal(rows.length, 2);
  assert.equal(rows[0].studentCode, '10001');
  assert.equal(rows[0].weightedTotal, 78); // 32 + 16 + 30
  assert.equal(rows[0].thaiGrade, '3.5');
  assert.equal(rows[1].studentCode, '10002');
  assert.equal(rows[1].weightedTotal, 0);
  assert.equal(rows[1].thaiGrade, '0');
  assert.equal(rows[1].worksheetStatuses.M1_W01, 'pending_ai_grade');

  const csv = exportGradebookCsv(rows, {
    grade: 'ม.1',
    room: 'ม.1/1',
    worksheets: [{ id: 'M1_W01', title: 'ใบงาน 1', max_total_score: 10 }],
  });
  assert.ok(csv.startsWith('\uFEFF'));
  assert.ok(csv.includes('10001'));
  assert.ok(csv.includes('3.5'));
});

test('skipping an approved exam counts as 0 against category max instead of inflating to 100%', () => {
  const rows = buildHybridGradebook({
    roster: [
      {
        id: '1',
        student_id: '10001',
        title_prefix: 'เด็กชาย',
        name: 'กิตติ',
        classroom_id: 'CLS_M1_1',
        grade_level: 'ม.1/1',
        seat_number: 1,
        status: 'active',
      },
    ],
    worksheets: [],
    submissions: [],
    exams: [
      { id: 'M1_P01_POST', category: 'Post-test (หลังเรียนสุ่ม)', order_no: 102, approved: true, question_count: 10 },
      { id: 'M1_P02_POST', category: 'Post-test (หลังเรียนสุ่ม)', order_no: 104, approved: true, question_count: 10 },
    ],
    scores: [{ exam_id: 'M1_P01_POST', student_code: '10001', score: 10, max_score: 10 }],
    config: {
      weights_json: { worksheets: 0, post_tests: 100, unit_tests: 0, midterm: 0, final: 0 },
      include_standalone_worksheets: true,
      grade_cutoffs_json: STANDARD_CUTOFFS,
    },
  });
  // 10 out of (10 + 10) = 50%, NOT 100%!
  assert.equal(rows[0].postAvgPct, 50);
  assert.equal(rows[0].weightedTotal, 50);
});
