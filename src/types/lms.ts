export type GradeLevel = 'ม.1' | 'ม.2' | 'ม.3' | string;

export type KpaDim = 'K' | 'P' | 'A';

export type SubmissionStatus =
  | 'draft'
  | 'pending_ai_grade'
  | 'ai_grading'
  | 'ai_graded'
  | 'approved'
  | 'revision_requested';

export interface LearningResource {
  title: string;
  url: string;
  provider: string;
  type: 'video' | 'practice' | 'article' | 'slide';
  description?: string;
}

export interface TopicQuizQuestion {
  id: string;
  question: string;
  choices: string[];
}

export interface LmsLessonTopic {
  id: string;
  lesson_id: string;
  topic_no: number;
  title: string;
  content_md: string;
  image_url: string;
  resources_json: LearningResource[];
  quiz_questions_json: TopicQuizQuestion[];
  pass_score: number;
  updated_at?: string;
}

export interface LmsTopicAttempt {
  id?: string;
  topic_id: string;
  student_code: string;
  score: number;
  max_score: number;
  passed: boolean;
  attempt_count: number;
  best_score: number;
  last_answers_json?: Record<string, number>;
  passed_at?: string | null;
  updated_at?: string;
}

export interface LmsLesson {
  id: string;
  subject_code?: string;
  grade: GradeLevel;
  unit_no: number;
  unit_title: string;
  lesson_no: number;
  title: string;
  indicators: string;
  summary_md: string;
  cover_image_url: string;
  resources_json: LearningResource[];
  slide_url: string;
  video_url: string;
  pre_exam_id: string | null;
  post_exam_id: string | null;
  published: boolean;
  published_rooms: string[];
  require_worksheet_for_post: boolean;
  updated_at?: string;
}

export type WorksheetBlockType =
  | 'section_header'
  | 'choice_single'
  | 'choice_multi'
  | 'short_text'
  | 'long_text'
  | 'table_fill'
  | 'artifact_link'
  | 'image_upload';

export interface TableColumnDef {
  key: string;
  label: string;
  readOnly?: boolean;
  placeholder?: string;
}

export interface WorksheetBlock {
  id: string;
  type: WorksheetBlockType;
  label: string;
  description?: string;
  placeholder?: string;
  required?: boolean;
  points?: number;
  grading?: 'auto' | 'auto_exact' | 'ai_rubric' | 'teacher';
  options?: string[];
  columns?: TableColumnDef[];
  presetRows?: Array<Record<string, string>>;
  minRows?: number;
}

export interface RubricItem {
  block_id: string;
  title: string;
  kpa_dim: KpaDim;
  max_score: number;
  grading_owner: 'ai' | 'teacher';
  criteria_levels: {
    excellent: string;
    good: string;
    improve: string;
  };
}

export interface AiRubricResult {
  block_id: string;
  kpa_dim: KpaDim;
  score: number;
  max_score: number;
  level: 'ดีมาก' | 'ดี' | 'ปรับปรุง';
  comment: string;
}

export interface LmsWorksheet {
  id: string;
  subject_code?: string;
  grade: GradeLevel;
  lesson_id: string | null;
  title: string;
  instructions: string;
  published: boolean;
  published_rooms: string[];
  max_auto_score: number;
  max_written_score: number;
  max_total_score: number;
  schema_json: WorksheetBlock[];
  rubric_json: RubricItem[];
  due_at: string | null;
  updated_at?: string;
}

export interface LmsSubmission {
  id: string;
  worksheet_id: string;
  student_code: string;
  grade: string;
  student_room: string;
  student_name: string;
  answers_json: Record<string, unknown>;
  auto_score: number;
  auto_breakdown_json: Record<string, { score: number; max: number; correct: boolean }>;
  ai_score: number | null;
  ai_rubric_json: AiRubricResult[] | null;
  ai_feedback: string | null;
  ai_graded_by: string | null;
  ai_graded_at: string | null;
  teacher_score: number | null;
  teacher_feedback: string | null;
  final_score: number | null;
  status: SubmissionStatus;
  revision_count: number;
  is_late: boolean;
  submitted_at: string | null;
  approved_at: string | null;
  updated_at?: string;
}

export interface AnnouncementAttachment {
  label: string;
  url: string;
  type: 'link' | 'file';
}

export interface LmsAnnouncement {
  id: string;
  subject_code?: string;
  grade: string;
  target_rooms: string[];
  title: string;
  body_md: string;
  attachments_json: AnnouncementAttachment[];
  pinned: boolean;
  published: boolean;
  created_by?: string | null;
  created_at: string;
  updated_at?: string;
}

export interface GradeCutoff {
  grade: string;
  min: number;
}

export interface GradebookWeights {
  worksheets: number;
  post_tests: number;
  unit_tests: number;
  midterm: number;
  final: number;
}

export interface LmsStudentCourse {
  student_code: string;
  subject_code: string;
  grade: string;
  student_room: string;
  student_name: string;
  enrolled_at: string;
}

export interface GradebookConfig {
  id?: string;
  subject_code?: string;
  grade: string;
  academic_year: string;
  term: string;
  weights_json: GradebookWeights;
  include_standalone_worksheets: boolean;
  grade_cutoffs_json: GradeCutoff[];
  school_name?: string;
  subject_name?: string;
  teacher_name?: string;
  head_dept_name?: string;
  academic_head_name?: string;
  director_name?: string;
}

export interface StudentRosterRow {
  id: string;
  student_id: string;
  title_prefix: string | null;
  name: string;
  classroom_id: string | null;
  grade_level: string | null;
  seat_number: number | null;
  status: string | null;
}

export type StudentGender = 'male' | 'female' | 'other';

export interface StudentProfile {
  studentCode: string;
  titlePrefix: string;
  fullName: string;
  grade: string;
  room: string;
  seatNumber: number | null;
}

export interface StudentSession {
  token: string;
  student: StudentProfile;
}

export interface ExamRef {
  id: string;
  grade?: string;
  category: string;
  order_no?: number;
  title?: string;
  approved?: boolean;
  question_count?: number;
}

export interface ScoreLite {
  exam_id: string;
  student_code: string;
  score: number;
  max_score: number;
  percentage?: number;
}

export interface GradebookRow {
  studentCode: string;
  seatNumber: number | null;
  gender: StudentGender;
  fullName: string;
  room: string;
  worksheetScores: Record<string, number | null>;
  worksheetStatuses: Record<string, SubmissionStatus | 'not_submitted'>;
  examScores: Record<string, { score: number; max: number } | null>;
  preAvgPct: number | null;
  postAvgPct: number | null;
  learningGainPct: number | null;
  worksheetEarned: number;
  worksheetMax: number;
  categoryWeighted: {
    worksheets: number;
    post_tests: number;
    unit_tests: number;
    midterm: number;
    final: number;
  };
  weightedTotal: number;
  thaiGrade: string;
}
