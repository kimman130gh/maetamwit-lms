import { BookOpen, ExternalLink, Gamepad2, Presentation, Video } from 'lucide-react';
import type { LearningResource } from '../types/lms.ts';

const TYPE_META: Record<
  LearningResource['type'],
  { label: string; badge: string; Icon: typeof Video }
> = {
  video: { label: 'วิดีโอสอน', badge: 'bg-rose-100 text-rose-700', Icon: Video },
  practice: { label: 'เว็บฝึกปฏิบัติ', badge: 'bg-emerald-100 text-emerald-700', Icon: Gamepad2 },
  article: { label: 'บทความ/คู่มือ', badge: 'bg-blue-100 text-blue-700', Icon: BookOpen },
  slide: { label: 'สไลด์การสอน', badge: 'bg-amber-100 text-amber-800', Icon: Presentation },
};

export function ResourceCards({ resources }: { resources: LearningResource[] }) {
  if (!resources || resources.length === 0) return null;

  return (
    <div className="space-y-2.5">
      <div className="text-sm font-bold text-slate-800">แหล่งเรียนรู้และสื่อฝึกปฏิบัติเพิ่มเติม</div>
      <div className="grid gap-3 sm:grid-cols-2">
        {resources.map((res, idx) => {
          const meta = TYPE_META[res.type] || TYPE_META.article;
          const Icon = meta.Icon;
          return (
            <a
              key={`${res.url}-${idx}`}
              href={res.url}
              target="_blank"
              rel="noopener noreferrer"
              className="group flex items-start gap-3 rounded-xl border border-slate-200 bg-white p-3.5 shadow-xs transition hover:border-blue-400 hover:shadow-md"
            >
              <div className={`rounded-lg p-2 ${meta.badge}`}>
                <Icon className="h-4 w-4" />
              </div>
              <div className="min-w-0 flex-1">
                <div className="flex items-center gap-2">
                  <span className={`rounded-full px-2 py-0.5 text-[11px] font-semibold ${meta.badge}`}>
                    {meta.label}
                  </span>
                  <span className="truncate text-xs text-slate-500">{res.provider}</span>
                </div>
                <div className="mt-1 flex items-center gap-1 text-sm font-semibold text-slate-900 group-hover:text-blue-700">
                  <span className="truncate">{res.title}</span>
                  <ExternalLink className="h-3.5 w-3.5 shrink-0 opacity-60" />
                </div>
                {res.description && (
                  <p className="mt-0.5 line-clamp-2 text-xs text-slate-600">{res.description}</p>
                )}
              </div>
            </a>
          );
        })}
      </div>
    </div>
  );
}
