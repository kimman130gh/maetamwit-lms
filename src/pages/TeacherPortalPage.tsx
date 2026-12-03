import { useState } from 'react';
import {
  Award,
  BookOpen,
  ClipboardCheck,
  FileSpreadsheet,
  LogOut,
  Megaphone,
} from 'lucide-react';
import { supabase } from '../lib/supabase.ts';
import { AnnouncementsManager } from './teacher/AnnouncementsManager.tsx';
import { GradebookView } from './teacher/GradebookView.tsx';
import { GradingQueueView } from './teacher/GradingQueueView.tsx';
import { LessonManager } from './teacher/LessonManager.tsx';
import { WorksheetBuilder } from './teacher/WorksheetBuilder.tsx';

interface Props {
  teacherEmail: string;
  onLoggedOut: () => void;
}

export function TeacherPortalPage({ teacherEmail, onLoggedOut }: Props) {
  const [tab, setTab] = useState<'queue' | 'lessons' | 'worksheets' | 'announcements' | 'gradebook'>(
    'queue'
  );

  const handleLogout = async () => {
    await supabase.auth.signOut();
    onLoggedOut();
  };

  return (
    <div className="min-h-screen bg-slate-50 pb-12">
      <header className="no-print sticky top-0 z-20 border-b border-indigo-900 bg-indigo-950 text-white shadow-sm">
        <div className="mx-auto flex max-w-6xl items-center justify-between px-4 py-3">
          <div>
            <div className="text-base font-bold">Maetamwit LMS — หลังบ้านครูผู้สอน</div>
            <div className="text-xs text-indigo-200">{teacherEmail}</div>
          </div>
          <button
            type="button"
            onClick={handleLogout}
            className="inline-flex items-center gap-1 rounded-lg bg-white/10 px-3 py-1.5 text-xs font-semibold hover:bg-rose-600"
          >
            <LogOut className="h-3.5 w-3.5" /> ออกจากระบบ
          </button>
        </div>

        <div className="mx-auto flex max-w-6xl gap-1 overflow-x-auto px-4">
          {[
            { id: 'queue', label: 'คิวตรวจ AI / อนุมัติ', Icon: ClipboardCheck },
            { id: 'gradebook', label: 'สมุดพกคะแนน A+B', Icon: Award },
            { id: 'lessons', label: 'บทเรียน & ด่าน 4/5', Icon: BookOpen },
            { id: 'worksheets', label: 'สร้าง/แก้ใบงาน', Icon: FileSpreadsheet },
            { id: 'announcements', label: 'ประกาศหน้าสตรีม', Icon: Megaphone },
          ].map(({ id, label, Icon }) => (
            <button
              key={id}
              type="button"
              onClick={() => setTab(id as typeof tab)}
              className={`inline-flex shrink-0 items-center gap-1.5 border-b-2 px-4 py-2.5 text-sm font-semibold transition ${
                tab === id
                  ? 'border-amber-400 text-amber-300'
                  : 'border-transparent text-indigo-200 hover:text-white'
              }`}
            >
              <Icon className="h-4 w-4" />
              {label}
            </button>
          ))}
        </div>
      </header>

      <main className="mx-auto mt-6 max-w-6xl px-4">
        {tab === 'queue' && <GradingQueueView />}
        {tab === 'gradebook' && <GradebookView />}
        {tab === 'lessons' && <LessonManager />}
        {tab === 'worksheets' && <WorksheetBuilder />}
        {tab === 'announcements' && <AnnouncementsManager />}
      </main>
    </div>
  );
}
