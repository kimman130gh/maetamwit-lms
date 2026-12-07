import test from 'node:test';
import assert from 'node:assert/strict';
import {
  buildIndicatorSummary,
  buildProgressMatrix,
  exportIndicatorSummaryCsv,
  parseIndicatorCodes,
} from '../src/lib/progressMatrix.ts';
import type {
  GradebookRow,
  LmsLesson,
  LmsLessonTopic,
  LmsSubmission,
  LmsTopicAttempt,
  LmsWorksheet,
} from '../src/types/lms.ts';

test('parseIndicatorCodes splits comma-separated Thai indicators and normalizes Office indicators', () => {
  assert.deepEqual(parseIndicatorCodes('ว 4.1 ม.1/1, ว 4.2 ม.1/3'), ['ว 4.1 ม.1/1', 'ว 4.2 ม.1/3']);
  assert.deepEqual(parseIndicatorCodes('ว 4.2 (โปรแกรมประมวลผลคำ • แผนที่ 1)'), ['ว 4.2 แผนที่ 1']);
  assert.deepEqual(parseIndicatorCodes(''), []);
});

test('buildProgressMatrix and buildIndicatorSummary compute Code.org bubbles, indicator mastery & CSV cleanly', () => {
  const lessons: LmsLesson[] = [
    {
      id: 'M1_L01',
      subject_code: 'TECH',
      grade: 'ม.1',
      unit_no: 1,
      unit_title: 'หน่วยที่ 1',
      lesson_no: 1,
      title: 'บทเรียนที่ 1',
      indicators: 'ว 4.1 ม.1/1, ว 4.2 ม.1/3',
      summary_md: '',
      cover_image_url: null,
      resources_json: [],
      pre_exam_id: 'M1_P01_PRE',
      post_exam_id: 'M1_P01_POST',
      published: true,
      published_rooms: ['ทั้งหมด'],
    },
  ];
  const topics: LmsLessonTopic[] = [
    {
      id: 'M1_L01_T1',
      lesson_id: 'M1_L01',
      topic_no: 1,
      title: 'หัวข้อ 1',
      content_md: '',
      image_url: null,
      resources_json: [],
      quiz_questions_json: [],
      pass_score: 4,
    },
    {
      id: 'M1_L01_T2',
      lesson_id: 'M1_L01',
      topic_no: 2,
      title: 'หัวข้อ 2',
      content_md: '',
      image_url: null,
      resources_json: [],
      quiz_questions_json: [],
      pass_score: 4,
    },
  ];
  const worksheets: LmsWorksheet[] = [
    {
      id: 'M1_W01',
      subject_code: 'TECH',
      grade: 'ม.1',
      lesson_id: 'M1_L01',
      title: 'ใบงาน 1',
      instructions: '',
      published: true,
      published_rooms: ['ทั้งหมด'],
      max_auto_score: 4,
      max_written_score: 6,
      max_total_score: 10,
      schema_json: [],
      rubric_json: [],
      due_at: null,
    },
  ];
  const topicAttempts: LmsTopicAttempt[] = [
    {
      id: 'att1',
      topic_id: 'M1_L01_T1',
      student_code: '03101',
      score: 5,
      max_score: 5,
      passed: true,
      attempt_count: 1,
      best_score: 5,
      passed_at: '2026-12-07T00:00:00Z',
    },
    {
      id: 'att2',
      topic_id: 'M1_L01_T2',
      student_code: '03101',
      score: 3,
      max_score: 5,
      passed: false,
      attempt_count: 1,
      best_score: 3,
      passed_at: null,
    },
  ];
  const submissions: LmsSubmission[] = [
    {
      id: 'sub1',
      worksheet_id: 'M1_W01',
      student_code: '03101',
      grade: 'ม.1',
      student_room: 'ม.1/1',
      student_name: 'ด.ช.สมชาย',
      answers_json: {},
      auto_score: 4,
      auto_breakdown_json: {},
      ai_score: 5,
      ai_rubric_json: null,
      ai_feedback: null,
      ai_graded_by: null,
      ai_graded_at: null,
      teacher_score: 5,
      teacher_feedback: null,
      final_score: 9,
      status: 'approved',
      revision_count: 0,
      is_late: false,
      submitted_at: '2026-12-07T00:00:00Z',
      approved_at: '2026-12-07T00:00:00Z',
    },
  ];
  const gradebookRows: GradebookRow[] = [
    {
      studentCode: '03101',
      seatNumber: 1,
      gender: 'male',
      fullName: 'ด.ช.สมชาย',
      room: 'ม.1/1',
      worksheetScores: { M1_W01: 9 },
      worksheetStatuses: { M1_W01: 'approved' },
      examScores: {},
      preAvgPct: 60,
      postAvgPct: 90,
      learningGainPct: 30,
      worksheetEarned: 9,
      worksheetMax: 10,
      categoryWeighted: { worksheets: 27, post_tests: 9, unit_tests: 0, midterm: 0, final: 0 },
      weightedTotal: 82,
      thaiGrade: '4',
    },
  ];
  const scores = [
    { exam_id: 'M1_P01_PRE', student_code: '03101', score: 6, max_score: 10 },
    { exam_id: 'M1_P01_POST', student_code: '03101', score: 9, max_score: 10 },
  ];

  const matrix = buildProgressMatrix({
    lessons,
    topics,
    topicAttempts,
    worksheets,
    submissions,
    scores,
    gradebookRows,
  });
  assert.equal(matrix.length, 1);
  // 5 total steps: Pre (done) + T1 (passed) + T2 (attempted) + W (approved) + Post (done) => 4/5 = 80%
  assert.equal(matrix[0].totalSteps, 5);
  assert.equal(matrix[0].completedSteps, 4);
  assert.equal(matrix[0].progressPct, 80);
  assert.equal(matrix[0].cells[0].topics[0].state, 'passed');
  assert.equal(matrix[0].cells[0].topics[1].state, 'attempted');
  assert.equal(matrix[0].cells[0].worksheet.state, 'passed');

  const summary = buildIndicatorSummary({
    lessons,
    topics,
    topicAttempts,
    worksheets,
    submissions,
    scores,
    gradebookRows,
  });
  assert.deepEqual(summary.indicatorCodes, ['ว 4.1 ม.1/1', 'ว 4.2 ม.1/3']);
  // earned = 5 + 3 + 9 + 9 = 26, max = 5 + 5 + 10 + 10 = 30 => 86.7%
  assert.equal(summary.rows[0].indicators['ว 4.1 ม.1/1'].pct, 86.7);
  assert.equal(summary.rows[0].indicators['ว 4.1 ม.1/1'].passed, true);
  assert.equal(summary.rows[0].passedCount, 2);
  assert.equal(summary.rows[0].thaiGrade, '4');

  const csv = exportIndicatorSummaryCsv(summary);
  assert.ok(csv.includes('ว 4.1 ม.1/1 (%)'));
  assert.ok(csv.includes('2/2'));
});
