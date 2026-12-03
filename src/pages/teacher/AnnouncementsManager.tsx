import { useEffect, useState } from 'react';
import { Paperclip, Pin, Plus, Trash2 } from 'lucide-react';
import { supabase } from '../../lib/supabase.ts';
import { LMS_SUBJECTS, getSubjectMeta } from '../../lib/subjects.ts';
import type { AnnouncementAttachment, LmsAnnouncement } from '../../types/lms.ts';

export function AnnouncementsManager() {
  const [items, setItems] = useState<LmsAnnouncement[]>([]);
  const [title, setTitle] = useState('');
  const [bodyMd, setBodyMd] = useState('');
  const [subjectCode, setSubjectCode] = useState('ALL');
  const [grade, setGrade] = useState('ม.1');
  const [roomsText, setRoomsText] = useState('ทั้งหมด');
  const [pinned, setPinned] = useState(false);
  const [linkLabel, setLinkLabel] = useState('');
  const [linkUrl, setLinkUrl] = useState('');
  const [attachments, setAttachments] = useState<AnnouncementAttachment[]>([]);
  const [busy, setBusy] = useState(false);
  const [msg, setMsg] = useState('');

  const load = async () => {
    const { data } = await supabase
      .from('lms_announcements')
      .select('*')
      .order('pinned', { ascending: false })
      .order('created_at', { ascending: false });
    setItems((data || []) as LmsAnnouncement[]);
  };

  useEffect(() => {
    load();
  }, []);

  const handleAddLink = () => {
    if (!linkUrl.trim()) return;
    setAttachments((prev) => [
      ...prev,
      { label: linkLabel.trim() || linkUrl.trim(), url: linkUrl.trim(), type: 'link' },
    ]);
    setLinkLabel('');
    setLinkUrl('');
  };

  const handleFileUpload = async (file: File | null) => {
    if (!file) return;
    setBusy(true);
    setMsg('');
    try {
      const ext = file.name.split('.').pop() || 'pdf';
      const path = `teacher/announcements/${Date.now()}_${crypto.randomUUID().slice(0, 8)}.${ext}`;
      const { error } = await supabase.storage.from('lms-teacher-files').upload(path, file);
      if (error) throw error;
      const { data: signed } = await supabase.storage
        .from('lms-teacher-files')
        .createSignedUrl(path, 60 * 60 * 24 * 365);
      if (signed?.signedUrl) {
        setAttachments((prev) => [
          ...prev,
          { label: file.name, url: signed.signedUrl, type: 'file' },
        ]);
      }
      setMsg(`อัปโหลดไฟล์ ${file.name} เรียบร้อย`);
    } catch (e) {
      setMsg(e instanceof Error ? e.message : 'อัปโหลดไฟล์ไม่สำเร็จ');
    } finally {
      setBusy(false);
    }
  };

  const handleCreate = async () => {
    if (!title.trim()) return;
    setBusy(true);
    setMsg('');
    try {
      const targetRooms = roomsText
        .split(',')
        .map((r) => r.trim())
        .filter(Boolean);
      const { data: userRes } = await supabase.auth.getUser();
      const { error } = await supabase.from('lms_announcements').insert({
        subject_code: subjectCode,
        grade,
        target_rooms: targetRooms.length ? targetRooms : ['ทั้งหมด'],
        title: title.trim(),
        body_md: bodyMd.trim(),
        attachments_json: attachments,
        pinned,
        published: true,
        created_by: userRes.user?.id || null,
      });
      if (error) throw error;
      setTitle('');
      setBodyMd('');
      setPinned(false);
      setAttachments([]);
      setMsg('เผยแพร่ประกาศใหม่เรียบร้อยแล้ว');
      await load();
    } catch (e) {
      setMsg(e instanceof Error ? e.message : 'บันทึกประกาศไม่สำเร็จ');
    } finally {
      setBusy(false);
    }
  };

  const togglePin = async (item: LmsAnnouncement) => {
    await supabase.from('lms_announcements').update({ pinned: !item.pinned }).eq('id', item.id);
    await load();
  };

  const removeItem = async (id: string) => {
    if (!window.confirm('ต้องการลบประกาศนี้ใช่หรือไม่?')) return;
    await supabase.from('lms_announcements').delete().eq('id', id);
    await load();
  };

  return (
    <div className="space-y-6">
      <div className="rounded-2xl border border-slate-200 bg-white p-5 shadow-xs space-y-4">
        <h2 className="text-base font-bold text-slate-900">สร้างประกาศ / โพสต์หน้าสตรีมใหม่</h2>
        <div className="grid gap-3 sm:grid-cols-4">
          <select
            value={subjectCode}
            onChange={(e) => setSubjectCode(e.target.value)}
            className="rounded-xl border border-slate-300 px-3 py-2 text-sm"
          >
            <option value="ALL">ทุกรายวิชา</option>
            {LMS_SUBJECTS.map((s) => (
              <option key={s.code} value={s.code}>
                {s.shortName}
              </option>
            ))}
          </select>
          <select
            value={grade}
            onChange={(e) => setGrade(e.target.value)}
            className="rounded-xl border border-slate-300 px-3 py-2 text-sm"
          >
            <option value="ทั้งหมด">ทุกระดับชั้น</option>
            <option value="ม.1">ชั้น ม.1</option>
            <option value="ม.2">ชั้น ม.2</option>
            <option value="ม.3">ชั้น ม.3</option>
          </select>
          <input
            type="text"
            value={roomsText}
            onChange={(e) => setRoomsText(e.target.value)}
            placeholder="ห้องเรียน เช่น ทั้งหมด หรือ ม.1/1, ม.1/2"
            className="rounded-xl border border-slate-300 px-3 py-2 text-sm sm:col-span-2"
          />
        </div>

        <input
          type="text"
          value={title}
          onChange={(e) => setTitle(e.target.value)}
          placeholder="หัวข้อประกาศ..."
          className="w-full rounded-xl border border-slate-300 px-3.5 py-2 text-sm"
        />

        <textarea
          rows={3}
          value={bodyMd}
          onChange={(e) => setBodyMd(e.target.value)}
          placeholder="เนื้อหาประกาศ (รองรับ **ตัวหนา** และรายการหัวข้อย่อย)..."
          className="w-full rounded-xl border border-slate-300 px-3.5 py-2 text-sm"
        />

        <div className="flex flex-wrap items-center gap-2">
          <input
            type="text"
            value={linkLabel}
            onChange={(e) => setLinkLabel(e.target.value)}
            placeholder="ชื่อลิงก์สื่อ"
            className="rounded-lg border border-slate-300 px-3 py-1.5 text-xs"
          />
          <input
            type="url"
            value={linkUrl}
            onChange={(e) => setLinkUrl(e.target.value)}
            placeholder="https://..."
            className="min-w-[220px] flex-1 rounded-lg border border-slate-300 px-3 py-1.5 text-xs"
          />
          <button
            type="button"
            onClick={handleAddLink}
            className="rounded-lg bg-slate-200 px-3 py-1.5 text-xs font-semibold text-slate-800 hover:bg-slate-300"
          >
            + แนบลิงก์
          </button>
          <label className="inline-flex cursor-pointer items-center gap-1 rounded-lg border border-dashed border-blue-400 px-3 py-1.5 text-xs font-semibold text-blue-700 hover:bg-blue-50">
            <Paperclip className="h-3.5 w-3.5" /> แนบ PDF/รูป
            <input
              type="file"
              accept="application/pdf,image/jpeg,image/png,image/webp"
              className="hidden"
              onChange={(e) => handleFileUpload(e.target.files?.[0] || null)}
            />
          </label>
        </div>

        {attachments.length > 0 && (
          <div className="flex flex-wrap gap-2">
            {attachments.map((a, idx) => (
              <span
                key={idx}
                className="inline-flex items-center gap-1 rounded-full bg-blue-50 px-2.5 py-1 text-xs text-blue-800"
              >
                {a.label}
                <button
                  type="button"
                  onClick={() => setAttachments((p) => p.filter((_, i) => i !== idx))}
                  className="text-rose-600"
                >
                  ×
                </button>
              </span>
            ))}
          </div>
        )}

        <div className="flex flex-wrap items-center justify-between gap-3">
          <label className="inline-flex items-center gap-2 text-sm text-slate-700">
            <input type="checkbox" checked={pinned} onChange={(e) => setPinned(e.target.checked)} />
            ปักหมุดไว้บนสุดของหน้าสตรีม
          </label>
          <button
            type="button"
            disabled={busy || !title.trim()}
            onClick={handleCreate}
            className="inline-flex items-center gap-1.5 rounded-xl bg-blue-700 px-5 py-2 text-sm font-bold text-white hover:bg-blue-800 disabled:opacity-50"
          >
            <Plus className="h-4 w-4" /> โพสต์ประกาศ
          </button>
        </div>
        {msg && <p className="text-xs font-semibold text-emerald-700">{msg}</p>}
      </div>

      <div className="space-y-3">
        {items.map((item) => (
          <div
            key={item.id}
            className="flex flex-wrap items-start justify-between gap-3 rounded-2xl border border-slate-200 bg-white p-4"
          >
            <div className="min-w-0 flex-1">
              <div className="flex flex-wrap items-center gap-2">
                <span className="rounded bg-blue-50 px-2 py-0.5 text-xs font-semibold text-blue-800">
                  {item.subject_code && item.subject_code !== 'ALL'
                    ? getSubjectMeta(item.subject_code).shortName
                    : 'ทุกรายวิชา'}
                </span>
                <span className="rounded bg-slate-100 px-2 py-0.5 text-xs font-semibold text-slate-700">
                  {item.grade} ({(item.target_rooms || []).join(', ')})
                </span>
                <span className="font-bold text-slate-900">{item.title}</span>
              </div>
              <p className="mt-1 whitespace-pre-wrap text-xs text-slate-600">{item.body_md}</p>
            </div>
            <div className="flex items-center gap-1.5">
              <button
                type="button"
                onClick={() => togglePin(item)}
                className={`rounded-lg px-2.5 py-1.5 text-xs font-semibold ${
                  item.pinned ? 'bg-amber-100 text-amber-800' : 'bg-slate-100 text-slate-600'
                }`}
              >
                <Pin className="h-3.5 w-3.5" />
              </button>
              <button
                type="button"
                onClick={() => removeItem(item.id)}
                className="rounded-lg bg-rose-50 px-2.5 py-1.5 text-xs font-semibold text-rose-700 hover:bg-rose-100"
              >
                <Trash2 className="h-3.5 w-3.5" />
              </button>
            </div>
          </div>
        ))}
      </div>
    </div>
  );
}
