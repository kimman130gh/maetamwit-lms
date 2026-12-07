import type {
  GradebookRow,
  LmsLesson,
  LmsLessonTopic,
  LmsSubmission,
  LmsTopicAttempt,
  LmsWorksheet,
  ScoreLite,
} from '../types/lms.ts';
import { dedupeBestExamScores } from './gradebook.ts';

export type BubbleState = 'passed' | 'attempted' | 'pending' | 'revision' | 'todo';

export interface LessonProgressCell {
  lessonId: string;
  lessonNo: number;
  title: string;
  pre: { state: 'passed' | 'todo'; label: string };
  topics: Array<{
    topicId: string;
    topicNo: number;
    state: 'passed' | 'attempted' | 'todo';
    label: string;
  }>;
  worksheet: {
    worksheetId: string | null;
    state: BubbleState;
    label: string;
  };
  post: { state: 'passed' | 'todo'; label: string };
}

export interface StudentProgressRow {
  studentCode: string;
  room: string;
  fullName: string;
  cells: LessonProgressCell[];
  completedSteps: number;
  totalSteps: number;
  progressPct: number;
  weightedTotal: number;
  thaiGrade: string;
}

export interface IndicatorCell {
  code: string;
  earned: number;
  max: number;
  pct: number | null;
  passed: boolean;
}

export interface StudentIndicatorRow {
  studentCode: string;
  room: string;
  fullName: string;
  indicators: Record<string, IndicatorCell>;
  passedCount: number;
  totalIndicators: number;
  weightedTotal: number;
  thaiGrade: string;
}

export interface IndicatorSummaryResult {
  indicatorCodes: string[];
  rows: StudentIndicatorRow[];
}

function round1(val: number): number {
  return Math.round(val * 10) / 10;
}

/**
 * Parse Thai curriculum indicator strings into clean individual codes.
 * Examples:
 * - "ว 4.1 ม.1/1, ว 4.2 ม.1/3" -> ["ว 4.1 ม.1/1", "ว 4.2 ม.1/3"]
 * - "ว 4.2 (โปรแกรมประมวลผลคำ • แผนที่ 1)" -> ["ว 4.2 แผนที่ 1"]
 */
export function parseIndicatorCodes(raw: string | null | undefined): string[] {
  const text = (raw || '').trim();
  if (!text) return [];
  const parts = text
    .split(/[,;]+/)
    .map((s) => s.trim())
    .filter(Boolean);

  const out: string[] = [];
  for (const part of parts) {
    const officeMatch = part.match(/^(ว\s*\d+\.\d+)\s*\([^•)]*•\s*([^)]+)\)$/);
    const clean = officeMatch
      ? `${officeMatch[1].replace(/\s+/g, ' ')} ${officeMatch[2].trim()}`
      : part.replace(/\s+/g, ' ');
    if (clean && !out.includes(clean)) {
      out.push(clean);
    }
  }
  return out;
}

