# Maetamwit LMS (`maetamwit-lms`) — System Design Document

**Date:** 2026-12-03  
**Project Folder:** `d:\OneDrive - maetamwit.ac.th\0หลักสูตรระดับชั้นเรียน\maetamwit-lms`  
**Shared Supabase Project:** `mpkmxhxvcoowemjfdhcu` (`KimClassroomOrg`, `ap-southeast-1`)  
**Status:** Approved by Teacher (2026-12-03) — Ready for Implementation Planning

---

## 1. Intent & The Why

The teacher currently runs classes using Google Classroom alongside a custom Supabase-backed CBT exam system (`onet-cbt-supabase` + `onet-cbt-teacher-app`). Google Classroom creates three recurring bottlenecks:
1. Repetitive manual posting and updating of lesson materials and worksheets for every class/section.
2. Paper or `.docx` worksheets that force students to download/print/re-upload files.
3. High manual grading load for open-ended written worksheet answers and manual score consolidation across Pre-test, Worksheet, and Post-test.

**Goal of `maetamwit-lms`:** Provide a modern, paperless, blended-learning web application (combining Google Classroom's simplicity with Moodle's structured Learning Path and automated gradebook) that:
- Turns existing lesson plans, slides, and 10 worksheets into structured interactive online units.
- Eliminates paper completely by rendering each worksheet as an interactive web form (fill-in-the-blank, checkboxes/choices, editable tables, artifact links/compressed photos, and AAR reflection).
- Automates objective grading instantaneously and queues written/open-ended answers for zero-cost AI rubric grading (supporting BOTH **Antigravity via Supabase MCP** and a local **Cyrus `open-cyrus` Python pull-worker**), with human-in-the-loop teacher approval.
- Automatically consolidates Pre-test, Worksheet, Post-test, Unit, Midterm, and Final scores from the existing Supabase database into a **Hybrid Gradebook** (raw score matrix + Excel/A4 export AND configurable weighted category totals + Thai `0–4` grade calculation).

---

## 2. Scope, Goals, Non-Goals & Anti-Goals

