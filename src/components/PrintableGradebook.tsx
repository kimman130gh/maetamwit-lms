import type { GradebookConfig, GradebookRow, LmsWorksheet } from '../types/lms.ts';

interface Props {
  config: GradebookConfig;
  roomLabel: string;
  worksheets: LmsWorksheet[];
  rows: GradebookRow[];
}

export function PrintableGradebook({ config, roomLabel, worksheets, rows }: Props) {
  return (
    <div className="a4-print-sheet hidden print-only bg-white p-4 text-black">
      <div className="text-center">
        <h1>{config.school_name || 'โรงเรียนแม่ต๋ำตาดควันวิทยาคม'}</h1>
        <h2>
          แบบรายงานผลการเรียน (สมุดพกคะแนน / ปพ.5) รายวิชา {config.subject_name}
        </h2>
        <p>
          ระดับชั้น {config.grade} • ห้อง {roomLabel} • ปีการศึกษา {config.academic_year} ภาคเรียนที่ {config.term}
        </p>
      </div>

      <table className="mt-3 w-full border-collapse border border-black">
        <thead>
          <tr>
            <th className="border border-black p-1 text-center">ที่</th>
            <th className="border border-black p-1 text-center">รหัส</th>
            <th className="border border-black p-1 text-left">ชื่อ-นามสกุล</th>
            <th className="border border-black p-1 text-center">ใบงาน ({config.weights_json.worksheets})</th>
            <th className="border border-black p-1 text-center">หลังเรียน ({config.weights_json.post_tests})</th>
            <th className="border border-black p-1 text-center">ท้ายหน่วย ({config.weights_json.unit_tests})</th>
            <th className="border border-black p-1 text-center">กลางภาค ({config.weights_json.midterm})</th>
            <th className="border border-black p-1 text-center">ปลายภาค ({config.weights_json.final})</th>
            <th className="border border-black p-1 text-center">รวม 100</th>
            <th className="border border-black p-1 text-center">เกรด</th>
          </tr>
        </thead>
        <tbody>
          {rows.map((r, idx) => (
            <tr key={r.studentCode}>
              <td className="border border-black p-1 text-center">{idx + 1}</td>
              <td className="border border-black p-1 text-center">{r.studentCode}</td>
              <td className="border border-black p-1">{r.fullName}</td>
              <td className="border border-black p-1 text-center">{r.categoryWeighted.worksheets}</td>
              <td className="border border-black p-1 text-center">{r.categoryWeighted.post_tests}</td>
              <td className="border border-black p-1 text-center">{r.categoryWeighted.unit_tests}</td>
              <td className="border border-black p-1 text-center">{r.categoryWeighted.midterm}</td>
              <td className="border border-black p-1 text-center">{r.categoryWeighted.final}</td>
              <td className="border border-black p-1 text-center font-bold">{r.weightedTotal}</td>
              <td className="border border-black p-1 text-center font-bold">{r.thaiGrade}</td>
            </tr>
          ))}
        </tbody>
      </table>

      <div className="mt-2">
        จำนวนนักเรียนทั้งหมด {rows.length} คน | จำนวนใบงานในระบบ {worksheets.length} ชุด
      </div>

      <table className="mt-8 w-full border-collapse">
        <tbody>
          <tr>
            <td className="w-1/2 p-3 text-center">
              ลงชื่อ .................................................... ครูผู้สอน
              <br />({config.teacher_name || 'นายนิรุด ไชยเกษม'})
            </td>
            <td className="w-1/2 p-3 text-center">
              ลงชื่อ .................................................... หัวหน้ากลุ่มสาระฯ
              <br />({config.head_dept_name || '............................................'})
            </td>
          </tr>
          <tr>
            <td className="w-1/2 p-3 text-center">
              ลงชื่อ .................................................... หัวหน้างานวิชาการ
              <br />({config.academic_head_name || '............................................'})
            </td>
            <td className="w-1/2 p-3 text-center">
              ลงชื่อ .................................................... ผู้อำนวยการสถานศึกษา
              <br />({config.director_name || '............................................'})
            </td>
          </tr>
        </tbody>
      </table>
    </div>
  );
}
