export type SubjectCode = 'TECH' | 'WORD' | 'EXCEL' | 'PPT';

export interface SubjectMeta {
  code: SubjectCode;
  shortName: string;
  fullName: string;
  description: string;
  examGradeKey: string | null; // null => uses student's own grade (ม.1/ม.2/ม.3)
  lessonGradeFilter: 'student_grade' | 'ทุกระดับ';
  accentClass: string;
  badgeText: string;
  extraUrl?: string;
  extraLabel?: string;
}

export const LMS_SUBJECTS: SubjectMeta[] = [
  {
    code: 'TECH',
    shortName: 'เทคโนโลยี (DT & CS)',
    fullName: 'การออกแบบและเทคโนโลยี & วิทยาการคำนวณ',
    description: 'บทเรียน 10 แผนตามระดับชั้น (ม.1 / ม.2 / ม.3) ครบ Pre-Test, ด่าน 4/5, ใบงาน และ Post-Test',
    examGradeKey: null,
    lessonGradeFilter: 'student_grade',
    accentClass: 'from-blue-900 to-indigo-800',
    badgeText: 'วิชาหลักตามระดับชั้น',
    extraUrl: 'https://kimman130gh.github.io/thai-typing-practice/',
    extraLabel: '⌨️ เปิดเว็บฝึกพิมพ์สัมผัส & มินิเกม 3 เกม',
  },
  {
    code: 'WORD',
    shortName: 'โปรแกรมประมวลผลคำ (Word)',
    fullName: 'วิชาการใช้งานโปรแกรมประมวลผลคำ (Microsoft Word)',
    description: 'พิมพ์สัมผัสภาษาไทย จัดเอกสารราชการ TH SarabunPSK 16pt ตาราง บันทึกข้อความ และส่งออก PDF',
    examGradeKey: 'วิชา MS Word',
    lessonGradeFilter: 'ทุกระดับ',
    accentClass: 'from-sky-800 to-blue-700',
    badgeText: 'วิชาเพิ่มเติม • MS Word',
    extraUrl: 'https://kimman130gh.github.io/thai-typing-practice/',
    extraLabel: '⌨️ เปิดเว็บฝึกพิมพ์สัมผัส & มินิเกม 3 เกม',
  },
  {
    code: 'EXCEL',
    shortName: 'โปรแกรมตารางคำนวณ (Excel)',
    fullName: 'วิชาการใช้งานโปรแกรมตารางคำนวณ (Microsoft Excel)',
    description: 'จัดตารางข้อมูล สูตร SUM/AVERAGE/MAX/MIN/IF/COUNTIF กราฟเล่าเรื่องข้อมูล และแดชบอร์ดสรุปผล',
    examGradeKey: 'วิชา MS Excel',
    lessonGradeFilter: 'ทุกระดับ',
    accentClass: 'from-emerald-800 to-green-700',
    badgeText: 'วิชาเพิ่มเติม • MS Excel',
  },
  {
    code: 'PPT',
    shortName: 'โปรแกรมนำเสนอ (PowerPoint)',
    fullName: 'วิชาการใช้งานโปรแกรมนำเสนอ (Microsoft PowerPoint)',
    description: 'ออกแบบสไลด์มืออาชีพ SmartArt, Transition/Animation, สไลด์ Interactive และ Pitching 3 นาที',
    examGradeKey: 'วิชา MS PowerPoint',
    lessonGradeFilter: 'ทุกระดับ',
    accentClass: 'from-orange-700 to-amber-600',
    badgeText: 'วิชาเพิ่มเติม • MS PowerPoint',
  },
];

export function getSubjectMeta(code: string | null | undefined): SubjectMeta {
  return LMS_SUBJECTS.find((s) => s.code === code) || LMS_SUBJECTS[0];
}
