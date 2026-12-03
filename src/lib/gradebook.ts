import type {
  ExamRef,
  GradeCutoff,
  GradebookConfig,
  GradebookRow,
  ScoreLite,
  StudentRosterRow,
  SubmissionStatus,
} from '../types/lms.ts';
import {
  compareByGenderAndCode,
  detectGender,
  extractRoomFromStudent,
  formatStudentFullName,
} from './roster.ts';

export interface GradebookWorksheetRef {
  id: string;
  lesson_id: string | null;
  title: string;
  max_total_score: number;
  published?: boolean;
}

export interface GradebookSubmissionRef {
  worksheet_id: string;
  student_code: string;
  status: SubmissionStatus;
  final_score: number | null;
  auto_score: number;
}

export interface GradebookBuildInput {
  roster: StudentRosterRow[];
  worksheets: GradebookWorksheetRef[];
  submissions: GradebookSubmissionRef[];
  exams: ExamRef[];
  scores: ScoreLite[];
  config: Pick<
    GradebookConfig,
    'weights_json' | 'include_standalone_worksheets' | 'grade_cutoffs_json'
  >;
}

export interface GradebookExportMeta {
  grade: string;
  room: string;
  worksheets: Array<{ id: string; title: string; max_total_score: number }>;
}

function round2(val: number): number {
  return Math.round(val * 100) / 100;
}

export function calculateThaiGrade(percentage: number, cutoffs: GradeCutoff[]): string {
  if (!Number.isFinite(percentage)) return '0';
  const sorted = [...cutoffs].sort((a, b) => b.min - a.min);
  for (const item of sorted) {
    if (percentage >= item.min) return item.grade;
  }
  return '0';
}

function classifyExamCategory(category: string): 'pre' | 'post' | 'unit' | 'midterm' | 'final' | 'other' {
  const c = (category || '').toLowerCase();
  if (c.includes('pre-test') || c.includes('ก่อนเรียน')) return 'pre';
  if (c.includes('post-test') || c.includes('หลังเรียน')) return 'post';
  if (c.includes('ท้ายหน่วย') || c.includes('unit')) return 'unit';
  if (c.includes('กลางภาค') || c.includes('midterm')) return 'midterm';
  if (c.includes('ปลายภาค') || c.includes('final')) return 'final';
  return 'other';
}

export function dedupeBestExamScores(scores: ScoreLite[]): Map<string, ScoreLite> {
  const best = new Map<string, ScoreLite>();
  for (const row of scores) {
    const key = `${row.exam_id}|${row.student_code}`;
    const prev = best.get(key);
    if (!prev || row.score > prev.score) {
      best.set(key, row);
    }
  }
  return best;
}

