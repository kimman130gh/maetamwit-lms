import { useCallback, useEffect, useState } from 'react';
import {
  clearStudentSession,
  loadStudentSession,
  studentApi,
  type StudentDashboardPayload,
  type TopicQuizSubmitResponse,
} from './lib/studentApi.ts';
import { supabase } from './lib/supabase.ts';
import { StudentDashboardPage } from './pages/StudentDashboardPage.tsx';
import { StudentLessonPage } from './pages/StudentLessonPage.tsx';
import { StudentLoginPage } from './pages/StudentLoginPage.tsx';
import { TeacherLoginPage } from './pages/TeacherLoginPage.tsx';
import { TeacherPortalPage } from './pages/TeacherPortalPage.tsx';
import { WorksheetRenderer } from './components/WorksheetRenderer.tsx';
import type { LmsLesson, LmsSubmission, LmsWorksheet, StudentSession } from './types/lms.ts';

function isTeacherRoute(): boolean {
  return window.location.hash.startsWith('#/teacher');
}

export default function App() {
  const [teacherMode, setTeacherMode] = useState<boolean>(isTeacherRoute);
  const [teacherEmail, setTeacherEmail] = useState<string | null>(null);
  const [checkingTeacher, setCheckingTeacher] = useState(false);

  const [studentSession, setStudentSession] = useState<StudentSession | null>(() =>
    loadStudentSession()
  );
  const [dashboard, setDashboard] = useState<StudentDashboardPayload | null>(null);
  const [loadingDash, setLoadingDash] = useState(false);
  const [dashError, setDashError] = useState('');
  const [activeLesson, setActiveLesson] = useState<LmsLesson | null>(null);
  const [activeStandaloneWs, setActiveStandaloneWs] = useState<LmsWorksheet | null>(null);

  useEffect(() => {
    const onHash = () => setTeacherMode(isTeacherRoute());
    window.addEventListener('hashchange', onHash);
    return () => window.removeEventListener('hashchange', onHash);
  }, []);

  const checkTeacherAuth = useCallback(async () => {
    setCheckingTeacher(true);
    const { data } = await supabase.auth.getUser();
    if (data.user) {
      const { data: adminRow } = await supabase
        .from('teacher_admins')
        .select('email')
        .eq('user_id', data.user.id)
        .maybeSingle();
      setTeacherEmail(adminRow?.email || null);
    } else {
      setTeacherEmail(null);
    }
    setCheckingTeacher(false);
  }, []);

  useEffect(() => {
    if (teacherMode) {
      checkTeacherAuth();
    }
  }, [teacherMode, checkTeacherAuth]);

  const fetchDashboard = useCallback(async (sess: StudentSession) => {
    setLoadingDash(true);
    setDashError('');
    try {
      const payload = await studentApi.dashboard(sess.token);
      setDashboard(payload);
    } catch (e) {
      const msg = e instanceof Error ? e.message : 'โหลดข้อมูลห้องเรียนไม่สำเร็จ';
      setDashError(msg);
      if (!loadStudentSession()) setStudentSession(null);
    } finally {
      setLoadingDash(false);
    }
  }, []);

  useEffect(() => {
    if (!teacherMode && studentSession) {
      fetchDashboard(studentSession);
    }
  }, [teacherMode, studentSession, fetchDashboard]);

  if (teacherMode) {
    if (checkingTeacher) {
      return (
        <div className="flex min-h-screen items-center justify-center text-sm text-slate-600">
          กำลังตรวจสอบสิทธิ์ครูผู้สอน...
        </div>
      );
    }
    if (!teacherEmail) {
      return (
        <TeacherLoginPage
          onSuccess={checkTeacherAuth}
          onBackStudent={() => {
            window.location.hash = '#/';
          }}
        />
      );
    }
    return (
      <TeacherPortalPage
        teacherEmail={teacherEmail}
        onLoggedOut={() => setTeacherEmail(null)}
      />
    );
  }

  if (!studentSession) {
    return (
      <StudentLoginPage
        onLoggedIn={(sess) => setStudentSession(sess)}
        onGoTeacher={() => {
          window.location.hash = '#/teacher';
        }}
      />
    );
  }

  if (!dashboard) {
    return (
      <div className="flex min-h-screen flex-col items-center justify-center gap-3 p-4 text-center">
        <div className="text-sm font-semibold text-slate-700">
          {loadingDash ? 'กำลังโหลดห้องเรียนออนไลน์...' : dashError || 'กำลังเตรียมข้อมูล'}
        </div>
        {dashError && (
          <div className="flex gap-2">
            <button
              type="button"
              onClick={() => fetchDashboard(studentSession)}
              className="rounded-xl bg-blue-700 px-4 py-2 text-xs font-bold text-white"
            >
              ลองใหม่
            </button>
            <button
              type="button"
              onClick={() => {
                clearStudentSession();
                setStudentSession(null);
              }}
              className="rounded-xl border border-slate-300 px-4 py-2 text-xs font-bold text-slate-700"
            >
              ออกจากระบบ
            </button>
          </div>
        )}
      </div>
    );
  }

  const handleSubmissionUpdated = (sub: LmsSubmission) => {
    setDashboard((prev) => {
      if (!prev) return prev;
      const others = prev.submissions.filter((x) => x.worksheet_id !== sub.worksheet_id);
      return { ...prev, submissions: [...others, sub] };
    });
  };

  const handleTopicAttemptUpdated = (res: TopicQuizSubmitResponse) => {
    setDashboard((prev) => {
      if (!prev) return prev;
      const others = prev.topicAttempts.filter((a) => a.topic_id !== res.attempt.topic_id);
      return { ...prev, topicAttempts: [...others, res.attempt] };
    });
  };

  if (activeLesson) {
    return (
      <StudentLessonPage
        token={studentSession.token}
        student={studentSession.student}
        lesson={activeLesson}
        data={dashboard}
        onBack={() => setActiveLesson(null)}
        onRefresh={() => fetchDashboard(studentSession)}
        onSubmissionUpdated={handleSubmissionUpdated}
        onTopicAttemptUpdated={handleTopicAttemptUpdated}
      />
    );
  }

  if (activeStandaloneWs) {
    const sub = dashboard.submissions.find((s) => s.worksheet_id === activeStandaloneWs.id) || null;
    return (
      <div className="min-h-screen bg-slate-50 pb-12">
        <div className="mx-auto max-w-4xl px-4 pt-5 space-y-4">
          <button
            type="button"
            onClick={() => setActiveStandaloneWs(null)}
            className="rounded-xl border border-slate-300 bg-white px-3.5 py-1.5 text-xs font-bold text-slate-700 hover:bg-slate-100"
          >
            ← กลับหน้าหลัก
          </button>
          <WorksheetRenderer
            token={studentSession.token}
            studentCode={studentSession.student.studentCode}
            worksheet={activeStandaloneWs}
            submission={sub}
            onSubmissionUpdated={handleSubmissionUpdated}
            onRequestPrint={() => window.print()}
          />
        </div>
      </div>
    );
  }

  return (
    <StudentDashboardPage
      token={studentSession.token}
      student={studentSession.student}
      data={dashboard}
      loading={loadingDash}
      onRefresh={() => fetchDashboard(studentSession)}
      onCourseEnrolled={(enrollment) => {
        setDashboard((prev) => {
          if (!prev) return prev;
          const others = (prev.enrollments || []).filter(
            (e) => e.subject_code !== enrollment.subject_code
          );
          return { ...prev, enrollments: [...others, enrollment] };
        });
      }}
      onOpenLesson={(l) => setActiveLesson(l)}
      onOpenStandaloneWorksheet={(w) => setActiveStandaloneWs(w)}
      onLogout={() => {
        clearStudentSession();
        setStudentSession(null);
        setDashboard(null);
      }}
    />
  );
}
