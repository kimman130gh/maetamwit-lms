import { createClient } from 'npm:@supabase/supabase-js@2';
import { corsHeaders } from 'jsr:@supabase/supabase-js@2/cors';
import {
  gradeWrittenWithAvailableAi,
  type SchemaBlockLite,
} from './aiGrader.ts';
import {
  signStudentToken,
  validateSchoolCredentials,
  verifyStudentToken,
  type StudentTokenPayload,
} from './auth.ts';
import {
  decideSubmissionTransition,
  gradeObjectiveBlocks,
  gradeTopicQuizAnswers,
  isSafeStudentStoragePath,
  isSubmissionEditable,
  LMS_CORS_ALLOW_HEADERS,
  type SubmissionStatus,
  type TopicQuizKeyEntry,
  type WorksheetBlockLite,
} from './grading.ts';

const ALLOWED_IMAGE_MIME: Record<string, string> = {
  'image/jpeg': 'jpg',
  'image/png': 'png',
  'image/webp': 'webp',
};

const MAX_STUDENT_UPLOAD_BYTES = 1024 * 1024; // 1 MB server cap
const SESSION_TTL_MS = 1000 * 60 * 60 * 12; // 12 hours

const lmsCorsHeaders = {
  ...corsHeaders,
  'Access-Control-Allow-Headers': LMS_CORS_ALLOW_HEADERS,
};

function jsonResponse(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...lmsCorsHeaders, 'Content-Type': 'application/json; charset=utf-8' },
  });
}

function extractRoom(gradeLevel: string | null, classroomId: string | null): string {
  const gl = (gradeLevel || '').trim();
  const mThai = gl.match(/มัธยมศึกษาปีที่\s*([1-6])\s*\/\s*(\d+)/);
  if (mThai) return `ม.${mThai[1]}/${mThai[2]}`;
  const mShort = gl.match(/ม\.\s*([1-6])\s*\/\s*(\d+)/);
  if (mShort) return `ม.${mShort[1]}/${mShort[2]}`;
  const cid = (classroomId || '').trim();
  const mCls = cid.match(/CLS_M([1-6])_(\d+)/i);
  if (mCls) return `ม.${mCls[1]}/${mCls[2]}`;
  return gl || cid || 'ม.1/1';
}

function extractGrade(room: string): string {
  const m = room.match(/ม\.\s*([1-6])/);
  return m ? `ม.${m[1]}` : 'ม.1';
}

function matchesGradeFilter(itemGrade: string | null | undefined, studentGrade: string): boolean {
  const g = (itemGrade || '').trim();
  return g === studentGrade || g === 'ทุกระดับ' || g === 'ทั้งหมด';
}

function matchesRoomFilter(allowedRooms: string[] | null | undefined, studentRoom: string): boolean {
  if (!allowedRooms || allowedRooms.length === 0) return true;
  return allowedRooms.includes('ทั้งหมด') || allowedRooms.includes(studentRoom);
}

function sanitizeSubmissionForStudent(sub: Record<string, unknown>) {
  if (sub.status === 'approved') return sub;
  return {
    ...sub,
    ai_score: null,
    ai_rubric_json: null,
    ai_feedback: null,
    teacher_score: null,
    ai_claim_token: null,
  };
}

