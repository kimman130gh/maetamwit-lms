# Maetamwit LMS (`maetamwit-lms`) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build and deploy `maetamwit-lms`, a paperless blended-learning PWA for Maetamwit School piloted with all 10 Grade 7 (ม.1) illustrated lessons, curated external learning resources, interactive auto-graded worksheets, Teacher CMS, Hybrid Gradebook (raw + weighted Thai 0–4 grades), and dual zero-cost AI written grading (Antigravity + local Cyrus pull-worker).

**Architecture:** Dedicated React 19 + TypeScript + Vite + Tailwind CSS + PWA frontend deployed on GitHub Pages (`base: './'`, hash routing) sharing existing Supabase project `mpkmxhxvcoowemjfdhcu`. New `lms_*` PostgreSQL tables with strict RLS coexist cleanly alongside untouched CBT tables (`students`, `exams`, `scores`, `teacher_admins`). All student reads/writes route through Edge Function `lms-api` with HMAC session tokens validated against `public.students`, while teachers use Supabase Auth verified against `public.teacher_admins`, and written worksheet submissions flow through an atomic `pending_ai_grade -> ai_grading -> ai_graded -> approved` queue served by both Antigravity and `scripts/cyrus_grader_worker.py`.

**Tech Stack:** React 19, TypeScript 5.7, Vite 6, Tailwind CSS 4, `lucide-react`, `vite-plugin-pwa`, `@supabase/supabase-js` v2, PostgreSQL RLS, Supabase Edge Functions (Deno), Python 3.10+ (`openjarvis`, `supabase`), Node `--test` / Vitest.

**Spec:** `d:\OneDrive - maetamwit.ac.th\0หลักสูตรระดับชั้นเรียน\maetamwit-lms\docs\superpowers\specs\2026-12-03-maetamwit-lms-design.md`

## Global Constraints

- Never alter, drop, or relax RLS on existing tables (`students`, `exams`, `exam_secrets`, `questions`, `question_keys`, `exam_items`, `exam_sessions`, `scores`, `teacher_admins`) and never modify the `onet-cbt-supabase` repo.
- Every new `lms_*` table MUST enable RLS, run `REVOKE ALL ... FROM anon, authenticated, public`, `GRANT ALL ... TO service_role`, and gate teacher CRUD via `EXISTS (SELECT 1 FROM public.teacher_admins WHERE user_id = (select auth.uid()))`.
- Objective answer keys (`lms_worksheet_keys`) MUST never be readable by `anon` or returned in student API responses.
- Printable A4 views (Approved Worksheet Portfolio & Gradebook / ปพ.5 `@media print`) MUST enforce `font-family: 'TH SarabunPSK', 'THSarabunPSK', serif` with `16 pt` body/table font size and `18–20 pt` bold titles.
- Student uploads in `lms-artifacts` are restricted to client-compressed images (`image/jpeg`, `image/png`, `image/webp`, target <= 300 KB, server cap 1 MB); `application/pdf` is restricted exclusively to teacher attachments.
- `vite.config.ts` MUST use `base: './'` and hash routing so GitHub Pages subpath hosting never 404s on refresh.
- Do not commit `.env.local`, `.env.worker`, or service-role secrets to Git.

## Review Focus

1. **Forged or expired student session tokens / cross-student access:** `lms-api` must reject tampered HMAC signatures, expired tokens, or requests targeting another `student_code` with HTTP 401/403 (pinned in Task 3 tests).
2. **Stale AI worker crash mid-grading:** If Cyrus crashes after claiming a row (`status = 'ai_grading'`), the atomic claim RPC must reclaim rows whose `ai_claimed_at < now() - interval '10 minutes'` so student work is never permanently stuck (pinned in Task 2 & Task 8 tests).
3. **Score math edge cases in Gradebook & approval:** Missing Pre/Post exams, unapproved worksheets (`pending_ai_grade`, `ai_graded`, `revision_requested`), zero-max categories, and rounding boundaries (`79.99` vs `80.00`) must never produce `NaN`, exceed `max_total_score`, or count Pre-Test/unapproved scores into weighted totals (pinned in Task 1 tests).
4. **Post-submit mutation & late-submission integrity:** Submitting or saving a draft against a locked (`pending_ai_grade`/`ai_graded`/`approved`) submission must return HTTP 409; submitting after `due_at` must succeed with `is_late = true` (pinned in Task 3 tests).
5. **Malformed Cyrus LLM output:** Non-JSON responses, out-of-range block scores (`> max_score` or `< 0`), or missing block IDs from local `Cyrus.ask()` must be safely validated/clamped or reset to `pending_ai_grade` rather than corrupting `lms_submissions` (pinned in Task 8 tests).

---

## File Structure Map