export function buildHybridGradebook(input: GradebookBuildInput): GradebookRow[] {
  const activeWorksheets = input.worksheets.filter(
    (w) =>
      w.published !== false &&
      (input.config.include_standalone_worksheets || w.lesson_id !== null)
  );
  const worksheetMaxTotal = activeWorksheets.reduce(
    (sum, w) => sum + Math.max(0, Number(w.max_total_score || 0)),
    0
  );

  const subMap = new Map<string, GradebookSubmissionRef>();
  for (const sub of input.submissions) {
    subMap.set(`${sub.worksheet_id}|${sub.student_code}`, sub);
  }

  const bestScores = dedupeBestExamScores(input.scores);
  const examsByBucket: Record<'pre' | 'post' | 'unit' | 'midterm' | 'final', ExamRef[]> = {
    pre: [],
    post: [],
    unit: [],
    midterm: [],
    final: [],
  };
  for (const exam of input.exams) {
    const bucket = classifyExamCategory(exam.category);
    if (bucket !== 'other') examsByBucket[bucket].push(exam);
  }

  const weights = input.config.weights_json;

  const rows: GradebookRow[] = input.roster.map((student) => {
    const code = student.student_id;
    const room = extractRoomFromStudent(student);
    const fullName = formatStudentFullName(student.title_prefix, student.name);
    const gender = detectGender(student.title_prefix, student.name);

    const worksheetScores: Record<string, number | null> = {};
    const worksheetStatuses: Record<string, SubmissionStatus | 'not_submitted'> = {};
    let worksheetEarned = 0;

    for (const ws of activeWorksheets) {
      const sub = subMap.get(`${ws.id}|${code}`);
      if (!sub) {
        worksheetScores[ws.id] = null;
        worksheetStatuses[ws.id] = 'not_submitted';
      } else {
        worksheetStatuses[ws.id] = sub.status;
        if (sub.status === 'approved' && sub.final_score != null) {
          const val = Math.min(ws.max_total_score, Math.max(0, Number(sub.final_score)));
          worksheetScores[ws.id] = val;
          worksheetEarned += val;
        } else {
          worksheetScores[ws.id] = null;
        }
      }
    }

    const examScores: Record<string, { score: number; max: number } | null> = {};
    for (const exam of input.exams) {
      const s = bestScores.get(`${exam.id}|${code}`);
      examScores[exam.id] = s ? { score: Number(s.score), max: Number(s.max_score) } : null;
    }

    const bucketPct = (bucket: 'pre' | 'post' | 'unit' | 'midterm' | 'final'): number | null => {
      const list = examsByBucket[bucket];
      if (list.length === 0) return null;
      let earned = 0;
      let max = 0;
      let hasAny = false;
      for (const ex of list) {
        const s = bestScores.get(`${ex.id}|${code}`);
        if (s && s.max_score > 0) {
          earned += Number(s.score);
          max += Number(s.max_score);
          hasAny = true;
        } else if (bucket !== 'pre' && ex.approved === true) {
          // Skipped approved exam counts as 0 against its expected max score (no 100% inflation)
          max += Number(ex.question_count ?? 10);
        }
      }
      if (!hasAny || max <= 0) return null;
      return round2((earned / max) * 100);
    };

    const preAvgPct = bucketPct('pre');
    const postAvgPct = bucketPct('post');
    const learningGainPct =
      preAvgPct != null && postAvgPct != null ? round2(postAvgPct - preAvgPct) : null;

    const calcWeighted = (earnedPct: number | null, weight: number): number => {
      if (!weight || earnedPct == null) return 0;
      return round2((earnedPct / 100) * weight);
    };

    const wsPct = worksheetMaxTotal > 0 ? (worksheetEarned / worksheetMaxTotal) * 100 : 0;
    const categoryWeighted = {
      worksheets: round2((wsPct / 100) * (weights.worksheets || 0)),
      post_tests: calcWeighted(postAvgPct, weights.post_tests || 0),
      unit_tests: calcWeighted(bucketPct('unit'), weights.unit_tests || 0),
      midterm: calcWeighted(bucketPct('midterm'), weights.midterm || 0),
      final: calcWeighted(bucketPct('final'), weights.final || 0),
    };

    const weightedTotal = round2(
      categoryWeighted.worksheets +
        categoryWeighted.post_tests +
        categoryWeighted.unit_tests +
        categoryWeighted.midterm +
        categoryWeighted.final
    );

    return {
      studentCode: code,
      seatNumber: student.seat_number,
      gender,
      fullName,
      room,
      worksheetScores,
      worksheetStatuses,
      examScores,
      preAvgPct,
      postAvgPct,
      learningGainPct,
      worksheetEarned: round2(worksheetEarned),
      worksheetMax: round2(worksheetMaxTotal),
      categoryWeighted,
      weightedTotal,
      thaiGrade: calculateThaiGrade(weightedTotal, input.config.grade_cutoffs_json),
    };
  });

  rows.sort((a, b) => compareByGenderAndCode(a, b, true));
  return rows;
}

function csvCell(val: string | number | null | undefined): string {
  const str = String(val ?? '');
  if (/[",\n\r]/.test(str)) {
    return `"${str.replace(/"/g, '""')}"`;
  }
  return str;
}

export function exportGradebookCsv(rows: GradebookRow[], meta: GradebookExportMeta): string {
  const headers = [
    'เลขประจำตัว',
    'ห้อง',
    'ชื่อ-นามสกุล',
    ...meta.worksheets.map((w) => `${w.title} (${w.max_total_score})`),
    'รวมใบงาน',
    'Pre-Test (%)',
    'Post-Test (%)',
    'พัฒนาการ (%)',
    'คะแนนรวมถ่วงน้ำหนัก (100)',
    'ผลการเรียน (เกรด)',
  ];

  const lines = [headers.map(csvCell).join(',')];
  for (const r of rows) {
    const wsCols = meta.worksheets.map((w) =>
      r.worksheetScores[w.id] != null ? r.worksheetScores[w.id] : ''
    );
    lines.push(
      [
        r.studentCode,
        r.room,
        r.fullName,
        ...wsCols,
        r.worksheetEarned,
        r.preAvgPct ?? '',
        r.postAvgPct ?? '',
        r.learningGainPct ?? '',
        r.weightedTotal,
        r.thaiGrade,
      ]
        .map(csvCell)
        .join(',')
    );
  }
  return `\uFEFF${lines.join('\r\n')}`;
}
