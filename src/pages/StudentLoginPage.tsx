import { useState, type FormEvent } from 'react';
import { GraduationCap, Lock, Mail, ShieldCheck } from 'lucide-react';
import { studentApi, saveStudentSession } from '../lib/studentApi.ts';
import type { StudentSession } from '../types/lms.ts';

interface Props {
  onLoggedIn: (session: StudentSession) => void;
  onGoTeacher: () => void;
}

export function StudentLoginPage({ onLoggedIn, onGoTeacher }: Props) {
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');

  const handleSubmit = async (e: FormEvent) => {
    e.preventDefault();
    setLoading(true);
    setError('');
    try {
      const session = await studentApi.login(email, password);
      saveStudentSession(session);
      onLoggedIn(session);
    } catch (err) {
      setError(err instanceof Error ? err.message : 'เข้าสู่ระบบไม่สำเร็จ');
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="flex min-h-screen flex-col items-center justify-center bg-gradient-to-br from-slate-900 via-blue-950 to-indigo-950 p-4">
      <div className="w-full max-w-md rounded-3xl bg-white p-7 shadow-2xl">
        <div className="flex flex-col items-center text-center">
          <div className="flex h-14 w-14 items-center justify-center rounded-2xl bg-blue-900 text-amber-400 shadow-lg">
            <GraduationCap className="h-8 w-8" />
          </div>
          <h1 className="mt-4 text-2xl font-bold text-slate-900">Maetamwit LMS</h1>
          <p className="mt-1 text-sm text-slate-600">
            ห้องเรียนออนไลน์ไร้กระดาษ • โรงเรียนแม่ต๋ำตาดควันวิทยาคม
          </p>
        </div>

        <form onSubmit={handleSubmit} className="mt-6 space-y-4">
          <div>
            <label className="mb-1.5 block text-sm font-semibold text-slate-700">
              อีเมลนักเรียนโรงเรียน
            </label>
            <div className="relative">
              <Mail className="pointer-events-none absolute left-3.5 top-3 h-4 w-4 text-slate-400" />
              <input
                type="email"
                required
                value={email}
                onChange={(e) => setEmail(e.target.value)}
                placeholder="mt00000@maetamwit.ac.th"
                className="w-full rounded-xl border border-slate-300 py-2.5 pl-10 pr-3 text-sm focus:border-blue-600 focus:outline-none"
              />
            </div>
          </div>

          <div>
            <label className="mb-1.5 block text-sm font-semibold text-slate-700">รหัสผ่าน</label>
            <div className="relative">
              <Lock className="pointer-events-none absolute left-3.5 top-3 h-4 w-4 text-slate-400" />
              <input
                type="password"
                required
                value={password}
                onChange={(e) => setPassword(e.target.value)}
                placeholder="Mtwit00000"
                className="w-full rounded-xl border border-slate-300 py-2.5 pl-10 pr-3 text-sm focus:border-blue-600 focus:outline-none"
              />
            </div>
            <p className="mt-1.5 text-xs text-slate-500">
              ใช้เลขประจำตัว 5 หลัก เช่น <code className="rounded bg-slate-100 px-1">mt12345@maetamwit.ac.th</code> /{' '}
              <code className="rounded bg-slate-100 px-1">Mtwit12345</code>
            </p>
          </div>

          {error && (
            <div className="rounded-xl border border-rose-200 bg-rose-50 px-3.5 py-2.5 text-sm text-rose-700">
              {error}
            </div>
          )}

          <button
            type="submit"
            disabled={loading}
            className="w-full rounded-xl bg-blue-700 py-3 text-sm font-bold text-white shadow-md transition hover:bg-blue-800 disabled:opacity-50"
          >
            {loading ? 'กำลังตรวจสอบทะเบียนนักเรียน...' : 'เข้าสู่ห้องเรียนออนไลน์'}
          </button>
        </form>

        <div className="mt-6 border-t border-slate-200 pt-4 text-center">
          <button
            type="button"
            onClick={onGoTeacher}
            className="inline-flex items-center gap-1.5 text-xs font-semibold text-slate-600 hover:text-blue-700"
          >
            <ShieldCheck className="h-4 w-4" /> เข้าสู่ระบบสำหรับครูผู้สอน (Teacher Portal)
          </button>
        </div>
      </div>
    </div>
  );
}