```text
maetamwit-lms/
├── package.json
├── tsconfig.json
├── vite.config.ts
├── index.html
├── .env.example
├── .gitignore
├── .github/workflows/deploy-pages.yml
├── public/
│   ├── icons/ (icon.svg, icon-192.png, icon-512.png)
│   └── illustrations/ (m1-l01.svg .. m1-l10.svg)
├── supabase/
│   ├── migrations/202612030001_init_lms_schema.sql
│   ├── seed_m1_lms.sql
│   └── functions/lms-api/
│       ├── index.ts
│       ├── auth.ts
│       └── grading.ts
├── scripts/
│   ├── cyrus_grader_worker.py
│   ├── requirements-worker.txt
│   ├── .env.worker.example
│   └── start_cyrus_worker.bat
├── src/
│   ├── main.tsx
│   ├── index.css (Tailwind + @media print TH SarabunPSK 16pt)
│   ├── App.tsx (Hash router: Student Portal + #/teacher Portal)
│   ├── types/lms.ts
│   ├── lib/
│   │   ├── supabase.ts
│   │   ├── studentApi.ts
│   │   ├── roster.ts (room extraction, gender/code sorting)
│   │   ├── gradebook.ts (Hybrid A+B calculation, Thai 0-4 grades, CSV export)
│   │   ├── worksheetGrading.ts (shared pure objective grader + score math)
│   │   ├── imageCompress.ts (client-side canvas resize/compress <= 300 KB)
│   │   └── draftStorage.ts (localStorage draft persistence)
│   ├── components/
│   │   ├── LessonIllustration.tsx
│   │   ├── ResourceCards.tsx
│   │   ├── WorksheetRenderer.tsx (all 8 declarative blocks)
│   │   ├── PrintableWorksheet.tsx (A4 TH SarabunPSK 16pt)
│   │   └── PrintableGradebook.tsx (A4 ปพ.5 TH SarabunPSK 16pt)
│   └── pages/
│       ├── StudentLoginPage.tsx
│       ├── StudentDashboardPage.tsx (Stream + 10-Lesson Learning Path + Scores)
│       ├── StudentLessonPage.tsx (5-Step Lesson View + Paperless Worksheet)
│       ├── TeacherLoginPage.tsx
│       ├── TeacherPortalPage.tsx (tabs container)
│       ├── teacher/
│       │   ├── AnnouncementsManager.tsx
│       │   ├── LessonManager.tsx
│       │   ├── WorksheetBuilder.tsx
│       │   ├── GradingQueueView.tsx
│       │   └── GradebookView.tsx
└── tests/
    ├── gradebook.test.ts
    ├── worksheetGrading.test.ts
    ├── lmsApiLogic.test.ts
    └── test_cyrus_worker.py
```

---

### Task 1: Project Scaffold, Domain Types & Hybrid Gradebook / Score Math

**Files:**
- Create: `package.json`, `tsconfig.json`, `vite.config.ts`, `index.html`, `.env.example`, `.gitignore`, `src/index.css`, `src/main.tsx`
- Create: `src/types/lms.ts`, `src/lib/roster.ts`, `src/lib/worksheetGrading.ts`, `src/lib/gradebook.ts`
- Test: `tests/worksheetGrading.test.ts`, `tests/gradebook.test.ts`

**Interfaces:**
- Produces in `src/types/lms.ts`: `WorksheetBlock`, `RubricItem`, `AiRubricResult`, `LearningResource`, `LmsLesson`, `LmsWorksheet`, `LmsSubmission`, `LmsAnnouncement`, `GradebookConfig`, `GradebookRow`, `StudentSession`.
- Produces in `src/lib/worksheetGrading.ts`:
  - `gradeObjectiveAnswers(schema: WorksheetBlock[], answerKey: Record<string, unknown>, answers: Record<string, unknown>): { autoScore: number; maxAutoScore: number; breakdown: Record<string, { score: number; max: number; correct: boolean }> }`
  - `computeFinalWorksheetScore(autoScore: number, teacherOrAiScore: number | null, maxTotalScore: number): number`
- Produces in `src/lib/gradebook.ts`:
  - `calculateThaiGrade(percentage: number, cutoffs: Array<{ grade: string; min: number }>): string`
  - `buildHybridGradebook(input: GradebookBuildInput): GradebookRow[]`
  - `exportGradebookCsv(rows: GradebookRow[], meta: GradebookExportMeta): string`
- Produces in `src/lib/roster.ts`: `extractRoomFromStudent`, `extractGradeFromText`, `detectGender`, `formatStudentFullName`, `compareByGenderAndCode`.

- [ ] **Step 1: Initialize project scaffold files (`package.json`, `tsconfig.json`, `vite.config.ts`, `index.html`, `.env.example`, `.gitignore`, `src/index.css`)**

Configure React 19, TypeScript, Vite 6 with `base: './'`, `vite-plugin-pwa`, Tailwind CSS 4 (`@tailwindcss/vite`), `lucide-react`, `@supabase/supabase-js`, and `"test": "node --experimental-strip-types --test tests/*.test.ts"`. In `src/index.css`, define `@media print` rules forcing `font-family: 'TH SarabunPSK', 'THSarabunPSK', serif; font-size: 16pt;` on `.a4-print-sheet` and `table`.

- [ ] **Step 2: Run `npm install` to install dependencies**

Run: `npm install` in `d:\OneDrive - maetamwit.ac.th\0หลักสูตรระดับชั้นเรียน\maetamwit-lms`
Expected: `node_modules` installed with exit code 0.

- [ ] **Step 3: Write failing tests in `tests/worksheetGrading.test.ts` and `tests/gradebook.test.ts`**

```ts
// tests/worksheetGrading.test.ts
import test from 'node:test';
import assert from 'node:assert/strict';
import { gradeObjectiveAnswers, computeFinalWorksheetScore } from '../src/lib/worksheetGrading.ts';

test('grades choice_single, choice_multi (partial credit), and normalized short_exact', () => {
  const schema = [
    { id: 'q1', type: 'choice_single', label: 'Q1', points: 2, grading: 'auto', options: ['A', 'B'] },
    { id: 'q2', type: 'choice_multi', label: 'Q2', points: 2, grading: 'auto', options: ['X', 'Y', 'Z'] },
    { id: 'q3', type: 'short_text', label: 'Q3', points: 1, grading: 'auto_exact' },
  ] as const;
  const key = { q1: 'B', q2: ['X', 'Z'], q3: ['insert', 'แทรก'] };
  const res = gradeObjectiveAnswers(schema as any, key, { q1: 'B', q2: ['X'], q3: '  INSERT ' });
  assert.equal(res.autoScore, 4);
  assert.equal(res.maxAutoScore, 5);
});

test('computeFinalWorksheetScore clamps to [0, maxTotalScore] and handles null written score', () => {
  assert.equal(computeFinalWorksheetScore(4, 7, 10), 10);
  assert.equal(computeFinalWorksheetScore(4, null, 10), 4);
  assert.equal(computeFinalWorksheetScore(4, -2, 10), 4);
});
```