### Goals (Phase 1 — Internal School Pilot: Grade 7 / ม.1)
1. **Multi-grade ready architecture, piloted with ม.1:** Schema and UI support grades `ม.1`, `ม.2`, `ม.3` (and future Phase 2 external courses), seeded first with all **10 ม.1 lessons & 10 paperless interactive worksheets** from `d:\OneDrive - maetamwit.ac.th\0หลักสูตรระดับชั้นเรียน\ชั้นมัธยมศึกษาปีที่ 1\`.
2. **Mastery Learning Path per Lesson (1 แผน = 1 ด่านการเรียนรู้แบบแบ่งหัวข้อย่อย):**
   - Step 1: **Pre-Test** — deep-linked to existing `onet-cbt-supabase` exams (`M1_P01_PRE`–`M1_P10_PRE`) and reads the student's deduplicated best score from `public.scores` strictly for Pre→Post learning-gain tracking.
   - Step 2: **Sub-Topics & Mastery Checkpoint Quizzes (หัวข้อย่อย + แบบทดสอบผ่านด่านหัวข้อละ 5 ข้อ ผ่าน ≥ 4/5):**
     - Each lesson is divided into sequential sub-topics (`lms_lesson_topics`, e.g., 2 topics per M.1 lesson matching the 2 Active Learning activities).
     - Each topic includes curated Thai M.1 lesson content (blending existing lesson plans + official sources like IPST Project14, Code.org, Scratch, ETDA), crisp visual SVG diagrams/illustrations, and curated external learning resource links (`resources_json`).
     - At the end of each topic, the student takes a **5-question Topic Checkpoint Quiz** (brand-new curated questions stored in `lms_lesson_topics` / `lms_topic_quiz_keys`, separate from the 561-question `public.questions` CBT exam bank so Post-Test items are never leaked!).
     - **Mastery Gate (Server-Verified in Supabase):** Passing threshold defaults to **4 out of 5 (`pass_score = 4`, configurable by teacher)**. Scoring `>= 4/5` unlocks the next sub-topic (and completing the final sub-topic unlocks the Paperless Worksheet & Post-Test). Scoring `< 4/5` keeps the next topic locked and prompts the student to review the topic content again before retrying (with shuffled choices).
   - Step 3: **Paperless Interactive Worksheet (ใบงานออนไลน์ไร้กระดาษ)** — students type directly into structured fields, tables, checkboxes, reflection boxes, and optional Scratch/Code.org/Drive URLs or client-compressed image uploads. Auto-saves drafts locally (`localStorage`) and to Supabase.
   - Step 4: **Post-Test** — linked to `M1_P01_POST`–`M1_P10_POST`, unlocked after passing all topic checkpoints (and optionally submitting the worksheet) so a full lesson completes smoothly with real mastery verification.
   - Step 5: **Hybrid Auto Gradebook (สมุดพกคะแนนอัตโนมัติแบบผสม A+B):**
     - **Raw Matrix View (A):** Lists every student from the authoritative `public.students` roster (sorted by gender + student code, matching `onet-cbt-teacher-app/src/lib/scoreReport.ts`), showing `ยังไม่ส่ง` for missing work, Pre/Post gain columns, Worksheets 1–10 (plus optional standalone extra worksheets), Unit tests, Midterm, and Final.
     - **Weighted & Thai Grade View (B):** Configurable per-grade category weights (default: Formative/Worksheets + Unit Tests + Midterm = 70%, Final = 30%; Pre-Test excluded from weighted total) and standard 8-level Thai grade calculation (`0, 1, 1.5, 2, 2.5, 3, 3.5, 4` at `0/50/55/60/65/70/75/80`, editable in Teacher Settings).
     - **Export & Print:** One-click CSV/Excel download (both raw scores and weighted total + grade) and official A4 print layout (`TH SarabunPSK 16pt`) with school header, academic year/term, summary stats, and teacher/department/academic/director signature block.
3. **Teacher Zero-Repost Control Panel & Full Content Management (CMS):**
   - **Stream / Announcements Manager:** Create/edit/delete/pin announcements targeted by grade and room (`ทั้งหมด` or specific rooms), with external links or teacher-uploaded PDF/image attachments.
   - **Lesson Manager:** Pre-load all 10 M.1 lessons; create/edit/reorder/archive lessons for any grade with per-room Publish/Lock switches and optional Pre/Post exam links.
   - **Visual Paperless Worksheet Builder:** Create/edit worksheets (linked to a lesson or standalone extra worksheets) using declarative blocks, configure server-side answer keys (`lms_worksheet_keys`) and KPA rubric criteria (`rubric_json`), plus JSON Import/Export.
   - **AI Grading Review Queue:** Per-block AI rubric scores & personalized feedback; teacher can review attached Scratch links/craft photos via 1-click KPA controls, adjust scores, click **"Approve All"**, or click **"ส่งกลับแก้ไข" (`revision_requested`)**.
4. **Phase 1 Dual Zero-Cost AI Written Grading (`Antigravity` + `Cyrus`):**
   - Objective items (`choice_single`, `choice_multi`, `short_text[auto_exact]`) are graded deterministically server-side in `lms-api` immediately on submission.
   - Written items (`short_text[ai_rubric]`, `long_text`, `table_fill`, `reflection`) enter `pending_ai_grade`.
   - Both **Antigravity** (via `supabase_mcp` / `/schedule`) and **`scripts/cyrus_grader_worker.py`** (local Python pull-worker using `openjarvis.Cyrus`) claim rows atomically via status `ai_grading` + `ai_claim_token` + `ai_claimed_at` (with 10-minute stale-claim recovery) to prevent double-grading, evaluate against per-block KPA rubrics, and write `ai_score`, `ai_rubric_json`, `ai_feedback`, and `status = 'ai_graded'`.

### Non-Goals (Deferred to Later Phases)
- External public learners, self-registration, course catalog SEO, and PDF certificates (**Phase 2**).
- Full content seeding of ม.2 and ม.3 lessons/worksheets (architecture supports them; content seeding follows ม.1 pilot).
- Real-time live chat, discussion forums, or video conferencing.
- Video file hosting inside Supabase Storage (YouTube Unlisted / Google Drive links only).
- Multi-attempt submission version diff history table (single row per `(worksheet_id, student_code)` with `revision_count` in Phase 1).

### Anti-Goals (Failure Modes to Explicitly Prevent)
- **Breaking existing CBT exams or school tables:** Must NEVER alter, drop, or relax RLS on existing `exams`, `exam_secrets`, `questions`, `question_keys`, `exam_items`, `exam_sessions`, `scores`, `students`, or `teacher_admins` tables. Also NEVER modify the `onet-cbt-supabase` repo in Phase 1.
- **Client-side score tampering:** Students must NEVER write scores or submit directly via browser Supabase client; all student actions route through `lms-api` Edge Function.
- **Exposing answer keys:** Objective answer keys and written model answers reside strictly in `lms_worksheet_keys` (zero `anon` access).
- **Exhausting Supabase 1 GB Free Storage:** Student uploads are restricted strictly to client-compressed `image_upload` (WebP/JPEG, <= 300 KB, max 1280px width) and external `artifact_link` URLs. `application/pdf` uploads in `lms-artifacts` are restricted exclusively to authenticated teachers (announcements/lesson handouts).
- **Data loss during class:** Dual draft persistence (`localStorage` on every keystroke + debounced/explicit Supabase draft sync).

---

## 3. Approaches Considered

| Approach | Summary | Trade-offs | Decision |
| :--- | :--- | :--- | :--- |
| **1. Dedicated `maetamwit-lms` PWA sharing existing Supabase DB** | New React + TypeScript + Vite + Tailwind + PWA repo deployed free on GitHub Pages, adding `lms_*` tables & `lms-api` Edge Function to existing Supabase project `mpkmxhxvcoowemjfdhcu`. | Clean separation from live O-NET exam code; modern LMS UX; automatic gradebook merge with existing `students`/`exams`/`scores`/`teacher_admins`; ready for Phase 2. Separate web URL linked to exam app via deep links. | **Selected** |
| **2. Expand inside `onet-cbt-supabase` & `onet-cbt-teacher-app`** | Add LMS tabs directly into existing exam apps. | Single student URL, but risks destabilizing live exams and complicates Phase 2 expansion. | Rejected |
| **3. Standalone LMS with new Supabase project** | Separate frontend and separate Supabase project. | Extra free-tier quota, but breaks automatic sync with existing student roster and Pre/Post exam scores. | Rejected |

---

## 4. Technical Architecture & Constraints

### Stack
- **Frontend:** React 19 + TypeScript + Vite + Tailwind CSS + `lucide-react` + `vite-plugin-pwa`.
- **Routing:** Hash-based routing + `vite.config.ts` `base: './'` for zero-config GitHub Pages deployment (`/maetamwit-lms/`).
- **Backend:** Existing Supabase project `mpkmxhxvcoowemjfdhcu`:
  - PostgreSQL with strict 2026 RLS + explicit `REVOKE`/`GRANT` on every `lms_*` table.
  - Supabase Edge Function `lms-api` (student auth against `public.students`, lesson/worksheet delivery without keys, draft save, submission, server-side objective grading, signed upload URLs for student images, and student gradebook summary).
  - Supabase Storage bucket `lms-artifacts` (private bucket accessed via signed URLs; student paths allow only `image/jpeg`, `image/png`, `image/webp` <= 1 MB; teacher paths additionally allow `application/pdf` <= 5 MB).
- **Local AI Worker (Phase 1 Deliverable):** `scripts/cyrus_grader_worker.py` (Python 3.10+, `openjarvis.Cyrus`, `supabase` Python client, local `.env.worker` gitignored, supporting `--once` batch mode and `--watch` polling mode with atomic claim lock).
- **Hosting / CI:** GitHub Pages via GitHub Actions workflow (same pattern as `onet-cbt-supabase`).
- **Thai Document Typography & Print Rule (Mandatory):**
  - Printable A4 views (Approved Worksheet Portfolio sheet & Gradebook / ปพ.5 summary print view via `@media print`) MUST enforce `font-family: 'TH SarabunPSK', 'THSarabunPSK', serif` with **`16 pt`** default body/table text and `18–20 pt` bold headings.

### Identity & Authentication Model
- **Students (Authoritative Roster Lookup — No Duplicate Student Table):**
  - Login validates school email `mt00000@maetamwit.ac.th` (`00000` = 5-digit `student_code`) + password `Mtwit00000` server-side in `lms-api` (password never stored).
  - `lms-api` looks up `student_code` directly in existing `public.students` (`student_id = student_code`) to populate authoritative `title_prefix`, `name`, `room` (parsed identically to `extractRoomFromStudent`), `grade`, and `seat_number`. Students cannot spoof or edit their roster identity; any roster corrections happen in `public.students`.
  - `lms-api` returns a signed HMAC session token stored in `localStorage` for subsequent authenticated requests.
- **Teachers:**
  - Uses existing Supabase Auth (`auth.users`) verified against `public.teacher_admins` (e.g., `kimman130@maetamwit.ac.th`).

---

## 5. Paperless Interactive Worksheet Engine & Scoring Semantics

### Declarative Block Types (`lms_worksheets.schema_json`)
1. **`section_header`**: Section title (ตอนที่ 1, ตอนที่ 2, เกร็ดเสริม อจท., ตอนที่ 3 สะท้อนคิด AAR) + instructions.
2. **`choice_single`**: Single-select radio/pill options (`grading: "auto"`).
3. **`choice_multi`**: Multi-select checkboxes (`grading: "auto"`, exact or partial credit).
4. **`short_text`**: Single-line fill-in-the-blank (`grading: "auto_exact"` or `"ai_rubric"`).
5. **`long_text`**: Multi-line textarea for analysis or AAR reflection (`grading: "ai_rubric"`).
6. **`table_fill`**: Editable table grid matching `.docx` tables (read-only prompt columns + editable student text/select cells; `grading: "ai_rubric"` or `"auto"` per cell).
7. **`artifact_link`**: Validated URL field (Scratch / Code.org / Google Drive link) — **teacher-reviewed** via 1-click KPA rubric controls; AI notes attachment presence without scraping external links.
8. **`image_upload`**: Client-compressed photo upload (<= 300 KB WebP/JPEG) for physical crafts (recycled toy, LED card) — **teacher-reviewed** via 1-click KPA rubric controls; AI notes attachment presence without multimodal fetching.

### Exact Score Field Semantics (Zero Ambiguity)
- `max_auto_score`: Sum of points of all objective auto-graded blocks.
- `max_written_score`: Sum of points of all written/table/reflection/artifact rubric blocks.
- `max_total_score = max_auto_score + max_written_score`.
- **`auto_score` (`0..max_auto_score`)**: Deterministic server-side score computed immediately in `lms-api` on submission.
- **`ai_score` (`0..max_written_score`)**: Aggregate written rubric subtotal produced by Antigravity or Cyrus (sum of per-block scores in `ai_rubric_json`).
- **`teacher_score` (`0..max_written_score`)**: Teacher's approved/adjusted score for the written + artifact portion (defaults to `ai_score` on 1-click Approve; includes manual score for `artifact_link`/`image_upload` blocks).
- **`final_score`**: Official worksheet score = `LEAST(max_total_score, auto_score + COALESCE(teacher_score, ai_score, 0))`. Set immediately on submit only when `max_written_score = 0`; otherwise finalized when teacher approves.

### Per-Block KPA Rubric Contract (`rubric_json` & `ai_rubric_json`)
Aligned with the M.1 lesson plans' **KPA** framework (Knowledge `K`, Practice `P`, Attitude/AAR `A`):
- `lms_worksheets.rubric_json`: Array of `{ block_id, title, kpa_dim: 'K'|'P'|'A', max_score, criteria_levels: { excellent, good, improve }, grading_owner: 'ai'|'teacher' }`.
- `lms_submissions.ai_rubric_json`: Array of `{ block_id, kpa_dim, score, max_score, level: 'ดีมาก'|'ดี'|'ปรับปรุง', comment }`.

### Submission Lifecycle & Edit Rules
- **Statuses:** `draft` → `pending_ai_grade` → `ai_grading` (atomic claim lock) → `ai_graded` → `approved` (or `revision_requested` → student edits & resubmits → `pending_ai_grade`).
- **Auto-only shortcut:** If `max_written_score = 0`, submission transitions directly from `draft` → `approved` with `final_score = auto_score`.
- **Post-submit lock:** Once in `pending_ai_grade`, `ai_grading`, `ai_graded`, or `approved`, student edits are blocked server-side unless the teacher sets `revision_requested`.
- **Resubmission:** Overwrites `answers_json` in place on the single `(worksheet_id, student_code)` row, clears `ai_score`/`ai_rubric_json`/`ai_feedback`/`teacher_score`/`final_score`, and increments `revision_count`.
- **Soft deadline (`due_at`):** Never blocks late submission; sets `is_late = true` when `submitted_at > due_at`.
- **Live key edits:** Already-`approved` submissions stay frozen; Teacher UI offers an explicit **"คำนวณคะแนนข้อปรนัยใหม่ (เฉพาะงานที่ยังไม่อนุมัติ)"** button when `answer_key_json` changes.
- **Post-Test unlock (`require_worksheet_for_post`):** UI-only gate inside `maetamwit-lms`; unlocks immediately when submission status is `pending_ai_grade`, `ai_grading`, `ai_graded`, or `approved`.
- **Visibility to students:** Students see `auto_score` immediately upon submit; `ai_score`/`ai_feedback` remain teacher-only until teacher clicks **Approve** (preventing grade disputes before review).

---

## 6. Database Schema (`lms_*` Tables in Shared Supabase)

1. **`public.lms_lessons`**: `id text PK`, `grade text`, `unit_no int`, `unit_title text`, `lesson_no int`, `title text`, `indicators text`, `summary_md text`, `cover_image_url text DEFAULT ''`, `resources_json jsonb NOT NULL DEFAULT '[]'::jsonb` (array of `{title, url, provider, type: 'video'|'practice'|'article'|'slide', description}`), `slide_url text`, `video_url text`, `pre_exam_id text FK->exams(id)`, `post_exam_id text FK->exams(id)`, `published bool DEFAULT false`, `published_rooms text[] DEFAULT ARRAY['ทั้งหมด']`, `require_worksheet_for_post bool DEFAULT false`, `updated_at`.
2. **`public.lms_worksheets`**: `id text PK`, `grade text NOT NULL`, `lesson_id text FK->lms_lessons(id) ON DELETE SET NULL` (nullable for standalone extra worksheets), `title text`, `instructions text`, `published bool DEFAULT false`, `published_rooms text[] DEFAULT ARRAY['ทั้งหมด']`, `max_auto_score numeric(5,2)`, `max_written_score numeric(5,2)`, `max_total_score numeric(5,2)`, `schema_json jsonb`, `rubric_json jsonb`, `due_at timestamptz`, `updated_at`.
3. **`public.lms_worksheet_keys`** *(Server & Teacher ONLY)*: `worksheet_id text PK FK->lms_worksheets(id) ON DELETE CASCADE`, `answer_key_json jsonb`, `updated_at`.
4. **`public.lms_lesson_progress`**: `student_code text`, `lesson_id text FK->lms_lessons(id) ON DELETE CASCADE`, `studied_at timestamptz`, `PK (student_code, lesson_id)`.
5. **`public.lms_submissions`**:
   - `id uuid PK`, `worksheet_id text FK->lms_worksheets(id) ON DELETE CASCADE`, `student_code text NOT NULL`, `grade text NOT NULL`, `student_room text NOT NULL`, `student_name text NOT NULL`
   - `answers_json jsonb DEFAULT '{}'`, `auto_score numeric(5,2) DEFAULT 0`, `auto_breakdown_json jsonb DEFAULT '{}'`
   - `ai_score numeric(5,2)`, `ai_rubric_json jsonb`, `ai_feedback text`, `ai_graded_by text`, `ai_graded_at timestamptz`
   - `ai_claim_token uuid`, `ai_claimed_at timestamptz` (atomic claim lock for Antigravity/Cyrus)
   - `teacher_score numeric(5,2)`, `teacher_feedback text`, `final_score numeric(5,2)`
   - `status text CHECK (status IN ('draft','pending_ai_grade','ai_grading','ai_graded','approved','revision_requested'))`
   - `revision_count integer NOT NULL DEFAULT 0`, `is_late boolean NOT NULL DEFAULT false`
   - `submitted_at`, `approved_at`, `updated_at`, `UNIQUE (worksheet_id, student_code)`.
6. **`public.lms_announcements`**: `id uuid PK`, `grade text DEFAULT 'ทั้งหมด'`, `target_rooms text[] DEFAULT ARRAY['ทั้งหมด']`, `title text`, `body_md text`, `attachments_json jsonb DEFAULT '[]'`, `pinned bool DEFAULT false`, `published bool DEFAULT true`, `created_by uuid FK->auth.users(id)`, `created_at`, `updated_at`.
7. **`public.lms_gradebook_configs`**:
   - `id uuid PK`, `grade text NOT NULL`, `academic_year text NOT NULL DEFAULT '2569'`, `term text NOT NULL DEFAULT '1'`
   - `weights_json jsonb NOT NULL` (e.g. `{ "worksheets": 30, "post_tests": 10, "unit_tests": 10, "midterm": 20, "final": 30 }` — sum = 100; Pre-tests always excluded from weighted sum)
   - `include_standalone_worksheets boolean NOT NULL DEFAULT true`
   - `grade_cutoffs_json jsonb NOT NULL` (default `[{"grade":"4","min":80},{"grade":"3.5","min":75},{"grade":"3","min":70},{"grade":"2.5","min":65},{"grade":"2","min":60},{"grade":"1.5","min":55},{"grade":"1","min":50},{"grade":"0","min":0}]`)
   - `school_name text`, `subject_name text`, `teacher_name text`, `head_dept_name text`, `academic_head_name text`, `director_name text` (for A4 ปพ.5 print header/signature block)
   - `UNIQUE (grade, academic_year, term)`.
8. **`public.lms_lesson_topics`**: `id text PK` (e.g. `M1_L01_T1`, `M1_L01_T2`), `lesson_id text NOT NULL FK->lms_lessons(id) ON DELETE CASCADE`, `topic_no int NOT NULL`, `title text NOT NULL`, `content_md text NOT NULL`, `image_url text DEFAULT ''`, `resources_json jsonb NOT NULL DEFAULT '[]'::jsonb`, `quiz_questions_json jsonb NOT NULL DEFAULT '[]'::jsonb` (5 questions with choices, NO answer keys), `pass_score int NOT NULL DEFAULT 4`, `updated_at`, `UNIQUE (lesson_id, topic_no)`.
9. **`public.lms_topic_quiz_keys`** *(Server & Teacher ONLY)*: `topic_id text PK FK->lms_lesson_topics(id) ON DELETE CASCADE`, `answer_key_json jsonb NOT NULL` (map of `question_id -> { correct_index, explanation }`), `updated_at`.
10. **`public.lms_topic_attempts`**: `id uuid PK`, `topic_id text NOT NULL FK->lms_lesson_topics(id) ON DELETE CASCADE`, `student_code text NOT NULL`, `score int NOT NULL`, `max_score int NOT NULL`, `passed boolean NOT NULL`, `attempt_count int NOT NULL DEFAULT 1`, `best_score int NOT NULL DEFAULT 0`, `last_answers_json jsonb NOT NULL DEFAULT '{}'::jsonb`, `passed_at timestamptz`, `updated_at`, `UNIQUE (topic_id, student_code)`.

### Security & RLS Summary
- `REVOKE ALL` from `anon`, `authenticated`, `public` on all `lms_*` tables; `GRANT ALL` to `service_role`.
- Authenticated teachers (`EXISTS (SELECT 1 FROM public.teacher_admins WHERE user_id = (select auth.uid()))`) receive full CRUD via RLS on all `lms_*` tables.
- Students (`anon`) interact exclusively through `lms-api` Edge Function with HMAC-signed session tokens; `lms_worksheet_keys` is never exposed to students.
- Exam membership in Gradebook is discovered dynamically from `public.exams WHERE grade = $1` grouped by `category` (`Pre-test`, `Post-test`, `ท้ายหน่วย`, `กลางภาคเรียน`, `ปลายภาคเรียน`) and `order_no`, deduplicating `public.scores` by highest score per `(exam_id, student_code)`.

---

## 7. M.1 Pilot Content Mapping (10 Lessons)

All 10 lessons map 1-to-1 to `ชั้นมัธยมศึกษาปีที่ 1` files and existing `public.exams` rows (`M1_P01_PRE`–`M1_P10_PRE`, `M1_P01_POST`–`M1_P10_POST`, `M1_U01`–`M1_U05`, `M1_MIDTERM`, `M1_FINAL`):

| Lesson | Title | Pre / Post Exam IDs | Worksheet Interaction Types |
| :--- | :--- | :--- | :--- |
| `M1_L01` | นักสืบเทคโนโลยีใกล้ตัว & ฝึกนิ้วซิ่งแป้นเหย้า (MS Word) | `M1_P01_PRE` / `M1_P01_POST` | Choice + 3x3 Tech Table + Short Text + AAR |
| `M1_L02` | นักคิดเชิงนามธรรม & ผังงานหุ่นยนต์เดินตามคำสั่ง (Flowchart) | `M1_P02_PRE` / `M1_P02_POST` | Choice + 2x3 & 4x3 Flowchart Tables + Short Text + AAR |
| `M1_L03` | ผจญภัยเขาวงกต Code.org (ลำดับคำสั่งและการวนซ้ำ Loops) | `M1_P03_PRE` / `M1_P03_POST` | Choice + 2x3 Loop Table + Code.org Link + AAR |
| `M1_L04` | คู่คิด AI เพื่อนรัก & บรรณาธิการการ์ดนิทานใน MS Word | `M1_P04_PRE` / `M1_P04_POST` | Choice + Prompt/AI Evaluation Text + Drive Link/Screenshot + AAR |
| `M1_L05` | นักสำรวจปัญหา & นักสร้างสรรค์ของเล่นรีไซเคิล (กลไกอย่างง่าย) | `M1_P05_PRE` / `M1_P05_POST` | Choice + 2x3 Design Table + Craft Photo Upload + AAR |
| `M1_L06` | การ์ดไฟกระพริบ LED วิเศษ & สำรวจเซนเซอร์ IoT ใกล้ตัว | `M1_P06_PRE` / `M1_P06_POST` | Choice + 3x3 & 2x3 IoT Tables + LED Photo Upload + AAR |
| `M1_L07` | แอนิเมชันตัวแรกใน Scratch (เสกแมวเต้น & เปลี่ยนคอสตูม) | `M1_P07_PRE` / `M1_P07_POST` | Choice + Scratch URL + Short Text + AAR |
| `M1_L08` | มินิเกมคณิต-วิทย์ใน Scratch (ตัวแปร Score & ปรับปรุงผลงาน) | `M1_P08_PRE` / `M1_P08_POST` | Choice + 3x2 Scratch Table + Scratch URL + AAR |
| `M1_L09` | นักสำรวจข้อมูลปฐมภูมิ (Word) & สายลับจับภัยไซเบอร์ | `M1_P09_PRE` / `M1_P09_POST` | Choice + 3x2 Phishing Table + Safe Password Formula + AAR |
| `M1_L10` | คลินิกปรับปรุงผลงาน & เทศกาลโชว์เคสสร้างสุข (Showcase) | `M1_P10_PRE` / `M1_P10_POST` | Choice + Portfolio Summary + Gallery Walk Reflection + AAR |

---

## 8. Architect Calls & What Is Left to the Builder

### Architect Calls Settled from Builder Check (Teacher Can Override)
1. **Authoritative Roster (`public.students`):** Students authenticate against existing `public.students` (no self-typed name/room errors; Gradebook shows missing students automatically).
2. **Score Math:** `final_score = auto_score + teacher_score` (where `teacher_score` defaults to `ai_score` on Approve); unapproved worksheets stay out of final grade totals until approved.
3. **Artifact Grading & Upload Limits:** Scratch links and compressed craft photos (<= 300 KB) are graded by teacher 1-click KPA rubric controls; student uploads allow compressed images + external links only (PDF uploads reserved for teachers).
4. **Post-Test Gate:** UI-only gate inside `maetamwit-lms` (zero changes to `onet-cbt-supabase`), unlocking Post-Test immediately upon worksheet submission (`pending_ai_grade` or `approved`) so a lesson finishes in 1 period.
5. **Submission & Deadline Rules:** Soft deadline (`is_late` badge, never blocks remediation); locked after submit until teacher clicks `ส่งกลับแก้ไข`; single submission row overwritten on revision with `revision_count`; already-approved scores remain frozen when keys are edited.
6. **Student Visibility of AI Feedback:** Students see `auto_score` immediately; AI written score/feedback appears only after teacher approval.
7. **Atomic Queue Locking:** `ai_grading` claim state + 10-minute stale recovery prevents duplicate grading between Antigravity and `scripts/cyrus_grader_worker.py`.

### Explicitly Left to the Builder
- Exact Tailwind visual design system, component layout, and responsive breakpoints (must uphold `TH SarabunPSK 16pt` on `@media print` views).
- Exact HMAC signing implementation and token TTL in `lms-api`.
- Client-side canvas image compression helper implementation.
- Automated test suite (Node `--test` or Vitest) for objective auto-grading, weighted gradebook/Thai grade calculation, rubric aggregation, and atomic claim logic.
- GitHub Actions workflow YAML mirroring `onet-cbt-supabase`.
