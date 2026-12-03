-- =========================================================================
-- 202612030002_add_subjects_and_enrollments.sql
-- Adds multi-subject separation (TECH, WORD, EXCEL, PPT) and student course
-- enrollment tracking (lms_student_courses) to Maetamwit LMS.
-- =========================================================================

-- 1. Add subject_code column to existing LMS content tables (defaults to 'TECH')
ALTER TABLE public.lms_lessons
  ADD COLUMN IF NOT EXISTS subject_code text NOT NULL DEFAULT 'TECH';

ALTER TABLE public.lms_worksheets
  ADD COLUMN IF NOT EXISTS subject_code text NOT NULL DEFAULT 'TECH';

ALTER TABLE public.lms_announcements
  ADD COLUMN IF NOT EXISTS subject_code text NOT NULL DEFAULT 'ALL';

ALTER TABLE public.lms_gradebook_configs
  ADD COLUMN IF NOT EXISTS subject_code text NOT NULL DEFAULT 'TECH';

-- Replace old unique constraint on lms_gradebook_configs so each subject has its own gradebook config
ALTER TABLE public.lms_gradebook_configs
  DROP CONSTRAINT IF EXISTS lms_gradebook_configs_grade_academic_year_term_key;

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint WHERE conname = 'lms_gradebook_configs_grade_subject_year_term_key'
  ) THEN
    ALTER TABLE public.lms_gradebook_configs
      ADD CONSTRAINT lms_gradebook_configs_grade_subject_year_term_key
      UNIQUE (grade, subject_code, academic_year, term);
  END IF;
END $$;

CREATE INDEX IF NOT EXISTS idx_lms_lessons_subject_grade
  ON public.lms_lessons (subject_code, grade, unit_no, lesson_no);

CREATE INDEX IF NOT EXISTS idx_lms_worksheets_subject_grade
  ON public.lms_worksheets (subject_code, grade, lesson_id);

-- 2. Student Course Enrollments table (tracks which student enrolled in which subject)
CREATE TABLE IF NOT EXISTS public.lms_student_courses (
  student_code text NOT NULL,
  subject_code text NOT NULL CHECK (subject_code IN ('TECH', 'WORD', 'EXCEL', 'PPT')),
  grade text NOT NULL,
  student_room text NOT NULL,
  student_name text NOT NULL,
  enrolled_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (student_code, subject_code)
);

CREATE INDEX IF NOT EXISTS idx_lms_student_courses_subject
  ON public.lms_student_courses (subject_code, grade, student_room);

ALTER TABLE public.lms_student_courses ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON TABLE public.lms_student_courses FROM PUBLIC, anon, authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE public.lms_student_courses TO authenticated;

DROP POLICY IF EXISTS lms_student_courses_teacher_all ON public.lms_student_courses;
CREATE POLICY lms_student_courses_teacher_all
  ON public.lms_student_courses
  FOR ALL
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.teacher_admins ta
      WHERE ta.user_id = (SELECT auth.uid())
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.teacher_admins ta
      WHERE ta.user_id = (SELECT auth.uid())
    )
  );

NOTIFY pgrst, 'reload schema';