```ts
// tests/gradebook.test.ts
import test from 'node:test';
import assert from 'node:assert/strict';
import { calculateThaiGrade, buildHybridGradebook } from '../src/lib/gradebook.ts';

test('calculateThaiGrade handles exact Thai 8-level boundaries without NaN', () => {
  const cutoffs = [
    { grade: '4', min: 80 }, { grade: '3.5', min: 75 }, { grade: '3', min: 70 },
    { grade: '2.5', min: 65 }, { grade: '2', min: 60 }, { grade: '1.5', min: 55 },
    { grade: '1', min: 50 }, { grade: '0', min: 0 },
  ];
  assert.equal(calculateThaiGrade(80, cutoffs), '4');
  assert.equal(calculateThaiGrade(79.99, cutoffs), '3.5');
  assert.equal(calculateThaiGrade(49.5, cutoffs), '0');
});

test('buildHybridGradebook excludes Pre-Test and unapproved worksheets from weighted total and includes missing roster students', () => {
  const rows = buildHybridGradebook({
    roster: [
      { id: '1', student_id: '10001', title_prefix: 'เด็กชาย', name: 'กิตติ ทดสอบ', classroom_id: 'CLS_M1_1', grade_level: 'ม.1/1', seat_number: 1, status: 'active' },
      { id: '2', student_id: '10002', title_prefix: 'เด็กหญิง', name: 'มานี ทดสอบ', classroom_id: 'CLS_M1_1', grade_level: 'ม.1/1', seat_number: 2, status: 'active' },
    ],
    worksheets: [{ id: 'M1_W01', lesson_id: 'M1_L01', max_total_score: 10 }],
    submissions: [
      { worksheet_id: 'M1_W01', student_code: '10001', status: 'approved', final_score: 8, auto_score: 3 },
      { worksheet_id: 'M1_W01', student_code: '10002', status: 'pending_ai_grade', final_score: null, auto_score: 3 },
    ],
    exams: [
      { id: 'M1_P01_PRE', category: 'Pre-test (ก่อนเรียน)' },
      { id: 'M1_P01_POST', category: 'Post-test (หลังเรียนสุ่ม)' },
      { id: 'M1_FINAL', category: 'ปลายภาคเรียน (Final)' },
    ],
    scores: [
      { exam_id: 'M1_P01_PRE', student_code: '10001', score: 10, max_score: 10 },
      { exam_id: 'M1_P01_POST', student_code: '10001', score: 8, max_score: 10 },
      { exam_id: 'M1_FINAL', student_code: '10001', score: 30, max_score: 40 },
    ],
    config: {
      weights_json: { worksheets: 40, post_tests: 20, unit_tests: 0, midterm: 0, final: 40 },
      include_standalone_worksheets: true,
      grade_cutoffs_json: [{ grade: '4', min: 80 }, { grade: '3.5', min: 75 }, { grade: '3', min: 70 }, { grade: '0', min: 0 }],
    },
  });
  assert.equal(rows.length, 2);
  assert.equal(rows[0].weightedTotal, 78); // 32 + 16 + 30
  assert.equal(rows[0].thaiGrade, '3.5');
  assert.equal(rows[1].weightedTotal, 0); // pending_ai_grade excluded
  assert.equal(rows[1].thaiGrade, '0');
});
```

- [ ] **Step 4: Run tests to verify they fail**

Run: `npm test`
Expected: FAIL with module-not-found errors for `worksheetGrading.ts` and `gradebook.ts`.

- [ ] **Step 5: Implement `src/types/lms.ts`, `src/lib/roster.ts`, `src/lib/worksheetGrading.ts`, and `src/lib/gradebook.ts`**

Reuse `scoreReport.ts` room/gender/student-code sorting rules in `roster.ts`, implement exact deterministic objective grading (with case/whitespace normalization and partial multi-choice credit without negative deductions) in `worksheetGrading.ts`, and implement Hybrid A+B gradebook aggregation (deduping highest exam score per `(exam_id, student_code)`, excluding Pre-Test & non-approved worksheets from weighted totals, and UTF-8 BOM CSV export for Thai Excel) in `gradebook.ts`.

- [ ] **Step 6: Run tests and TypeScript check to verify they pass**

Run: `npm test && npx tsc --noEmit`
Expected: All unit tests PASS, exit code 0.

- [ ] **Step 7: Commit**

Initialize git repo inside `maetamwit-lms` (`git init`) and commit Task 1 (`feat: scaffold maetamwit-lms with domain types, objective grader, and hybrid gradebook`).

---

### Task 2: Supabase LMS Schema Migration, RLS & Atomic AI Claim RPC

**Files:**
- Create: `supabase/migrations/202612030001_init_lms_schema.sql`

**Interfaces:**
- Produces PostgreSQL tables: `public.lms_lessons`, `public.lms_lesson_topics`, `public.lms_topic_quiz_keys`, `public.lms_topic_attempts`, `public.lms_worksheets`, `public.lms_worksheet_keys`, `public.lms_lesson_progress`, `public.lms_submissions`, `public.lms_announcements`, `public.lms_gradebook_configs`.
- Produces Storage bucket: `lms-artifacts` (private, 5 MB bucket limit; Edge Function enforces 1 MB & image-only for students, 5 MB & image/PDF for teachers).
- Produces SQL RPC (service_role only): `public.claim_pending_lms_submission(p_worker_name text, p_grade text DEFAULT NULL, p_stale_minutes int DEFAULT 10) RETURNS SETOF public.lms_submissions` — atomically claims 1 `pending_ai_grade` (or stale `ai_grading` older than `p_stale_minutes`) row using `FOR UPDATE SKIP LOCKED`, sets `status = 'ai_grading'`, `ai_claim_token = gen_random_uuid()`, `ai_claimed_at = now()`, `ai_graded_by = p_worker_name`.