Deno.serve(async (req: Request) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: lmsCorsHeaders });
  }
  if (req.method !== 'POST') {
    return jsonResponse({ error: 'Method not allowed' }, 405);
  }

  const supabaseUrl = Deno.env.get('SUPABASE_URL') ?? '';
  const serviceKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '';
  const sessionSecret = Deno.env.get('LMS_SESSION_SECRET') || serviceKey;
  if (!supabaseUrl || !serviceKey) {
    return jsonResponse({ error: 'Server misconfigured' }, 500);
  }

  const db = createClient(supabaseUrl, serviceKey, {
    auth: { persistSession: false, autoRefreshToken: false },
  });

  let body: Record<string, unknown>;
  try {
    body = (await req.json()) as Record<string, unknown>;
  } catch {
    return jsonResponse({ error: 'Invalid JSON payload' }, 400);
  }

  const action = String(body.action || '');

  // 1. Student login (authoritative lookup against public.students)
  if (action === 'student_login') {
    const email = String(body.email || '');
    const password = String(body.password || '');
    const studentCode = validateSchoolCredentials(email, password);
    if (!studentCode) {
      return jsonResponse(
        { error: 'อีเมลหรือรหัสผ่านไม่ถูกต้อง (ใช้อีเมล mt00000@maetamwit.ac.th และรหัส Mtwit00000)' },
        401
      );
    }

    const { data: rosterRow, error: rosterErr } = await db
      .from('students')
      .select('student_id, title_prefix, name, classroom_id, grade_level, seat_number, status')
      .eq('student_id', studentCode)
      .maybeSingle();

    if (rosterErr || !rosterRow) {
      return jsonResponse(
        { error: `ไม่พบเลขประจำตัว ${studentCode} ในทะเบียนนักเรียนของโรงเรียน กรุณาติดต่อครูผู้สอน` },
        401
      );
    }

    const room = extractRoom(rosterRow.grade_level, rosterRow.classroom_id);
    const grade = extractGrade(room);
    const titlePrefix = (rosterRow.title_prefix || '').trim();
    const rawName = (rosterRow.name || '').trim();
    const fullName =
      titlePrefix && !rawName.startsWith(titlePrefix) ? `${titlePrefix}${rawName}` : rawName;

    const token = await signStudentToken(
      { studentCode, grade, room, exp: Date.now() + SESSION_TTL_MS },
      sessionSecret
    );

    return jsonResponse({
      token,
      student: {
        studentCode,
        titlePrefix,
        fullName,
        grade,
        room,
        seatNumber: rosterRow.seat_number ?? null,
      },
    });
  }

  // 1.5. Teacher-triggered AI grading for a submitted worksheet (requires valid Teacher Supabase Auth JWT)
  if (action === 'teacher_ai_grade') {
    const authHdr = req.headers.get('authorization') || '';
    const jwt = authHdr.replace(/^Bearer\s+/i, '').trim();
    if (!jwt) return jsonResponse({ error: 'ต้องเข้าสู่ระบบครูผู้สอนก่อนใช้งาน AI ตรวจใบงาน' }, 401);

    const { data: userData, error: userErr } = await db.auth.getUser(jwt);
    if (userErr || !userData?.user) {
      return jsonResponse({ error: 'สิทธิ์ครูผู้สอนไม่ถูกต้องหรือหมดอายุ กรุณาเข้าสู่ระบบใหม่' }, 401);
    }

    const githubToken = Deno.env.get('GITHUB_MODELS_TOKEN') ?? '';
    const openrouterKey = Deno.env.get('OPENROUTER_API_KEY') ?? '';
    const geminiKey = Deno.env.get('GEMINI_API_KEY') ?? '';
    if (!githubToken && !openrouterKey && !geminiKey) {
      return jsonResponse(
        { error: 'ยังไม่ได้ตั้งค่า AI API Key (GITHUB_MODELS_TOKEN / OPENROUTER_API_KEY / GEMINI_API_KEY) ใน Supabase Secrets' },
        503
      );
    }

    const submissionId = String(body.submissionId || '');
    if (!submissionId) return jsonResponse({ error: 'Missing submissionId' }, 400);

    const { data: sub, error: subErr } = await db
      .from('lms_submissions')
      .select('*')
      .eq('id', submissionId)
      .maybeSingle();
    if (subErr || !sub) return jsonResponse({ error: 'ไม่พบใบงานที่ส่งในระบบ' }, 404);

    const [{ data: ws }, { data: keyRow }] = await Promise.all([
      db.from('lms_worksheets').select('*').eq('id', sub.worksheet_id).maybeSingle(),
      db.from('lms_worksheet_keys').select('answer_key_json').eq('worksheet_id', sub.worksheet_id).maybeSingle(),
    ]);
    if (!ws) return jsonResponse({ error: 'ไม่พบข้อมูลแม่แบบใบงาน' }, 404);

    try {
      const aiRes = await gradeWrittenWithAvailableAi({
        githubToken,
        openrouterKey,
        geminiKey,
        worksheetTitle: ws.title,
        rubricJson: ws.rubric_json,
        schemaJson: (ws.schema_json || []) as SchemaBlockLite[],
        modelAnswers: (keyRow?.answer_key_json || {}) as Record<string, unknown>,
        studentAnswers: (sub.answers_json || {}) as Record<string, unknown>,
        maxWrittenScore: Number(ws.max_written_score ?? 0),
      });
      if (!aiRes) {
        return jsonResponse({ error: 'ใบงานนี้ไม่มีข้ออัตนัยที่ต้องให้ AI ตรวจ' }, 400);
      }
      const nowIso = new Date().toISOString();
      const { data: updated, error: updErr } = await db
        .from('lms_submissions')
        .update({
          ai_score: aiRes.ai_score,
          ai_rubric_json: aiRes.ai_rubric_json,
          ai_feedback: aiRes.ai_feedback,
          ai_graded_by: aiRes.ai_graded_by,
          ai_graded_at: nowIso,
          status: sub.status === 'approved' ? 'approved' : 'ai_graded',
          updated_at: nowIso,
        })
        .eq('id', submissionId)
        .select('*')
        .single();
      if (updErr) return jsonResponse({ error: updErr.message }, 400);
      return jsonResponse({ submission: updated, aiResult: aiRes });
    } catch (err) {
      return jsonResponse(
        { error: `AI ตรวจไม่สำเร็จ: ${err instanceof Error ? err.message : String(err)}` },
        502
      );
    }
  }

  // All remaining actions require valid HMAC student token
  const authHeader = req.headers.get('x-lms-token') || String(body.token || '');
  const session: StudentTokenPayload | null = await verifyStudentToken(authHeader, sessionSecret);
  if (!session) {
    return jsonResponse({ error: 'เซสชันหมดอายุหรือไม่ถูกต้อง กรุณาเข้าสู่ระบบใหม่' }, 401);
  }

  const { studentCode, grade, room } = session;
  const isTeacherDemoStudent = ['99001', '99002', '99003'].includes(studentCode);

  // 2. Student Dashboard payload
  if (action === 'student_dashboard') {
    const [annRes, lessonRes, topicRes, attemptRes, wsRes, progRes, subRes, enrollRes, examRes, scoreRes] =
      await Promise.all([
        db
          .from('lms_announcements')
          .select('*')
          .eq('published', true)
          .in('grade', ['ทั้งหมด', 'ทุกระดับ', grade])
          .order('pinned', { ascending: false })
          .order('created_at', { ascending: false })
          .limit(30),
        db
          .from('lms_lessons')
          .select('*')
          .in('grade', [grade, 'ทุกระดับ'])
          .eq('published', true)
          .order('unit_no', { ascending: true })
          .order('lesson_no', { ascending: true }),
        db.from('lms_lesson_topics').select('*').order('topic_no', { ascending: true }),
        db.from('lms_topic_attempts').select('*').eq('student_code', studentCode),
        db
          .from('lms_worksheets')
          .select('*')
          .in('grade', [grade, 'ทุกระดับ'])
          .eq('published', true)
          .order('id', { ascending: true }),
        db.from('lms_lesson_progress').select('*').eq('student_code', studentCode),
        db.from('lms_submissions').select('*').eq('student_code', studentCode),
        db.from('lms_student_courses').select('*').eq('student_code', studentCode),
        db
          .from('exams')
          .select('id, grade, category, order_no, title, approved')
          .in('grade', [grade, 'วิชา MS Word', 'วิชา MS Excel', 'วิชา MS PowerPoint']),
        db
          .from('scores')
          .select('exam_id, student_code, score, max_score, percentage, submitted_at')
          .eq('student_code', studentCode),
      ]);

    const announcements = (annRes.data || []).filter((a) => matchesRoomFilter(a.target_rooms, room));
    const lessons = (lessonRes.data || []).filter((l) => matchesRoomFilter(l.published_rooms, room));
    const lessonIds = new Set(lessons.map((l) => l.id));
    const topics = (topicRes.data || []).filter((t) => lessonIds.has(t.lesson_id));
    const worksheets = (wsRes.data || []).filter((w) => matchesRoomFilter(w.published_rooms, room));
    const submissions = (subRes.data || []).map((s) =>
      sanitizeSubmissionForStudent(s as Record<string, unknown>)
    );

    return jsonResponse({
      announcements,
      lessons,
      topics,
      topicAttempts: attemptRes.data || [],
      worksheets,
      progress: progRes.data || [],
      submissions,
      enrollments: enrollRes.data || [],
      exams: examRes.data || [],
      scores: scoreRes.data || [],
    });
  }

  // 2.5. Student Self-Enrollment into a Subject Course
  if (action === 'enroll_course') {
    const subjectCode = String(body.subjectCode || '').toUpperCase();
    if (!['TECH', 'WORD', 'EXCEL', 'PPT'].includes(subjectCode)) {
      return jsonResponse({ error: 'รหัสรายวิชาไม่ถูกต้อง' }, 400);
    }
    const { data: rosterRow } = await db
      .from('students')
      .select('title_prefix, name')
      .eq('student_id', studentCode)
      .maybeSingle();
    const p = (rosterRow?.title_prefix || '').trim();
    const n = (rosterRow?.name || '').trim();
    const fullName = p && !n.startsWith(p) ? `${p}${n}` : n || studentCode;

    const { data: enrolled, error } = await db
      .from('lms_student_courses')
      .upsert(
        {
          student_code: studentCode,
          subject_code: subjectCode,
          grade,
          student_room: room,
          student_name: fullName,
        },
        { onConflict: 'student_code,subject_code' }
      )
      .select('*')
      .single();

    if (error) return jsonResponse({ error: error.message }, 400);
    return jsonResponse({ enrollment: enrolled });
  }

  // 3. Mark lesson studied
  if (action === 'mark_studied') {
    const lessonId = String(body.lessonId || '');
    if (!lessonId) return jsonResponse({ error: 'Missing lessonId' }, 400);
    const { error } = await db.from('lms_lesson_progress').upsert(
      { student_code: studentCode, lesson_id: lessonId, studied_at: new Date().toISOString() },
      { onConflict: 'student_code,lesson_id' }
    );
    if (error) return jsonResponse({ error: error.message }, 400);
    return jsonResponse({ ok: true });
  }

  // 4. Submit sub-topic mastery checkpoint quiz (5 questions, pass >= 4/5)
  if (action === 'submit_topic_quiz') {
    const topicId = String(body.topicId || '');
    const answers = (body.answers || {}) as Record<string, number>;
    if (!topicId) return jsonResponse({ error: 'Missing topicId' }, 400);

    const { data: topic, error: topicErr } = await db
      .from('lms_lesson_topics')
      .select('id, lesson_id, topic_no, pass_score')
      .eq('id', topicId)
      .maybeSingle();

    if (topicErr || !topic) return jsonResponse({ error: 'ไม่พบหัวข้อบทเรียนนี้' }, 404);

    // Enforce lesson publish + grade + room access
    const { data: parentLesson } = await db
      .from('lms_lessons')
      .select('id, grade, published, published_rooms')
      .eq('id', topic.lesson_id)
      .maybeSingle();

    if (
      !parentLesson ||
      !parentLesson.published ||
      !matchesGradeFilter(parentLesson.grade, grade) ||
      !matchesRoomFilter(parentLesson.published_rooms, room)
    ) {
      return jsonResponse({ error: 'บทเรียนนี้ยังไม่เปิดให้ห้องของคุณเข้าถึง' }, 403);
    }

    // Enforce sequential unlock: if topic_no > 1, previous topic must be passed (bypassed only for teacher demo preview accounts 99001-99003)
    if (!isTeacherDemoStudent && topic.topic_no > 1) {
      const { data: prevTopics } = await db
        .from('lms_lesson_topics')
        .select('id')
        .eq('lesson_id', topic.lesson_id)
        .lt('topic_no', topic.topic_no);
      const prevIds = (prevTopics || []).map((t) => t.id);
      if (prevIds.length > 0) {
        const { data: prevAttempts } = await db
          .from('lms_topic_attempts')
          .select('topic_id, passed')
          .eq('student_code', studentCode)
          .in('topic_id', prevIds);
        const passedSet = new Set((prevAttempts || []).filter((a) => a.passed).map((a) => a.topic_id));
        const allPrevPassed = prevIds.every((id) => passedSet.has(id));
        if (!allPrevPassed) {
          return jsonResponse(
            { error: 'กรุณาผ่านแบบทดสอบหัวข้อก่อนหน้าให้ได้ตามเกณฑ์ก่อนข้ามมาหัวข้อนี้' },
            403
          );
        }
      }
    }

    const { data: keyRow, error: keyErr } = await db
      .from('lms_topic_quiz_keys')
      .select('answer_key_json')
      .eq('topic_id', topicId)
      .maybeSingle();

    if (keyErr || !keyRow) return jsonResponse({ error: 'ไม่พบเฉลยข้อสอบประจำหัวข้อ' }, 500);

    const result = gradeTopicQuizAnswers(
      keyRow.answer_key_json as Record<string, TopicQuizKeyEntry>,
      answers,
      topic.pass_score
    );

    const { data: existing } = await db
      .from('lms_topic_attempts')
      .select('*')
      .eq('topic_id', topicId)
      .eq('student_code', studentCode)
      .maybeSingle();

    const nowIso = new Date().toISOString();
    const alreadyPassed = Boolean(existing?.passed);
    const passedNow = alreadyPassed || result.passed;
    const bestScore = Math.max(Number(existing?.best_score ?? 0), result.score);
    const attemptCount = Number(existing?.attempt_count ?? 0) + 1;

    const { data: savedAttempt, error: saveErr } = await db
      .from('lms_topic_attempts')
      .upsert(
        {
          topic_id: topicId,
          student_code: studentCode,
          score: result.score,
          max_score: result.maxScore,
          passed: passedNow,
          attempt_count: attemptCount,
          best_score: bestScore,
          last_answers_json: answers,
          passed_at: existing?.passed_at || (result.passed ? nowIso : null),
          updated_at: nowIso,
        },
        { onConflict: 'topic_id,student_code' }
      )
      .select('*')
      .single();

    if (saveErr) return jsonResponse({ error: saveErr.message }, 400);

    return jsonResponse({
      ...result,
      attempt: savedAttempt,
      unlockedNext: passedNow,
    });
  }

  // Helper to fetch roster name for submission writes
  const getStudentFullName = async (): Promise<string> => {
    const { data } = await db
      .from('students')
      .select('title_prefix, name')
      .eq('student_id', studentCode)
      .maybeSingle();
    const p = (data?.title_prefix || '').trim();
    const n = (data?.name || '').trim();
    return p && !n.startsWith(p) ? `${p}${n}` : n || studentCode;
  };

  // 5. Save Worksheet Draft
  if (action === 'save_draft') {
    const worksheetId = String(body.worksheetId || '');
    const answers = (body.answers || {}) as Record<string, unknown>;
    if (!worksheetId) return jsonResponse({ error: 'Missing worksheetId' }, 400);

    const { data: wsMeta } = await db
      .from('lms_worksheets')
      .select('id, grade, published, published_rooms')
      .eq('id', worksheetId)
      .maybeSingle();

    if (
      !wsMeta ||
      !wsMeta.published ||
      !matchesGradeFilter(wsMeta.grade, grade) ||
      !matchesRoomFilter(wsMeta.published_rooms, room)
    ) {
      return jsonResponse({ error: 'ใบงานนี้ยังไม่เปิดให้ห้องของคุณเข้าถึง' }, 403);
    }

    const { data: existing } = await db
      .from('lms_submissions')
      .select('*')
      .eq('worksheet_id', worksheetId)
      .eq('student_code', studentCode)
      .maybeSingle();

    if (existing && !isSubmissionEditable(existing.status as SubmissionStatus)) {
      return jsonResponse(
        { error: 'ใบงานนี้ถูกส่งแล้ว ไม่สามารถบันทึกร่างทับได้จนกว่าครูจะส่งกลับแก้ไข' },
        409
      );
    }

    const fullName = await getStudentFullName();
    const nextStatus: SubmissionStatus =
      existing?.status === 'revision_requested' ? 'revision_requested' : 'draft';

    const { data: saved, error } = await db
      .from('lms_submissions')
      .upsert(
        {
          worksheet_id: worksheetId,
          student_code: studentCode,
          grade,
          student_room: room,
          student_name: fullName,
          answers_json: answers,
          status: nextStatus,
          updated_at: new Date().toISOString(),
        },
        { onConflict: 'worksheet_id,student_code' }
      )
      .select('*')
      .single();

    if (error) return jsonResponse({ error: error.message }, 400);
    return jsonResponse({ submission: sanitizeSubmissionForStudent(saved as Record<string, unknown>) });
  }

  // 6. Submit Worksheet (server-side objective auto-grade + enqueue written AI grading)
  if (action === 'submit_worksheet') {
    const worksheetId = String(body.worksheetId || '');
    const answers = (body.answers || {}) as Record<string, unknown>;
    if (!worksheetId) return jsonResponse({ error: 'Missing worksheetId' }, 400);

    const [{ data: ws, error: wsErr }, { data: keyRow }, { data: existing }] = await Promise.all([
      db.from('lms_worksheets').select('*').eq('id', worksheetId).maybeSingle(),
      db.from('lms_worksheet_keys').select('answer_key_json').eq('worksheet_id', worksheetId).maybeSingle(),
      db
        .from('lms_submissions')
        .select('*')
        .eq('worksheet_id', worksheetId)
        .eq('student_code', studentCode)
        .maybeSingle(),
    ]);

    if (wsErr || !ws) return jsonResponse({ error: 'ไม่พบใบงานนี้ในระบบ' }, 404);

    if (!ws.published || !matchesGradeFilter(ws.grade, grade) || !matchesRoomFilter(ws.published_rooms, room)) {
      return jsonResponse({ error: 'ใบงานนี้ยังไม่เปิดให้ห้องของคุณส่งงาน' }, 403);
    }

    // Enforce topic mastery gate server-side if worksheet is bound to a lesson with topics (bypassed only for teacher demo preview accounts 99001-99003)
    if (!isTeacherDemoStudent && ws.lesson_id) {
      const { data: lessonTopics } = await db
        .from('lms_lesson_topics')
        .select('id')
        .eq('lesson_id', ws.lesson_id);
      const topicIds = (lessonTopics || []).map((t) => t.id);
      if (topicIds.length > 0) {
        const { data: passedRows } = await db
          .from('lms_topic_attempts')
          .select('topic_id')
          .eq('student_code', studentCode)
          .eq('passed', true)
          .in('topic_id', topicIds);
        const passedSet = new Set((passedRows || []).map((r) => r.topic_id));
        if (!topicIds.every((id) => passedSet.has(id))) {
          return jsonResponse(
            { error: 'กรุณาผ่านแบบทดสอบประจำหัวข้อย่อยให้ครบทุกหัวข้อก่อนส่งใบงาน' },
            403
          );
        }
      }
    }

    const transition = decideSubmissionTransition({
      currentStatus: (existing?.status as SubmissionStatus) ?? null,
      maxWrittenScore: Number(ws.max_written_score ?? 0),
      dueAt: ws.due_at ?? null,
      nowMs: Date.now(),
      currentRevisionCount: Number(existing?.revision_count ?? 0),
    });

    if (!transition.allowed) {
      return jsonResponse({ error: transition.reason }, transition.httpStatus);
    }

    const graded = gradeObjectiveBlocks(
      (ws.schema_json || []) as WorksheetBlockLite[],
      (keyRow?.answer_key_json || {}) as Record<string, unknown>,
      answers
    );

    const fullName = await getStudentFullName();
    const nowIso = new Date().toISOString();
    const isAutoOnly = transition.nextStatus === 'approved';

    // Automatic cloud AI written grading (GitHub Models -> OpenRouter -> Gemini; fail-safe)
    let aiResult: Awaited<ReturnType<typeof gradeWrittenWithAvailableAi>> = null;
    const githubToken = Deno.env.get('GITHUB_MODELS_TOKEN') ?? '';
    const openrouterKey = Deno.env.get('OPENROUTER_API_KEY') ?? '';
    const geminiKey = Deno.env.get('GEMINI_API_KEY') ?? '';
    if (!isAutoOnly && (githubToken || openrouterKey || geminiKey)) {
      try {
        aiResult = await gradeWrittenWithAvailableAi({
          githubToken,
          openrouterKey,
          geminiKey,
          worksheetTitle: ws.title,
          rubricJson: ws.rubric_json,
          schemaJson: (ws.schema_json || []) as SchemaBlockLite[],
          modelAnswers: (keyRow?.answer_key_json || {}) as Record<string, unknown>,
          studentAnswers: answers,
          maxWrittenScore: Number(ws.max_written_score ?? 0),
        });
      } catch (aiErr) {
        console.error('[lms-api] Cloud AI auto-grade fallback to pending_ai_grade:', aiErr);
      }
    }

    const finalStatus: SubmissionStatus = isAutoOnly
      ? 'approved'
      : aiResult
        ? 'ai_graded'
        : transition.nextStatus;

    const { data: saved, error: saveErr } = await db
      .from('lms_submissions')
      .upsert(
        {
          worksheet_id: worksheetId,
          student_code: studentCode,
          grade,
          student_room: room,
          student_name: fullName,
          answers_json: answers,
          auto_score: graded.autoScore,
          auto_breakdown_json: graded.breakdown,
          ai_score: aiResult ? aiResult.ai_score : null,
          ai_rubric_json: aiResult ? aiResult.ai_rubric_json : null,
          ai_feedback: aiResult ? aiResult.ai_feedback : null,
          ai_graded_by: aiResult ? aiResult.ai_graded_by : null,
          ai_graded_at: aiResult ? nowIso : null,
          ai_claim_token: null,
          ai_claimed_at: null,
          teacher_score: null,
          teacher_feedback: null,
          final_score: isAutoOnly ? Math.min(Number(ws.max_total_score), graded.autoScore) : null,
          status: finalStatus,
          revision_count: transition.nextRevisionCount,
          is_late: transition.isLate,
          submitted_at: nowIso,
          approved_at: isAutoOnly ? nowIso : null,
          updated_at: nowIso,
        },
        { onConflict: 'worksheet_id,student_code' }
      )
      .select('*')
      .single();

    if (saveErr) return jsonResponse({ error: saveErr.message }, 400);
    return jsonResponse({
      submission: sanitizeSubmissionForStudent(saved as Record<string, unknown>),
      autoScore: graded.autoScore,
      maxAutoScore: graded.maxAutoScore,
      aiGraded: Boolean(aiResult),
    });
  }

  // 7. Create Signed Upload URL for compressed student craft images (<= 1 MB, image/* only)
  if (action === 'create_upload_url') {
    const worksheetId = String(body.worksheetId || '').replace(/[^A-Za-z0-9_-]/g, '');
    const mimeType = String(body.mimeType || '');
    const fileSize = Number(body.fileSize || 0);
    const ext = ALLOWED_IMAGE_MIME[mimeType];

    if (!worksheetId) return jsonResponse({ error: 'Missing worksheetId' }, 400);
    if (!ext) {
      return jsonResponse({ error: 'อนุญาตเฉพาะไฟล์ภาพ JPG, PNG หรือ WebP เท่านั้น' }, 400);
    }
    if (!Number.isFinite(fileSize) || fileSize <= 0 || fileSize > MAX_STUDENT_UPLOAD_BYTES) {
      return jsonResponse({ error: 'ขนาดไฟล์ภาพต้องไม่เกิน 1 MB' }, 400);
    }

    const [{ data: wsMeta }, { data: existingSub }] = await Promise.all([
      db
        .from('lms_worksheets')
        .select('id, grade, published, published_rooms')
        .eq('id', worksheetId)
        .maybeSingle(),
      db
        .from('lms_submissions')
        .select('status')
        .eq('worksheet_id', worksheetId)
        .eq('student_code', studentCode)
        .maybeSingle(),
    ]);

    if (
      !wsMeta ||
      !wsMeta.published ||
      !matchesGradeFilter(wsMeta.grade, grade) ||
      !matchesRoomFilter(wsMeta.published_rooms, room)
    ) {
      return jsonResponse({ error: 'ไม่มีสิทธิ์อัปโหลดไฟล์สำหรับใบงานนี้' }, 403);
    }
    if (existingSub && !isSubmissionEditable(existingSub.status as SubmissionStatus)) {
      return jsonResponse({ error: 'ใบงานนี้ถูกส่งแล้ว ไม่สามารถอัปโหลดภาพเพิ่มได้' }, 409);
    }

    const storagePath = `students/${studentCode}/${worksheetId}/${crypto.randomUUID()}.${ext}`;
    const { data, error } = await db.storage.from('lms-artifacts').createSignedUploadUrl(storagePath);
    if (error || !data) {
      return jsonResponse({ error: error?.message || 'ไม่สามารถสร้างลิงก์อัปโหลดได้' }, 500);
    }

    return jsonResponse({
      storagePath,
      signedUrl: data.signedUrl,
      token: data.token,
    });
  }

  // 8. Get short-lived signed read URL for student's own uploaded image
  if (action === 'sign_read_url') {
    const storagePath = String(body.storagePath || '');
    if (!isSafeStudentStoragePath(studentCode, storagePath)) {
      return jsonResponse({ error: 'ไม่มีสิทธิ์เข้าถึงไฟล์นี้' }, 403);
    }
    const { data, error } = await db.storage.from('lms-artifacts').createSignedUrl(storagePath, 3600);
    if (error || !data) return jsonResponse({ error: 'ไม่พบไฟล์ภาพ' }, 404);
    return jsonResponse({ signedUrl: data.signedUrl });
  }

  return jsonResponse({ error: `Unknown action: ${action}` }, 400);
});