export function buildProgressMatrix(input: {
  lessons: LmsLesson[];
  topics: LmsLessonTopic[];
  topicAttempts: LmsTopicAttempt[];
  worksheets: LmsWorksheet[];
  submissions: LmsSubmission[];
  scores: ScoreLite[];
  gradebookRows: GradebookRow[];
}): StudentProgressRow[] {
  const sortedLessons = [...input.lessons].sort(
    (a, b) => a.unit_no - b.unit_no || a.lesson_no - b.lesson_no
  );
  const topicsByLesson = new Map<string, LmsLessonTopic[]>();
  for (const t of input.topics) {
    const arr = topicsByLesson.get(t.lesson_id) || [];
    arr.push(t);
    topicsByLesson.set(t.lesson_id, arr);
  }
  for (const arr of topicsByLesson.values()) {
    arr.sort((a, b) => a.topic_no - b.topic_no);
  }

  const wsByLesson = new Map<string, LmsWorksheet>();
  for (const w of input.worksheets) {
    if (w.lesson_id && !wsByLesson.has(w.lesson_id)) {
      wsByLesson.set(w.lesson_id, w);
    }
  }

  const attemptMap = new Map<string, LmsTopicAttempt>();
  for (const a of input.topicAttempts) {
    attemptMap.set(`${a.topic_id}|${a.student_code}`, a);
  }

  const subMap = new Map<string, LmsSubmission>();
  for (const s of input.submissions) {
    subMap.set(`${s.worksheet_id}|${s.student_code}`, s);
  }

  const bestScores = dedupeBestExamScores(input.scores);

  return input.gradebookRows.map((row) => {
    const code = row.studentCode;
    let completedSteps = 0;
    let totalSteps = 0;

    const cells: LessonProgressCell[] = sortedLessons.map((lesson) => {
      // Pre-Test
      let pre: LessonProgressCell['pre'] = { state: 'todo', label: 'Pre-Test: ยังไม่ทำ' };
      if (lesson.pre_exam_id) {
        totalSteps++;
        const s = bestScores.get(`${lesson.pre_exam_id}|${code}`);
        if (s) {
          completedSteps++;
          pre = { state: 'passed', label: `Pre-Test: ${s.score}/${s.max_score}` };
        }
      }

      // Topics (5-question checkpoints)
      const lTopics = topicsByLesson.get(lesson.id) || [];
      const topicCells = lTopics.map((t) => {
        totalSteps++;
        const att = attemptMap.get(`${t.id}|${code}`);
        if (att?.passed) {
          completedSteps++;
          return {
            topicId: t.id,
            topicNo: t.topic_no,
            state: 'passed' as const,
            label: `หัวข้อ ${t.topic_no}: ผ่าน (${att.best_score}/${att.max_score} • ${att.attempt_count} ครั้ง)`,
          };
        }
        if (att) {
          return {
            topicId: t.id,
            topicNo: t.topic_no,
            state: 'attempted' as const,
            label: `หัวข้อ ${t.topic_no}: ยังไม่ผ่าน (${att.best_score}/${att.max_score} • ${att.attempt_count} ครั้ง)`,
          };
        }
        return {
          topicId: t.id,
          topicNo: t.topic_no,
          state: 'todo' as const,
          label: `หัวข้อ ${t.topic_no}: ยังไม่ทำ`,
        };
      });

      // Worksheet
      const ws = wsByLesson.get(lesson.id) || null;
      let worksheet: LessonProgressCell['worksheet'] = {
        worksheetId: ws?.id || null,
        state: 'todo',
        label: 'ใบงาน: ยังไม่ส่ง',
      };
      if (ws) {
        totalSteps++;
        const sub = subMap.get(`${ws.id}|${code}`);
        if (sub?.status === 'approved') {
          completedSteps++;
          worksheet = {
            worksheetId: ws.id,
            state: 'passed',
            label: `ใบงาน: อนุมัติแล้ว (${sub.final_score ?? 0}/${ws.max_total_score})`,
          };
        } else if (
          sub &&
          (sub.status === 'pending_ai_grade' ||
            sub.status === 'ai_grading' ||
            sub.status === 'ai_graded')
        ) {
          completedSteps += 0.5;
          worksheet = {
            worksheetId: ws.id,
            state: 'pending',
            label: `ใบงาน: ส่งแล้ว รอครูอนุมัติ (อัตโนมัติ ${sub.auto_score}/${ws.max_auto_score})`,
          };
        } else if (sub?.status === 'revision_requested') {
          worksheet = {
            worksheetId: ws.id,
            state: 'revision',
            label: 'ใบงาน: ส่งกลับแก้ไข',
          };
        } else if (sub?.status === 'draft') {
          worksheet = {
            worksheetId: ws.id,
            state: 'attempted',
            label: 'ใบงาน: บันทึกร่างไว้แล้ว',
          };
        }
      }

      // Post-Test
      let post: LessonProgressCell['post'] = { state: 'todo', label: 'Post-Test: ยังไม่ทำ' };
      if (lesson.post_exam_id) {
        totalSteps++;
        const s = bestScores.get(`${lesson.post_exam_id}|${code}`);
        if (s) {
          completedSteps++;
          post = { state: 'passed', label: `Post-Test: ${s.score}/${s.max_score}` };
        }
      }

      return {
        lessonId: lesson.id,
        lessonNo: lesson.lesson_no,
        title: lesson.title,
        pre,
        topics: topicCells,
        worksheet,
        post,
      };
    });

    const progressPct = totalSteps > 0 ? Math.round((completedSteps / totalSteps) * 100) : 0;

    return {
      studentCode: row.studentCode,
      room: row.room,
      fullName: row.fullName,
      cells,
      completedSteps: Math.floor(completedSteps),
      totalSteps,
      progressPct,
      weightedTotal: row.weightedTotal,
      thaiGrade: row.thaiGrade,
    };
  });
}

