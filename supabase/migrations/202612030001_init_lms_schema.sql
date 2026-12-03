-- =========================================================================
-- 202612030001_init_lms_schema.sql
-- Maetamwit LMS (maetamwit-lms) — Coexists safely with onet-cbt-supabase
-- Strict 2026 Supabase Security:
--   1) Explicit REVOKE ALL + least-privilege GRANT on every lms_* table
--   2) RLS enabled on every lms_* table; teacher access verified via public.teacher_admins
--   3) lms_worksheet_keys & lms_topic_quiz_keys isolated 100% from anon
--   4) Atomic AI claim RPC (service_role only) with stale-claim recovery
-- =========================================================================

CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- 1. บทเรียนรายระดับชั้น (เชื่อมโยง Pre-Test / Post-Test เดิม + ภาพประกอบ + แหล่งเรียนรู้)
CREATE TABLE IF NOT EXISTS public.lms_lessons (
  id text PRIMARY KEY,
  grade text NOT NULL,
  unit_no integer NOT NULL DEFAULT 1,
  unit_title text NOT NULL DEFAULT '',
  lesson_no integer NOT NULL DEFAULT 1,
  title text NOT NULL,
  indicators text NOT NULL DEFAULT '',
  summary_md text NOT NULL DEFAULT '',
  cover_image_url text NOT NULL DEFAULT '',
  resources_json jsonb NOT NULL DEFAULT '[]'::jsonb,
  slide_url text NOT NULL DEFAULT '',
  video_url text NOT NULL DEFAULT '',
  pre_exam_id text REFERENCES public.exams(id) ON DELETE SET NULL,
  post_exam_id text REFERENCES public.exams(id) ON DELETE SET NULL,
  published boolean NOT NULL DEFAULT false,
  published_rooms text[] NOT NULL DEFAULT ARRAY['ทั้งหมด'],
  require_worksheet_for_post boolean NOT NULL DEFAULT false,
  updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_lms_lessons_grade ON public.lms_lessons(grade, unit_no, lesson_no);

-- 2. หัวข้อย่อยภายในแต่ละบทเรียน + โจทย์ทดสอบด่าน 5 ข้อ (ไม่มีเฉลยปน)
CREATE TABLE IF NOT EXISTS public.lms_lesson_topics (
  id text PRIMARY KEY,
  lesson_id text NOT NULL REFERENCES public.lms_lessons(id) ON DELETE CASCADE,
  topic_no integer NOT NULL DEFAULT 1,
  title text NOT NULL,
  content_md text NOT NULL DEFAULT '',
  image_url text NOT NULL DEFAULT '',
  resources_json jsonb NOT NULL DEFAULT '[]'::jsonb,
  quiz_questions_json jsonb NOT NULL DEFAULT '[]'::jsonb,
  pass_score integer NOT NULL DEFAULT 4 CHECK (pass_score >= 0),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (lesson_id, topic_no)
);
CREATE INDEX IF NOT EXISTS idx_lms_topics_lesson ON public.lms_lesson_topics(lesson_id, topic_no);

-- 3. เฉลยลับของแบบทดสอบประจำหัวข้อย่อย (Server & Teacher ONLY)
CREATE TABLE IF NOT EXISTS public.lms_topic_quiz_keys (
  topic_id text PRIMARY KEY REFERENCES public.lms_lesson_topics(id) ON DELETE CASCADE,
  answer_key_json jsonb NOT NULL DEFAULT '{}'::jsonb,
  updated_at timestamptz NOT NULL DEFAULT now()
);

-- 4. ประวัติการผ่านด่านหัวข้อย่อยของนักเรียน (ตรวจฝั่ง Server เท่านั้น)
CREATE TABLE IF NOT EXISTS public.lms_topic_attempts (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  topic_id text NOT NULL REFERENCES public.lms_lesson_topics(id) ON DELETE CASCADE,
  student_code text NOT NULL,
  score integer NOT NULL DEFAULT 0 CHECK (score >= 0),
  max_score integer NOT NULL DEFAULT 5 CHECK (max_score > 0),
  passed boolean NOT NULL DEFAULT false,
  attempt_count integer NOT NULL DEFAULT 1 CHECK (attempt_count >= 1),
  best_score integer NOT NULL DEFAULT 0 CHECK (best_score >= 0),
  last_answers_json jsonb NOT NULL DEFAULT '{}'::jsonb,
  passed_at timestamptz,
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (topic_id, student_code)
);
CREATE INDEX IF NOT EXISTS idx_lms_topic_attempts_student ON public.lms_topic_attempts(student_code, topic_id);

-- 5. ใบงานออนไลน์ไร้กระดาษ (ผูกบทเรียน หรือเป็นใบงานเสริมแยกเดี่ยวได้)
CREATE TABLE IF NOT EXISTS public.lms_worksheets (
  id text PRIMARY KEY,
  grade text NOT NULL,
  lesson_id text REFERENCES public.lms_lessons(id) ON DELETE SET NULL,
  title text NOT NULL,
  instructions text NOT NULL DEFAULT '',
  published boolean NOT NULL DEFAULT false,
  published_rooms text[] NOT NULL DEFAULT ARRAY['ทั้งหมด'],
  max_auto_score numeric(5,2) NOT NULL DEFAULT 0 CHECK (max_auto_score >= 0),
  max_written_score numeric(5,2) NOT NULL DEFAULT 10 CHECK (max_written_score >= 0),
  max_total_score numeric(5,2) NOT NULL DEFAULT 10 CHECK (max_total_score >= 0),
  schema_json jsonb NOT NULL DEFAULT '[]'::jsonb,
  rubric_json jsonb NOT NULL DEFAULT '[]'::jsonb,
  due_at timestamptz,
  updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_lms_worksheets_grade ON public.lms_worksheets(grade, lesson_id);

-- 6. เฉลยข้อปรนัยและแนวคำตอบลับสำหรับ AI ตรวจใบงาน (Server & Teacher ONLY)
CREATE TABLE IF NOT EXISTS public.lms_worksheet_keys (
  worksheet_id text PRIMARY KEY REFERENCES public.lms_worksheets(id) ON DELETE CASCADE,
  answer_key_json jsonb NOT NULL DEFAULT '{}'::jsonb,
  updated_at timestamptz NOT NULL DEFAULT now()
);

-- 7. บันทึกความคืบหน้าการเข้าศึกษาบทเรียน
CREATE TABLE IF NOT EXISTS public.lms_lesson_progress (
  student_code text NOT NULL,
  lesson_id text NOT NULL REFERENCES public.lms_lessons(id) ON DELETE CASCADE,
  studied_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (student_code, lesson_id)
);

-- 8. การส่งใบงานของนักเรียน & คิวตรวจข้อเขียน AI (Antigravity + Cyrus)
CREATE TABLE IF NOT EXISTS public.lms_submissions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  worksheet_id text NOT NULL REFERENCES public.lms_worksheets(id) ON DELETE CASCADE,
  student_code text NOT NULL,
  grade text NOT NULL,
  student_room text NOT NULL,
  student_name text NOT NULL,
  answers_json jsonb NOT NULL DEFAULT '{}'::jsonb,
  auto_score numeric(5,2) NOT NULL DEFAULT 0 CHECK (auto_score >= 0),
  auto_breakdown_json jsonb NOT NULL DEFAULT '{}'::jsonb,
  ai_score numeric(5,2) CHECK (ai_score IS NULL OR ai_score >= 0),
  ai_rubric_json jsonb,
  ai_feedback text,
  ai_graded_by text,
  ai_graded_at timestamptz,
  ai_claim_token uuid,
  ai_claimed_at timestamptz,
  teacher_score numeric(5,2) CHECK (teacher_score IS NULL OR teacher_score >= 0),
  teacher_feedback text,
  final_score numeric(5,2) CHECK (final_score IS NULL OR final_score >= 0),
  status text NOT NULL DEFAULT 'draft' CHECK (
    status IN ('draft', 'pending_ai_grade', 'ai_grading', 'ai_graded', 'approved', 'revision_requested')
  ),
  revision_count integer NOT NULL DEFAULT 0 CHECK (revision_count >= 0),
  is_late boolean NOT NULL DEFAULT false,
  submitted_at timestamptz,
  approved_at timestamptz,
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (worksheet_id, student_code)
);
CREATE INDEX IF NOT EXISTS idx_lms_submissions_queue ON public.lms_submissions(status, ai_claimed_at);
CREATE INDEX IF NOT EXISTS idx_lms_submissions_student ON public.lms_submissions(student_code, worksheet_id);
CREATE INDEX IF NOT EXISTS idx_lms_submissions_grade_room ON public.lms_submissions(grade, student_room, status);

-- 9. ประกาศและโพสต์หน้าสตรีมห้องเรียน
CREATE TABLE IF NOT EXISTS public.lms_announcements (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  grade text NOT NULL DEFAULT 'ทั้งหมด',
  target_rooms text[] NOT NULL DEFAULT ARRAY['ทั้งหมด'],
  title text NOT NULL,
  body_md text NOT NULL DEFAULT '',
  attachments_json jsonb NOT NULL DEFAULT '[]'::jsonb,
  pinned boolean NOT NULL DEFAULT false,
  published boolean NOT NULL DEFAULT true,
  created_by uuid REFERENCES auth.users(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_lms_announcements_grade ON public.lms_announcements(grade, pinned DESC, created_at DESC);

-- 10. การตั้งค่าสมุดพกคะแนนแบบผสม (น้ำหนักสัดส่วน + เกณฑ์เกรด 0-4 + หัวกระดาษ ปพ.5)
CREATE TABLE IF NOT EXISTS public.lms_gradebook_configs (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  grade text NOT NULL,
  academic_year text NOT NULL DEFAULT '2569',
  term text NOT NULL DEFAULT '1',
  weights_json jsonb NOT NULL DEFAULT '{"worksheets":30,"post_tests":10,"unit_tests":10,"midterm":20,"final":30}'::jsonb,
  include_standalone_worksheets boolean NOT NULL DEFAULT true,
  grade_cutoffs_json jsonb NOT NULL DEFAULT '[{"grade":"4","min":80},{"grade":"3.5","min":75},{"grade":"3","min":70},{"grade":"2.5","min":65},{"grade":"2","min":60},{"grade":"1.5","min":55},{"grade":"1","min":50},{"grade":"0","min":0}]'::jsonb,
  school_name text NOT NULL DEFAULT 'โรงเรียนแม่ต๋ำตาดควันวิทยาคม',
  subject_name text NOT NULL DEFAULT 'การออกแบบและเทคโนโลยี & วิทยาการคำนวณ',
  teacher_name text NOT NULL DEFAULT 'ครูผู้สอน',
  head_dept_name text NOT NULL DEFAULT '',
  academic_head_name text NOT NULL DEFAULT '',
  director_name text NOT NULL DEFAULT '',
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (grade, academic_year, term)
);

-- =========================================================================
-- ATOMIC AI QUEUE CLAIM RPC (service_role ONLY — prevents double grading)
-- =========================================================================
CREATE OR REPLACE FUNCTION public.claim_pending_lms_submission(
  p_worker_name text,
  p_grade text DEFAULT NULL,
  p_stale_minutes integer DEFAULT 10
)
RETURNS SETOF public.lms_submissions
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = public
AS $$
DECLARE
  v_id uuid;
BEGIN
  SELECT s.id
    INTO v_id
    FROM public.lms_submissions s
   WHERE (p_grade IS NULL OR s.grade = p_grade)
     AND (
       s.status = 'pending_ai_grade'
       OR (
         s.status = 'ai_grading'
         AND (
           s.ai_claimed_at IS NULL
           OR s.ai_claimed_at < now() - make_interval(mins => GREATEST(1, p_stale_minutes))
         )
       )
     )
   ORDER BY s.submitted_at ASC NULLS LAST, s.updated_at ASC
   FOR UPDATE SKIP LOCKED
   LIMIT 1;

  IF v_id IS NULL THEN
    RETURN;
  END IF;

  RETURN QUERY
  UPDATE public.lms_submissions
     SET status = 'ai_grading',
         ai_claim_token = gen_random_uuid(),
         ai_claimed_at = now(),
         ai_graded_by = COALESCE(NULLIF(btrim(p_worker_name), ''), 'worker'),
         updated_at = now()
   WHERE id = v_id
  RETURNING *;
END;
$$;

REVOKE ALL ON FUNCTION public.claim_pending_lms_submission(text, text, integer) FROM anon, authenticated, public;
GRANT EXECUTE ON FUNCTION public.claim_pending_lms_submission(text, text, integer) TO service_role;

-- =========================================================================
-- SECURITY: EXPLICIT GRANTS + ROW LEVEL SECURITY (RLS) ON EVERY lms_* TABLE
-- =========================================================================
ALTER TABLE public.lms_lessons ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.lms_lesson_topics ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.lms_topic_quiz_keys ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.lms_topic_attempts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.lms_worksheets ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.lms_worksheet_keys ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.lms_lesson_progress ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.lms_submissions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.lms_announcements ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.lms_gradebook_configs ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON
  public.lms_lessons,
  public.lms_lesson_topics,
  public.lms_topic_quiz_keys,
  public.lms_topic_attempts,
  public.lms_worksheets,
  public.lms_worksheet_keys,
  public.lms_lesson_progress,
  public.lms_submissions,
  public.lms_announcements,
  public.lms_gradebook_configs
FROM anon, authenticated, public;

GRANT ALL ON
  public.lms_lessons,
  public.lms_lesson_topics,
  public.lms_topic_quiz_keys,
  public.lms_topic_attempts,
  public.lms_worksheets,
  public.lms_worksheet_keys,
  public.lms_lesson_progress,
  public.lms_submissions,
  public.lms_announcements,
  public.lms_gradebook_configs
TO service_role;

-- Authenticated teachers verified via public.teacher_admins get full CRUD via RLS
GRANT SELECT, INSERT, UPDATE, DELETE ON
  public.lms_lessons,
  public.lms_lesson_topics,
  public.lms_topic_quiz_keys,
  public.lms_topic_attempts,
  public.lms_worksheets,
  public.lms_worksheet_keys,
  public.lms_lesson_progress,
  public.lms_submissions,
  public.lms_announcements,
  public.lms_gradebook_configs
TO authenticated;

DO $$
DECLARE
  tbl text;
BEGIN
  FOREACH tbl IN ARRAY ARRAY[
    'lms_lessons',
    'lms_lesson_topics',
    'lms_topic_quiz_keys',
    'lms_topic_attempts',
    'lms_worksheets',
    'lms_worksheet_keys',
    'lms_lesson_progress',
    'lms_submissions',
    'lms_announcements',
    'lms_gradebook_configs'
  ]
  LOOP
    EXECUTE format('DROP POLICY IF EXISTS "teacher_full_access_%s" ON public.%I;', tbl, tbl);
    EXECUTE format(
      'CREATE POLICY "teacher_full_access_%s" ON public.%I FOR ALL TO authenticated USING (EXISTS (SELECT 1 FROM public.teacher_admins WHERE user_id = (select auth.uid()))) WITH CHECK (EXISTS (SELECT 1 FROM public.teacher_admins WHERE user_id = (select auth.uid())));',
      tbl,
      tbl
    );
  END LOOP;
END;
$$;

-- =========================================================================
-- STORAGE BUCKETS:
--   1) lms-artifacts      : Student craft photos ONLY (strict 1 MB cap, image/* only)
--   2) lms-teacher-files  : Teacher announcements & handouts (5 MB cap, image/* + PDF)
-- =========================================================================
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES
  (
    'lms-artifacts',
    'lms-artifacts',
    false,
    1048576,
    ARRAY['image/jpeg', 'image/png', 'image/webp']
  ),
  (
    'lms-teacher-files',
    'lms-teacher-files',
    false,
    5242880,
    ARRAY['image/jpeg', 'image/png', 'image/webp', 'application/pdf']
  )
ON CONFLICT (id) DO UPDATE
  SET public = false,
      file_size_limit = EXCLUDED.file_size_limit,
      allowed_mime_types = EXCLUDED.allowed_mime_types;

DROP POLICY IF EXISTS "teacher_manage_lms_artifacts" ON storage.objects;
CREATE POLICY "teacher_manage_lms_artifacts"
  ON storage.objects
  FOR ALL
  TO authenticated
  USING (
    bucket_id IN ('lms-artifacts', 'lms-teacher-files')
    AND EXISTS (SELECT 1 FROM public.teacher_admins WHERE user_id = (select auth.uid()))
  )
  WITH CHECK (
    bucket_id IN ('lms-artifacts', 'lms-teacher-files')
    AND EXISTS (SELECT 1 FROM public.teacher_admins WHERE user_id = (select auth.uid()))
  );
