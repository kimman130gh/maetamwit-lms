import type { LmsLesson, LmsSubmission, LmsWorksheet, StudentProfile } from '../types/lms.ts';

interface Props {
  student: StudentProfile;
  lesson: LmsLesson;
  worksheet: LmsWorksheet;
  submission: LmsSubmission;
  preScore: { score: number; max: number } | null;
  postScore: { score: number; max: number } | null;
}

export function PrintableWorksheet({
  student,
  lesson,
  worksheet,
  submission,
  preScore,
  postScore,
}: Props) {
  const answers = submission.answers_json || {};

  return (
    <div className="a4-print-sheet hidden print-only bg-white p-6 text-black">
      <div className="text-center">
        <h1>โรงเรียนแม่ต๋ำตาดควันวิทยาคม อำเภอพญาเม็งราย จังหวัดเชียงราย</h1>
        <h2>{worksheet.title}</h2>
        <p>
          รายวิชา การออกแบบและเทคโนโลยี &amp; วิทยาการคำนวณ ชั้น {lesson.grade} | ตัวชี้วัด : {lesson.indicators}
        </p>
      </div>

      <table className="mt-3 w-full border-collapse border border-black">
        <tbody>
          <tr>
            <td className="border border-black p-2">
              <strong>ชื่อ-สกุล:</strong> {student.fullName} &nbsp; <strong>เลขประจำตัว:</strong> {student.studentCode} &nbsp; <strong>ห้อง:</strong> {student.room}
            </td>
            <td className="border border-black p-2">
              <strong>Pre-test:</strong> {preScore ? `${preScore.score}/${preScore.max}` : '-'} |{' '}
              <strong>Post-test:</strong> {postScore ? `${postScore.score}/${postScore.max}` : '-'} |{' '}
              <strong>ใบงาน:</strong> {submission.final_score ?? '-'}/{worksheet.max_total_score}
            </td>
          </tr>
        </tbody>
      </table>

      <div className="mt-4 space-y-3">
        {worksheet.schema_json.map((b) => {
          if (b.type === 'section_header') {
            return (
              <h3 key={b.id} className="mt-3 border-b border-black pb-0.5">
                {b.label}
              </h3>
            );
          }
          const val = answers[b.id];
          return (
            <div key={b.id} className="space-y-1">
              <div>
                <strong>{b.label}</strong>
              </div>
              {b.type === 'table_fill' && Array.isArray(val) ? (
                <table className="w-full border-collapse border border-black">
                  <thead>
                    <tr>
                      {(b.columns || []).map((c) => (
                        <th key={c.key} className="border border-black p-1.5 text-left">
                          {c.label}
                        </th>
                      ))}
                    </tr>
                  </thead>
                  <tbody>
                    {(val as Array<Record<string, string>>).map((row, idx) => (
                      <tr key={idx}>
                        {(b.columns || []).map((c) => (
                          <td key={c.key} className="border border-black p-1.5">
                            {row[c.key] || '-'}
                          </td>
                        ))}
                      </tr>
                    ))}
                  </tbody>
                </table>
              ) : (
                <div className="pl-3">
                  คำตอบ: {Array.isArray(val) ? val.join(', ') : String(val || '-')}
                </div>
              )}
            </div>
          );
        })}
      </div>

      <table className="mt-6 w-full border-collapse border border-black">
        <tbody>
          <tr>
            <td className="w-2/3 border border-black p-2">
              <strong>ความเห็นครูผู้สอน:</strong>{' '}
              {submission.teacher_feedback || submission.ai_feedback || 'ผ่านเกณฑ์การประเมิน'}
            </td>
            <td className="border border-black p-2 text-center">
              ลงชื่อ ....................................... ครูผู้สอน
              <br />
              (นายนิรุด ไชยเกษม)
            </td>
          </tr>
        </tbody>
      </table>
    </div>
  );
}