export function buildIndicatorSummary(input: {
  lessons: LmsLesson[];
  topics: LmsLessonTopic[];
  topicAttempts: LmsTopicAttempt[];
  worksheets: LmsWorksheet[];
  submissions: LmsSubmission[];
  scores: ScoreLite[];
  gradebookRows: GradebookRow[];
}): IndicatorSummaryResult {
  const sortedLessons = [...input.lessons].sort(
    (a, b) => a.unit_no - b.unit_no || a.lesson_no - b.lesson_no
  );

  // Map indicator -> list of lessons
  const indicatorLessons = new Map<string, LmsLesson[]>();
  const indicatorCodes: string[] = [];

  for (const lesson of sortedLessons) {
    const codes = parseIndicatorCodes(lesson.indicators);
    for (const c of codes) {
      if (!indicatorLessons.has(c)) {
        indicatorLessons.set(c, []);
        indicatorCodes.push(c);
      }
      indicatorLessons.get(c)!.push(lesson);
    }
  }

  const topicsByLesson = new Map<string, LmsLessonTopic[]>();
  for (const t of input.topics) {
    const arr = topicsByLesson.get(t.lesson_id) || [];
    arr.push(t);
    topicsByLesson.set(t.lesson_id, arr);
  }

  const wsByLesson = new Map<string, LmsWorksheet[]>();
  for (const w of input.worksheets) {
    if (!w.lesson_id) continue;
    const arr = wsByLesson.get(w.lesson_id) || [];
    arr.push(w);
    wsByLesson.set(w.lesson_id, arr);
  }

  const attemptMap = new Map<string, LmsTopicAttempt>();
  for (const a of input.topicAttempts) {
    attemptMap.set(`${a.topic_id}|${a.student_code}`, a);
  }

  const subMap = new Map<string, LmsSubmission>();
  for (const s of input.submissions) {
    subMap.set(`${s.worksheet_id}|${s.student_code}`, s);
  }

  const bestScores = dedupeBestExamScores(input.scores);

  const rows: StudentIndicatorRow[] = input.gradebookRows.map((row) => {
    const code = row.studentCode;
    const indicators: Record<string, IndicatorCell> = {};
    let passedCount = 0;

    for (const ind of indicatorCodes) {
      const linkedLessons = indicatorLessons.get(ind) || [];
      let earned = 0;
      let max = 0;
      let hasAnyData = false;

      for (const lesson of linkedLessons) {
        // 1) Topic mastery quizzes
        const lTopics = topicsByLesson.get(lesson.id) || [];
        for (const t of lTopics) {
          const att = attemptMap.get(`${t.id}|${code}`);
          const tMax = Number(att?.max_score || 5);
          max += tMax;
          if (att) {
            earned += Number(att.best_score || 0);
            hasAnyData = true;
          }
        }
        // 2) Approved worksheets
        const lWs = wsByLesson.get(lesson.id) || [];
        for (const w of lWs) {
          max += Number(w.max_total_score || 10);
          const sub = subMap.get(`${w.id}|${code}`);
          if (sub?.status === 'approved' && sub.final_score != null) {
            earned += Math.min(w.max_total_score, Math.max(0, Number(sub.final_score)));
            hasAnyData = true;
          }
        }
        // 3) Post-Test CBT
        if (lesson.post_exam_id) {
          const s = bestScores.get(`${lesson.post_exam_id}|${code}`);
          if (s && s.max_score > 0) {
            max += Number(s.max_score);
            earned += Number(s.score);
            hasAnyData = true;
          }
        }
      }

      const pct = hasAnyData && max > 0 ? round1((earned / max) * 100) : null;
      const passed = pct != null && pct >= 50;
      if (passed) passedCount++;

      indicators[ind] = {
        code: ind,
        earned: round1(earned),
        max: round1(max),
        pct,
        passed,
      };
    }

    return {
      studentCode: row.studentCode,
      room: row.room,
      fullName: row.fullName,
      indicators,
      passedCount,
      totalIndicators: indicatorCodes.length,
      weightedTotal: row.weightedTotal,
      thaiGrade: row.thaiGrade,
    };
  });

  return { indicatorCodes, rows };
}

function csvCell(val: string | number | null | undefined): string {
  const str = String(val ?? '');
  if (/[",\n\r]/.test(str)) {
    return `"${str.replace(/"/g, '""')}"`;
  }
  return str;
}

export function exportIndicatorSummaryCsv(summary: IndicatorSummaryResult): string {
  const headers = [
    'เลขประจำตัว',
    'ห้อง',
    'ชื่อ-นามสกุล',
    ...summary.indicatorCodes.map((c) => `${c} (%)`),
    'ผ่านตัวชี้วัด',
    'คะแนนรวมถ่วงน้ำหนัก (100)',
    'ผลการเรียน (เกรด)',
  ];
  const lines = [headers.map(csvCell).join(',')];
  for (const r of summary.rows) {
    lines.push(
      [
        r.studentCode,
        r.room,
        r.fullName,
        ...summary.indicatorCodes.map((c) => r.indicators[c]?.pct ?? ''),
        `${r.passedCount}/${r.totalIndicators}`,
        r.weightedTotal,
        r.thaiGrade,
      ]
        .map(csvCell)
        .join(',')
    );
  }
  return `\uFEFF${lines.join('\r\n')}`;
}
