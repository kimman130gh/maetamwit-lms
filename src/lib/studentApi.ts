import { SUPABASE_PUBLISHABLE_KEY, SUPABASE_URL } from './supabase.ts';
import type {
  ExamRef,
  LmsAnnouncement,
  LmsLesson,
  LmsLessonTopic,
  LmsStudentCourse,
  LmsSubmission,
  LmsTopicAttempt,
  LmsWorksheet,
  ScoreLite,
  StudentSession,
} from '../types/lms.ts';

const STORAGE_KEY = 'maetamwit_lms_student_v1';

export function loadStudentSession(): StudentSession | null {
  try {
    const raw = localStorage.getItem(STORAGE_KEY);
    if (!raw) return null;
    const parsed = JSON.parse(raw) as StudentSession;
    return parsed?.token && parsed?.student?.studentCode ? parsed : null;
  } catch {
    return null;
  }
}

export function saveStudentSession(session: StudentSession): void {
  localStorage.setItem(STORAGE_KEY, JSON.stringify(session));
}

export function clearStudentSession(): void {
  localStorage.removeItem(STORAGE_KEY);
}

async function callLmsApi<T>(
  action: string,
  payload: Record<string, unknown> = {},
  token?: string
): Promise<T> {
  if (!SUPABASE_URL || !SUPABASE_PUBLISHABLE_KEY) {
    throw new Error('ยังไม่ได้ตั้งค่า VITE_SUPABASE_URL และ VITE_SUPABASE_PUBLISHABLE_KEY ใน .env.local');
  }
  const headers: Record<string, string> = {
    'Content-Type': 'application/json',
    apikey: SUPABASE_PUBLISHABLE_KEY,
    Authorization: `Bearer ${SUPABASE_PUBLISHABLE_KEY}`,
  };
  if (token) headers['x-lms-token'] = token;

  const res = await fetch(`${SUPABASE_URL}/functions/v1/lms-api`, {
    method: 'POST',
    headers,
    body: JSON.stringify({ action, ...payload }),
  });

  const data = (await res.json().catch(() => ({}))) as T & { error?: string };
  if (!res.ok) {
    if (res.status === 401 && token) {
      clearStudentSession();
    }
    throw new Error(data.error || `เกิดข้อผิดพลาดจากเซิร์ฟเวอร์ (${res.status})`);
  }
  return data;
}

export interface StudentDashboardPayload {
  announcements: LmsAnnouncement[];
  lessons: LmsLesson[];
  topics: LmsLessonTopic[];
  topicAttempts: LmsTopicAttempt[];
  worksheets: LmsWorksheet[];
  progress: Array<{ student_code: string; lesson_id: string; studied_at: string }>;
  submissions: LmsSubmission[];
  enrollments?: LmsStudentCourse[];
  exams: ExamRef[];
  scores: ScoreLite[];
}

export interface TopicQuizSubmitResponse {
  score: number;
  maxScore: number;
  passScore: number;
  passed: boolean;
  unlockedNext: boolean;
  explanations: Record<string, string>;
  attempt: LmsTopicAttempt;
}

export const studentApi = {
  login: (email: string, password: string) =>
    callLmsApi<StudentSession>('student_login', { email, password }),

  dashboard: (token: string) =>
    callLmsApi<StudentDashboardPayload>('student_dashboard', {}, token),

  enrollCourse: (token: string, subjectCode: string) =>
    callLmsApi<{ enrollment: LmsStudentCourse }>('enroll_course', { subjectCode }, token),

  markStudied: (token: string, lessonId: string) =>
    callLmsApi<{ ok: boolean }>('mark_studied', { lessonId }, token),

  submitTopicQuiz: (token: string, topicId: string, answers: Record<string, number>) =>
    callLmsApi<TopicQuizSubmitResponse>('submit_topic_quiz', { topicId, answers }, token),

  saveDraft: (token: string, worksheetId: string, answers: Record<string, unknown>) =>
    callLmsApi<{ submission: LmsSubmission }>('save_draft', { worksheetId, answers }, token),

  submitWorksheet: (token: string, worksheetId: string, answers: Record<string, unknown>) =>
    callLmsApi<{ submission: LmsSubmission; autoScore: number; maxAutoScore: number }>(
      'submit_worksheet',
      { worksheetId, answers },
      token
    ),

  createUploadUrl: (token: string, worksheetId: string, mimeType: string, fileSize: number) =>
    callLmsApi<{ storagePath: string; signedUrl: string; token: string }>(
      'create_upload_url',
      { worksheetId, mimeType, fileSize },
      token
    ),

  signReadUrl: (token: string, storagePath: string) =>
    callLmsApi<{ signedUrl: string }>('sign_read_url', { storagePath }, token),
};
