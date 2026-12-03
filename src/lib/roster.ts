import type { StudentGender, StudentRosterRow } from '../types/lms.ts';

const MALE_PREFIXES = ['เด็กชาย', 'ด.ช.', 'นาย'];
const FEMALE_PREFIXES = ['เด็กหญิง', 'ด.ญ.', 'นางสาว', 'น.ส.', 'นาง'];

const GENDER_RANK: Record<StudentGender, number> = {
  male: 0,
  female: 1,
  other: 2,
};

export function extractGradeFromText(raw: string | null | undefined): string {
  const text = (raw || '').trim();
  if (!text) return '';
  const mThai = text.match(/มัธยมศึกษาปีที่\s*([1-6])/);
  if (mThai) return `ม.${mThai[1]}`;
  const mShort = text.match(/ม\.\s*([1-6])/);
  if (mShort) return `ม.${mShort[1]}`;
  const mCls = text.match(/CLS_M([1-6])/i);
  if (mCls) return `ม.${mCls[1]}`;
  return '';
}

export function extractRoomFromStudent(
  student: Pick<StudentRosterRow, 'grade_level' | 'classroom_id'>
): string {
  const gl = (student.grade_level || '').trim();
  const mThai = gl.match(/มัธยมศึกษาปีที่\s*([1-6])\s*\/\s*(\d+)/);
  if (mThai) return `ม.${mThai[1]}/${mThai[2]}`;
  const mShort = gl.match(/ม\.\s*([1-6])\s*\/\s*(\d+)/);
  if (mShort) return `ม.${mShort[1]}/${mShort[2]}`;
  const cid = (student.classroom_id || '').trim();
  const mCls = cid.match(/CLS_M([1-6])_(\d+)/i);
  if (mCls) return `ม.${mCls[1]}/${mCls[2]}`;
  return gl || cid;
}

export function detectGender(
  titlePrefix?: string | null,
  fallbackName?: string | null
): StudentGender {
  const candidates = [(titlePrefix || '').trim(), (fallbackName || '').trim()].filter(Boolean);
  for (const text of candidates) {
    if (MALE_PREFIXES.some((p) => text.startsWith(p))) return 'male';
    if (FEMALE_PREFIXES.some((p) => text.startsWith(p))) return 'female';
  }
  return 'other';
}

export function formatStudentFullName(
  titlePrefix?: string | null,
  name?: string | null
): string {
  const cleanName = (name || '').trim();
  const cleanPrefix = (titlePrefix || '').trim();
  if (!cleanPrefix) return cleanName;
  if (cleanName.startsWith(cleanPrefix)) return cleanName;
  return `${cleanPrefix}${cleanName}`;
}

export function compareStudentCodes(a: string, b: string): number {
  const numA = /^\d+$/.test(a) ? Number(a) : Number.NaN;
  const numB = /^\d+$/.test(b) ? Number(b) : Number.NaN;
  if (!Number.isNaN(numA) && !Number.isNaN(numB) && numA !== numB) {
    return numA - numB;
  }
  return a.localeCompare(b, 'th', { numeric: true });
}

export function compareByGenderAndCode(
  a: { gender: StudentGender; studentCode: string; room: string },
  b: { gender: StudentGender; studentCode: string; room: string },
  groupByRoom = false
): number {
  if (groupByRoom && a.room !== b.room) {
    return a.room.localeCompare(b.room, 'th', { numeric: true });
  }
  const ga = GENDER_RANK[a.gender];
  const gb = GENDER_RANK[b.gender];
  if (ga !== gb) return ga - gb;
  return compareStudentCodes(a.studentCode, b.studentCode);
}
