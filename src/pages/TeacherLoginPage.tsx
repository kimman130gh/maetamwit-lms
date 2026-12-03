import { useState, type FormEvent } from 'react';
import { ArrowLeft, Lock, Mail, ShieldCheck } from 'lucide-react';
import { supabase } from '../lib/supabase.ts';

interface Props {
  onSuccess: () => void;
  onBackStudent: () => void;
}

export function TeacherLoginPage({ onSuccess, onBackStudent }: Props) {
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');

  const handleSubmit = async (e: FormEvent) => {
    e.preventDefault();
    setLoading(true);
    setError('');
    try {
      const { data, error: authErr } = await supabase.auth.signInWithPassword({ email, password });
      if (authErr || !data.user) {
        throw new Error(authErr?.message || 'เข้าสู่ระบบครูไม่สำเร็จ');
      }
      const { data: adminRow, error: adminErr } = await supabase
        .from('teacher_admins')
        .select('user_id, email, display_name')
        .eq('user_id', data.user.id)
        .maybeSingle();

      if (adminErr || !adminRow) {
        await supabase.auth.signOut();
        throw new Error('บัญชีนี้ไม่มีสิทธิ์ครูผู้ดูแลระบบในตาราง teacher_admins');
      }
      onSuccess();
    } catch (err) {
      setError(err instanceof Error ? err.message : 'เข้าสู่ระบบไม่สำเร็จ');
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="flex min-h-screen items-center justify-center bg-slate-900 p-4">
      <div className="w-full max-w-md rounded-3xl bg-white p-7 shadow-2xl">
        <button
          type="button"
          onClick={onBackStudent}
          className="inline-flex items-center gap-1 text-xs font-semibold text-slate-500 hover:text-blue-700"
        >
          <ArrowLeft className="h-3.5 w-3.5" /> กลับหน้าเข้าสู่ระบบนักเรียน
        </button>

        <div className="mt-4 flex flex-col items-center text-center">
          <div className="flex h-12 w-12 items-center justify-center rounded-2xl bg-indigo-900 text-amber-300">
            <ShieldCheck className="h-7 w-7" />
          </div>
          <h1 className="mt-3 text-xl font-bold text-slate-900">Teacher Portal — หลังบ้านครูผู้สอน</h1>
          <p className="mt-1 text-xs text-slate-500">
            ใช้บัญชีครู Supabase Auth ที่ลงทะเบียนไว้ใน teacher_admins
          </p>
        </div>

        <form onSubmit={handleSubmit} className="mt-6 space-y-4">
          <div>
            <label className="mb-1 block text-sm font-semibold text-slate-700">อีเมลครูผู้สอน</label>
            <div className="relative">
              <Mail className="pointer-events-none absolute left-3.5 top-3 h-4 w-4 text-slate-400" />
              <input
                type="email"
                required
                value={email}
                onChange={(e) => setEmail(e.target.value)}
                placeholder="kimman130@maetamwit.ac.th"
                className="w-full rounded-xl border border-slate-300 py-2.5 pl-10 pr-3 text-sm focus:border-indigo-600 focus:outline-none"
              />
            </div>
          </div>

          <div>
            <label className="mb-1 block text-sm font-semibold text-slate-700">รหัสผ่าน</label>
            <div className="relative">
              <Lock className="pointer-events-none absolute left-3.5 top-3 h-4 w-4 text-slate-400" />
              <input
                type="password"
                required
                value={password}
                onChange={(e) => setPassword(e.target.value)}
                className="w-full rounded-xl border border-slate-300 py-2.5 pl-10 pr-3 text-sm focus:border-indigo-600 focus:outline-none"
              />
            </div>
          </div>

          {error && (
            <div className="rounded-xl border border-rose-200 bg-rose-50 px-3 py-2 text-sm text-rose-700">
              {error}
            </div>
          )}

          <button
            type="submit"
            disabled={loading}
            className="w-full rounded-xl bg-indigo-700 py-3 text-sm font-bold text-white hover:bg-indigo-800 disabled:opacity-50"
          >
            {loading ? 'กำลังตรวจสอบสิทธิ์...' : 'เข้าสู่หลังบ้านครู'}
          </button>
        </form>
      </div>
    </div>
  );
}