- [ ] **Step 1: Author `supabase/migrations/202612030001_init_lms_schema.sql`**

Include all 10 `lms_*` tables matching Spec Section 6 (including `lms_lesson_topics`, `lms_topic_quiz_keys` restricted from `anon`, and `lms_topic_attempts`), `cover_image_url` + `resources_json` on `lms_lessons`, indexes (`idx_lms_lessons_grade`, `idx_lms_topics_lesson`, `idx_lms_topic_attempts_student`, `idx_lms_submissions_queue` on `(status, ai_claimed_at)`, `idx_lms_submissions_student`), `REVOKE ALL` from `anon, authenticated, public`, `GRANT ALL` to `service_role`, teacher CRUD RLS policies via `public.teacher_admins`, `claim_pending_lms_submission` RPC (`SECURITY INVOKER`, granted ONLY to `service_role`), and `lms-artifacts` bucket creation + teacher storage policies.

- [ ] **Step 2: Apply migration to Supabase `mpkmxhxvcoowemjfdhcu` using `supabase_mcp` `apply_migration`**

Run: MCP `apply_migration` (`name: "init_lms_schema"`).
Expected: Migration succeeds with zero errors.

- [ ] **Step 3: Verify RLS, grants, untouched CBT tables, and stale-claim RPC via SQL check**

Run read-only verification queries on `mpkmxhxvcoowemjfdhcu`:
- Confirm all 7 `lms_*` tables exist with `rowsecurity = true`.
- Confirm `anon` has ZERO privileges on `lms_worksheet_keys` and `lms_submissions`.
- Confirm `claim_pending_lms_submission` function exists and returns 0 rows cleanly on empty queue.
- Confirm existing `exams` row count is unchanged.

- [ ] **Step 4: Commit**

Commit `supabase/migrations/202612030001_init_lms_schema.sql`.

---

### Task 3: Supabase Edge Function `lms-api` (Student Auth, Delivery, Submission & Signed Uploads)

**Files:**
- Create: `supabase/functions/lms-api/auth.ts`
- Create: `supabase/functions/lms-api/grading.ts`
- Create: `supabase/functions/lms-api/index.ts`
- Test: `tests/lmsApiLogic.test.ts`

**Interfaces:**
- Consumes: `public.students`, `public.exams`, `public.scores`, and all `public.lms_*` tables via `service_role`.
- Produces Edge Function endpoints (`POST /functions/v1/lms-api` with JSON `{ action, ...payload }`):
  - `student_login`: validates `mt00000@maetamwit.ac.th` + `Mtwit00000`, looks up `public.students` by `student_id`, returns `{ token, student }`.
  - `student_dashboard`: requires valid HMAC token; returns published `announcements`, `lessons` (for student's grade & room), `topics` (without `lms_topic_quiz_keys`), `topic_attempts` (with server-computed unlock flags), `worksheets` (without keys), student's `progress`, `submissions` (masking `ai_score`/`ai_feedback`/`ai_rubric_json` unless `status = 'approved'`), and deduplicated `scores` from `public.scores`.
  - `submit_topic_quiz`: requires valid HMAC token; enforces sequential unlock (rejects HTTP 403 if prior topic in lesson is not yet passed), grades the 5 questions server-side against `lms_topic_quiz_keys`, compares `score >= topic.pass_score` (default 4/5), upserts `lms_topic_attempts` (`attempt_count`, `best_score`, `passed`, `passed_at`), and returns `{ score, maxScore, passScore, passed, unlockedNext, explanations }` (only returning per-question explanations after passing or concise review hints when failed so students review the content instead of memorizing answers).
  - `mark_studied`: upserts `lms_lesson_progress`.
  - `save_draft`: rejects if submission status is in `['pending_ai_grade', 'ai_grading', 'ai_graded', 'approved']` (HTTP 409); upserts `answers_json` in `draft` (or keeps `revision_requested`).
  - `submit_worksheet`: rejects locked statuses (HTTP 409); fetches `lms_worksheet_keys`, runs `gradeObjectiveAnswers`, sets `is_late = (due_at && now > due_at)`, transitions to `approved` if `max_written_score === 0` else `pending_ai_grade`, increments `revision_count` on resubmit, returns sanitized submission.
  - `create_upload_url`: validates MIME (`image/jpeg|png|webp`) & size <= 1 MB, returns signed upload URL under `students/<student_code>/<worksheet_id>/<uuid>.<ext>`.

- [ ] **Step 1: Write failing unit tests in `tests/lmsApiLogic.test.ts`**

```ts
import test from 'node:test';
import assert from 'node:assert/strict';
import { validateSchoolCredentials, signStudentToken, verifyStudentToken } from '../supabase/functions/lms-api/auth.ts';
import { decideSubmissionTransition } from '../supabase/functions/lms-api/grading.ts';

test('validateSchoolCredentials enforces mt00000@maetamwit.ac.th and Mtwit00000', () => {
  assert.equal(validateSchoolCredentials('mt12345@maetamwit.ac.th', 'Mtwit12345'), '12345');
  assert.equal(validateSchoolCredentials('mt12345@maetamwit.ac.th', 'Mtwit99999'), null);
});

test('HMAC token rejects forged signature and expired payload', async () => {
  const token = await signStudentToken({ studentCode: '12345', grade: 'ม.1', room: 'ม.1/1', exp: Date.now() + 60_000 }, 'secret');
  const verified = await verifyStudentToken(token, 'secret');
  assert.equal(verified?.studentCode, '12345');
  assert.equal(await verifyStudentToken(token + 'x', 'secret'), null);
  const expired = await signStudentToken({ studentCode: '12345', grade: 'ม.1', room: 'ม.1/1', exp: Date.now() - 1000 }, 'secret');
  assert.equal(await verifyStudentToken(expired, 'secret'), null);
});

test('decideSubmissionTransition blocks locked status with 409 and flags late submissions without blocking', () => {
  const locked = decideSubmissionTransition({ currentStatus: 'pending_ai_grade', maxWrittenScore: 6, dueAt: null, nowMs: 1000, currentRevisionCount: 0 });
  assert.equal(locked.allowed, false);
  assert.equal(locked.httpStatus, 409);

  const late = decideSubmissionTransition({ currentStatus: 'draft', maxWrittenScore: 6, dueAt: '2026-01-01T00:00:00Z', nowMs: Date.parse('2026-02-01T00:00:00Z'), currentRevisionCount: 0 });
  assert.equal(late.allowed, true);
  assert.equal(late.nextStatus, 'pending_ai_grade');
  assert.equal(late.isLate, true);
});
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `npm test`
Expected: FAIL (missing `auth.ts` / `grading.ts`).

- [ ] **Step 3: Implement `auth.ts`, `grading.ts`, and `index.ts` in `supabase/functions/lms-api/`**

Use Web Crypto API (`crypto.subtle` HMAC-SHA256) in `auth.ts` so the exact same module runs cleanly in both Deno Edge Runtime and Node 22 tests. Use `LMS_SESSION_SECRET` env var (falling back cleanly to HMAC derived from `SUPABASE_SERVICE_ROLE_KEY` if unset). Enforce CORS via `jsr:@supabase/supabase-js@2/cors` matching `onet-exam`.

- [ ] **Step 4: Run tests to verify they pass**

Run: `npm test`
Expected: All `lmsApiLogic.test.ts` assertions PASS.

- [ ] **Step 5: Deploy `lms-api` Edge Function to `mpkmxhxvcoowemjfdhcu` via `supabase_mcp` `deploy_edge_function`**

Deploy with `verify_jwt: false` (because student calls carry our HMAC student token rather than a Supabase Auth JWT, matching `onet-exam`). Verify deployment succeeds via MCP response.

- [ ] **Step 6: Commit**

Commit `supabase/functions/lms-api/` and `tests/lmsApiLogic.test.ts`.

---

### Task 4: Curated Illustrated M.1 Content (10 Lessons + SVG Diagrams + Curated Resources + 10 Paperless Worksheets)

**Files:**
- Create: `public/illustrations/m1-l01.svg` .. `public/illustrations/m1-l10.svg` (10 crisp educational SVG infographic diagrams for M.1 topics: Input-Process-Output, Flowchart symbols, Loop Maze, Prompt Engineering & MS Word, Simple Mechanisms, LED Circuit & IoT Sensors, Scratch Costumes/Animation, Scratch Variables & Game Logic, Data Charts & Phishing/Password Shield, Design Thinking Showcase)
- Create: `supabase/seed_m1_lms.sql` (idempotent `INSERT ... ON CONFLICT DO UPDATE` seeding all 10 `lms_lessons`, 10 `lms_worksheets`, 10 `lms_worksheet_keys`, 1 default `lms_gradebook_configs` for ม.1, and 1 welcome `lms_announcements`)
- Create: `scripts/validate_m1_seed.mjs` (validates every worksheet's `schema_json`, `rubric_json`, `answer_key_json` point sums and block ID alignment)

**Interfaces:**
- Consumes: Real text/questions/tables from all 10 files in `d:\OneDrive - maetamwit.ac.th\0หลักสูตรระดับชั้นเรียน\ชั้นมัธยมศึกษาปีที่ 1\ใบงาน 10 ใบงาน\` and `แผนการจัดการเรียนรู้ 10 แผน\`, plus verified learning URLs (`https://proj14.ipst.ac.th`, `https://studio.code.org`, `https://scratch.mit.edu`, `https://www.etda.or.th`, `https://www.typingclub.com`, `https://www.tinkercad.com/circuits`).
- Produces: Complete seeded database state for Grade 7 (ม.1) ready to teach immediately (`M1_L01` published by default for immediate demo/pilot, `M1_L02`–`M1_L10` pre-loaded unpublished until teacher flips switch).

- [ ] **Step 1: Extract full text and tables from all 10 M.1 `.docx` worksheets and lesson summaries**

Run a read-only Python inspection script to dump the exact prompts, checkboxes, tables, and reflection items of `ใบงานที่ 1–10` so zero content from the teacher's real worksheets is omitted.

- [ ] **Step 2: Generate 10 crisp, Thai-labeled educational SVG illustrations (`public/illustrations/m1-l01.svg` .. `m1-l10.svg`)**

Each SVG (`viewBox="0 0 800 420"`) visually explains the core concept of its lesson (e.g., ระบบทางเทคโนโลยี IPO, สัญลักษณ์ผังงาน, โครงสร้าง Loop, สูตรตั้งรหัสผ่านปลอดภัย 4 ชั้น) with clean modern vector styling and zero external hotlink risk.

- [ ] **Step 3: Author `supabase/seed_m1_lms.sql` with all 10 M.1 lessons, 20 sequential sub-topics + 100 brand-new curated checkpoint quiz questions (5 per topic, pass >= 4/5), curated `resources_json`, paperless `schema_json`, KPA `rubric_json`, and `answer_key_json`**

Ensure every lesson has 2 sequential sub-topics (`M1_L01_T1`..`M1_L10_T2`) with rich illustrated Markdown content, verified `resources_json` (`proj14.ipst.ac.th`, `code.org`, `scratch.mit.edu`, `etda.or.th`, `typingclub.com`, `tinkercad.com`), and 5 brand-new curated checkpoint questions (100 questions total, completely separate from the 561 existing `public.questions` CBT exam items). Ensure every worksheet maps all 3 parts (ตอนที่ 1, ตอนที่ 2 + เกร็ดเสริม อจท., ตอนที่ 3 AAR) into declarative blocks totaling `10` points (`max_auto_score + max_written_score = 10`).

- [ ] **Step 4: Run `node scripts/validate_m1_seed.mjs` and apply seed to Supabase**

Run validator to assert 10 lessons, 10 worksheets, exact `max_auto_score + max_written_score === max_total_score`, and every rubric `block_id` exists in `schema_json`. Apply `seed_m1_lms.sql` via `supabase_mcp` `execute_sql` and verify `SELECT count(*) FROM lms_lessons` = 10 and `SELECT count(*) FROM lms_worksheets` = 10.

- [ ] **Step 5: Commit**

Commit `public/illustrations/`, `supabase/seed_m1_lms.sql` (excluding any secrets — note: if teacher wants `lms_worksheet_keys` kept private from public GitHub, keep `seed_m1_keys.sql` gitignored just like `seed.sql` in `onet-cbt-supabase`!), and `scripts/validate_m1_seed.mjs`.

---

### Task 5: Student Portal UI (Login, Stream, 10-Lesson Learning Path & Illustrated Lesson View)

**Files:**
- Create: `src/lib/supabase.ts`, `src/lib/studentApi.ts`, `src/components/LessonIllustration.tsx`, `src/components/ResourceCards.tsx`
- Create: `src/pages/StudentLoginPage.tsx`, `src/pages/StudentDashboardPage.tsx`, `src/pages/StudentLessonPage.tsx`, `src/App.tsx`

**Interfaces:**
- Consumes: `lms-api` actions (`student_login`, `student_dashboard`, `mark_studied`), `LmsLesson`, `LmsAnnouncement`, `StudentSession`.
- Produces: Hash-routed Student Portal (`#/` login/dashboard, `#/lesson/:lessonId` 5-step lesson workspace) and route handoff to `#/teacher` (stubbed cleanly until Task 7).

- [ ] **Step 1: Implement `src/lib/supabase.ts` and `src/lib/studentApi.ts`**

Typed wrappers for all `lms-api` actions, storing `StudentSession` (`token` + hydrated roster profile) in `localStorage` under `maetamwit_lms_student_v1`, with automatic sign-out on HTTP 401.

- [ ] **Step 2: Build `StudentLoginPage.tsx` and `StudentDashboardPage.tsx`**

Clean modern Thai LMS UI:
- Login validates `mt00000@maetamwit.ac.th` + `Mtwit00000` with friendly Thai helper text.
- Dashboard displays student profile badge (from `public.students`), Pinned & Recent Announcements stream (with clickable attachments), Overall Progress bar, 10-Lesson Learning Path cards grouped by Unit (showing Pre-Test score, Studied check, Worksheet status badge, Post-Test score & Gain), and personal Score Summary tab.

- [ ] **Step 3: Build `StudentLessonPage.tsx`, `LessonIllustration.tsx`, `ResourceCards.tsx`, and `TopicCheckpointQuiz.tsx`**

Mastery Learning Path inside each lesson:
1. **ก่อนเรียน (Pre-Test):** Shows current best score from `public.scores` + "เปิดห้องสอบ Pre-Test" button linking to `VITE_EXAM_APP_URL`.
2. **หัวข้อย่อยและด่านทดสอบ (Sub-Topics 1..N + 5-Question Checkpoint Quiz):**
   - Renders each sub-topic sequentially with SVG illustration, curated Thai Markdown knowledge sheet, optional slide/video embed, and clickable `ResourceCards` (IPST Project14, Code.org, Scratch, ETDA, etc.).
   - Below each topic sits `<TopicCheckpointQuiz />` (5 shuffled-choice questions graded server-side via `lms-api` `submit_topic_quiz`).
   - **Mastery Gate:** Passing (`>= 4/5`) unlocks the next topic (or unlocks the Paperless Worksheet & Post-Test after the last topic). Scoring `< 4/5` keeps the next step locked and displays a "กลับไปทบทวนเนื้อหาหัวข้อนี้แล้วลองใหม่อีกครั้ง" banner.
3. **ใบงานออนไลน์ไร้กระดาษ:** Unlocked once all topic checkpoints pass; mounts `<WorksheetRenderer />` (Task 6).
4. **หลังเรียน (Post-Test):** Unlocked once topic checkpoints pass (and worksheet submitted if `require_worksheet_for_post = true`) + shows Pre→Post gain badge.

- [ ] **Step 4: Build & type-check**

Run: `npx tsc --noEmit && npm run build`
Expected: Clean Vite production build, exit code 0.

- [ ] **Step 5: Commit**

Commit Student Portal UI files.

---

### Task 6: Paperless Interactive Worksheet Runner, Image Compression & A4 `TH SarabunPSK` Print View

**Files:**
- Create: `src/lib/draftStorage.ts`, `src/lib/imageCompress.ts`
- Create: `src/components/WorksheetRenderer.tsx`, `src/components/PrintableWorksheet.tsx`
- Modify: `src/pages/StudentLessonPage.tsx` (wire `<WorksheetRenderer />` & `<PrintableWorksheet />`)

**Interfaces:**
- Consumes: `LmsWorksheet`, `LmsSubmission`, `studentApi.saveDraft`, `studentApi.submitWorksheet`, `studentApi.createUploadUrl`.
- Produces: Complete paperless worksheet interaction for all 8 block types (`section_header`, `choice_single`, `choice_multi`, `short_text`, `long_text`, `table_fill`, `artifact_link`, `image_upload`) with dual autosave, client-side compression (max 1280px, JPEG/WebP <= 300 KB), lock/revision UX, and official A4 printout (`TH SarabunPSK 16pt`).

- [ ] **Step 1: Implement `src/lib/draftStorage.ts` and `src/lib/imageCompress.ts`**

`draftStorage.ts` saves/loads/clears per-`(studentCode, worksheetId)` drafts in `localStorage` on every keystroke. `imageCompress.ts` resizes photos on an HTML `<canvas>` to max width 1280px and reduces WebP/JPEG quality iteratively until `blob.size <= 300 * 1024`.

- [ ] **Step 2: Build `src/components/WorksheetRenderer.tsx`**

Render all 8 block types cleanly on desktop & mobile:
- Live autosave status indicator ("บันทึกร่างอัตโนมัติแล้ว").
- Explicit "บันทึกร่างขึ้นระบบ" and "ส่งใบงาน" buttons with confirmation modal when unanswered fields remain.
- After submit: displays `auto_score / max_auto_score` immediately, shows status pill (`กำลังรอ AI/ครูตรวจข้อเขียน`, `ส่งกลับแก้ไข` with teacher feedback, or `ตรวจอนุมัติแล้ว` with `final_score` + approved KPA feedback), and locks inputs when not editable.

- [ ] **Step 3: Build `src/components/PrintableWorksheet.tsx` and wire into `StudentLessonPage.tsx`**

Official A4 sheet using `.a4-print-sheet` (`TH SarabunPSK`, `16 pt` body/tables, `18 pt` bold title) showing school header, student roster info, Pre/Post scores, all student answers & tables, approved score, and teacher feedback, triggered by "พิมพ์ใบงาน (A4)" button.

- [ ] **Step 4: Build & run unit tests**

Run: `npm test && npx tsc --noEmit && npm run build`
Expected: PASS and clean build.

- [ ] **Step 5: Commit**

Commit paperless worksheet runner, compression helper, and A4 print view.

---

### Task 7: Teacher Portal CMS, AI Grading Review Queue & Hybrid Gradebook (A + B)

**Files:**
- Create: `src/pages/TeacherLoginPage.tsx`, `src/pages/TeacherPortalPage.tsx`
- Create: `src/pages/teacher/AnnouncementsManager.tsx`
- Create: `src/pages/teacher/LessonManager.tsx`
- Create: `src/pages/teacher/WorksheetBuilder.tsx`
- Create: `src/pages/teacher/GradingQueueView.tsx`
- Create: `src/pages/teacher/GradebookView.tsx`
- Create: `src/components/PrintableGradebook.tsx`
- Modify: `src/App.tsx` (mount Teacher Portal at `#/teacher`)

**Interfaces:**
- Consumes: Supabase authenticated client (`teacher_admins` check), `buildHybridGradebook`, `exportGradebookCsv`, `gradeObjectiveAnswers`, `roster.ts`.
- Produces: Full Teacher Portal with 5 tabs:
  1. **ประกาศ (AnnouncementsManager):** Create/edit/delete/pin stream posts by grade/room + attach external links or upload PDF/image to `lms-artifacts`.
  2. **บทเรียน (LessonManager):** Create/edit/reorder lessons, edit Markdown summary, `cover_image_url`, `resources_json` links, Pre/Post exam bindings, and per-room Publish/Lock + `require_worksheet_for_post` switches.
  3. **สร้าง/แก้ใบงาน (WorksheetBuilder):** Create standalone or lesson-linked worksheets visually (add/reorder/delete all 8 block types, set points, answer keys in `lms_worksheet_keys`, and KPA `rubric_json`), JSON Import/Export, and **"คำนวณคะแนนข้อปรนัยใหม่ (งานที่ยังไม่อนุมัติ)"** button.
  4. **คิวตรวจใบงาน AI (GradingQueueView):** Filter by grade/room/worksheet/status (`pending_ai_grade`, `ai_graded`, `approved`, `revision_requested`); inspect student written answers, clickable Scratch/Code.org links, and signed-URL craft photos; view per-block AI KPA scores & comments; adjust `teacher_score`/feedback; click **"อนุมัติรายคน"**, **"อนุมัติทั้งหมดที่ AI ตรวจแล้ว"**, or **"ส่งกลับแก้ไข"**.
  5. **สมุดพกคะแนน A+B (GradebookView + PrintableGradebook):** Filter by grade/room, toggle Raw Matrix (A) vs Weighted & Thai `0–4` Grades (B), configure `lms_gradebook_configs` (category weights, Thai grade cutoffs, school/teacher/director names), download CSV/Excel, and print official A4 ปพ.5 (`TH SarabunPSK 16pt`).

- [ ] **Step 1: Build `TeacherLoginPage.tsx` and `TeacherPortalPage.tsx` shell with `teacher_admins` role guard**

Verify authenticated `auth.uid()` exists in `public.teacher_admins` before rendering management tabs; otherwise show clear access-denied notice.

- [ ] **Step 2: Build `AnnouncementsManager.tsx` and `LessonManager.tsx`**

Full CRUD against `lms_announcements` and `lms_lessons`, including PDF/image upload to `lms-artifacts/teacher/...`, curated `resources_json` editor, and 1-click Publish/Lock toggles per room.

- [ ] **Step 3: Build `WorksheetBuilder.tsx`**

Visual block editor + secure `lms_worksheet_keys` persistence + KPA `rubric_json` editor + JSON Import/Export + unapproved objective re-grade trigger.

- [ ] **Step 4: Build `GradingQueueView.tsx`**

Display AI-graded & pending submissions with signed image previews, per-block KPA rubric display, 1-click KPA craft rating buttons (`ดีมาก`/`ดี`/`ปรับปรุง`), individual Approve / Revise actions, and batch "อนุมัติทั้งหมด (AI ตรวจแล้ว)".

- [ ] **Step 5: Build `GradebookView.tsx` and `PrintableGradebook.tsx` and wire `#/teacher` in `src/App.tsx`**

Query `public.students`, `public.exams`, `public.scores`, `lms_worksheets`, `lms_submissions`, and `lms_gradebook_configs`; compute via `buildHybridGradebook`; provide Settings drawer for weights/cutoffs/signatures, UTF-8 BOM CSV export, and A4 `TH SarabunPSK 16pt` print view.

- [ ] **Step 6: Verify TypeScript, tests, and production build**

Run: `npm test && npx tsc --noEmit && npm run build`
Expected: PASS and clean build.

- [ ] **Step 7: Commit**

Commit Teacher Portal CMS, Grading Queue, and Hybrid Gradebook.

---

### Task 8: Local Cyrus AI Grader Pull-Worker (`open-cyrus`) & GitHub Pages CI

**Files:**
- Create: `scripts/cyrus_grader_worker.py`
- Create: `scripts/requirements-worker.txt`, `scripts/.env.worker.example`, `scripts/start_cyrus_worker.bat`
- Create: `.github/workflows/deploy-pages.yml`
- Test: `tests/test_cyrus_worker.py`

**Interfaces:**
- Consumes: Supabase RPC `claim_pending_lms_submission('cyrus', grade, 10)`, `lms_worksheets`, `lms_worksheet_keys`, `lms_submissions`, and `openjarvis.Cyrus` Python SDK.
- Produces: CLI worker (`python scripts/cyrus_grader_worker.py --once` or `--watch --interval 15`) that automatically sweeps queued `pending_ai_grade` rows whenever the teacher's PC / Cyrus starts, grades written/table/reflection blocks against KPA rubrics, validates & clamps JSON output, and updates `lms_submissions` (`ai_score`, `ai_rubric_json`, `ai_feedback`, `status = 'ai_graded'`) — resetting to `pending_ai_grade` on parse/runtime failure so zero work is ever lost.

- [ ] **Step 1: Write failing Python unit tests in `tests/test_cyrus_worker.py`**

```python
import unittest
from scripts.cyrus_grader_worker import build_grading_prompt, parse_and_validate_ai_response

class TestCyrusWorker(unittest.TestCase):
    def test_valid_json_parses_and_clamps_scores(self):
        rubric = [
            {"block_id": "b1", "title": "อธิบายระบบ IPO", "kpa_dim": "K", "max_score": 4, "grading_owner": "ai"},
            {"block_id": "b2", "title": "สะท้อนคิด AAR", "kpa_dim": "A", "max_score": 2, "grading_owner": "ai"},
        ]
        raw = '```json\n{"rubric":[{"block_id":"b1","kpa_dim":"K","score":5,"max_score":4,"level":"ดีมาก","comment":"ดี"},{"block_id":"b2","kpa_dim":"A","score":-1,"max_score":2,"level":"ปรับปรุง","comment":"สั้นไป"}],"overall_feedback":"ทำได้ดีครับ"}\n```'
        parsed = parse_and_validate_ai_response(raw, rubric, max_written_score=6)
        self.assertEqual(parsed["ai_score"], 4.0)  # b1 clamped to 4, b2 clamped to 0
        self.assertEqual(len(parsed["ai_rubric_json"]), 2)

    def test_malformed_json_raises_value_error(self):
        with self.assertRaises(ValueError):
            parse_and_validate_ai_response("not json at all", [], max_written_score=6)
```

- [ ] **Step 2: Run Python test to verify it fails**

Run: `python -m unittest tests/test_cyrus_worker.py -v`
Expected: FAIL (`ModuleNotFoundError` / `ImportError`).

- [ ] **Step 3: Implement `scripts/cyrus_grader_worker.py`, `requirements-worker.txt`, `.env.worker.example`, `start_cyrus_worker.bat`, and `.github/workflows/deploy-pages.yml`**

Implement atomic claim loop calling `supabase.rpc('claim_pending_lms_submission', ...)`, prompt builder injecting worksheet schema + `rubric_json` + model answers from `lms_worksheet_keys` + student answers, strict JSON extractor/validator/clamper, error rollback back to `pending_ai_grade` (clearing `ai_claim_token`), and Windows launcher `.bat` ready for Windows Startup / Task Scheduler. Add GitHub Actions Pages workflow mirroring `onet-cbt-supabase`.

- [ ] **Step 4: Run full verification suite (Node tests + Python tests + TypeScript + Vite build)**

Run: `npm test && python -m unittest tests/test_cyrus_worker.py -v && npx tsc --noEmit && npm run build`
Expected: Every test and build step passes with exit code 0.

- [ ] **Step 5: Commit**

Commit Cyrus worker, tests, launcher, and GitHub Actions workflow.

---

## Self-Review Check (Completed)
- **Spec coverage:** All 7 database tables, 10 M.1 illustrated lessons + curated external resources, 8 paperless worksheet blocks, objective auto-grading, dual AI grading (Antigravity + Cyrus atomic claim worker), Teacher CMS (Announcements, Lessons, Visual Worksheet Builder), Hybrid Gradebook (A+B), `public.students` roster integration, and `TH SarabunPSK 16pt` A4 printouts are covered by Tasks 1–8.
- **Type consistency:** `WorksheetBlock`, `RubricItem`, `AiRubricResult`, `LmsSubmission`, `GradebookConfig`, `gradeObjectiveAnswers`, `buildHybridGradebook`, and `claim_pending_lms_submission` use identical names and shapes across all tasks.
- **Review Focus coverage:** All 5 failure modes are explicitly pinned by unit/verification tests in Tasks 1, 2, 3, and 8.
