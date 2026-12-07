-- =========================================================================
-- Maetamwit LMS — 3 Dedicated Office Courses (MS Word, MS Excel, MS PowerPoint)
-- 15 Lessons (5/subject), 30 Sub-Topics, 150 Length-Balanced Checkpoint Quizzes,
-- 15 Paperless Worksheets, Gradebook Configs & Announcements
-- Prerequisite: Run 202612030002_add_subjects_and_enrollments.sql & seed_office_exams.sql first
-- =========================================================================
BEGIN;

INSERT INTO public.lms_lessons (
  id, subject_code, grade, unit_no, unit_title, lesson_no, title, indicators,
  summary_md, cover_image_url, resources_json, pre_exam_id, post_exam_id,
  published, published_rooms, require_worksheet_for_post
) VALUES (
  'WORD_L01', 'WORD', 'ทุกระดับ', 1, 'หน่วยที่ 1 : พื้นฐานโปรแกรมประมวลผลคำและการพิมพ์สัมผัสภาษาไทย', 1,
  'รู้จัก Microsoft Word, แป้นเหย้าสัมผัส & การจัดการไฟล์เอกสาร', 'ว 4.2 (โปรแกรมประมวลผลคำ • แผนที่ 1)', '### สรุปสาระสำคัญ
- **Microsoft Word** คือโปรแกรมประมวลผลคำ (Word Processing) สำหรับสร้าง แก้ไข จัดรูปแบบ และพิมพ์เอกสาร รายงาน และบันทึกข้อความ
- **การพิมพ์สัมผัสภาษาไทย (แป้นเกษมณี):** มือซ้ายวางบนแป้น **ฟ ห ก ด** มือขวาวางบนแป้น **่ า ส ว** นิ้วโป้งกด **Spacebar**
- **คีย์ลัดพื้นฐานที่ต้องจำ:** `Ctrl+S` (บันทึก), `Ctrl+Z` (ย้อนกลับ), `Ctrl+C`/`Ctrl+V` (คัดลอก/วาง), `Ctrl+P` (สั่งพิมพ์) และความต่างระหว่าง `.docx` (แก้ไขต่อได้) กับ `.pdf` (ล็อกหน้าไม่ให้เพี้ยน)',
  'illustrations/word-l01.svg', '[{"title": "เว็บฝึกพิมพ์สัมผัสภาษาไทย & มินิเกม 3 เกม (โรงเรียนแม่ต๋ำตาดควันวิทยาคม)", "url": "https://kimman130gh.github.io/thai-typing-practice/", "provider": "Maetamwit Typing", "type": "practice", "description": "ฝึกแป้นเหย้า 6 ด่าน มินิเกม 3 เกม และแบบทดสอบวัดผล"}, {"title": "Microsoft Support — เริ่มต้นใช้งาน Microsoft Word", "url": "https://support.microsoft.com/th-th/word/", "provider": "Microsoft", "type": "article", "description": "คู่มือใช้งานแถบ Ribbon และการบันทึกไฟล์เอกสาร"}]'::jsonb,
  'WORD_P01_PRE', 'WORD_P01_POST',
  true, ARRAY['ทั้งหมด'], false
) ON CONFLICT (id) DO UPDATE SET
  subject_code = EXCLUDED.subject_code,
  grade = EXCLUDED.grade,
  title = EXCLUDED.title,
  indicators = EXCLUDED.indicators,
  summary_md = EXCLUDED.summary_md,
  cover_image_url = EXCLUDED.cover_image_url,
  resources_json = EXCLUDED.resources_json,
  pre_exam_id = EXCLUDED.pre_exam_id,
  post_exam_id = EXCLUDED.post_exam_id,
  updated_at = now();

INSERT INTO public.lms_lesson_topics (
  id, lesson_id, topic_no, title, content_md, image_url, resources_json, quiz_questions_json, pass_score
) VALUES (
  'WORD_L01_T1', 'WORD_L01', 1, 'หัวข้อที่ 1 : หน้าต่าง MS Word, แถบ Ribbon และการพิมพ์สัมผัสแป้นเหย้า',
  '#### 1. ส่วนประกอบสำคัญของหน้าต่าง MS Word
- **แถบริบบอน (Ribbon):** รวมแท็บคำสั่งหลัก เช่น หน้าแรก (Home), แทรก (Insert), เค้าโครง (Layout), การอ้างอิง (References)
- **แถบเครื่องมือด่วน (Quick Access Toolbar):** ปุ่มบันทึก, ย้อนกลับ (Undo), ทำซ้ำ (Redo) ด้านบนซ้าย
- **แถบสถานะ (Status Bar):** แสดงเลขหน้า จำนวนคำ (Word Count) และปุ่มย่อ-ขยายหน้ากระดาษ

#### 2. แป้นเหย้าภาษาไทย (Home Row)
- มือซ้าย: **ฟ ห ก ด** (นิ้วชี้แตะปุ่มนูน ด) | มือขวา: **่ า ส ว** (นิ้วชี้แตะปุ่มนูน ่) | นิ้วหัวแม่มือ: **Spacebar**', 'illustrations/word-l01.svg', '[{"title": "ฝึกวางนิ้วแป้นเหย้าออนไลน์ทันที", "url": "https://kimman130gh.github.io/thai-typing-practice/", "provider": "Maetamwit Typing", "type": "practice", "description": "ฝึกด่าน 1–6 และเล่นมินิเกมเจาะลูกโป่งจำแป้นนิ้ว"}]'::jsonb,
  '[{"id": "q1", "question": "โปรแกรม Microsoft Word จัดอยู่ในกลุ่มซอฟต์แวร์ประยุกต์ประเภทใด?", "choices": ["โปรแกรมประมวลผลคำ (Word Processing) สำหรับสร้างและจัดรูปแบบเอกสาร", "โปรแกรมระบบปฏิบัติการสำหรับควบคุมฮาร์ดแวร์และหน่วยความจำเครื่อง", "โปรแกรมตัดต่อวิดีโอความละเอียดสูงสำหรับสร้างภาพยนตร์แอนิเมชัน", "โปรแกรมตารางคำนวณ (Spreadsheet) สำหรับวิเคราะห์สูตรบัญชีและกราฟ"]}, {"id": "q2", "question": "ตำแหน่งแป้นเหย้า (Home Row) ของมือซ้ายและมือขวาบนแป้นพิมพ์ไทยเกษมณีคือข้อใด?", "choices": ["มือซ้ายวางบนแป้น ผ ป แ อ และมือขวาวางบนแป้น ิ ื ท ม", "มือซ้ายวางบนแป้น ๆ ไ ำ พ และมือขวาวางบนแป้น ะ ั ี ร", "มือซ้ายวางบนแป้น ภ ถ ุ ึ และมือขวาวางบนแป้น ค ต จ ข", "มือซ้ายวางบนแป้น ฟ ห ก ด และมือขวาวางบนแป้น ่ า ส ว"]}, {"id": "q3", "question": "แถบสถานะ (Status Bar) ด้านล่างสุดของหน้าต่าง MS Word แสดงข้อมูลสำคัญใดแก่ผู้ใช้งาน?", "choices": ["หมายเลขหน้าปัจจุบัน จำนวนคำทั้งหมดในเอกสาร และแถบซูมย่อ-ขยาย", "รายชื่อไฟล์เพลงและคลิปวิดีโอทั้งหมดที่จัดเก็บอยู่ในเครื่องคอมพิวเตอร์", "รหัสผ่านบัญชีอีเมลของนักเรียนและประวัติการเข้าชมเว็บไซต์ทั้งหมด", "อุณหภูมิของซีพียู ความเร็วพัดลม และปริมาณแบตเตอรี่ของลำโพง"]}, {"id": "q4", "question": "หากต้องการพิมพ์อักษรตัวบนของปุ่มบนแป้นพิมพ์ภาษาไทย (เช่น ศ ษ โ) ต้องกดปุ่มใดร่วมด้วย?", "choices": ["กดปุ่ม Shift ค้างไว้ด้วยนิ้วก้อยมือฝั่งตรงข้ามแล้วกดปุ่มอักษรนั้น", "กดปุ่ม Delete ค้างไว้ด้วยนิ้วนางขวาแล้วกดปุ่มอักษรนั้น", "กดปุ่ม Spacebar ค้างไว้ด้วยนิ้วหัวแม่มือแล้วกดปุ่มอักษรนั้น", "กดปุ่ม Escape ค้างไว้ด้วยนิ้วก้อยซ้ายแล้วกดปุ่มอักษรนั้น"]}, {"id": "q5", "question": "แถบคำสั่งใดบน Ribbon ที่รวมเครื่องมือจัดแบบอักษร ตัวหนา สีข้อความ และการจัดย่อหน้า?", "choices": ["แท็บ การส่งจดหมาย (Mailings)", "แท็บ ตรวจทาน (Review)", "แท็บ นักพัฒนา (Developer)", "แท็บ หน้าแรก (Home)"]}]'::jsonb, 4
) ON CONFLICT (id) DO UPDATE SET
  title = EXCLUDED.title,
  content_md = EXCLUDED.content_md,
  image_url = EXCLUDED.image_url,
  resources_json = EXCLUDED.resources_json,
  quiz_questions_json = EXCLUDED.quiz_questions_json,
  pass_score = EXCLUDED.pass_score,
  updated_at = now();

INSERT INTO public.lms_lesson_topics (
  id, lesson_id, topic_no, title, content_md, image_url, resources_json, quiz_questions_json, pass_score
) VALUES (
  'WORD_L01_T2', 'WORD_L01', 2, 'หัวข้อที่ 2 : คีย์ลัดประหยัดเวลาและการบันทึกไฟล์ .docx vs .pdf',
  '#### 1. คีย์ลัดพื้นฐาน 7 ปุ่มที่ต้องใช้ให้คล่อง
- **`Ctrl + S`** บันทึกงาน | **`Ctrl + Z`** ย้อนกลับ (Undo) | **`Ctrl + Y`** ทำซ้ำ (Redo)
- **`Ctrl + C`** คัดลอก | **`Ctrl + X`** ตัด | **`Ctrl + V`** วาง | **`Ctrl + A`** เลือกทั้งหมด

#### 2. ความต่างระหว่าง Save กับ Save As และไฟล์ `.docx` กับ `.pdf`
- **Save:** บันทึกทับไฟล์เดิม | **Save As:** บันทึกเป็นไฟล์ชื่อใหม่ ตำแหน่งใหม่ หรือเปลี่ยนชนิดไฟล์
- **`.docx`:** ไฟล์ต้นฉบับของ MS Word สำหรับเปิดกลับมาแก้ไขต่อ
- **`.pdf`:** ไฟล์สำหรับส่งงานหรือส่งพิมพ์ ช่วยล็อกฟอนต์ ระยะขอบ และตำแหน่งภาพไม่ให้เพี้ยนบนเครื่องอื่น', 'illustrations/word-l01.svg', '[{"title": "Microsoft Support — แป้นพิมพ์ลัดใน MS Word", "url": "https://support.microsoft.com/th-th/word/", "provider": "Microsoft", "type": "article", "description": "รวมคีย์ลัดช่วยพิมพ์และจัดการเอกสารให้เร็วขึ้นสองเท่า"}]'::jsonb,
  '[{"id": "q1", "question": "หากเผลอกดลบย่อหน้าสำคัญหายไปใน MS Word ควรกดคีย์ลัดใดทันทีเพื่อกู้ข้อความคืน?", "choices": ["กดปุ่ม Ctrl + P (Print) เพื่อเปิดหน้าต่างสั่งพิมพ์กระดาษ", "กดปุ่ม Ctrl + N (New) เพื่อสร้างหน้าเอกสารเปล่าขึ้นมาใหม่", "กดปุ่ม Ctrl + Z (Undo) เพื่อย้อนกลับคำสั่งล่าสุดทันที", "กดปุ่ม Ctrl + E (Center) เพื่อจัดข้อความให้อยู่กึ่งกลางหน้า"]}, {"id": "q2", "question": "คำสั่ง Save กับ Save As ในโปรแกรม MS Word แตกต่างกันอย่างไร?", "choices": ["Save ใช้ล็อกรหัสผ่านไฟล์ ส่วน Save As ใช้ลบไฟล์ออกจากเครื่อง", "Save บันทึกทับไฟล์เดิม ส่วน Save As ใช้ตั้งชื่อไฟล์ใหม่หรือเปลี่ยนชนิดไฟล์", "Save ใช้สำหรับส่งอีเมลทันที ส่วน Save As ใช้สั่งพิมพ์กระดาษ", "Save ใช้ได้เฉพาะไฟล์รูปภาพ ส่วน Save As ใช้ได้เฉพาะไฟล์เสียง"]}, {"id": "q3", "question": "เหตุใดก่อนส่งไฟล์รายงานให้ครูหรือร้านถ่ายเอกสาร จึงควรส่งออกสำรองเป็นไฟล์ `.pdf`?", "choices": ["ช่วยตรวจและแก้คำสะกดผิดภาษาไทยทุกคำในเอกสารให้เองอัตโนมัติ", "ช่วยล็อกฟอนต์ ระยะขอบ และการจัดวางภาพไม่ให้เพี้ยนเมื่อเปิดบนเครื่องอื่น", "ช่วยให้ผู้รับไฟล์สามารถเปลี่ยนธีมสีของโปรแกรมคอมพิวเตอร์ได้ทันที", "ช่วยขยายขนาดไฟล์ให้ใหญ่ขึ้นสิบเท่าเพื่อเพิ่มความละเอียดตัวอักษร"]}, {"id": "q4", "question": "คีย์ลัดชุดใดใช้สำหรับ ''ตัด (Cut)'' ข้อความแล้วย้ายไป ''วาง (Paste)'' ในตำแหน่งใหม่?", "choices": ["กด Ctrl + X เพื่อตัดข้อความ และกด Ctrl + V เพื่อวางตำแหน่งใหม่", "กด Ctrl + B เพื่อตัดข้อความ และกด Ctrl + U เพื่อวางตำแหน่งใหม่", "กด Ctrl + L เพื่อตัดข้อความ และกด Ctrl + R เพื่อวางตำแหน่งใหม่", "กด Ctrl + F เพื่อตัดข้อความ และกด Ctrl + H เพื่อวางตำแหน่งใหม่"]}, {"id": "q5", "question": "วิธีตั้งชื่อไฟล์รายงาน MS Word ที่ดีและค้นหาได้ง่ายที่สุดคือข้อใด?", "choices": ["Document1.docx ใช้ชื่อเริ่มต้นของโปรแกรมทุกไฟล์เหมือนกันหมด", "งานใหม่(1)(2)(finalจริงๆ).docx เพื่อบอกว่าเป็นไฟล์ล่าสุด", "M1_2_03185_ReportWord.docx ระบุชั้น รหัส และชื่องานชัดเจน", "asdf1234.docx พิมพ์ตัวอักษรสุ่มให้สั้นที่สุดเพื่อประหยัดเวลา"]}]'::jsonb, 4
) ON CONFLICT (id) DO UPDATE SET
  title = EXCLUDED.title,
  content_md = EXCLUDED.content_md,
  image_url = EXCLUDED.image_url,
  resources_json = EXCLUDED.resources_json,
  quiz_questions_json = EXCLUDED.quiz_questions_json,
  pass_score = EXCLUDED.pass_score,
  updated_at = now();

INSERT INTO public.lms_worksheets (
  id, subject_code, grade, lesson_id, title, instructions, published, published_rooms,
  max_auto_score, max_written_score, max_total_score, schema_json, rubric_json
) VALUES (
  'WORD_W01', 'WORD', 'ทุกระดับ', 'WORD_L01', 'ใบงาน Word ที่ 1 : แป้นเหย้าสัมผัส คีย์ลัด และการจัดการไฟล์ .docx / .pdf', 'สรุปการใช้คีย์ลัดและแยกความแตกต่างระหว่างไฟล์ .docx กับ .pdf พร้อมบันทึกผลฝึกพิมพ์ (K=4, P=4, A=2 รวม 10 คะแนน)',
  true, ARRAY['ทั้งหมด'],
  3, 7, 10,
  '[{"id": "ww1_sec1", "type": "section_header", "label": "ตอนที่ 1 : ตารางวิเคราะห์คีย์ลัดสำคัญใน Microsoft Word", "description": "เลือกคีย์ลัดที่ใช้งานจริง 2 คีย์ลัด แล้วระบุหน้าที่และสถานการณ์การใช้งานจริง"}, {"id": "ww1_table", "type": "table_fill", "label": "ตารางสรุปคีย์ลัดคู่ใจใน MS Word (2 คีย์ลัด)", "required": true, "points": 3, "grading": "ai_rubric", "columns": [{"key": "shortcut", "label": "คีย์ลัด", "placeholder": "เช่น Ctrl + S / Ctrl + Z / Ctrl + C"}, {"key": "func", "label": "หน้าที่ของคำสั่ง", "placeholder": "เช่น บันทึกไฟล์ / ย้อนกลับคำสั่งล่าสุด"}, {"key": "use", "label": "สถานการณ์ที่นำมาใช้จริง", "placeholder": "เช่น กดบันทึกทุก 5 นาทีกันไฟดับ"}], "presetRows": [{"shortcut": "", "func": "", "use": ""}, {"shortcut": "", "func": "", "use": ""}]}, {"id": "ww1_sec2", "type": "section_header", "label": "ตอนที่ 2 : ความรู้แป้นเหย้าและการจัดการไฟล์", "description": "ตอบคำถามตรวจสอบความเข้าใจ"}, {"id": "ww1_auto1", "type": "choice_single", "label": "คีย์ลัดใดใช้บันทึกความเปลี่ยนแปลงลงไฟล์เอกสาร MS Word ทันที?", "options": ["Ctrl + S", "Ctrl + P", "Ctrl + X"], "required": true, "points": 2, "grading": "auto"}, {"id": "ww1_auto2", "type": "choice_single", "label": "ไฟล์นามสกุลใดเหมาะสำหรับส่งงานหรือส่งพิมพ์เพื่อไม่ให้ฟอนต์และหน้ากระดาษเพี้ยน?", "options": [".pdf", ".txt", ".mp3"], "required": true, "points": 1, "grading": "auto"}, {"id": "ww1_short", "type": "short_text", "label": "ตั้งชื่อไฟล์รายงาน MS Word ตามหลักที่ดีสำหรับตนเอง 1 ชื่อ (ระบุชั้น รหัส และหัวข้องาน)", "placeholder": "เช่น M1_2_03185_WordLesson1.docx", "required": true, "points": 1, "grading": "ai_rubric"}, {"id": "ww1_long", "type": "long_text", "label": "อธิบายความแตกต่างระหว่างการบันทึกเป็นไฟล์ `.docx` กับ `.pdf` และบอกว่าเหตุใดจึงควรเก็บไว้ทั้งสองไฟล์", "placeholder": ".docx ใช้สำหรับ... ส่วน .pdf ใช้สำหรับ...", "required": true, "points": 1, "grading": "ai_rubric"}, {"id": "ww1_sec3", "type": "section_header", "label": "ตอนที่ 3 : สะท้อนคิดหลังปฏิบัติการ (Reflection & AAR)", "description": "เขียนสรุปทักษะโปรแกรมสำนักงานที่ทำได้สำเร็จในคาบนี้ (ด้านคุณลักษณะ A : 2 คะแนน)"}, {"id": "ww1_aar_proud", "type": "long_text", "label": "1. ทักษะใหม่ที่ทำสำเร็จและสามารถนำไปประยุกต์ใช้ในงานเรียนหรือชีวิตจริงได้คืออะไร?", "placeholder": "เล่าสิ่งที่ทำสำเร็จ ปุ่มลัดหรือเครื่องมือที่ชอบ และแนวทางนำไปใช้งานจริง...", "required": true, "points": 2, "grading": "ai_rubric"}, {"id": "ww1_aar_feel", "type": "choice_single", "label": "2. ความมั่นใจในการใช้งานเครื่องมือบทนี้", "options": ["มั่นใจมาก ทำเองได้คล่อง", "ทำได้ส่วนใหญ่ แต่อยากฝึกซ้ำเพิ่ม", "อยากให้ครูสาธิตซ้ำเพิ่มเติม"], "required": true, "points": 0}]'::jsonb, '[{"block_id": "ww1_table", "title": "ระบุคีย์ลัด หน้าที่ และสถานการณ์ใช้จริงครบ 2 รายการ", "kpa_dim": "P", "max_score": 3, "grading_owner": "ai", "criteria_levels": {"excellent": "กรอกครบ 2 รายการ ถูกต้อง สอดคล้องกับการปฏิบัติจริง", "good": "กรอกครบ 2 รายการ แต่รายละเอียดบางช่องยังสั้น", "improve": "กรอกไม่ครบหรือคลาดเคลื่อนจากหลักการ"}}, {"block_id": "ww1_short", "title": "ตั้งชื่อไฟล์สื่อความหมายถูกต้องตามรูปแบบ .docx", "kpa_dim": "K", "max_score": 1, "grading_owner": "ai", "criteria_levels": {"excellent": "ตอบถูกต้องชัดเจน", "good": "ตอบใกล้เคียง", "improve": "ไม่ถูกต้อง"}}, {"block_id": "ww1_long", "title": "เปรียบเทียบ .docx กับ .pdf ได้ถูกต้องชัดเจน", "kpa_dim": "K", "max_score": 1, "grading_owner": "ai", "criteria_levels": {"excellent": "อธิบายขั้นตอนหรือเหตุผลชัดเจน", "good": "อธิบายได้พอเข้าใจ", "improve": "ขาดรายละเอียด"}}, {"block_id": "ww1_aar_proud", "title": "สะท้อนคิด AAR ท้ายคาบ", "kpa_dim": "A", "max_score": 2, "grading_owner": "ai", "criteria_levels": {"excellent": "สะท้อนความสำเร็จและแนวทางประยุกต์ชัดเจน", "good": "สะท้อนคิดตรงกิจกรรม", "improve": "สั้นเกินไป"}}]'::jsonb
) ON CONFLICT (id) DO UPDATE SET
  subject_code = EXCLUDED.subject_code,
  grade = EXCLUDED.grade,
  title = EXCLUDED.title,
  instructions = EXCLUDED.instructions,
  max_auto_score = EXCLUDED.max_auto_score,
  max_written_score = EXCLUDED.max_written_score,
  max_total_score = EXCLUDED.max_total_score,
  schema_json = EXCLUDED.schema_json,
  rubric_json = EXCLUDED.rubric_json,
  updated_at = now();

INSERT INTO public.lms_lessons (
  id, subject_code, grade, unit_no, unit_title, lesson_no, title, indicators,
  summary_md, cover_image_url, resources_json, pre_exam_id, post_exam_id,
  published, published_rooms, require_worksheet_for_post
) VALUES (
  'WORD_L02', 'WORD', 'ทุกระดับ', 1, 'หน่วยที่ 1 : พื้นฐานโปรแกรมประมวลผลคำและการพิมพ์สัมผัสภาษาไทย', 2,
  'จัดรูปแบบตัวอักษรมาตรฐานราชการ (TH SarabunPSK 16pt) & ย่อหน้า', 'ว 4.2 (โปรแกรมประมวลผลคำ • แผนที่ 2)', '### สรุปสาระสำคัญ
- **มาตรฐานฟอนต์เอกสารไทย:** ใช้ **`TH SarabunPSK`** เนื้อหาทั่วไป **`16 pt`**, หัวข้อรอง `16–18 pt` ตัวหนา, ชื่อเรื่อง `18–20 pt` ตัวหนา
- **การจัดแนวข้อความ (Alignment):** ชิดซ้าย (`Ctrl+L`), กึ่งกลาง (`Ctrl+E`), ชิดขวา (`Ctrl+R`), และ **กระจายแบบไทย (Thai Distributed)** ที่จัดขอบซ้าย-ขวาตรงสวยโดยไม่ยืดช่องไฟจนห่างเกิน
- **ย่อหน้าและหัวข้อย่อย:** ใช้ปุ่ม **Tab / First Line Indent** บนไม้บรรทัดแทนการเคาะ Spacebar หลายๆ ครั้ง และใช้ **Bullets / Numbering** จัดรายการให้อ่านง่าย',
  'illustrations/word-l02.svg', '[{"title": "Microsoft Support — การจัดรูปแบบข้อความและย่อหน้าใน Word", "url": "https://support.microsoft.com/th-th/word/", "provider": "Microsoft", "type": "article", "description": "เทคนิคตั้งระยะห่างบรรทัด ย่อหน้า และ Format Painter"}]'::jsonb,
  'WORD_P02_PRE', 'WORD_P02_POST',
  false, ARRAY['ทั้งหมด'], false
) ON CONFLICT (id) DO UPDATE SET
  subject_code = EXCLUDED.subject_code,
  grade = EXCLUDED.grade,
  title = EXCLUDED.title,
  indicators = EXCLUDED.indicators,
  summary_md = EXCLUDED.summary_md,
  cover_image_url = EXCLUDED.cover_image_url,
  resources_json = EXCLUDED.resources_json,
  pre_exam_id = EXCLUDED.pre_exam_id,
  post_exam_id = EXCLUDED.post_exam_id,
  updated_at = now();

INSERT INTO public.lms_lesson_topics (
  id, lesson_id, topic_no, title, content_md, image_url, resources_json, quiz_questions_json, pass_score
) VALUES (
  'WORD_L02_T1', 'WORD_L02', 1, 'หัวข้อที่ 1 : ฟอนต์มาตรฐานไทย TH SarabunPSK 16pt และ Format Painter',
  '#### 1. กฎฟอนต์มาตรฐานเอกสารราชการและรายงานไทย
- ชื่อฟอนต์มาตรฐาน: **`TH SarabunPSK`** (เขียนติดกัน)
- ขนาดตัวอักษรเนื้อหาทั่วไปและตาราง: **`16 pt`**
- ขนาดหัวข้อหลัก/ชื่อรายงาน: **`18–20 pt` ตัวหนา (`Ctrl+B`)**

#### 2. เครื่องมือคัดลอกรูปแบบ (Format Painter — รูปแปรงทาสี)
ใช้คัดลอกฟอนต์ ขนาด สี และความหนาจากข้อความต้นแบบไปทาลงบนข้อความอื่นได้ในคลิกเดียว (ดับเบิลคลิกที่รูปแปรงเพื่อทาได้หลายจุดต่อเนื่อง!)', 'illustrations/word-l02.svg', '[{"title": "Microsoft Word — วิธีใช้ Format Painter คัดลอกรูปแบบ", "url": "https://support.microsoft.com/th-th/word/", "provider": "Microsoft", "type": "article", "description": "ประหยัดเวลาจัดฟอนต์ทั้งเอกสารให้เหมือนกันทุกหัวข้อ"}]'::jsonb,
  '[{"id": "q1", "question": "ฟอนต์และขนาดตัวอักษรมาตรฐานสำหรับเนื้อหาหลักในรายงานและเอกสารราชการไทยคือข้อใด?", "choices": ["ฟอนต์ TH SarabunPSK ขนาด 16 พอยต์", "ฟอนต์ Impact ตัวหนาขนาด 9 พอยต์", "ฟอนต์ Comic Sans MS ขนาด 10 พอยต์", "ฟอนต์ Times New Roman ขนาด 28 พอยต์"]}, {"id": "q2", "question": "เครื่องมือ ''Format Painter'' (สัญลักษณ์รูปแปรงทาสี) ในแท็บหน้าแรกของ MS Word ใช้ทำอะไร?", "choices": ["คัดลอกรูปแบบฟอนต์ ขนาด และสีไปวางทับข้อความอื่น", "วาดภาพระบายสีลงบนพื้นหลังหน้ากระดาษแทนโปรแกรม Paint", "เปลี่ยนรูปภาพขาวดำให้กลายเป็นภาพสีสันสดใสอัตโนมัติ", "ลบตัวอักษรภาษาอังกฤษทั้งหมดออกจากเอกสารโดยอัตโนมัติ"]}, {"id": "q3", "question": "คีย์ลัด `Ctrl + B`, `Ctrl + I`, `Ctrl + U` ใน MS Word ใช้จัดรูปแบบตัวอักษรใดตามลำดับ?", "choices": ["ชิดซ้าย (Left), กึ่งกลาง (Center), และชิดขวา (Right)", "ตัวหนา (Bold), ตัวเอียง (Italic), และขีดเส้นใต้ (Underline)", "บันทึก (Save), พิมพ์ (Print), และปิดไฟล์ (Close)", "คัดลอก (Copy), ตัด (Cut), และวาง (Paste)"]}, {"id": "q4", "question": "หากต้องการพิมพ์สูตรเคมี `H₂O` หรือเลขยกกำลัง `10²` ใน MS Word ต้องใช้ปุ่มเครื่องมือใด?", "choices": ["ตัวห้อย (Subscript) และตัวยก (Superscript) ที่แท็บหน้าแรก", "ตัวหนา (Bold) และขีดเส้นใต้ (Underline) ที่แท็บหน้าแรก", "หัวข้อย่อย (Bullets) และลำดับเลข (Numbering)", "การเปลี่ยนตัวพิมพ์ใหญ่-เล็ก (Change Case)"]}, {"id": "q5", "question": "ปุ่ม ''ล้างการจัดรูปแบบทั้งหมด (Clear All Formatting)'' มีประโยชน์มากที่สุดในสถานการณ์ใด?", "choices": ["เมื่อต้องการลบไฟล์เอกสารทั้งฉบับออกจากเครื่องคอมพิวเตอร์ถาวร", "เมื่อต้องการแทรกรูปภาพจากกล้องถ่ายรูปลงในย่อหน้าแรก", "เมื่อคัดลอกข้อความจากเว็บมาวางแล้วติดสีพื้นหลังหรือฟอนต์เพี้ยนปนมา", "เมื่อต้องการสั่งพิมพ์เอกสารออกเป็นกระดาษสองหน้าคู่กัน"]}]'::jsonb, 4
) ON CONFLICT (id) DO UPDATE SET
  title = EXCLUDED.title,
  content_md = EXCLUDED.content_md,
  image_url = EXCLUDED.image_url,
  resources_json = EXCLUDED.resources_json,
  quiz_questions_json = EXCLUDED.quiz_questions_json,
  pass_score = EXCLUDED.pass_score,
  updated_at = now();

INSERT INTO public.lms_lesson_topics (
  id, lesson_id, topic_no, title, content_md, image_url, resources_json, quiz_questions_json, pass_score
) VALUES (
  'WORD_L02_T2', 'WORD_L02', 2, 'หัวข้อที่ 2 : การจัดย่อหน้า ระยะห่างบรรทัด กระจายแบบไทย และหัวข้อย่อย',
  '#### 1. การจัดแนวข้อความภาษาไทยให้เรียบเนียน
- **ชิดซ้าย (`Ctrl+L`)** สำหรับรายการทั่วไป | **กึ่งกลาง (`Ctrl+E`)** สำหรับหัวข้อปก/ชื่อเรื่อง
- **กระจายแบบไทย (Thai Distributed):** จัดขอบซ้ายและขอบขวาตรงสวยพอดีกันโดยแบ่งช่องว่างตามหลักคำไทย ไม่ยืดช่องว่างจนแหว่งเป็นรู

#### 2. ย่อหน้าบรรทัดแรกอย่างมืออาชีพ
- **ห้ามเคาะ Spacebar รัวๆ** เพื่อทำย่อหน้า เพราะเวลาเปลี่ยนขนาดฟอนต์หน้าจะเบี้ยวหมด! ให้ใช้ปุ่ม **`Tab`** หรือลากตัวตั้งย่อหน้า **`First Line Indent`** บนไม้บรรทัด (Ruler) แทน
- ใช้ **Bullets (`•`)** สำหรับรายการไม่เรียงลำดับ และ **Numbering (`1. 2. 3.`)** สำหรับขั้นตอนที่มีลำดับก่อนหลัง', 'illustrations/word-l02.svg', '[{"title": "Microsoft Word — การตั้งค่าไม้บรรทัดและย่อหน้า", "url": "https://support.microsoft.com/th-th/word/", "provider": "Microsoft", "type": "article", "description": "จัดขอบย่อหน้าและรายการย่อยอย่างมืออาชีพ"}]'::jsonb,
  '[{"id": "q1", "question": "เหตุใดในการทำย่อหน้าบรรทัดแรกของรายงานภาษาไทย จึงไม่ควรใช้วิธีเคาะปุ่ม Spacebar หลายๆ ครั้ง?", "choices": ["เพราะปุ่ม Spacebar บนแป้นพิมพ์ไม่สามารถทำงานร่วมกับภาษาไทยได้", "เพราะทำให้ไม่สามารถบันทึกเอกสารเป็นไฟล์สกุล PDF ได้", "เพราะแนวหัวบรรทัดแต่ละย่อหน้าจะไม่ตรงกันและเพี้ยนทันทีเมื่อเปลี่ยนฟอนต์", "เพราะโปรแกรม MS Word จะลบย่อหน้าที่มีการเคาะวรรคทิ้งอัตโนมัติ"]}, {"id": "q2", "question": "รูปแบบการจัดแนวข้อความ (Alignment) ใดที่ทำให้ขอบซ้ายและขอบขวาของเนื้อหาภาษาไทยตรงเสมอกันสวยที่สุด?", "choices": ["จัดเรียงแนวตั้งจากบนลงล่างเหมือนป้ายโฆษณาหน้าร้านค้า", "กระจายแบบไทย (Thai Distributed) ซึ่งแบ่งช่องไฟตามหลักคำภาษาไทย", "จัดกึ่งกลาง (Center) ให้เนื้อหาทุกบรรทัดอยู่ตรงกลางหน้ากระดาษ", "จัดชิดขวา (Align Right) ให้ข้อความทั้งหมดไหลไปรวมด้านขวาสุด"]}, {"id": "q3", "question": "หากต้องการพิมพ์ ''ขั้นตอนการทำโครงงาน 5 ขั้นตอนเรียงตามลำดับ 1 ถึง 5'' ควรใช้เครื่องมือใด?", "choices": ["อักษรศิลป์ (WordArt) ขนาดใหญ่เต็มความกว้างของหน้ากระดาษ", "การแทรกกล่องข้อความแยกห้ากล่องวางสลับไปมาซ้ายขวา", "ลำดับเลข (Numbering) เพื่อให้โปรแกรมรันเลขข้อและจัดแนวให้อัตโนมัติ", "การขีดฆ่าข้อความ (Strikethrough) ทับทุกขั้นตอนการทำงาน"]}, {"id": "q4", "question": "หากย่อหน้าในเอกสารมีระยะห่างระหว่างบรรทัดชิดแน่นเกินไปจนสระบน-ล่างชนกัน ควรปรับแก้ที่คำสั่งใด?", "choices": ["การเปลี่ยนภาษาของแป้นพิมพ์จากไทยเป็นอังกฤษ", "ความสว่างของหน้าจอคอมพิวเตอร์ที่ปุ่มข้างจอภาพ", "ระยะห่างบรรทัด (Line Spacing) ในแท็บหน้าแรก", "ขนาดความกว้างของตารางในแท็บเค้าโครงตาราง"]}, {"id": "q5", "question": "คีย์ลัด `Ctrl + E` ในโปรแกรม MS Word ใช้จัดตำแหน่งข้อความให้อยู่ในแนวใด?", "choices": ["จัดข้อความให้ชิดขอบซ้ายสุดของกระดาษ (Align Left)", "จัดข้อความให้ชิดขอบขวาสุดของกระดาษ (Align Right)", "สั่งปิดหน้าต่างโปรแกรมออกจากเครื่องทันที (Exit)", "จัดข้อความให้อยู่กึ่งกลางหน้ากระดาษ (Center)"]}]'::jsonb, 4
) ON CONFLICT (id) DO UPDATE SET
  title = EXCLUDED.title,
  content_md = EXCLUDED.content_md,
  image_url = EXCLUDED.image_url,
  resources_json = EXCLUDED.resources_json,
  quiz_questions_json = EXCLUDED.quiz_questions_json,
  pass_score = EXCLUDED.pass_score,
  updated_at = now();

INSERT INTO public.lms_worksheets (
  id, subject_code, grade, lesson_id, title, instructions, published, published_rooms,
  max_auto_score, max_written_score, max_total_score, schema_json, rubric_json
) VALUES (
  'WORD_W02', 'WORD', 'ทุกระดับ', 'WORD_L02', 'ใบงาน Word ที่ 2 : ฟอนต์มาตรฐาน TH SarabunPSK 16pt และการจัดย่อหน้า', 'วางแผนการจัดรูปแบบเอกสารรายงานตามมาตรฐานสถานศึกษาไทยและเลือกใช้เครื่องมือย่อหน้าถูกต้อง (K=4, P=4, A=2 รวม 10 คะแนน)',
  false, ARRAY['ทั้งหมด'],
  3, 7, 10,
  '[{"id": "ww2_sec1", "type": "section_header", "label": "ตอนที่ 1 : กำหนดมาตรฐานรูปแบบเอกสารรายงาน 2 ส่วนหลัก", "description": "ระบุชื่อฟอนต์ ขนาด ความหนา และการจัดแนวที่เหมาะสมสำหรับหัวข้อเรื่องและเนื้อหาหลัก"}, {"id": "ww2_table", "type": "table_fill", "label": "ตารางกำหนดมาตรฐานรูปแบบรายงานภาษาไทย (2 ส่วน)", "required": true, "points": 3, "grading": "ai_rubric", "columns": [{"key": "part", "label": "ส่วนของเอกสาร", "placeholder": "1. ชื่อเรื่อง/หัวข้อหลัก / 2. เนื้อหาหลักในย่อหน้า"}, {"key": "font", "label": "ชื่อฟอนต์และขนาด (pt)", "placeholder": "เช่น TH SarabunPSK 18-20pt หนา / 16pt ปกติ"}, {"key": "align", "label": "การจัดแนวและย่อหน้า", "placeholder": "เช่น กึ่งกลาง / กระจายแบบไทย + Tab ย่อหน้า"}], "presetRows": [{"part": "", "font": "", "align": ""}, {"part": "", "font": "", "align": ""}]}, {"id": "ww2_sec2", "type": "section_header", "label": "ตอนที่ 2 : เครื่องมือจัดรูปแบบใน MS Word", "description": "เลือกคำตอบที่ถูกต้องและอธิบายแนวปฏิบัติที่ดี"}, {"id": "ww2_auto1", "type": "choice_single", "label": "เครื่องมือใดใช้คัดลอกรูปแบบฟอนต์ ขนาด และสีจากข้อความหนึ่งไปทาบนข้อความอื่นได้อย่างรวดเร็ว?", "options": ["Format Painter (รูปแปรงทาสี)", "Word Count", "Find & Replace"], "required": true, "points": 2, "grading": "auto"}, {"id": "ww2_auto2", "type": "choice_single", "label": "การจัดแนวข้อความแบบใดทำให้ขอบซ้าย-ขวาของเนื้อหาภาษาไทยตรงเสมอกันสวยที่สุด?", "options": ["กระจายแบบไทย (Thai Distributed)", "จัดชิดขวา", "จัดกึ่งกลาง"], "required": true, "points": 1, "grading": "auto"}, {"id": "ww2_short", "type": "short_text", "label": "หากคัดลอกข้อความจากเว็บไซต์มาวางแล้วติดพื้นหลังสีเทาและฟอนต์เพี้ยน ควรใช้คำสั่งใดแก้ไขเร็วที่สุด?", "placeholder": "เช่น Clear All Formatting หรือ วางแบบ Keep Text Only...", "required": true, "points": 1, "grading": "ai_rubric"}, {"id": "ww2_long", "type": "long_text", "label": "อธิบายว่าทำไมในการพิมพ์รายงานจึงควรใช้ปุ่ม Tab หรือ First Line Indent แทนการเคาะ Spacebar หลายๆ ครั้ง", "placeholder": "เพราะการใช้ Tab หรือ First Line Indent ช่วยให้...", "required": true, "points": 1, "grading": "ai_rubric"}, {"id": "ww2_sec3", "type": "section_header", "label": "ตอนที่ 3 : สะท้อนคิดหลังปฏิบัติการ (Reflection & AAR)", "description": "เขียนสรุปทักษะโปรแกรมสำนักงานที่ทำได้สำเร็จในคาบนี้ (ด้านคุณลักษณะ A : 2 คะแนน)"}, {"id": "ww2_aar_proud", "type": "long_text", "label": "1. ทักษะใหม่ที่ทำสำเร็จและสามารถนำไปประยุกต์ใช้ในงานเรียนหรือชีวิตจริงได้คืออะไร?", "placeholder": "เล่าสิ่งที่ทำสำเร็จ ปุ่มลัดหรือเครื่องมือที่ชอบ และแนวทางนำไปใช้งานจริง...", "required": true, "points": 2, "grading": "ai_rubric"}, {"id": "ww2_aar_feel", "type": "choice_single", "label": "2. ความมั่นใจในการใช้งานเครื่องมือบทนี้", "options": ["มั่นใจมาก ทำเองได้คล่อง", "ทำได้ส่วนใหญ่ แต่อยากฝึกซ้ำเพิ่ม", "อยากให้ครูสาธิตซ้ำเพิ่มเติม"], "required": true, "points": 0}]'::jsonb, '[{"block_id": "ww2_table", "title": "กำหนดมาตรฐาน TH SarabunPSK และการจัดแนวครบ 2 ส่วนถูกต้อง", "kpa_dim": "P", "max_score": 3, "grading_owner": "ai", "criteria_levels": {"excellent": "กรอกครบ 2 รายการ ถูกต้อง สอดคล้องกับการปฏิบัติจริง", "good": "กรอกครบ 2 รายการ แต่รายละเอียดบางช่องยังสั้น", "improve": "กรอกไม่ครบหรือคลาดเคลื่อนจากหลักการ"}}, {"block_id": "ww2_short", "title": "ระบุวิธีล้างรูปแบบเพี้ยนจากเว็บถูกต้อง", "kpa_dim": "K", "max_score": 1, "grading_owner": "ai", "criteria_levels": {"excellent": "ตอบถูกต้องชัดเจน", "good": "ตอบใกล้เคียง", "improve": "ไม่ถูกต้อง"}}, {"block_id": "ww2_long", "title": "อธิบายข้อดีของ Tab/Indent เทียบกับ Spacebar ชัดเจน", "kpa_dim": "K", "max_score": 1, "grading_owner": "ai", "criteria_levels": {"excellent": "อธิบายขั้นตอนหรือเหตุผลชัดเจน", "good": "อธิบายได้พอเข้าใจ", "improve": "ขาดรายละเอียด"}}, {"block_id": "ww2_aar_proud", "title": "สะท้อนคิด AAR ท้ายคาบ", "kpa_dim": "A", "max_score": 2, "grading_owner": "ai", "criteria_levels": {"excellent": "สะท้อนความสำเร็จและแนวทางประยุกต์ชัดเจน", "good": "สะท้อนคิดตรงกิจกรรม", "improve": "สั้นเกินไป"}}]'::jsonb
) ON CONFLICT (id) DO UPDATE SET
  subject_code = EXCLUDED.subject_code,
  grade = EXCLUDED.grade,
  title = EXCLUDED.title,
  instructions = EXCLUDED.instructions,
  max_auto_score = EXCLUDED.max_auto_score,
  max_written_score = EXCLUDED.max_written_score,
  max_total_score = EXCLUDED.max_total_score,
  schema_json = EXCLUDED.schema_json,
  rubric_json = EXCLUDED.rubric_json,
  updated_at = now();

INSERT INTO public.lms_lessons (
  id, subject_code, grade, unit_no, unit_title, lesson_no, title, indicators,
  summary_md, cover_image_url, resources_json, pre_exam_id, post_exam_id,
  published, published_rooms, require_worksheet_for_post
) VALUES (
  'WORD_L03', 'WORD', 'ทุกระดับ', 1, 'หน่วยที่ 1 : พื้นฐานโปรแกรมประมวลผลคำและการพิมพ์สัมผัสภาษาไทย', 3,
  'การสร้างตารางข้อมูล แทรกรูปภาพ & จัดวางข้อความรอบภาพ (Wrap Text)', 'ว 4.2 (โปรแกรมประมวลผลคำ • แผนที่ 3)', '### สรุปสาระสำคัญ
- **การสร้างตาราง (Insert → Table):** เพิ่ม/ลบแถวและคอลัมน์, **ผสานเซลล์ (Merge Cells)** เพื่อทำหัวตารางรวม, **แยกเซลล์ (Split Cells)**, ปรับเส้นขอบ/สีพื้นหัวตาราง และตั้ง **Repeat Header Rows** เมื่อตารางยาวข้ามหน้า
- **การแทรกภาพและจัดวาง (Wrap Text):** ภาพที่เพิ่งแทรกจะเป็น `In Line with Text` (ลากอิสระไม่ได้) ต้องเปลี่ยนเป็น **`Square` (จัตุรัส)**, **`Tight`**, หรือ **`In Front of Text`** เพื่อให้ลากจัดตำแหน่งคู่ข้อความได้สวยงาม
- **SmartArt & Shapes:** สร้างแผนผังขั้นตอนหรือโครงสร้างองค์กรในเอกสารได้อย่างรวดเร็ว',
  'illustrations/word-l03.svg', '[{"title": "Microsoft Word — การสร้างตารางและจัดการรูปภาพ", "url": "https://support.microsoft.com/th-th/word/", "provider": "Microsoft", "type": "article", "description": "คู่มือ Merge Cells, Repeat Header Rows และ Wrap Text"}]'::jsonb,
  'WORD_P03_PRE', 'WORD_P03_POST',
  false, ARRAY['ทั้งหมด'], false
) ON CONFLICT (id) DO UPDATE SET
  subject_code = EXCLUDED.subject_code,
  grade = EXCLUDED.grade,
  title = EXCLUDED.title,
  indicators = EXCLUDED.indicators,
  summary_md = EXCLUDED.summary_md,
  cover_image_url = EXCLUDED.cover_image_url,
  resources_json = EXCLUDED.resources_json,
  pre_exam_id = EXCLUDED.pre_exam_id,
  post_exam_id = EXCLUDED.post_exam_id,
  updated_at = now();

INSERT INTO public.lms_lesson_topics (
  id, lesson_id, topic_no, title, content_md, image_url, resources_json, quiz_questions_json, pass_score
) VALUES (
  'WORD_L03_T1', 'WORD_L03', 1, 'หัวข้อที่ 1 : สร้างตาราง ผสานเซลล์ และทำหัวตารางซ้ำเมื่อขึ้นหน้าใหม่',
  '#### เทคนิคจัดการตาราง MS Word ระดับมืออาชีพ
1. **สร้างตาราง:** เมนู **แทรก (Insert) → ตาราง (Table)** เลือกจำนวนคอลัมน์ × แถว
2. **ผสานเซลล์ (Merge Cells):** คลุมเซลล์ที่ติดกันแล้วคลิกขวา → ผสานเซลล์ (นิยมใช้ทำหัวตารางใหญ่)
3. **ทำซ้ำแถวหัวตาราง (Repeat Header Rows):** เมื่อตารางมีหลายสิบแถวยาวข้ามไปหน้าถัดไป ให้คลิกแถวหัวตารางแล้วเปิดคำสั่งนี้ หัวตารางจะโผล่ซ้ำด้านบนหน้าใหม่อัตโนมัติ!
4. **ขนาดฟอนต์ในตาราง:** ยึดมาตรฐาน `TH SarabunPSK 16 pt` จัดข้อความชิดซ้ายและตัวเลขจัดกึ่งกลาง/ชิดขวาให้อ่านง่าย', 'illustrations/word-l03.svg', '[{"title": "Microsoft Word — ปรับแต่งตารางและการซ้ำแถวหัวเรื่อง", "url": "https://support.microsoft.com/th-th/word/", "provider": "Microsoft", "type": "article", "description": "จัดเส้นขอบ สีแรเงา และ Repeat Header Rows"}]'::jsonb,
  '[{"id": "q1", "question": "หากต้องการรวมช่องตาราง 3 ช่องในแถวบนสุดให้กลายเป็นช่องหัวตารางใหญ่เพียงช่องเดียว ต้องใช้คำสั่งใด?", "choices": ["ลบตาราง (Delete Table)", "เรียงลำดับ (Sort Ascending)", "ผสานเซลล์ (Merge Cells)", "แยกเซลล์ (Split Cells)"]}, {"id": "q2", "question": "เมื่อตารางรายชื่อนักเรียนยาวเกิน 1 หน้ากระดาษ คำสั่งใดที่ช่วยให้แถวหัวตารางปรากฏซ้ำด้านบนหน้าถัดไปอัตโนมัติ?", "choices": ["คัดลอกตารางวางใหม่ทั้งตารางทุกหน้า", "ย่อขนาดตัวอักษรทั้งตารางให้เหลือ 8 พอยต์", "เปลี่ยนสีเส้นขอบตารางเป็นสีขาวทั้งหมด", "ทำซ้ำแถวส่วนหัว (Repeat Header Rows)"]}, {"id": "q3", "question": "หากอยู่ช่องสุดท้ายด้านขวาล่างของตารางใน MS Word แล้วต้องการเพิ่มแถวใหม่ด้านล่างอย่างรวดเร็วที่สุด ต้องกดปุ่มใด?", "choices": ["กดปุ่ม Tab บนแป้นพิมพ์หนึ่งครั้งเพื่อเพิ่มแถวใหม่ทันที", "กดปุ่ม Ctrl + P เพื่อสั่งเพิ่มแถวใหม่ผ่านหน้าต่างพิมพ์", "ลบตารางเก่าทั้งหมดทิ้งแล้วแทรกตารางใหม่ที่ใหญ่กว่าเดิม", "กดปุ่ม Escape เพื่อสร้างแถวใหม่ด้านล่างสุดทันที"]}, {"id": "q4", "question": "คำสั่ง ''แบ่งเซลล์ (Split Cells)'' ในตาราง MS Word ใช้ทำหน้าที่ใด?", "choices": ["เปลี่ยนเส้นขอบของตารางจากเส้นทึบเป็นเส้นประสีแดง", "ย้ายตารางทั้งหมดไปวางไว้ในไฟล์ Excel อัตโนมัติ", "ลบข้อความภาษาไทยทั้งหมดภายในเซลล์นั้นออกทันที", "แบ่งเซลล์หนึ่งช่องออกเป็นหลายคอลัมน์หรือหลายแถวย่อย"]}, {"id": "q5", "question": "วิธีจัดวางข้อความและตัวเลขในตารางรายงานให้อ่านเปรียบเทียบได้ชัดเจนที่สุดคือข้อใด?", "choices": ["ใส่สีพื้นหลังสีดำทึบคู่กับตัวอักษรสีน้ำเงินเข้มทุกเซลล์", "หัวตารางตัวหนากึ่งกลาง ข้อความชิดซ้าย ตัวเลขชิดขวา", "เว้นบรรทัดว่างห้าบรรทัดคั่นระหว่างข้อมูลทุกแถวในตาราง", "จัดตัวอักษรทุกช่องเป็นตัวเอียงขีดเส้นใต้ทั้งหมดทุกแถว"]}]'::jsonb, 4
) ON CONFLICT (id) DO UPDATE SET
  title = EXCLUDED.title,
  content_md = EXCLUDED.content_md,
  image_url = EXCLUDED.image_url,
  resources_json = EXCLUDED.resources_json,
  quiz_questions_json = EXCLUDED.quiz_questions_json,
  pass_score = EXCLUDED.pass_score,
  updated_at = now();

INSERT INTO public.lms_lesson_topics (
  id, lesson_id, topic_no, title, content_md, image_url, resources_json, quiz_questions_json, pass_score
) VALUES (
  'WORD_L03_T2', 'WORD_L03', 2, 'หัวข้อที่ 2 : แทรกรูปภาพ การตัดข้อความรอบภาพ (Wrap Text) และ SmartArt',
  '#### 1. แก้ปัญหารูปลากไปไหนไม่ได้ด้วย `Wrap Text`
- ค่าเริ่มต้นเมื่อแทรกรูปคือ **In Line with Text** (รูปถูกยึดเหมือนตัวอักษร 1 ตัว ลากอิสระไม่ได้)
- เปลี่ยนเป็น **`Square` (สี่เหลี่ยมจัตุรัส)** เพื่อให้ข้อความไหลโอบรอบรูปอย่างเป็นระเบียบ
- ใช้ **`Behind Text`** เมื่อทำลายน้ำพื้นหลัง และ **`In Front of Text`** เมื่อวางตราครุฑหรือโลโก้

#### 2. หลักการย่อ-ขยายรูปภาพให้ไม่บิดเบี้ยว
- ลากที่ **จุดมุมทั้ง 4 ด้าน** เสมอ (ห้ามดึงด้านข้างหรือด้านบน-ล่างตรงกลาง เพราะภาพจะยืดแบนผิดสัดส่วน!)', 'illustrations/word-l03.svg', '[{"title": "Microsoft Word — การตัดข้อความรอบรูปภาพ (Wrap Text)", "url": "https://support.microsoft.com/th-th/word/", "provider": "Microsoft", "type": "article", "description": "เทียบความต่าง Square, Tight, Behind Text และ In Front of Text"}]'::jsonb,
  '[{"id": "q1", "question": "เมื่อแทรกรูปภาพลงใน MS Word แล้วลากย้ายตำแหน่งไม่ได้อิสระ ควรเปลี่ยนคำสั่ง ''ตัดข้อความ (Wrap Text)'' เป็นแบบใด?", "choices": ["เปลี่ยนฟอนต์ของเอกสารทั้งหมดให้เป็นตัวอักษรภาษาอังกฤษ", "เปลี่ยนขนาดหน้ากระดาษจากแนวตั้งเป็นแนวนอนขนาดใหญ่พิเศษ", "เปลี่ยนจาก In Line with Text เป็น Square หรือ In Front of Text", "สั่งบันทึกไฟล์แล้วปิดโปรแกรมเปิดใหม่สิบครั้งติดต่อกัน"]}, {"id": "q2", "question": "วิธีปรับย่อ-ขยายขนาดรูปภาพใน MS Word โดยไม่ทำให้ภาพยืดเบี้ยวผิดสัดส่วนคือข้อใด?", "choices": ["ดึงจุดจับตรงกลางด้านซ้ายหรือด้านขวาเพื่อยืดความกว้างอย่างเดียว", "ใช้คำสั่งหมุนภาพเก้าสิบองศาก่อนแล้วค่อยดึงด้านข้างออก", "ลากปรับขนาดจากจุดจับที่มุมทั้งสี่ด้านของกรอบรูปภาพเสมอ", "ดึงจุดจับตรงกลางด้านบนหรือด้านล่างเพื่อบีบความสูงให้แบนลง"]}, {"id": "q3", "question": "หากต้องการวางรูปภาพให้ข้อความไหลโอบรอบรูปอย่างเป็นระเบียบเหมือนในนิตยสาร ควรเลือก Wrap Text แบบใด?", "choices": ["แบบอยู่ข้างหน้าข้อความ (In Front of Text) ทับตัวหนังสือ", "แบบซ่อนรูปภาพไว้ไม่ให้แสดงผลบนหน้ากระดาษ", "แบบสี่เหลี่ยมจัตุรัส (Square) หรือแบบแน่น (Tight)", "แบบบรรทัดเดียวกับข้อความ (In Line with Text)"]}, {"id": "q4", "question": "เครื่องมือ ''SmartArt'' ในแท็บแทรก (Insert) เหมาะสำหรับสร้างสิ่งใดในรายงานมากที่สุด?", "choices": ["การบันทึกเสียงพูดบรรยายลงไปในแต่ละย่อหน้าของรายงาน", "การตรวจสอบไวรัสคอมพิวเตอร์ภายในแฟลชไดรฟ์ก่อนเปิดไฟล์", "การคำนวณสูตรภาษีและดอกเบี้ยทบต้นหลายร้อยรายการ", "แผนผังลำดับขั้นตอน โครงสร้างองค์กร หรือวัฏจักร"]}, {"id": "q5", "question": "หากต้องการตัดส่วนขอบด้านข้างที่ไม่ต้องการออกจากรูปภาพโดยไม่เปลี่ยนขนาดของวัตถุหลัก ควรใช้คำสั่งใด?", "choices": ["ดึงย่อขนาดรูปให้เล็กลงจนมองไม่เห็นขอบด้านข้าง", "เปลี่ยนสีของรูปภาพทั้งหมดให้เป็นสีขาวกลมกลืนกับกระดาษ", "ลบพื้นหลังทั้งหมดแล้ววาดรูปใหม่ด้วยเมาส์", "ครอบตัด (Crop) ในแท็บรูปแบบรูปภาพ (Picture Format)"]}]'::jsonb, 4
) ON CONFLICT (id) DO UPDATE SET
  title = EXCLUDED.title,
  content_md = EXCLUDED.content_md,
  image_url = EXCLUDED.image_url,
  resources_json = EXCLUDED.resources_json,
  quiz_questions_json = EXCLUDED.quiz_questions_json,
  pass_score = EXCLUDED.pass_score,
  updated_at = now();

INSERT INTO public.lms_worksheets (
  id, subject_code, grade, lesson_id, title, instructions, published, published_rooms,
  max_auto_score, max_written_score, max_total_score, schema_json, rubric_json
) VALUES (
  'WORD_W03', 'WORD', 'ทุกระดับ', 'WORD_L03', 'ใบงาน Word ที่ 3 : ตารางข้อมูล รูปภาพ Wrap Text และ SmartArt', 'ออกแบบโครงสร้างตารางรายงานและเลือกใช้ Wrap Text จัดวางภาพประกอบอย่างมืออาชีพ (K=4, P=4, A=2 รวม 10 คะแนน)',
  false, ARRAY['ทั้งหมด'],
  3, 7, 10,
  '[{"id": "ww3_sec1", "type": "section_header", "label": "ตอนที่ 1 : เปรียบเทียบคำสั่งจัดการตารางและรูปภาพ", "description": "ระบุเครื่องมือที่เหมาะสมสำหรับ 2 สถานการณ์จัดทำรายงานจริงใน MS Word"}, {"id": "ww3_table", "type": "table_fill", "label": "ตารางเลือกใช้เครื่องมือตารางและรูปภาพใน MS Word (2 สถานการณ์)", "required": true, "points": 3, "grading": "ai_rubric", "columns": [{"key": "case", "label": "สถานการณ์จัดหน้าเอกสาร", "placeholder": "เช่น 1. ตารางยาวข้าม 2 หน้า / 2. รูปบังข้อความ"}, {"key": "tool", "label": "คำสั่ง/เครื่องมือที่เลือกใช้", "placeholder": "เช่น Repeat Header Rows / Wrap Text -> Square"}, {"key": "result", "label": "ผลลัพธ์ที่ได้", "placeholder": "เช่น หัวตารางโผล่ซ้ำหน้า 2 / ข้อความไหลโอบรอบรูป"}], "presetRows": [{"case": "", "tool": "", "result": ""}, {"case": "", "tool": "", "result": ""}]}, {"id": "ww3_sec2", "type": "section_header", "label": "ตอนที่ 2 : ตรวจสอบความเข้าใจตารางและรูปภาพ", "description": "เลือกคำตอบที่ถูกต้องและอธิบายขั้นตอนปฏิบัติ"}, {"id": "ww3_auto1", "type": "choice_single", "label": "คำสั่งใดช่วยให้แถวหัวตารางแสดงซ้ำอัตโนมัติเมื่อตารางยาวขึ้นหน้าใหม่?", "options": ["Repeat Header Rows (ทำซ้ำแถวส่วนหัว)", "Merge Cells", "Split Cells"], "required": true, "points": 2, "grading": "auto"}, {"id": "ww3_auto2", "type": "choice_single", "label": "หากต้องการย่อ-ขยายรูปภาพไม่ให้ภาพยืดเบี้ยวผิดสัดส่วน ต้องลากที่ตำแหน่งใด?", "options": ["จุดจับที่มุมทั้ง 4 ด้านของรูป", "จุดจับตรงกลางด้านซ้าย-ขวา", "จุดจับตรงกลางด้านบน-ล่าง"], "required": true, "points": 1, "grading": "auto"}, {"id": "ww3_short", "type": "short_text", "label": "เมื่อแทรกภาพใหม่ใน MS Word แล้วลากจัดวางไม่ได้ ควรเปลี่ยน Wrap Text เป็นรูปแบบใด?", "placeholder": "เช่น Square หรือ Tight หรือ In Front of Text", "required": true, "points": 1, "grading": "ai_rubric"}, {"id": "ww3_long", "type": "long_text", "label": "วางแผนสร้างตารางสรุป ''ตารางเรียนประจำสัปดาห์ของห้องตนเอง'' ใน MS Word: ต้องใช้กี่แถว กี่คอลัมน์ และใช้ Merge Cells ตรงจุดใดบ้าง?", "placeholder": "จำนวนแถว/คอลัมน์: ... / จุดที่ใช้ Merge Cells คือ ...", "required": true, "points": 1, "grading": "ai_rubric"}, {"id": "ww3_sec3", "type": "section_header", "label": "ตอนที่ 3 : สะท้อนคิดหลังปฏิบัติการ (Reflection & AAR)", "description": "เขียนสรุปทักษะโปรแกรมสำนักงานที่ทำได้สำเร็จในคาบนี้ (ด้านคุณลักษณะ A : 2 คะแนน)"}, {"id": "ww3_aar_proud", "type": "long_text", "label": "1. ทักษะใหม่ที่ทำสำเร็จและสามารถนำไปประยุกต์ใช้ในงานเรียนหรือชีวิตจริงได้คืออะไร?", "placeholder": "เล่าสิ่งที่ทำสำเร็จ ปุ่มลัดหรือเครื่องมือที่ชอบ และแนวทางนำไปใช้งานจริง...", "required": true, "points": 2, "grading": "ai_rubric"}, {"id": "ww3_aar_feel", "type": "choice_single", "label": "2. ความมั่นใจในการใช้งานเครื่องมือบทนี้", "options": ["มั่นใจมาก ทำเองได้คล่อง", "ทำได้ส่วนใหญ่ แต่อยากฝึกซ้ำเพิ่ม", "อยากให้ครูสาธิตซ้ำเพิ่มเติม"], "required": true, "points": 0}]'::jsonb, '[{"block_id": "ww3_table", "title": "เลือกใช้เครื่องมือตารางและรูปภาพตรงสถานการณ์ครบ 2 ข้อ", "kpa_dim": "P", "max_score": 3, "grading_owner": "ai", "criteria_levels": {"excellent": "กรอกครบ 2 รายการ ถูกต้อง สอดคล้องกับการปฏิบัติจริง", "good": "กรอกครบ 2 รายการ แต่รายละเอียดบางช่องยังสั้น", "improve": "กรอกไม่ครบหรือคลาดเคลื่อนจากหลักการ"}}, {"block_id": "ww3_short", "title": "ระบุรูปแบบ Wrap Text ที่ถูกต้อง", "kpa_dim": "K", "max_score": 1, "grading_owner": "ai", "criteria_levels": {"excellent": "ตอบถูกต้องชัดเจน", "good": "ตอบใกล้เคียง", "improve": "ไม่ถูกต้อง"}}, {"block_id": "ww3_long", "title": "ออกแบบโครงสร้างตารางเรียนและจุด Merge Cells สมเหตุสมผล", "kpa_dim": "K", "max_score": 1, "grading_owner": "ai", "criteria_levels": {"excellent": "อธิบายขั้นตอนหรือเหตุผลชัดเจน", "good": "อธิบายได้พอเข้าใจ", "improve": "ขาดรายละเอียด"}}, {"block_id": "ww3_aar_proud", "title": "สะท้อนคิด AAR ท้ายคาบ", "kpa_dim": "A", "max_score": 2, "grading_owner": "ai", "criteria_levels": {"excellent": "สะท้อนความสำเร็จและแนวทางประยุกต์ชัดเจน", "good": "สะท้อนคิดตรงกิจกรรม", "improve": "สั้นเกินไป"}}]'::jsonb
) ON CONFLICT (id) DO UPDATE SET
  subject_code = EXCLUDED.subject_code,
  grade = EXCLUDED.grade,
  title = EXCLUDED.title,
  instructions = EXCLUDED.instructions,
  max_auto_score = EXCLUDED.max_auto_score,
  max_written_score = EXCLUDED.max_written_score,
  max_total_score = EXCLUDED.max_total_score,
  schema_json = EXCLUDED.schema_json,
  rubric_json = EXCLUDED.rubric_json,
  updated_at = now();

INSERT INTO public.lms_lessons (
  id, subject_code, grade, unit_no, unit_title, lesson_no, title, indicators,
  summary_md, cover_image_url, resources_json, pre_exam_id, post_exam_id,
  published, published_rooms, require_worksheet_for_post
) VALUES (
  'WORD_L04', 'WORD', 'ทุกระดับ', 2, 'หน่วยที่ 2 : การตั้งค่าหน้ากระดาษ เอกสารราชการ และโครงงานรายงานมืออาชีพ', 4,
  'ตั้งค่าหน้ากระดาษ A4, หัว-ท้ายกระดาษ, เลขหน้า & บันทึกข้อความราชการ', 'ว 4.2 (โปรแกรมประมวลผลคำ • แผนที่ 4)', '### สรุปสาระสำคัญ
- **การตั้งค่าหน้ากระดาษ (Layout → Page Setup):** เลือกขนาด **`A4`**, แนวตั้ง (Portrait) หรือแนวนอน (Landscape) และตั้ง **ระยะขอบ (Margins)** เผื่อเข้าเล่มด้านซ้าย
- **หัวกระดาษ ท้ายกระดาษ และเลขหน้า (Header, Footer & Page Number):** ใส่ชื่อเอกสาร/เลขหน้าอัตโนมัติ และติ๊ก **`Different First Page`** เพื่อซ่อนเลขหน้าในหน้าปก
- **รูปแบบบันทึกข้อความราชการ:** ตราครุฑสูง 1.5 ซม., คำว่า **`บันทึกข้อความ`** ขนาด **`29 pt` ตัวหนา**, ส่วนราชการ/ที่/วันที่/เรื่อง/เรียน/เนื้อหา/ลงชื่อ ขนาด **`16 pt` ฟอนต์ `TH SarabunPSK`**',
  'illustrations/word-l04.svg', '[{"title": "Microsoft Word — หัวกระดาษ ท้ายกระดาษ และการใส่เลขหน้า", "url": "https://support.microsoft.com/th-th/word/", "provider": "Microsoft", "type": "article", "description": "วิธีใส่เลขหน้าและซ่อนเลขหน้าบนหน้าปกด้วย Different First Page"}]'::jsonb,
  'WORD_P04_PRE', 'WORD_P04_POST',
  false, ARRAY['ทั้งหมด'], false
) ON CONFLICT (id) DO UPDATE SET
  subject_code = EXCLUDED.subject_code,
  grade = EXCLUDED.grade,
  title = EXCLUDED.title,
  indicators = EXCLUDED.indicators,
  summary_md = EXCLUDED.summary_md,
  cover_image_url = EXCLUDED.cover_image_url,
  resources_json = EXCLUDED.resources_json,
  pre_exam_id = EXCLUDED.pre_exam_id,
  post_exam_id = EXCLUDED.post_exam_id,
  updated_at = now();

INSERT INTO public.lms_lesson_topics (
  id, lesson_id, topic_no, title, content_md, image_url, resources_json, quiz_questions_json, pass_score
) VALUES (
  'WORD_L04_T1', 'WORD_L04', 1, 'หัวข้อที่ 1 : การตั้งค่าหน้ากระดาษ A4, ระยะขอบ, หัว-ท้ายกระดาษ และเลขหน้า',
  '#### 1. ตั้งค่าหน้ากระดาษก่อนเริ่มพิมพ์ทุกครั้ง!
- แท็บ **เค้าโครง (Layout) → ขนาด (Size) → A4** (21 × 29.7 ซม.) ไม่ใช้ Letter!
- **ระยะขอบ (Margins):** เอกสารรายงาน/ราชการนิยมตั้ง **ซ้าย 3 ซม.** (เผื่อเย็บเล่ม), บน/ล่าง 2.5 ซม., ขวา 2 ซม.
- **Page Break (`Ctrl + Enter`):** ขึ้นหน้าใหม่อย่างสะอาด แทนการกด Enter 20 ครั้ง!

#### 2. ใส่เลขหน้าโดยไม่ให้ขึ้นบนหน้าปก
- เมนู **แทรก (Insert) → หมายเลขหน้า (Page Number)**
- ติ๊กช่อง **หน้าแรกต่างกัน (Different First Page)** เพื่อให้หน้าปกไม่มีเลข 1 โผล่กวนสายตา!', 'illustrations/word-l04.svg', '[{"title": "Microsoft Word — การใช้ Page Break และ Section Break", "url": "https://support.microsoft.com/th-th/word/", "provider": "Microsoft", "type": "article", "description": "แยกหน้าแนวนอนและแนวตั้งในไฟล์รายงานเดียวกัน"}]'::jsonb,
  '[{"id": "q1", "question": "ก่อนเริ่มพิมพ์รายงานส่งครู ควรตั้งค่าขนาดหน้ากระดาษมาตรฐานในประเทศไทยเป็นขนาดใด?", "choices": ["ขนาด Letter ของสหรัฐอเมริกา", "ขนาดนามบัตร 9 × 5 เซนติเมตร", "ขนาด A4 (21 × 29.7 เซนติเมตร)", "ขนาดซองจดหมายเบอร์ 10"]}, {"id": "q2", "question": "เหตุใดจึงควรกด `Ctrl + Enter` (Page Break) เมื่อต้องการขึ้นหน้าใหม่ แทนการกดปุ่ม Enter ซ้ำๆ ยี่สิบครั้ง?", "choices": ["ช่วยเพิ่มขนาดฟอนต์ในหน้าถัดไปให้ใหญ่ขึ้นเป็นสองเท่าโดยอัตโนมัติ", "ป้องกันไม่ให้ข้อความหน้าถัดไปเลื่อนตกขอบเมื่อเพิ่มหรือลบเนื้อหาหน้าก่อนหน้า", "ช่วยประหยัดหมึกสีดำขณะสั่งพิมพ์เอกสารออกทางเครื่องพิมพ์", "ช่วยให้หน้ากระดาษใหม่เปลี่ยนเป็นแนวนอนได้เองทุกครั้งที่กด"]}, {"id": "q3", "question": "หากใส่เลขหน้าให้รายงานครบทุกหน้าแล้ว แต่ต้องการซ่อนเลข 1 ไม่ให้ปรากฏบน ''หน้าปก'' ต้องติ๊กเลือกตัวเลือกใด?", "choices": ["ปิดการใช้งานแป้นพิมพ์ตัวเลขทางด้านขวาของคีย์บอร์ด", "เปลี่ยนสีของตัวอักษรหน้าปกทั้งหมดให้เป็นสีขาวล้วน", "หน้าแรกต่างกัน (Different First Page) ในแถบหัวกระดาษและท้ายกระดาษ", "ลบเลขหน้าทั้งหมดออกจากเอกสารแล้วใช้ปากกาเขียนเลขหน้าเอง"]}, {"id": "q4", "question": "เหตุใดการตั้งระยะขอบกระดาษ (Margins) ของรายงานรูปเล่มจึงนิยมเว้น ''ขอบซ้าย'' กว้างกว่า ''ขอบขวา''?", "choices": ["เพราะเครื่องพิมพ์ทุกยี่ห้อไม่สามารถพิมพ์หมึกลงฝั่งซ้ายของกระดาษได้", "เพื่อบังคับให้จำนวนหน้าของรายงานเพิ่มขึ้นอีกเท่าตัว", "เผื่อพื้นที่สำหรับเข้าเล่ม เจาะรู หรือเย็บสันปกไม่ให้บังเนื้อหาด้านซ้าย", "เพราะคนไทยอ่านหนังสือจากด้านขวาไปด้านซ้ายจึงต้องเว้นขอบซ้ายไว้มาก"]}, {"id": "q5", "question": "หากในรายงานเล่มเดียวกันต้องการให้ ''หน้า 1–4 เป็นแนวตั้ง'' แต่ ''หน้า 5 (ตารางกว้าง) เป็นแนวนอน'' ต้องใช้ตัวแบ่งชนิดใด?", "choices": ["การพิมพ์คำว่าแนวนอนลงไปในหัวกระดาษของหน้าแรก", "ตัวแบ่งส่วนหน้าถัดไป (Section Break — Next Page)", "การเคาะปุ่ม Spacebar หลายครั้งจนข้อความตกไปหน้าใหม่", "การย่อหน้าจอซูมลงเหลือยี่สิบเปอร์เซ็นต์"]}]'::jsonb, 4
) ON CONFLICT (id) DO UPDATE SET
  title = EXCLUDED.title,
  content_md = EXCLUDED.content_md,
  image_url = EXCLUDED.image_url,
  resources_json = EXCLUDED.resources_json,
  quiz_questions_json = EXCLUDED.quiz_questions_json,
  pass_score = EXCLUDED.pass_score,
  updated_at = now();

INSERT INTO public.lms_lesson_topics (
  id, lesson_id, topic_no, title, content_md, image_url, resources_json, quiz_questions_json, pass_score
) VALUES (
  'WORD_L04_T2', 'WORD_L04', 2, 'หัวข้อที่ 2 : องค์ประกอบและมาตรฐานการจัดพิมพ์ ''บันทึกข้อความ'' ราชการ',
  '#### มาตรฐานการจัดพิมพ์บันทึกข้อความ (ระเบียบงานสารบรรณ)
1. **ตราครุฑ:** ขนาดสูง **1.5 ซม.** วางมุมบนซ้าย
2. **คำว่า `บันทึกข้อความ`:** ฟอนต์ `TH SarabunPSK` ขนาด **`29 pt` ตัวหนา** วางกึ่งกลางบรรทัดบน
3. **ส่วนหัว 4 บรรทัด (ขนาด `16 pt`):**
   - **ส่วนราชการ** (ตัวหนา) ตามด้วยชื่อโรงเรียน/กลุ่มสาระ
   - **ที่** ... และ **วันที่** ... (อยู่บรรทัดเดียวกัน)
   - **เรื่อง** (ตัวหนา) ตามด้วยชื่อเรื่องกระชับชัดเจน
   - เส้นคั่นยาว 1 เส้น แล้วขึ้น **เรียน** (เช่น เรียน ผู้อำนวยการโรงเรียนแม่ต๋ำตาดควันวิทยาคม)
4. **ส่วนเนื้อหาและลงชื่อ (`16 pt`):** ย่อหน้าแรก (เหตุผล/ความจำเป็น) → ย่อหน้าสอง (ความประสงค์) → คำลงท้าย *"จึงเรียนมาเพื่อโปรดพิจารณา"* → ชื่อ-สกุลในวงเล็บ และตำแหน่ง', 'illustrations/word-l04.svg', '[{"title": "ระเบียบสำนักนายกรัฐมนตรีว่าด้วยงานสารบรรณ — รูปแบบบันทึกข้อความ", "url": "https://support.microsoft.com/th-th/word/", "provider": "มาตรฐานงานสารบรรณไทย", "type": "article", "description": "ขนาดฟอนต์ 29pt หัวเรื่องและ 16pt เนื้อหาของบันทึกข้อความ"}]'::jsonb,
  '[{"id": "q1", "question": "ตามระเบียบงานสารบรรณไทย คำว่า ''บันทึกข้อความ'' ด้านบนสุดต้องใช้ฟอนต์ TH SarabunPSK ขนาดเท่าใด?", "choices": ["ขนาด 12 พอยต์ ตัวเอียง", "ขนาด 48 พอยต์ สีแดงสด", "ขนาด 16 พอยต์ ขีดเส้นใต้", "ขนาด 29 พอยต์ ตัวหนา"]}, {"id": "q2", "question": "ขนาดความสูงมาตรฐานของตราครุฑที่ใช้ในแบบฟอร์ม ''บันทึกข้อความ'' คือขนาดเท่าใด?", "choices": ["สูง 1.5 เซนติเมตร วางมุมบนซ้ายของหน้ากระดาษ", "ไม่ต้องใส่ตราครุฑแต่ใส่รูปการ์ตูนแทนที่มุมบนขวา", "สูง 5.0 เซนติเมตร วางตรงกลางเต็มครึ่งหน้ากระดาษ", "สูง 8.0 เซนติเมตร วางไว้ที่มุมขวาล่างของหน้าสุดท้าย"]}, {"id": "q3", "question": "องค์ประกอบใดต่อไปนี้อยู่ในส่วนหัวของบันทึกข้อความครบถ้วนถูกต้องตามลำดับ?", "choices": ["คำลงท้าย → ลงชื่อ → หมายเหตุ → รายการอ้างอิง", "สารบัญ → กิตติกรรมประกาศ → ภาคผนวก → บรรณานุกรม", "ส่วนราชการ → ที่ / วันที่ → เรื่อง → เรียน", "รหัสผ่าน → อีเมล → เบอร์โทร → ชื่อบัญชีโซเชียล"]}, {"id": "q4", "question": "คำลงท้ายมาตรฐานที่นิยมใช้ในตอนท้ายของบันทึกข้อความก่อนลงชื่อผู้เสนอคือข้อใด?", "choices": ["จบการนำเสนอแต่เพียงเท่านี้ ขอบคุณครับ", "ขอแสดงความยินดีเป็นอย่างยิ่งในวันขึ้นปีใหม่", "จึงเรียนมาเพื่อโปรดพิจารณา (หรือ จึงเรียนมาเพื่อโปรดทราบ)", "กรุณากดไลก์และกดแชร์เอกสารฉบับนี้ด้วย"]}, {"id": "q5", "question": "ในการพิมพ์ส่วนลงชื่อท้ายบันทึกข้อความ เช่น `(นายนิรุด ไชยเกษม)` ต้องตั้งค่าฟอนต์และขนาดใด?", "choices": ["ฟอนต์ TH SarabunPSK ขนาด 16 พอยต์ เหมือนเนื้อหาหลักทั้งฉบับ", "ฟอนต์ภาษาอังกฤษตัวหนาขนาด 24 พอยต์ ใส่กรอบสีทอง", "ฟอนต์ตัวเอียงขนาด 29 พอยต์ ขีดเส้นใต้สองเส้น", "ฟอนต์ลายมือขนาด 10 พอยต์ จัดชิดขอบซ้ายสุดของกระดาษ"]}]'::jsonb, 4
) ON CONFLICT (id) DO UPDATE SET
  title = EXCLUDED.title,
  content_md = EXCLUDED.content_md,
  image_url = EXCLUDED.image_url,
  resources_json = EXCLUDED.resources_json,
  quiz_questions_json = EXCLUDED.quiz_questions_json,
  pass_score = EXCLUDED.pass_score,
  updated_at = now();

INSERT INTO public.lms_worksheets (
  id, subject_code, grade, lesson_id, title, instructions, published, published_rooms,
  max_auto_score, max_written_score, max_total_score, schema_json, rubric_json
) VALUES (
  'WORD_W04', 'WORD', 'ทุกระดับ', 'WORD_L04', 'ใบงาน Word ที่ 4 : ตั้งค่าหน้ากระดาษ A4 เลขหน้า & บันทึกข้อความราชการ', 'วางโครงร่างบันทึกข้อความขออนุญาตจัดกิจกรรมชุมนุม และตรวจสอบการตั้งค่าหน้ากระดาษ A4 (K=4, P=4, A=2 รวม 10 คะแนน)',
  false, ARRAY['ทั้งหมด'],
  3, 7, 10,
  '[{"id": "ww4_sec1", "type": "section_header", "label": "ตอนที่ 1 : ร่างโครงสร้างบันทึกข้อความขออนุญาตใช้ห้องปฏิบัติการคอมพิวเตอร์", "description": "เติมองค์ประกอบสำคัญ 2 ส่วน (ส่วนหัวเรื่อง และ ส่วนเนื้อหาความประสงค์) ให้ถูกต้องตามระเบียบงานสารบรรณ"}, {"id": "ww4_table", "type": "table_fill", "label": "ตารางร่างบันทึกข้อความมาตรฐาน (2 ส่วนหลัก)", "required": true, "points": 3, "grading": "ai_rubric", "columns": [{"key": "part", "label": "ส่วนของบันทึกข้อความ", "placeholder": "1. ส่วนหัว (ส่วนราชการ/เรื่อง/เรียน) / 2. เนื้อหา & คำลงท้าย"}, {"key": "text", "label": "ข้อความที่ร่าง", "placeholder": "เช่น เรื่อง ขออนุญาตใช้ห้องคอมพิวเตอร์ / เรียน ผอ.โรงเรียน..."}, {"key": "style", "label": "ฟอนต์และขนาดที่ใช้", "placeholder": "เช่น TH SarabunPSK 16pt (คำว่าบันทึกข้อความ 29pt หนา)"}], "presetRows": [{"part": "", "text": "", "style": ""}, {"part": "", "text": "", "style": ""}]}, {"id": "ww4_sec2", "type": "section_header", "label": "ตอนที่ 2 : การตั้งค่าหน้ากระดาษและเลขหน้า", "description": "เลือกคำตอบที่ถูกต้องและอธิบายหลักการ"}, {"id": "ww4_auto1", "type": "choice_single", "label": "คำว่า ''บันทึกข้อความ'' ด้านบนสุดต้องตั้งขนาดฟอนต์ TH SarabunPSK เท่าใด?", "options": ["29 pt ตัวหนา", "16 pt ตัวปกติ", "12 pt ตัวเอียง"], "required": true, "points": 2, "grading": "auto"}, {"id": "ww4_auto2", "type": "choice_single", "label": "หากต้องการขึ้นหน้าใหม่โดยไม่ให้ข้อความหน้าถัดไปเลื่อนตกเมื่อแก้ไขหน้าก่อน ควรกดคีย์ลัดใด?", "options": ["Ctrl + Enter (Page Break)", "กด Enter 20 ครั้ง", "Ctrl + X"], "required": true, "points": 1, "grading": "auto"}, {"id": "ww4_short", "type": "short_text", "label": "หากต้องการซ่อนเลขหน้าไม่ให้แสดงบน ''หน้าปก'' ของรายงาน ต้องติ๊กช่องคำสั่งใดในแถบ Header & Footer?", "placeholder": "Different First Page (หน้าแรกต่างกัน)", "required": true, "points": 1, "grading": "ai_rubric"}, {"id": "ww4_long", "type": "long_text", "label": "อธิบายว่าทำไมจึงต้องใช้ Section Break (Next Page) แทน Page Break เมื่อต้องการทำหน้า 5 เป็นแนวนอนท่ามกลางรายงานแนวตั้ง", "placeholder": "เพราะ Section Break สามารถ...", "required": true, "points": 1, "grading": "ai_rubric"}, {"id": "ww4_sec3", "type": "section_header", "label": "ตอนที่ 3 : สะท้อนคิดหลังปฏิบัติการ (Reflection & AAR)", "description": "เขียนสรุปทักษะโปรแกรมสำนักงานที่ทำได้สำเร็จในคาบนี้ (ด้านคุณลักษณะ A : 2 คะแนน)"}, {"id": "ww4_aar_proud", "type": "long_text", "label": "1. ทักษะใหม่ที่ทำสำเร็จและสามารถนำไปประยุกต์ใช้ในงานเรียนหรือชีวิตจริงได้คืออะไร?", "placeholder": "เล่าสิ่งที่ทำสำเร็จ ปุ่มลัดหรือเครื่องมือที่ชอบ และแนวทางนำไปใช้งานจริง...", "required": true, "points": 2, "grading": "ai_rubric"}, {"id": "ww4_aar_feel", "type": "choice_single", "label": "2. ความมั่นใจในการใช้งานเครื่องมือบทนี้", "options": ["มั่นใจมาก ทำเองได้คล่อง", "ทำได้ส่วนใหญ่ แต่อยากฝึกซ้ำเพิ่ม", "อยากให้ครูสาธิตซ้ำเพิ่มเติม"], "required": true, "points": 0}]'::jsonb, '[{"block_id": "ww4_table", "title": "ร่างบันทึกข้อความครบส่วนหัว-เนื้อหาและระบุขนาดฟอนต์ถูกต้อง", "kpa_dim": "P", "max_score": 3, "grading_owner": "ai", "criteria_levels": {"excellent": "กรอกครบ 2 รายการ ถูกต้อง สอดคล้องกับการปฏิบัติจริง", "good": "กรอกครบ 2 รายการ แต่รายละเอียดบางช่องยังสั้น", "improve": "กรอกไม่ครบหรือคลาดเคลื่อนจากหลักการ"}}, {"block_id": "ww4_short", "title": "ระบุคำสั่ง Different First Page ถูกต้อง", "kpa_dim": "K", "max_score": 1, "grading_owner": "ai", "criteria_levels": {"excellent": "ตอบถูกต้องชัดเจน", "good": "ตอบใกล้เคียง", "improve": "ไม่ถูกต้อง"}}, {"block_id": "ww4_long", "title": "อธิบายหน้าที่ Section Break แยกแนวหน้ากระดาษได้ถูกต้อง", "kpa_dim": "K", "max_score": 1, "grading_owner": "ai", "criteria_levels": {"excellent": "อธิบายขั้นตอนหรือเหตุผลชัดเจน", "good": "อธิบายได้พอเข้าใจ", "improve": "ขาดรายละเอียด"}}, {"block_id": "ww4_aar_proud", "title": "สะท้อนคิด AAR ท้ายคาบ", "kpa_dim": "A", "max_score": 2, "grading_owner": "ai", "criteria_levels": {"excellent": "สะท้อนความสำเร็จและแนวทางประยุกต์ชัดเจน", "good": "สะท้อนคิดตรงกิจกรรม", "improve": "สั้นเกินไป"}}]'::jsonb
) ON CONFLICT (id) DO UPDATE SET
  subject_code = EXCLUDED.subject_code,
  grade = EXCLUDED.grade,
  title = EXCLUDED.title,
  instructions = EXCLUDED.instructions,
  max_auto_score = EXCLUDED.max_auto_score,
  max_written_score = EXCLUDED.max_written_score,
  max_total_score = EXCLUDED.max_total_score,
  schema_json = EXCLUDED.schema_json,
  rubric_json = EXCLUDED.rubric_json,
  updated_at = now();

INSERT INTO public.lms_lessons (
  id, subject_code, grade, unit_no, unit_title, lesson_no, title, indicators,
  summary_md, cover_image_url, resources_json, pre_exam_id, post_exam_id,
  published, published_rooms, require_worksheet_for_post
) VALUES (
  'WORD_L05', 'WORD', 'ทุกระดับ', 2, 'หน่วยที่ 2 : การตั้งค่าหน้ากระดาษ เอกสารราชการ และโครงงานรายงานมืออาชีพ', 5,
  'โครงงานรายงานมืออาชีพ สารบัญอัตโนมัติ & ส่งออก PDF', 'ว 4.2 (โปรแกรมประมวลผลคำ • แผนที่ 5)', '### สรุปสาระสำคัญ
- **สไตล์หัวเรื่อง (Heading Styles):** กำหนดหัวข้อหลักด้วย `Heading 1` และหัวข้อย่อยด้วย `Heading 2` เพื่อให้หน้าตาตรงกันทั้งเล่มและสร้างสารบัญอัตโนมัติได้
- **สารบัญอัตโนมัติ (References → Table of Contents):** สร้างรายชื่อบทพร้อมจุดนำและเลขหน้าตรงเป๊ะในคลิกเดียว และกด **Update Table** ได้ทุกครั้งที่เนื้อหาเปลี่ยนหน้า
- **การตรวจทาน (Review) & Export PDF:** ใช้ Find & Replace (`Ctrl+H`) แก้คำผิดทั้งเล่ม, ตรวจตัวสะกด, ตรวจสอบ Print Preview ก่อนส่งออกเป็นไฟล์ PDF พร้อมใช้งานจริง',
  'illustrations/word-l05.svg', '[{"title": "Microsoft Word — วิธีสร้างสารบัญอัตโนมัติด้วย Heading Styles", "url": "https://support.microsoft.com/th-th/word/", "provider": "Microsoft", "type": "article", "description": "สร้างและอัปเดตสารบัญอัตโนมัติในคลิกเดียว"}]'::jsonb,
  'WORD_P05_PRE', 'WORD_P05_POST',
  false, ARRAY['ทั้งหมด'], false
) ON CONFLICT (id) DO UPDATE SET
  subject_code = EXCLUDED.subject_code,
  grade = EXCLUDED.grade,
  title = EXCLUDED.title,
  indicators = EXCLUDED.indicators,
  summary_md = EXCLUDED.summary_md,
  cover_image_url = EXCLUDED.cover_image_url,
  resources_json = EXCLUDED.resources_json,
  pre_exam_id = EXCLUDED.pre_exam_id,
  post_exam_id = EXCLUDED.post_exam_id,
  updated_at = now();

INSERT INTO public.lms_lesson_topics (
  id, lesson_id, topic_no, title, content_md, image_url, resources_json, quiz_questions_json, pass_score
) VALUES (
  'WORD_L05_T1', 'WORD_L05', 1, 'หัวข้อที่ 1 : Heading Styles และการสร้างสารบัญอัตโนมัติ (Table of Contents)',
  '#### ทำสารบัญ 10 วินาที ไม่ต้องพิมพ์จุดไข่ปลาเอง!
1. **กำหนดสไตล์หัวเรื่อง:** คลุมชื่อบทหลัก (เช่น บทที่ 1 บทนำ) แล้วเลือกสไตล์ **`Heading 1`** (ปรับฟอนต์เป็น `TH SarabunPSK 18pt หนา`) และหัวข้อย่อยเป็น **`Heading 2`** (`16pt หนา`)
2. **แทรกสารบัญอัตโนมัติ:** ไปที่หน้าสารบัญ → แท็บ **การอ้างอิง (References) → สารบัญ (Table of Contents)**
3. **อัปเดตเมื่อหน้าเปลี่ยน:** เมื่อเพิ่มเนื้อหาแล้วเลขหน้าเปลี่ยน แค่คลิกที่สารบัญ → กด **Update Table → Update entire table** เลขหน้าทั้งหมดจะอัปเดตตรงเป๊ะทันที!', 'illustrations/word-l05.svg', '[{"title": "Microsoft Word — Table of Contents", "url": "https://support.microsoft.com/th-th/word/", "provider": "Microsoft", "type": "article", "description": "คู่มือสร้างสารบัญอัตโนมัติ"}]'::jsonb,
  '[{"id": "q1", "question": "ก่อนจะสามารถสร้าง ''สารบัญอัตโนมัติ (Table of Contents)'' ใน MS Word ได้ ต้องกำหนดสิ่งใดให้หัวข้อแต่ละบทก่อน?", "choices": ["กำหนดสไตล์หัวเรื่อง (Heading 1, Heading 2) ให้กับชื่อบทและหัวข้อย่อย", "สั่งพิมพ์เอกสารทั้งหมดออกกระดาษแล้วสแกนกลับเข้าเครื่องใหม่", "พิมพ์จุดไข่ปลาติดต่อกันด้วยมือในทุกบรรทัดของหน้าแรกก่อน", "เปลี่ยนชื่อไฟล์เอกสารให้ลงท้ายด้วยคำว่า TOC เป็นภาษาอังกฤษ"]}, {"id": "q2", "question": "คำสั่ง ''สารบัญ (Table of Contents)'' อยู่ในแท็บเมนูใดของโปรแกรม Microsoft Word?", "choices": ["แท็บ การส่งจดหมาย (Mailings)", "แท็บ นักพัฒนา (Developer)", "แท็บ ภาพเคลื่อนไหว (Animations)", "แท็บ การอ้างอิง (References)"]}, {"id": "q3", "question": "หลังจากสร้างสารบัญอัตโนมัติแล้ว หากเพิ่มรูปภาพในบทที่ 2 จนบทที่ 3 เลื่อนไปหน้าถัดไป ควรทำอย่างไร?", "choices": ["คลิกที่ตารางสารบัญแล้วกดปุ่ม Update Table เพื่ออัปเดตเลขหน้าอัตโนมัติ", "ไม่ต้องแก้ไขอะไรปล่อยให้เลขหน้าในสารบัญไม่ตรงกับเนื้อหาจริง", "ลบรูปภาพในบทที่ 2 ทิ้งเพื่อบังคับให้บทที่ 3 กลับมาอยู่หน้าเดิม", "ลบทั้งหน้าสารบัญทิ้งแล้วพิมพ์ชื่อบทกับเลขหน้าใหม่เองทุกบรรทัด"]}, {"id": "q4", "question": "การใช้ Heading Styles นอกจากช่วยสร้างสารบัญอัตโนมัติแล้ว ยังมีประโยชน์ในข้อใดอีก?", "choices": ["ช่วยทำให้เครื่องพิมพ์พิมพ์สีได้โดยไม่ต้องใส่ตลับหมึกสี", "ช่วยบีบอัดไฟล์วิดีโอความยาวหนึ่งชั่วโมงใส่ลงในหน้าปกได้", "ช่วยเชื่อมต่อไฟล์ Word เข้ากับเซนเซอร์วัดความชื้นดินโดยตรง", "ช่วยเปิดแผงนำทาง (Navigation Pane) คลิกกระโดดข้ามไปยังแต่ละบทได้ทันที"]}, {"id": "q5", "question": "ข้อใดคือวิธีจัดทำสารบัญที่ ''ไม่ควรทำ'' ในรายงานมืออาชีพ?", "choices": ["ตั้งฟอนต์ในสารบัญให้เป็น TH SarabunPSK 16pt สม่ำเสมอทั้งหน้า", "เคาะปุ่มจุด (.) รัวๆ ด้วยมือทีละบรรทัดแล้วพิมพ์เลขหน้าเองทั้งหมด", "ตรวจสอบความตรงกันของเลขหน้าในสารบัญกับเนื้อหาก่อนส่งออก PDF", "ใช้ Heading 1 สำหรับหัวข้อหลักและ Heading 2 สำหรับหัวข้อย่อย"]}]'::jsonb, 4
) ON CONFLICT (id) DO UPDATE SET
  title = EXCLUDED.title,
  content_md = EXCLUDED.content_md,
  image_url = EXCLUDED.image_url,
  resources_json = EXCLUDED.resources_json,
  quiz_questions_json = EXCLUDED.quiz_questions_json,
  pass_score = EXCLUDED.pass_score,
  updated_at = now();

INSERT INTO public.lms_lesson_topics (
  id, lesson_id, topic_no, title, content_md, image_url, resources_json, quiz_questions_json, pass_score
) VALUES (
  'WORD_L05_T2', 'WORD_L05', 2, 'หัวข้อที่ 2 : ค้นหา-แทนที่ (Ctrl+H), ตรวจทาน (Review) และส่งออก PDF',
  '#### เช็กลิสต์ก่อนส่งรายงานฉบับสมบูรณ์
1. **ค้นหาและแทนที่ (`Ctrl + H`):** หากพิมพ์ชื่อโรงเรียนหรือคำศัพท์ผิดซ้ำกัน 30 จุด ใช้ Find & Replace แก้พร้อมกันทั้งเล่มใน 3 วินาที!
2. **ตรวจทานและนับคำ (Review → Spelling & Word Count):** ตรวจคำสะกดผิดและเช็กจำนวนคำ/จำนวนหน้า
3. **Print Preview (`Ctrl + P`):** กวาดสายตาดูทุกหน้าว่าไม่มีหัวข้อหลุดอยู่บรรทัดสุดท้ายหน้าเก่า (Orphan Heading) และไม่มีตารางตกขอบ
4. **Export เป็น PDF:** เมนู **ไฟล์ (File) → ส่งออก (Export) → Create PDF/XPS** พร้อมตั้งชื่อไฟล์เรียบร้อย', 'illustrations/word-l05.svg', '[{"title": "Microsoft Word — ค้นหาและแทนที่ข้อความ (Find & Replace)", "url": "https://support.microsoft.com/th-th/word/", "provider": "Microsoft", "type": "article", "description": "แก้คำผิดทั้งเอกสารในคลิกเดียวด้วย Ctrl + H"}]'::jsonb,
  '[{"id": "q1", "question": "หากพิมพ์คำว่า ''แม่ต่ำ'' ผิดซ้ำกัน 25 แห่งในรายงาน และต้องการแก้เป็น ''แม่ต๋ำ'' พร้อมกันทั้งหมด ควรใช้คีย์ลัดใด?", "choices": ["กด Ctrl + H เพื่อเปิดหน้าต่าง Find & Replace แล้วกด Replace All", "กด Ctrl + P เพื่อสั่งพิมพ์ออกกระดาษแล้วใช้ลิควิดลบคำผิดทีละจุด", "กด Ctrl + U เพื่อขีดเส้นใต้คำที่สะกดผิดทั้งหมดไว้เฉยๆ", "กด Ctrl + N เพื่อเปิดเอกสารใหม่แล้วพิมพ์รายงานใหม่ตั้งแต่หน้าแรก"]}, {"id": "q2", "question": "ข้อใดคือประโยชน์ของการตรวจสอบหน้าตัวอย่างก่อนพิมพ์ (Print Preview — `Ctrl + P`) ก่อนส่งออก PDF?", "choices": ["ช่วยติดตั้งฟอนต์ใหม่ลงในเครื่องคอมพิวเตอร์ของผู้อ่านไฟล์", "ช่วยเปลี่ยนเนื้อหารายงานภาษาไทยให้แปลเป็นภาษาอังกฤษโดยอัตโนมัติ", "เห็นภาพรวมทุกหน้าเพื่อเช็กหน้าว่างเกิน หัวข้อหลุดท้ายหน้า และตารางตกขอบ", "ช่วยเพิ่มคะแนนรายงานจากครูผู้สอนให้เต็มสิบคะแนนทันที"]}, {"id": "q3", "question": "หากพบ ''หัวข้อบทที่ 3'' หลุดไปอยู่บรรทัดล่างสุดของหน้า 5 เพียงบรรทัดเดียว ส่วนเนื้อหาไปอยู่หน้า 6 ควรแก้ปัญหาอย่างไร?", "choices": ["ตัดเนื้อหาบทที่ 3 ทิ้งครึ่งหนึ่งเพื่อประหยัดจำนวนหน้ากระดาษ", "แทรก Page Break (`Ctrl + Enter`) ก่อนหน้าหัวข้อบทที่ 3 ให้ขึ้นไปเริ่มบนหน้า 6", "ลบหัวข้อบทที่ 3 ออกไปเลยเพื่อไม่ให้ดูแปลกตาในหน้ากระดาษ", "ลดขนาดฟอนต์ทั้งหน้า 5 ลงเหลือ 6 พอยต์เพื่อให้เนื้อหาทั้งหมดยัดเข้ามาได้"]}, {"id": "q4", "question": "ฟีเจอร์ ''ติดตามการเปลี่ยนแปลง (Track Changes)'' และ ''ข้อคิดเห็น (Comments)'' ในแท็บตรวจทานมีประโยชน์อย่างไร?", "choices": ["ช่วยให้ล็อกไฟล์ไม่ให้ครูผู้สอนสามารถเปิดอ่านเนื้อหาภายในได้", "ช่วยให้ครูและเพื่อนร่วมกลุ่มช่วยตรวจแก้และใส่คำแนะนำโดยไม่ทำลายต้นฉบับเดิม", "ช่วยให้เปลี่ยนสีหน้าปกของรายงานทุกห้าวินาทีโดยอัตโนมัติ", "ช่วยให้โปรแกรม Word เล่นเกมพิมพ์สัมผัสได้พร้อมกับพิมพ์รายงาน"]}, {"id": "q5", "question": "ลักษณะของไฟล์รายงาน MS Word ฉบับสมบูรณ์ที่พร้อมส่งครูควรมีองค์ประกอบใดครบถ้วน?", "choices": ["รูปภาพขนาดใหญ่เต็มหน้าโดยไม่มีคำอธิบายและไม่มีเลขหน้ากำกับเลย", "ไฟล์เปล่าที่ตั้งชื่อไว้สวยงามแต่ยังไม่ได้กดบันทึกเนื้อหาลงไป", "เฉพาะเนื้อหาที่คัดลอกจากเว็บไซต์มาวางโดยไม่จัดฟอนต์และไม่ใส่ชื่อผู้จัดทำ", "หน้าปก สารบัญอัตโนมัติ เนื้อหา TH SarabunPSK 16pt อ้างอิง และไฟล์ PDF สำรอง"]}]'::jsonb, 4
) ON CONFLICT (id) DO UPDATE SET
  title = EXCLUDED.title,
  content_md = EXCLUDED.content_md,
  image_url = EXCLUDED.image_url,
  resources_json = EXCLUDED.resources_json,
  quiz_questions_json = EXCLUDED.quiz_questions_json,
  pass_score = EXCLUDED.pass_score,
  updated_at = now();

INSERT INTO public.lms_worksheets (
  id, subject_code, grade, lesson_id, title, instructions, published, published_rooms,
  max_auto_score, max_written_score, max_total_score, schema_json, rubric_json
) VALUES (
  'WORD_W05', 'WORD', 'ทุกระดับ', 'WORD_L05', 'ใบงาน Word ที่ 5 : โครงงานรายงานมืออาชีพ สารบัญอัตโนมัติ & ส่งออก PDF', 'วางแผนโครงสร้างรายงานด้วย Heading Styles ตรวจเช็กคุณภาพเอกสารก่อนส่งออก PDF (K=4, P=4, A=2 รวม 10 คะแนน)',
  false, ARRAY['ทั้งหมด'],
  3, 7, 10,
  '[{"id": "ww5_sec1", "type": "section_header", "label": "ตอนที่ 1 : วางแผนโครงสร้าง Heading Styles สำหรับรายงานโครงงานของตนเอง", "description": "กำหนดระดับ Heading 1 และ Heading 2 สำหรับรายงาน 2 ส่วนหลักเพื่อสร้างสารบัญอัตโนมัติ"}, {"id": "ww5_table", "type": "table_fill", "label": "ตารางออกแบบโครงสร้างหัวข้อรายงานสำหรับสารบัญอัตโนมัติ (2 บทหลัก)", "required": true, "points": 3, "grading": "ai_rubric", "columns": [{"key": "h1", "label": "หัวข้อหลัก (Heading 1)", "placeholder": "เช่น บทที่ 1 บทนำ / บทที่ 2 วิธีดำเนินงาน"}, {"key": "h2", "label": "หัวข้อย่อย (Heading 2)", "placeholder": "เช่น 1.1 ที่มาของปัญหา, 1.2 วัตถุประสงค์"}, {"key": "style", "label": "รูปแบบฟอนต์ที่ตั้งไว้", "placeholder": "เช่น TH SarabunPSK 18pt หนา / 16pt หนา"}], "presetRows": [{"h1": "", "h2": "", "style": ""}, {"h1": "", "h2": "", "style": ""}]}, {"id": "ww5_sec2", "type": "section_header", "label": "ตอนที่ 2 : ตรวจทานเอกสารและส่งออก PDF", "description": "เลือกคำตอบที่ถูกต้องและสรุปเช็กลิสต์ก่อนส่งงาน"}, {"id": "ww5_auto1", "type": "choice_single", "label": "คีย์ลัดใดใช้เปิดหน้าต่าง Find & Replace เพื่อแก้คำที่พิมพ์ผิดซ้ำกันหลายจุดทั้งเอกสารพร้อมกัน?", "options": ["Ctrl + H", "Ctrl + E", "Ctrl + B"], "required": true, "points": 2, "grading": "auto"}, {"id": "ww5_auto2", "type": "choice_single", "label": "เมื่อเพิ่มเนื้อหาจนเลขหน้าเปลี่ยน ต้องกดคำสั่งใดที่ตารางสารบัญอัตโนมัติเพื่ออัปเดตเลขหน้าทั้งหมด?", "options": ["Update Table", "Delete Table", "Clear Formatting"], "required": true, "points": 1, "grading": "auto"}, {"id": "ww5_short", "type": "short_text", "label": "หากต้องตรวจทานเอกสารก่อน Export เป็น PDF ระบุ 2 จุดสำคัญที่ต้องดูใน Print Preview", "placeholder": "เช่น 1. ไม่มีหัวข้อหลุดท้ายหน้า 2. ตารางและรูปไม่ตกขอบ...", "required": true, "points": 1, "grading": "ai_rubric"}, {"id": "ww5_long", "type": "long_text", "label": "สรุปขั้นตอนการทำรายงาน 1 เล่มตั้งแต่เริ่มตั้งค่าหน้ากระดาษจนถึงส่งออกไฟล์ PDF เป็น 5 ขั้นตอนสั้นๆ", "placeholder": "1. ตั้งค่าหน้า A4/ขอบ... 2. ... 3. ... 4. ... 5. Export PDF", "required": true, "points": 1, "grading": "ai_rubric"}, {"id": "ww5_sec3", "type": "section_header", "label": "ตอนที่ 3 : สะท้อนคิดหลังปฏิบัติการ (Reflection & AAR)", "description": "เขียนสรุปทักษะโปรแกรมสำนักงานที่ทำได้สำเร็จในคาบนี้ (ด้านคุณลักษณะ A : 2 คะแนน)"}, {"id": "ww5_aar_proud", "type": "long_text", "label": "1. ทักษะใหม่ที่ทำสำเร็จและสามารถนำไปประยุกต์ใช้ในงานเรียนหรือชีวิตจริงได้คืออะไร?", "placeholder": "เล่าสิ่งที่ทำสำเร็จ ปุ่มลัดหรือเครื่องมือที่ชอบ และแนวทางนำไปใช้งานจริง...", "required": true, "points": 2, "grading": "ai_rubric"}, {"id": "ww5_aar_feel", "type": "choice_single", "label": "2. ความมั่นใจในการใช้งานเครื่องมือบทนี้", "options": ["มั่นใจมาก ทำเองได้คล่อง", "ทำได้ส่วนใหญ่ แต่อยากฝึกซ้ำเพิ่ม", "อยากให้ครูสาธิตซ้ำเพิ่มเติม"], "required": true, "points": 0}]'::jsonb, '[{"block_id": "ww5_table", "title": "ออกแบบโครงสร้าง Heading 1 และ Heading 2 ครบ 2 บทชัดเจน", "kpa_dim": "P", "max_score": 3, "grading_owner": "ai", "criteria_levels": {"excellent": "กรอกครบ 2 รายการ ถูกต้อง สอดคล้องกับการปฏิบัติจริง", "good": "กรอกครบ 2 รายการ แต่รายละเอียดบางช่องยังสั้น", "improve": "กรอกไม่ครบหรือคลาดเคลื่อนจากหลักการ"}}, {"block_id": "ww5_short", "title": "ระบุจุดตรวจ Print Preview 2 ข้อถูกต้อง", "kpa_dim": "K", "max_score": 1, "grading_owner": "ai", "criteria_levels": {"excellent": "ตอบถูกต้องชัดเจน", "good": "ตอบใกล้เคียง", "improve": "ไม่ถูกต้อง"}}, {"block_id": "ww5_long", "title": "สรุปลำดับขั้นตอนทำรายงาน MS Word ครบ 5 ขั้นตอนถูกต้อง", "kpa_dim": "K", "max_score": 1, "grading_owner": "ai", "criteria_levels": {"excellent": "อธิบายขั้นตอนหรือเหตุผลชัดเจน", "good": "อธิบายได้พอเข้าใจ", "improve": "ขาดรายละเอียด"}}, {"block_id": "ww5_aar_proud", "title": "สะท้อนคิด AAR ท้ายคาบ", "kpa_dim": "A", "max_score": 2, "grading_owner": "ai", "criteria_levels": {"excellent": "สะท้อนความสำเร็จและแนวทางประยุกต์ชัดเจน", "good": "สะท้อนคิดตรงกิจกรรม", "improve": "สั้นเกินไป"}}]'::jsonb
) ON CONFLICT (id) DO UPDATE SET
  subject_code = EXCLUDED.subject_code,
  grade = EXCLUDED.grade,
  title = EXCLUDED.title,
  instructions = EXCLUDED.instructions,
  max_auto_score = EXCLUDED.max_auto_score,
  max_written_score = EXCLUDED.max_written_score,
  max_total_score = EXCLUDED.max_total_score,
  schema_json = EXCLUDED.schema_json,
  rubric_json = EXCLUDED.rubric_json,
  updated_at = now();

INSERT INTO public.lms_lessons (
  id, subject_code, grade, unit_no, unit_title, lesson_no, title, indicators,
  summary_md, cover_image_url, resources_json, pre_exam_id, post_exam_id,
  published, published_rooms, require_worksheet_for_post
) VALUES (
  'EXCEL_L01', 'EXCEL', 'ทุกระดับ', 1, 'หน่วยที่ 1 : โครงสร้างตารางคำนวณ สูตรพื้นฐาน และการจัดการข้อมูล', 1,
  'รู้จัก Microsoft Excel, โครงสร้างเซลล์ ชนิดข้อมูล & Data Cleaning', 'ว 4.2 (โปรแกรมตารางคำนวณ • แผนที่ 1)', '### สรุปสาระสำคัญ
- **โครงสร้างสมุดงาน (Workbook & Worksheet):** ประกอบด้วยคอลัมน์ (`A, B, C...`) ตัดกับแถว (`1, 2, 3...`) เกิดเป็น **เซลล์ (Cell)** เช่น `B5` และกลุ่มเซลล์เรียกว่า **ช่วงเซลล์ (Range)** เช่น `B2:B20`
- **ชนิดข้อมูลสำคัญ:** ข้อความ (Text ชิดซ้ายอัตโนมัติ), ตัวเลข (Number ชิดขวาอัตโนมัติ), วันที่ (Date), และสูตร (Formula ขึ้นต้นด้วย `=`)
- **กฎเหล็กของตารางคำนวณ:** ห้ามพิมพ์หน่วย (บาท/คน/คะแนน) ปนในช่องตัวเลข ให้ใส่หน่วยไว้ที่หัวคอลัมน์หรือใช้ Number Format แทน และทำความสะอาดข้อมูลก่อนคำนวณ',
  'illustrations/excel-l01.svg', '[{"title": "Microsoft Support — เริ่มต้นใช้งาน Microsoft Excel", "url": "https://support.microsoft.com/th-th/excel/", "provider": "Microsoft", "type": "article", "description": "รู้จักแถว คอลัมน์ เซลล์ และการจัดรูปแบบตัวเลข"}]'::jsonb,
  'EXCEL_P01_PRE', 'EXCEL_P01_POST',
  true, ARRAY['ทั้งหมด'], false
) ON CONFLICT (id) DO UPDATE SET
  subject_code = EXCLUDED.subject_code,
  grade = EXCLUDED.grade,
  title = EXCLUDED.title,
  indicators = EXCLUDED.indicators,
  summary_md = EXCLUDED.summary_md,
  cover_image_url = EXCLUDED.cover_image_url,
  resources_json = EXCLUDED.resources_json,
  pre_exam_id = EXCLUDED.pre_exam_id,
  post_exam_id = EXCLUDED.post_exam_id,
  updated_at = now();

INSERT INTO public.lms_lesson_topics (
  id, lesson_id, topic_no, title, content_md, image_url, resources_json, quiz_questions_json, pass_score
) VALUES (
  'EXCEL_L01_T1', 'EXCEL_L01', 1, 'หัวข้อที่ 1 : สมุดงาน แผ่นงาน ชื่อเซลล์ ช่วงเซลล์ และ AutoFill',
  '#### 1. คำศัพท์พื้นฐานใน Microsoft Excel
- **Workbook:** ไฟล์งาน `.xlsx` 1 ไฟล์ (มีหลายแผ่นงานด้านในได้)
- **Worksheet (Sheet):** แผ่นงานตารางแต่ละแท็บด้านล่าง
- **Cell Reference:** ชื่อตำแหน่งเซลล์ ขึ้นต้นด้วยอักษรคอลัมน์ตามด้วยเลขแถว เช่น **`C4`** (คอลัมน์ C แถวที่ 4)
- **Range (ช่วงเซลล์):** ใช้เครื่องหมายโคลอน `:` เชื่อมจุดเริ่มและจุดสิ้นสุด เช่น **`A2:D10`**

#### 2. AutoFill (จุดจับเติมข้อมูลอัตโนมัติ)
ลากมุมขวาล่างของเซลล์ (Fill Handle รูปเครื่องหมาย `+` สีดำ) เพื่อรันเลขลำดับ `1, 2, 3...`, วันจันทร์–อาทิตย์, เดือน ม.ค.–ธ.ค. หรือคัดลอกสูตรลงทั้งคอลัมน์ได้ใน 1 วินาที!', 'illustrations/excel-l01.svg', '[{"title": "Microsoft Excel — ใช้ Fill Handle เติมข้อมูลอัตโนมัติ", "url": "https://support.microsoft.com/th-th/excel/", "provider": "Microsoft", "type": "article", "description": "เทคนิค AutoFill รันลำดับและลากสูตร"}]'::jsonb,
  '[{"id": "q1", "question": "จุดตัดระหว่าง ''คอลัมน์ D'' กับ ''แถวที่ 8'' ในแผ่นงาน Microsoft Excel มีชื่อตำแหน่งเซลล์ว่าอย่างไร?", "choices": ["เซลล์ 4x8", "เซลล์ 8D", "เซลล์ D:8", "เซลล์ D8"]}, {"id": "q2", "question": "สัญลักษณ์ `B2:B15` ในโปรแกรมตารางคำนวณ Excel หมายถึงสิ่งใด?", "choices": ["การนำค่าในเซลล์ B2 มาหารด้วยค่าในเซลล์ B15", "การเปรียบเทียบว่าเซลล์ B2 มีค่ามากกว่าเซลล์ B15", "ช่วงเซลล์ (Range) ตั้งแต่เซลล์ B2 ลงไปจนถึงเซลล์ B15", "เฉพาะสองเซลล์คือ B2 กับ B15 โดยไม่รวมเซลล์ตรงกลาง"]}, {"id": "q3", "question": "เครื่องมือ ''Fill Handle'' (จุดสี่เหลี่ยมเล็กที่มุมขวาล่างของเซลล์) มีประโยชน์หลักอย่างไร?", "choices": ["ใช้ล็อกรหัสผ่านไม่ให้ผู้อื่นเปิดอ่านไฟล์ตารางคำนวณ", "ใช้เปลี่ยนชนิดไฟล์จาก .xlsx เป็นไฟล์ภาพถ่าย .jpg", "ใช้ลบแผ่นงานทั้งหมดในไฟล์สมุดงานออกในคลิกเดียว", "ลากเติมลำดับตัวเลข วันที่ หรือคัดลอกสูตรไปยังเซลล์ถัดไปอัตโนมัติ"]}, {"id": "q4", "question": "ไฟล์งานมาตรฐานของโปรแกรม Microsoft Excel รุ่นปัจจุบันมีนามสกุลไฟล์เป็นข้อใด?", "choices": [".docx", ".xlsx", ".pptx", ".mp4"]}, {"id": "q5", "question": "แถบสูตร (Formula Bar) ด้านบนตารางมีหน้าที่สำคัญอย่างไร?", "choices": ["ใช้ปรับระดับความดังของเสียงลำโพงเครื่องคอมพิวเตอร์", "แสดงรายชื่อเว็บไซต์ที่นักเรียนเปิดค้างไว้บนเบราว์เซอร์", "ใช้เลือกภาพเคลื่อนไหวสำหรับเปลี่ยนหน้าสไลด์นำเสนอ", "แสดงและให้แก้ไขสูตรคำนวณหรือเนื้อหาจริงที่ซ่อนอยู่ภายในเซลล์ที่เลือก"]}]'::jsonb, 4
) ON CONFLICT (id) DO UPDATE SET
  title = EXCLUDED.title,
  content_md = EXCLUDED.content_md,
  image_url = EXCLUDED.image_url,
  resources_json = EXCLUDED.resources_json,
  quiz_questions_json = EXCLUDED.quiz_questions_json,
  pass_score = EXCLUDED.pass_score,
  updated_at = now();

INSERT INTO public.lms_lesson_topics (
  id, lesson_id, topic_no, title, content_md, image_url, resources_json, quiz_questions_json, pass_score
) VALUES (
  'EXCEL_L01_T2', 'EXCEL_L01', 2, 'หัวข้อที่ 2 : ชนิดข้อมูล, Number Format และการทำความสะอาดข้อมูล',
  '#### 1. ข้อสังเกตชนิดข้อมูลบนเซลล์ Excel
- พิมพ์ **ข้อความ (Text)** → โปรแกรมจัด **ชิดซ้าย** อัตโนมัติ
- พิมพ์ **ตัวเลข (Number)** → โปรแกรมจัด **ชิดขวา** อัตโนมัติ
- หากเห็นสัญลักษณ์ **`#####`** ในเซลล์ → ไม่ได้แปลว่าสูตรผิด! แต่แปลว่า **คอลัมน์แคบเกินไป** จนแสดงตัวเลขไม่พอ แค่ดับเบิลคลิกเส้นคั่นหัวคอลัมน์เพื่อขยายความกว้าง!

#### 2. หลักกรอกข้อมูลให้คำนวณได้ไม่ Error
- กรอกเฉพาะตัวเลขล้วน เช่น `250` แล้วใส่หน่วย `(บาท)` ไว้ที่หัวคอลัมน์ หรือตั้ง **Number Format** เป็นสกุลเงิน `฿250.00` (ห้ามพิมพ์คำว่า `250 บาท` ลงไปตรงๆ)', 'illustrations/excel-l01.svg', '[{"title": "Microsoft Excel — จัดรูปแบบตัวเลข สกุลเงิน และเปอร์เซ็นต์", "url": "https://support.microsoft.com/th-th/excel/", "provider": "Microsoft", "type": "article", "description": "วิธีใส่เครื่องหมายจุลภาค ทศนิยม และสกุลเงินบาทโดยยังคำนวณได้"}]'::jsonb,
  '[{"id": "q1", "question": "หากในเซลล์ Excel แสดงเครื่องหมาย `#######` เต็มช่อง เกิดจากสาเหตุใดและแก้ไขอย่างไร?", "choices": ["คอมพิวเตอร์ติดไวรัสเรียกค่าไถ่ต้องปิดเครื่องถอดปลั๊กทันที", "สูตรคำนวณพังถาวรต้องลบไฟล์ Excel ทิ้งแล้วสร้างใหม่ทั้งหมด", "ข้อมูลในเซลล์เป็นภาษาไทยจึงไม่สามารถแสดงผลได้", "ความกว้างคอลัมน์แคบเกินไปจนแสดงตัวเลขไม่พอ ให้ขยายความกว้างคอลัมน์"]}, {"id": "q2", "question": "เมื่อพิมพ์ค่าลงในเซลล์ Excel โดยไม่ได้กดจัดตำแหน่งเอง ข้อความกับตัวเลขจะมีลักษณะต่างกันอย่างไร?", "choices": ["ข้อความจะชิดซ้ายของเซลล์ ส่วนตัวเลขจะชิดขวาของเซลล์โดยอัตโนมัติ", "ข้อความจะเป็นสีแดง ส่วนตัวเลขจะเป็นสีเขียวเข้มโดยอัตโนมัติ", "ข้อความและตัวเลขจะถูกซ่อนไว้จนกว่าจะกดสั่งพิมพ์กระดาษ", "ข้อความจะอยู่กึ่งกลาง ส่วนตัวเลขจะหมุนเอียงสี่สิบห้าองศาอัตโนมัติ"]}, {"id": "q3", "question": "หากต้องการให้ตัวเลข `1500` แสดงเป็น `1,500.00` และยังนำไปบวกลบในสูตรได้ ควรทำอย่างไร?", "choices": ["แยกพิมพ์เลข 1 ไว้คอลัมน์ A และเลข 500 ไว้คอลัมน์ B", "ใส่เครื่องหมายคำพูดครอบตัวเลขไว้ด้านหน้าและด้านหลัง", "พิมพ์ข้อความว่า 1,500.00 บาทถ้วน ลงไปในเซลล์ตรงๆ ทุกแถว", "กรอกเลข 1500 แล้วตั้ง Number Format โดยไม่พิมพ์คำว่าบาทปน"]}, {"id": "q4", "question": "หากต้องการเก็บ ''รหัสประจำตัวนักเรียน 03185'' ไม่ให้ Excel ตัดเลข 0 ด้านหน้าทิ้ง ควรทำอย่างไร?", "choices": ["เพิ่มเลข 1 ไว้ด้านหน้าแทนเลข 0 ทุกครั้งเพื่อให้ครบห้าหลัก", "ตั้งรูปแบบเป็นข้อความ (Text) หรือพิมพ์ '' นำหน้า เช่น ''03185", "เปลี่ยนขนาดฟอนต์เป็น 24 พอยต์เพื่อให้เลขศูนย์มองเห็นชัดขึ้น", "คูณรหัสนักเรียนด้วยสิบเพื่อเพิ่มเลขศูนย์ไว้ด้านหลังแทน"]}, {"id": "q5", "question": "คำสั่ง ''ลบรายการที่ซ้ำกัน (Remove Duplicates)'' ในแท็บข้อมูล (Data) ใช้ประโยชน์ในขั้นตอนใด?", "choices": ["การเพิ่มแถวว่างคั่นระหว่างข้อมูลทุกสองแถวในตาราง", "การสร้างแผนภูมิวงกลมแสดงสัดส่วนรายจ่ายประจำเดือน", "การล้างข้อมูล (Data Cleaning) เพื่อลบรายการที่ซ้ำออก", "การล็อกแผ่นงานไม่ให้แก้ไขสูตรคำนวณ"]}]'::jsonb, 4
) ON CONFLICT (id) DO UPDATE SET
  title = EXCLUDED.title,
  content_md = EXCLUDED.content_md,
  image_url = EXCLUDED.image_url,
  resources_json = EXCLUDED.resources_json,
  quiz_questions_json = EXCLUDED.quiz_questions_json,
  pass_score = EXCLUDED.pass_score,
  updated_at = now();

INSERT INTO public.lms_worksheets (
  id, subject_code, grade, lesson_id, title, instructions, published, published_rooms,
  max_auto_score, max_written_score, max_total_score, schema_json, rubric_json
) VALUES (
  'EXCEL_W01', 'EXCEL', 'ทุกระดับ', 'EXCEL_L01', 'ใบงาน Excel ที่ 1 : โครงสร้างเซลล์ ชนิดข้อมูล และ Data Cleaning', 'วิเคราะห์ตำแหน่งเซลล์ ชนิดข้อมูล และวิธีแก้ปัญหาการกรอกข้อมูลที่พบบ่อยใน MS Excel (K=4, P=4, A=2 รวม 10 คะแนน)',
  true, ARRAY['ทั้งหมด'],
  3, 7, 10,
  '[{"id": "ew1_sec1", "type": "section_header", "label": "ตอนที่ 1 : วินิจฉัยและแก้ไขปัญหาการกรอกข้อมูลใน Excel", "description": "วิเคราะห์อาการผิดปกติที่พบบ่อย 2 กรณี (เช่น ขึ้น ##### หรือ เลข 0 นำหน้ารหัสหาย) พร้อมวิธีแก้"}, {"id": "ew1_table", "type": "table_fill", "label": "ตารางวินิจฉัยปัญหาข้อมูลใน MS Excel (2 กรณี)", "required": true, "points": 3, "grading": "ai_rubric", "columns": [{"key": "issue", "label": "อาการที่พบในเซลล์ Excel", "placeholder": "เช่น 1. เซลล์ขึ้น ##### / 2. พิมพ์ 03185 แล้ว 0 หาย"}, {"key": "cause", "label": "สาเหตุที่เกิดขึ้น", "placeholder": "เช่น คอลัมน์แคบเกินไป / Excel มองเป็นตัวเลข"}, {"key": "fix", "label": "วิธีแก้ไขที่ถูกต้อง", "placeholder": "เช่น ขยายความกว้างคอลัมน์ / ตั้ง Format เป็น Text"}], "presetRows": [{"issue": "", "cause": "", "fix": ""}, {"issue": "", "cause": "", "fix": ""}]}, {"id": "ew1_sec2", "type": "section_header", "label": "ตอนที่ 2 : ความรู้ตำแหน่งเซลล์และช่วงข้อมูล", "description": "เลือกคำตอบที่ถูกต้องและตอบคำถามสั้น"}, {"id": "ew1_auto1", "type": "choice_single", "label": "สัญลักษณ์ `C2:C25` ในโปรแกรม MS Excel หมายถึงข้อใด?", "options": ["ช่วงเซลล์ต่อเนื่องตั้งแต่ C2 ถึง C25", "การหาร C2 ด้วย C25", "เฉพาะสองเซลล์ C2 และ C25"], "required": true, "points": 2, "grading": "auto"}, {"id": "ew1_auto2", "type": "choice_single", "label": "เมื่อพิมพ์ ''ตัวเลข'' ที่ถูกต้องลงในเซลล์ Excel (โดยไม่จัดแนวเอง) ตัวเลขจะชิดด้านใดของเซลล์?", "options": ["ชิดขวาของเซลล์", "ชิดซ้ายของเซลล์", "กึ่งกลางของเซลล์"], "required": true, "points": 1, "grading": "auto"}, {"id": "ew1_short", "type": "short_text", "label": "จุดตัดระหว่างคอลัมน์ E กับแถวที่ 12 มีชื่อตำแหน่งเซลล์ว่าอะไร และจุดจับลากเติมลำดับอัตโนมัติเรียกว่าอะไร?", "placeholder": "เซลล์: ... / จุดจับลาก: ...", "required": true, "points": 1, "grading": "ai_rubric"}, {"id": "ew1_long", "type": "long_text", "label": "อธิบายว่าทำไมในการทำตารางบัญชีรายรับ-รายจ่าย จึงห้ามพิมพ์คำว่า ''บาท'' ต่อท้ายตัวเลขในเซลล์ราคา และควรทำอย่างไรแทน", "placeholder": "เพราะหากพิมพ์คำว่าบาทปนตัวเลข... วิธีที่ถูกต้องคือ...", "required": true, "points": 1, "grading": "ai_rubric"}, {"id": "ew1_sec3", "type": "section_header", "label": "ตอนที่ 3 : สะท้อนคิดหลังปฏิบัติการ (Reflection & AAR)", "description": "เขียนสรุปทักษะโปรแกรมสำนักงานที่ทำได้สำเร็จในคาบนี้ (ด้านคุณลักษณะ A : 2 คะแนน)"}, {"id": "ew1_aar_proud", "type": "long_text", "label": "1. ทักษะใหม่ที่ทำสำเร็จและสามารถนำไปประยุกต์ใช้ในงานเรียนหรือชีวิตจริงได้คืออะไร?", "placeholder": "เล่าสิ่งที่ทำสำเร็จ ปุ่มลัดหรือเครื่องมือที่ชอบ และแนวทางนำไปใช้งานจริง...", "required": true, "points": 2, "grading": "ai_rubric"}, {"id": "ew1_aar_feel", "type": "choice_single", "label": "2. ความมั่นใจในการใช้งานเครื่องมือบทนี้", "options": ["มั่นใจมาก ทำเองได้คล่อง", "ทำได้ส่วนใหญ่ แต่อยากฝึกซ้ำเพิ่ม", "อยากให้ครูสาธิตซ้ำเพิ่มเติม"], "required": true, "points": 0}]'::jsonb, '[{"block_id": "ew1_table", "title": "วินิจฉัยสาเหตุและวิธีแก้ปัญหาเซลล์ Excel ครบ 2 กรณี", "kpa_dim": "P", "max_score": 3, "grading_owner": "ai", "criteria_levels": {"excellent": "กรอกครบ 2 รายการ ถูกต้อง สอดคล้องกับการปฏิบัติจริง", "good": "กรอกครบ 2 รายการ แต่รายละเอียดบางช่องยังสั้น", "improve": "กรอกไม่ครบหรือคลาดเคลื่อนจากหลักการ"}}, {"block_id": "ew1_short", "title": "ระบุชื่อเซลล์ E12 และ Fill Handle ถูกต้อง", "kpa_dim": "K", "max_score": 1, "grading_owner": "ai", "criteria_levels": {"excellent": "ตอบถูกต้องชัดเจน", "good": "ตอบใกล้เคียง", "improve": "ไม่ถูกต้อง"}}, {"block_id": "ew1_long", "title": "อธิบายผลกระทบและวิธีใช้ Number Format/หัวคอลัมน์ถูกต้อง", "kpa_dim": "K", "max_score": 1, "grading_owner": "ai", "criteria_levels": {"excellent": "อธิบายขั้นตอนหรือเหตุผลชัดเจน", "good": "อธิบายได้พอเข้าใจ", "improve": "ขาดรายละเอียด"}}, {"block_id": "ew1_aar_proud", "title": "สะท้อนคิด AAR ท้ายคาบ", "kpa_dim": "A", "max_score": 2, "grading_owner": "ai", "criteria_levels": {"excellent": "สะท้อนความสำเร็จและแนวทางประยุกต์ชัดเจน", "good": "สะท้อนคิดตรงกิจกรรม", "improve": "สั้นเกินไป"}}]'::jsonb
) ON CONFLICT (id) DO UPDATE SET
  subject_code = EXCLUDED.subject_code,
  grade = EXCLUDED.grade,
  title = EXCLUDED.title,
  instructions = EXCLUDED.instructions,
  max_auto_score = EXCLUDED.max_auto_score,
  max_written_score = EXCLUDED.max_written_score,
  max_total_score = EXCLUDED.max_total_score,
  schema_json = EXCLUDED.schema_json,
  rubric_json = EXCLUDED.rubric_json,
  updated_at = now();

INSERT INTO public.lms_lessons (
  id, subject_code, grade, unit_no, unit_title, lesson_no, title, indicators,
  summary_md, cover_image_url, resources_json, pre_exam_id, post_exam_id,
  published, published_rooms, require_worksheet_for_post
) VALUES (
  'EXCEL_L02', 'EXCEL', 'ทุกระดับ', 1, 'หน่วยที่ 1 : โครงสร้างตารางคำนวณ สูตรพื้นฐาน และการจัดการข้อมูล', 2,
  'สูตรคำนวณพื้นฐาน 5 ฟังก์ชันหลัก & การอ้างอิงเซลล์ ($A$1)', 'ว 4.2 (โปรแกรมตารางคำนวณ • แผนที่ 2)', '### สรุปสาระสำคัญ
- **เครื่องหมายคำนวณใน Excel:** `+` (บวก), `-` (ลบ), `*` (คูณ), `/` (หาร), `^` (ยกกำลัง) และลำดับความสำคัญ **วงเล็บ → ยกกำลัง → คูณ/หาร → บวก/ลบ**
- **5 ฟังก์ชันพื้นฐาน:** `=SUM()`, `=AVERAGE()`, `=MAX()`, `=MIN()`, `=COUNT()` (ขึ้นต้นด้วย `=` เสมอ!)
- **การอ้างอิงเซลล์แบบสัมพัทธ์ vs สมบูรณ์:** `B2` (เปลี่ยนตามเมื่อลากสูตร) กับ **`$B$2`** (ล็อกตำแหน่งคงที่ กดปุ่ม **`F4`** เพื่อใส่ `$` รวดเร็ว เช่น คูณอัตราส่วนลดหรือภาษีที่อยู่ในเซลล์เดียว)',
  'illustrations/excel-l02.svg', '[{"title": "Microsoft Excel — ฟังก์ชัน SUM, AVERAGE และการอ้างอิงเซลล์", "url": "https://support.microsoft.com/th-th/excel/", "provider": "Microsoft", "type": "article", "description": "ความต่างระหว่าง Relative Reference (A1) และ Absolute Reference ($A$1)"}]'::jsonb,
  'EXCEL_P02_PRE', 'EXCEL_P02_POST',
  false, ARRAY['ทั้งหมด'], false
) ON CONFLICT (id) DO UPDATE SET
  subject_code = EXCLUDED.subject_code,
  grade = EXCLUDED.grade,
  title = EXCLUDED.title,
  indicators = EXCLUDED.indicators,
  summary_md = EXCLUDED.summary_md,
  cover_image_url = EXCLUDED.cover_image_url,
  resources_json = EXCLUDED.resources_json,
  pre_exam_id = EXCLUDED.pre_exam_id,
  post_exam_id = EXCLUDED.post_exam_id,
  updated_at = now();

INSERT INTO public.lms_lesson_topics (
  id, lesson_id, topic_no, title, content_md, image_url, resources_json, quiz_questions_json, pass_score
) VALUES (
  'EXCEL_L02_T1', 'EXCEL_L02', 1, 'หัวข้อที่ 1 : ลำดับเครื่องหมายคำนวณและ 5 ฟังก์ชันพื้นฐาน',
  '#### 1. สูตรคำนวณและลำดับความสำคัญ
- ทุกสูตรขึ้นต้นด้วย `=` เช่น `=B2*C2` (ราคา × จำนวน)
- **ระวังเรื่องวงเล็บ!** `=10+20/2` ได้ `20` (เพราะหารทำก่อนบวก!) แต่ `=(10+20)/2` ได้ `15`

#### 2. 5 ฟังก์ชันยอดนิยม
- `=SUM(B2:B20)` ผลรวม | `=AVERAGE(B2:B20)` ค่าเฉลี่ย
- `=MAX(B2:B20)` ค่าสูงสุด | `=MIN(B2:B20)` ค่าต่ำสุด | `=COUNT(B2:B20)` นับช่องตัวเลข', 'illustrations/excel-l02.svg', '[{"title": "Microsoft Excel — ลำดับการคำนวณในสูตร", "url": "https://support.microsoft.com/th-th/excel/", "provider": "Microsoft", "type": "article", "description": "ตัวอย่างผลของวงเล็บต่อคำตอบของสูตร"}]'::jsonb,
  '[{"id": "q1", "question": "ผลลัพธ์ของสูตร `=10+20/2` ใน Microsoft Excel มีค่าเท่ากับข้อใด?", "choices": ["20 เพราะโปรแกรมทำการหาร (20/2 = 10) ก่อนแล้วจึงบวกกับ 10", "10 เพราะโปรแกรมคิดเฉพาะตัวเลขตัวแรกที่อยู่หลังเครื่องหมายเท่ากับ", "30 เพราะโปรแกรมข้ามเครื่องหมายหารและนำตัวเลขมาบวกกันทั้งหมด", "15 เพราะโปรแกรมบวกจากซ้ายไปขวาก่อนเสมอโดยไม่สนลำดับเครื่องหมาย"]}, {"id": "q2", "question": "ใน Excel เครื่องหมายใดที่ใช้สำหรับ ''การคูณ'' และ ''การหาร'' ตามลำดับ?", "choices": ["ตัวอักษร x สำหรับคูณ และเครื่องหมายโคลอน (:) สำหรับหาร", "เครื่องหมายดอกจัน (*) สำหรับคูณ และเครื่องหมายทับ (/) สำหรับหาร", "เครื่องหมายเปอร์เซ็นต์ (%) สำหรับคูณ และเครื่องหมายคำถาม (?) สำหรับหาร", "เครื่องหมายแฮชแท็ก (#) สำหรับคูณ และเครื่องหมายขีดล่าง (_) สำหรับหาร"]}, {"id": "q3", "question": "หากต้องการหา ''คะแนนสูงสุด'' ของนักเรียนในเซลล์ D2 ถึง D35 ต้องเขียนสูตรใด?", "choices": ["=MAX(D2:D35)", "=MIN(D2:D35)", "=AVERAGE(D2:D35)", "=COUNT(D2:D35)"]}, {"id": "q4", "question": "หากต้องการทราบว่ามีนักเรียนกี่คนที่กรอกคะแนนตัวเลขแล้วในช่วง D2:D35 ควรใช้สูตรใด?", "choices": ["=SUM(D2:D35)", "=MAX(D2:D35)", "=COUNT(D2:D35)", "=MIN(D2:D35)"]}, {"id": "q5", "question": "ปุ่ม `AutoSum (∑)` บนแท็บหน้าแรกช่วยอำนวยความสะดวกอย่างไร?", "choices": ["ส่งไฟล์ตารางคำนวณไปยังอีเมลของครูผู้สอนทันที", "ลบตัวเลขที่มีค่าน้อยที่สุดออกจากตารางโดยอัตโนมัติ", "เปลี่ยนตัวเลขทั้งหมดในตารางให้เป็นสีแดงและตัวเอียง", "สร้างสูตร =SUM() คลุมช่วงตัวเลขที่ติดกันให้อัตโนมัติ"]}]'::jsonb, 4
) ON CONFLICT (id) DO UPDATE SET
  title = EXCLUDED.title,
  content_md = EXCLUDED.content_md,
  image_url = EXCLUDED.image_url,
  resources_json = EXCLUDED.resources_json,
  quiz_questions_json = EXCLUDED.quiz_questions_json,
  pass_score = EXCLUDED.pass_score,
  updated_at = now();

INSERT INTO public.lms_lesson_topics (
  id, lesson_id, topic_no, title, content_md, image_url, resources_json, quiz_questions_json, pass_score
) VALUES (
  'EXCEL_L02_T2', 'EXCEL_L02', 2, 'หัวข้อที่ 2 : การอ้างอิงเซลล์สัมพัทธ์ (A1) vs สมบูรณ์ ($A$1) และการแก้ Error',
  '#### 1. ทำไมต้องใส่เครื่องหมาย `$` (Absolute Reference)?
สมมติอัตราภาษี 7% อยู่ที่เซลล์ **`$F$1`** ช่องเดียว แล้วเราต้องการคูณราคากับภาษีทุกแถวตั้งแต่ `B2` ถึง `B20`:
- ถ้าเขียน `=B2*F1` แล้วลากลง แถวถัดไปจะเพี้ยนเป็น `=B3*F2` (ช่อง `F2` ว่าง → ได้ 0!)
- ต้องเขียน **`=B2*$F$1`** (กดปุ่ม **`F4`** หลังคลิก `F1` เพื่อใส่ `$` ล็อกทั้งคอลัมน์และแถว!) เมื่อลากลงจะได้ `=B3*$F$1`, `=B4*$F$1` ถูกต้องทุกแถว!

#### 2. รู้จัก Error ยอดฮิต 3 ตัวใน Excel
- **`#DIV/0!`** = หารด้วยเลข 0 หรือเซลล์ว่าง
- **`#NAME?`** = สะกดชื่อฟังก์ชันผิด (เช่น พิมพ์ `=AVARAGE()`)
- **`#VALUE!`** = นำข้อความไปบวกลบคูณหารกับตัวเลข', 'illustrations/excel-l02.svg', '[{"title": "Microsoft Excel — วิธีแก้ #DIV/0!, #NAME? และ #VALUE!", "url": "https://support.microsoft.com/th-th/excel/", "provider": "Microsoft", "type": "article", "description": "เข้าใจความหมายและวิธีแก้ไขข้อความ Error ในสูตร Excel"}]'::jsonb,
  '[{"id": "q1", "question": "เซลล์ `F1` เก็บอัตราส่วนลด 10% ไว้ช่องเดียว ต้องการเขียนสูตรในช่อง `C2` เพื่อคูณราคาใน `B2` กับส่วนลดแล้วลากลงถึง `C20` ควรเขียนสูตรใด?", "choices": ["=B2*$F$1 เพื่อล็อกเซลล์ F1 ให้คงที่ขณะลากสูตรลงทุกแถว", "=$B$2*F1 เพื่อล็อกราคาสินค้าให้ใช้เฉพาะแถวที่สองซ้ำทุกแถว", "=SUM(B2:F1) เพื่อนำทุกช่องระหว่างคอลัมน์ B ถึง F มารวมกัน", "=B2*F1 เพื่อให้ F1 เลื่อนลงเป็น F2, F3 ตามแถวที่ลากลงไป"]}, {"id": "q2", "question": "เมื่อเซลล์ Excel แสดงข้อความผิดพลาด `#DIV/0!` หมายความว่าเกิดข้อผิดพลาดใด?", "choices": ["ชื่อไฟล์ตารางคำนวณมีตัวอักษรภาษาไทยปะปนอยู่", "ความกว้างของคอลัมน์แคบเกินไปจนแสดงตัวเลขไม่ได้", "สูตรมีการหารด้วยเลขศูนย์ (0) หรืออ้างอิงตัวหารเป็นเซลล์ว่าง", "เครื่องคอมพิวเตอร์ไม่ได้เชื่อมต่อเครือข่ายอินเทอร์เน็ต"]}, {"id": "q3", "question": "หากพิมพ์สูตรว่า `=AVARAGE(B2:B10)` (สะกดคำว่า AVERAGE ผิด) โปรแกรม Excel จะแสดง Error ใด?", "choices": ["#NULL! เพราะยังไม่ได้ใส่สีพื้นหลังให้เซลล์หัวตาราง", "#NAME? เพราะโปรแกรมไม่รู้จักชื่อฟังก์ชันที่พิมพ์ผิด", "#DIV/0! เพราะตัวเลขในเซลล์ B2 มีค่าเท่ากับศูนย์", "##### เพราะตัวอักษรในสูตรยาวเกินขนาดหน้าจอ"]}, {"id": "q4", "question": "Error `#VALUE!` ในสูตรเช่น `=B2*C2` มักเกิดจากสาเหตุใดมากที่สุด?", "choices": ["ผู้ใช้ลืมเปลี่ยนฟอนต์ของสูตรให้เป็น TH SarabunPSK", "จำนวนแถวในตารางมีมากกว่าหนึ่งร้อยแถวเกินขีดจำกัดโปรแกรม", "ผลลัพธ์ของการคูณมีค่ามากกว่าหนึ่งพันบาทขึ้นไป", "เซลล์ที่คำนวณมีข้อความปนอยู่ เช่น 50 บาท จึงคูณไม่ได้"]}, {"id": "q5", "question": "แป้นฟังก์ชันใดบนคีย์บอร์ดที่ใช้กดสลับใส่เครื่องหมาย `$` ล็อกตำแหน่งเซลล์ (เช่น `F1` → `$F$1`) ได้เร็วที่สุด?", "choices": ["ปุ่ม F1 เพื่อเปิดหน้าต่างช่วยเหลือออนไลน์", "ปุ่ม Escape เพื่อยกเลิกการพิมพ์สูตรทันที", "ปุ่ม Caps Lock เพื่อเปลี่ยนตัวอักษรเป็นพิมพ์ใหญ่", "ปุ่ม F4 ขณะเคอร์เซอร์อยู่ที่ชื่อเซลล์ในแถบสูตร"]}]'::jsonb, 4
) ON CONFLICT (id) DO UPDATE SET
  title = EXCLUDED.title,
  content_md = EXCLUDED.content_md,
  image_url = EXCLUDED.image_url,
  resources_json = EXCLUDED.resources_json,
  quiz_questions_json = EXCLUDED.quiz_questions_json,
  pass_score = EXCLUDED.pass_score,
  updated_at = now();

INSERT INTO public.lms_worksheets (
  id, subject_code, grade, lesson_id, title, instructions, published, published_rooms,
  max_auto_score, max_written_score, max_total_score, schema_json, rubric_json
) VALUES (
  'EXCEL_W02', 'EXCEL', 'ทุกระดับ', 'EXCEL_L02', 'ใบงาน Excel ที่ 2 : 5 ฟังก์ชันพื้นฐาน การล็อกเซลล์ $A$1 และแก้ Error', 'ฝึกเขียนสูตรคำนวณ ล็อกเซลล์คงที่ด้วย $ และวินิจฉัย Error ยอดฮิตใน MS Excel (K=4, P=4, A=2 รวม 10 คะแนน)',
  false, ARRAY['ทั้งหมด'],
  3, 7, 10,
  '[{"id": "ew2_sec1", "type": "section_header", "label": "ตอนที่ 1 : จับคู่ Error สูตร Excel กับสาเหตุและวิธีแก้", "description": "เลือก Error ที่พบบ่อย 2 ตัว (#DIV/0!, #NAME?, #VALUE!) แล้วระบุสาเหตุและวิธีแก้ไข"}, {"id": "ew2_table", "type": "table_fill", "label": "ตารางวิเคราะห์ Error ในสูตร Excel (2 ชนิด)", "required": true, "points": 3, "grading": "ai_rubric", "columns": [{"key": "err", "label": "ข้อความ Error", "placeholder": "เช่น 1. #NAME? / 2. #VALUE! หรือ #DIV/0!"}, {"key": "cause", "label": "สาเหตุที่เกิด", "placeholder": "เช่น สะกดชื่อฟังก์ชันผิด / เอาข้อความไปคูณตัวเลข"}, {"key": "fix", "label": "วิธีแก้ไข", "placeholder": "เช่น ตรวจตัวสะกดชื่อฟังก์ชัน / ลบคำว่าบาทออกเหลือแต่เลข"}], "presetRows": [{"err": "", "cause": "", "fix": ""}, {"err": "", "cause": "", "fix": ""}]}, {"id": "ew2_sec2", "type": "section_header", "label": "ตอนที่ 2 : ลำดับเครื่องหมายและการล็อกเซลล์ ($)", "description": "เลือกคำตอบที่ถูกต้องและเขียนสูตรล็อกเซลล์"}, {"id": "ew2_auto1", "type": "choice_single", "label": "ผลลัพธ์ของสูตร `=10+20/2` ใน Microsoft Excel เท่ากับเท่าใด?", "options": ["20", "15", "30"], "required": true, "points": 2, "grading": "auto"}, {"id": "ew2_auto2", "type": "choice_single", "label": "หากพิมพ์สูตรผิดเป็น `=SUMM(A1:A5)` โปรแกรมจะแสดง Error ใด?", "options": ["#NAME?", "#DIV/0!", "#####"], "required": true, "points": 1, "grading": "auto"}, {"id": "ew2_short", "type": "short_text", "label": "ถ้าเซลล์ `E1` เก็บค่า VAT `0.07` และ `B2` คือราคาสินค้า จงเขียนสูตรใน `C2` ที่พร้อมลากลงถึง `C10` ได้ไม่เพี้ยน", "placeholder": "=B2*$E$1", "required": true, "points": 1, "grading": "ai_rubric"}, {"id": "ew2_long", "type": "long_text", "label": "สมมติตารางคะแนนสอบ 30 คนอยู่ในช่อง `C2:C31` จงเขียนสูตร 4 ตัวเพื่อหา ผลรวม, ค่าเฉลี่ย, คะแนนสูงสุด และคะแนนต่ำสุด", "placeholder": "ผลรวม: =SUM(...) / เฉลี่ย: ... / สูงสุด: ... / ต่ำสุด: ...", "required": true, "points": 1, "grading": "ai_rubric"}, {"id": "ew2_sec3", "type": "section_header", "label": "ตอนที่ 3 : สะท้อนคิดหลังปฏิบัติการ (Reflection & AAR)", "description": "เขียนสรุปทักษะโปรแกรมสำนักงานที่ทำได้สำเร็จในคาบนี้ (ด้านคุณลักษณะ A : 2 คะแนน)"}, {"id": "ew2_aar_proud", "type": "long_text", "label": "1. ทักษะใหม่ที่ทำสำเร็จและสามารถนำไปประยุกต์ใช้ในงานเรียนหรือชีวิตจริงได้คืออะไร?", "placeholder": "เล่าสิ่งที่ทำสำเร็จ ปุ่มลัดหรือเครื่องมือที่ชอบ และแนวทางนำไปใช้งานจริง...", "required": true, "points": 2, "grading": "ai_rubric"}, {"id": "ew2_aar_feel", "type": "choice_single", "label": "2. ความมั่นใจในการใช้งานเครื่องมือบทนี้", "options": ["มั่นใจมาก ทำเองได้คล่อง", "ทำได้ส่วนใหญ่ แต่อยากฝึกซ้ำเพิ่ม", "อยากให้ครูสาธิตซ้ำเพิ่มเติม"], "required": true, "points": 0}]'::jsonb, '[{"block_id": "ew2_table", "title": "วิเคราะห์สาเหตุและวิธีแก้ Error Excel ครบ 2 ชนิดถูกต้อง", "kpa_dim": "P", "max_score": 3, "grading_owner": "ai", "criteria_levels": {"excellent": "กรอกครบ 2 รายการ ถูกต้อง สอดคล้องกับการปฏิบัติจริง", "good": "กรอกครบ 2 รายการ แต่รายละเอียดบางช่องยังสั้น", "improve": "กรอกไม่ครบหรือคลาดเคลื่อนจากหลักการ"}}, {"block_id": "ew2_short", "title": "เขียนสูตรล็อกเซลล์ด้วย Absolute Reference ($E$1) ถูกต้อง", "kpa_dim": "K", "max_score": 1, "grading_owner": "ai", "criteria_levels": {"excellent": "ตอบถูกต้องชัดเจน", "good": "ตอบใกล้เคียง", "improve": "ไม่ถูกต้อง"}}, {"block_id": "ew2_long", "title": "เขียนสูตร SUM, AVERAGE, MAX, MIN ครบ 4 ตัวถูกต้อง", "kpa_dim": "K", "max_score": 1, "grading_owner": "ai", "criteria_levels": {"excellent": "อธิบายขั้นตอนหรือเหตุผลชัดเจน", "good": "อธิบายได้พอเข้าใจ", "improve": "ขาดรายละเอียด"}}, {"block_id": "ew2_aar_proud", "title": "สะท้อนคิด AAR ท้ายคาบ", "kpa_dim": "A", "max_score": 2, "grading_owner": "ai", "criteria_levels": {"excellent": "สะท้อนความสำเร็จและแนวทางประยุกต์ชัดเจน", "good": "สะท้อนคิดตรงกิจกรรม", "improve": "สั้นเกินไป"}}]'::jsonb
) ON CONFLICT (id) DO UPDATE SET
  subject_code = EXCLUDED.subject_code,
  grade = EXCLUDED.grade,
  title = EXCLUDED.title,
  instructions = EXCLUDED.instructions,
  max_auto_score = EXCLUDED.max_auto_score,
  max_written_score = EXCLUDED.max_written_score,
  max_total_score = EXCLUDED.max_total_score,
  schema_json = EXCLUDED.schema_json,
  rubric_json = EXCLUDED.rubric_json,
  updated_at = now();

INSERT INTO public.lms_lessons (
  id, subject_code, grade, unit_no, unit_title, lesson_no, title, indicators,
  summary_md, cover_image_url, resources_json, pre_exam_id, post_exam_id,
  published, published_rooms, require_worksheet_for_post
) VALUES (
  'EXCEL_L03', 'EXCEL', 'ทุกระดับ', 1, 'หน่วยที่ 1 : โครงสร้างตารางคำนวณ สูตรพื้นฐาน และการจัดการข้อมูล', 3,
  'ฟังก์ชันตรรกะ IF, COUNTIF, SUMIF & การจัดรูปแบบตามเงื่อนไข', 'ว 4.2 (โปรแกรมตารางคำนวณ • แผนที่ 3)', '### สรุปสาระสำคัญ
- **ฟังก์ชันตัดสินใจ `IF`:** `=IF(เงื่อนไข, ค่าเมื่อจริง, ค่าเมื่อเท็จ)` เช่น `=IF(C2>=50, "ผ่าน", "ไม่ผ่าน")` (และซ้อน IF ตัดเกรดหลายระดับได้)
- **ฟังก์ชันสรุปตามเงื่อนไข:**
  - **`=COUNTIF(D2:D35, "ผ่าน")`** นับจำนวนเซลล์ที่ตรงเงื่อนไข
  - **`=SUMIF(A2:A20, "อาหาร", B2:B20)`** รวมยอดเฉพาะรายการที่หมวดหมู่ตรงเงื่อนไข
- **Conditional Formatting:** ใส่สีไฮไลต์เซลล์อัตโนมัติ เช่น คะแนน `< 50` ขึ้นพื้นสีแดงอ่อน, `>= 80` ขึ้นสีเขียวอ่อน ช่วยกวาดสายตาเห็นผลทันที',
  'illustrations/excel-l03.svg', '[{"title": "Microsoft Excel — วิธีใช้ IF, COUNTIF และ SUMIF", "url": "https://support.microsoft.com/th-th/excel/", "provider": "Microsoft", "type": "article", "description": "ตัวอย่างการตัดเกรดและสรุปยอดตามหมวดหมู่"}]'::jsonb,
  'EXCEL_P03_PRE', 'EXCEL_P03_POST',
  false, ARRAY['ทั้งหมด'], false
) ON CONFLICT (id) DO UPDATE SET
  subject_code = EXCLUDED.subject_code,
  grade = EXCLUDED.grade,
  title = EXCLUDED.title,
  indicators = EXCLUDED.indicators,
  summary_md = EXCLUDED.summary_md,
  cover_image_url = EXCLUDED.cover_image_url,
  resources_json = EXCLUDED.resources_json,
  pre_exam_id = EXCLUDED.pre_exam_id,
  post_exam_id = EXCLUDED.post_exam_id,
  updated_at = now();

INSERT INTO public.lms_lesson_topics (
  id, lesson_id, topic_no, title, content_md, image_url, resources_json, quiz_questions_json, pass_score
) VALUES (
  'EXCEL_L03_T1', 'EXCEL_L03', 1, 'หัวข้อที่ 1 : ฟังก์ชันเงื่อนไข IF และการซ้อนเงื่อนไขตัดเกรด',
  '#### โครงสร้างฟังก์ชัน `IF`
`=IF(logical_test, value_if_true, value_if_false)`
- ตัวอย่างตรวจผลสอบ: `=IF(C2>=50, "ผ่าน", "ซ่อมเสริม")`
- **ข้อควรจำ:** ข้อความภาษาไทยหรืออังกฤษในสูตรต้องใส่เครื่องหมายคำพูด **`"..."`** ครอบเสมอ แต่ตัวเลขไม่ต้องใส่!
- **IF ซ้อน (Nested IF) สำหรับ 3 ระดับ:**
  `=IF(C2>=80, "ดีเยี่ยม", IF(C2>=50, "ผ่าน", "ปรับปรุง"))`', 'illustrations/excel-l03.svg', '[{"title": "Microsoft Excel — ฟังก์ชัน IF และ IF ซ้อน", "url": "https://support.microsoft.com/th-th/excel/", "provider": "Microsoft", "type": "article", "description": "ฝึกเขียนสูตรตัดสินเงื่อนไขหลายระดับ"}]'::jsonb,
  '[{"id": "q1", "question": "โครงสร้างที่ถูกต้องของฟังก์ชัน `IF` ใน Microsoft Excel คือข้อใด?", "choices": ["=IF(ช่วงเซลล์เริ่มต้น : ช่วงเซลล์สิ้นสุด)", "=IF(ค่าเมื่อจริง, เงื่อนไข, ค่าเมื่อเท็จ)", "=IF(ผลรวมทั้งหมด + ค่าเฉลี่ยทั้งหมด)", "=IF(เงื่อนไข, ค่าเมื่อจริง, ค่าเมื่อเท็จ)"]}, {"id": "q2", "question": "หากเซลล์ `C2` มีค่าเท่ากับ `72` สูตร `=IF(C2>=80, \"ดีมาก\", IF(C2>=50, \"ผ่าน\", \"ไม่ผ่าน\"))` จะแสดงผลลัพธ์ใด?", "choices": ["ดีมาก เพราะ 72 มีค่าใกล้เคียงกับ 80 มากที่สุด", "ผ่าน เพราะ 72 ไม่ถึง 80 แต่มีค่าตั้งแต่ 50 ขึ้นไป", "ไม่ผ่าน เพราะเงื่อนไขแรกเป็นเท็จจึงจบการทำงานทันที", "72 เพราะฟังก์ชัน IF ไม่สามารถแสดงผลเป็นข้อความภาษาไทยได้"]}, {"id": "q3", "question": "หากต้องการให้สูตร `IF` แสดงข้อความว่า `ผ่านเกณฑ์` เหตุใดจึงต้องใส่เครื่องหมาย `\" \"` ครอบข้อความนั้น?", "choices": ["เพื่อสั่งให้โปรแกรมแปลข้อความนั้นเป็นภาษาอังกฤษอัตโนมัติ", "เพื่อซ่อนข้อความไม่ให้มองเห็นเวลาสั่งพิมพ์ออกกระดาษ", "เพื่อทำให้ตัวอักษรในเซลล์กลายเป็นตัวหนาและขีดเส้นใต้", "เพื่อระบุว่าเป็นข้อความ (Text) ไม่ใช่ชื่อสูตรหรือเซลล์"]}, {"id": "q4", "question": "สูตร `=IF(B2>=500, B2*0.1, 0)` ใช้คำนวณสิ่งใดในตารางขายสินค้า?", "choices": ["ให้ส่วนลด 10% เมื่อยอดซื้อใน B2 ตั้งแต่ 500 บาทขึ้นไป มิฉะนั้นได้ส่วนลด 0", "บวกค่าขนส่งเพิ่ม 500 บาทให้กับสินค้าทุกชิ้นในตาราง", "หาค่าเฉลี่ยของยอดขายสินค้าทั้งหมดตั้งแต่แถวแรกถึงแถวสุดท้าย", "นับจำนวนลูกค้าที่ซื้อสินค้าราคาน้อยกว่า 10 บาท"]}, {"id": "q5", "question": "ข้อใดคือข้อผิดพลาดที่ทำให้สูตร `=IF(C2>=50, ผ่าน, ตก)` แสดง `#NAME?`?", "choices": ["ลืมใส่เครื่องหมายคำพูด \"...\" ครอบคำว่า ผ่าน และ ตก", "เซลล์ C2 มีตัวเลขมากกว่าหนึ่งร้อยคะแนนขึ้นไป", "ลืมขยายความกว้างของคอลัมน์ C ให้กว้างกว่ายี่สิบเซนติเมตร", "ใช้เครื่องหมายมากกว่าหรือเท่ากับ (>=) ไม่ได้ใน Excel"]}]'::jsonb, 4
) ON CONFLICT (id) DO UPDATE SET
  title = EXCLUDED.title,
  content_md = EXCLUDED.content_md,
  image_url = EXCLUDED.image_url,
  resources_json = EXCLUDED.resources_json,
  quiz_questions_json = EXCLUDED.quiz_questions_json,
  pass_score = EXCLUDED.pass_score,
  updated_at = now();

INSERT INTO public.lms_lesson_topics (
  id, lesson_id, topic_no, title, content_md, image_url, resources_json, quiz_questions_json, pass_score
) VALUES (
  'EXCEL_L03_T2', 'EXCEL_L03', 2, 'หัวข้อที่ 2 : COUNTIF, SUMIF และ Conditional Formatting',
  '#### 1. นับและรวมตามเงื่อนไข (`COUNTIF` & `SUMIF`)
- **`=COUNTIF(D2:D35, "ผ่าน")`** → นับจำนวนนักเรียนที่ได้ผล "ผ่าน"
- **`=COUNTIF(C2:C35, ">=80")`** → นับจำนวนนักเรียนที่ได้คะแนนตั้งแต่ 80 ขึ้นไป
- **`=SUMIF(B2:B30, "ค่าอาหาร", C2:C30)`** → รวมเฉพาะจำนวนเงินในคอลัมน์ C ที่หมวดในคอลัมน์ B เป็น "ค่าอาหาร"

#### 2. Conditional Formatting (จัดรูปแบบตามเงื่อนไข)
เมนู **หน้าแรก (Home) → การจัดรูปแบบตามเงื่อนไข (Conditional Formatting)** ให้เซลล์เปลี่ยนสีพื้นหลัง/สีตัวอักษรอัตโนมัติตามค่าตัวเลข เช่น ต่ำกว่า 50 ขึ้นสีแดง, ตั้งแต่ 80 ขึ้นสีเขียว!', 'illustrations/excel-l03.svg', '[{"title": "Microsoft Excel — ใช้ COUNTIF, SUMIF และ Conditional Formatting", "url": "https://support.microsoft.com/th-th/excel/", "provider": "Microsoft", "type": "article", "description": "สรุปยอดตามหมวดและไฮไลต์สีอัตโนมัติ"}]'::jsonb,
  '[{"id": "q1", "question": "ต้องการนับจำนวนนักเรียนที่สอบได้คำว่า ''ผ่าน'' ในคอลัมน์ D (`D2:D35`) ควรใช้สูตรใด?", "choices": ["=MAX(D2:D35, \"ผ่าน\")", "=SUM(D2:D35, \"ผ่าน\")", "=AVERAGE(D2:D35, \"ผ่าน\")", "=COUNTIF(D2:D35, \"ผ่าน\")"]}, {"id": "q2", "question": "ต้องการรวมยอดเงินรายจ่ายในคอลัมน์ `C2:C50` เฉพาะแถวที่หมวดหมู่ในคอลัมน์ `B2:B50` เป็นคำว่า ''ค่าเดินทาง'' ต้องใช้สูตรใด?", "choices": ["=IF(B2:B50, \"ค่าเดินทาง\", C2:C50)", "=COUNT(B2:B50, \"ค่าเดินทาง\")", "=MIN(B2:B50, C2:C50)", "=SUMIF(B2:B50, \"ค่าเดินทาง\", C2:C50)"]}, {"id": "q3", "question": "ความสามารถของ ''Conditional Formatting (การจัดรูปแบบตามเงื่อนไข)'' ใน MS Excel คือข้อใด?", "choices": ["ส่งข้อความแจ้งเตือนเข้าสมาร์ตโฟนทุกครั้งที่แก้ไขตัวเลขในเซลล์", "เปลี่ยนชื่อคอลัมน์ A, B, C ให้กลายเป็นชื่อนักเรียนอัตโนมัติ", "ลบเซลล์ที่มีตัวเลขน้อยกว่าเกณฑ์ออกจากแผ่นงานโดยอัตโนมัติ", "เปลี่ยนสีพื้นหลังหรือสีตัวอักษรในเซลล์อัตโนมัติตามเงื่อนไข"]}, {"id": "q4", "question": "สูตร `=COUNTIF(C2:C31, \">=80\")` ให้ผลลัพธ์ตรงกับความหมายใด?", "choices": ["คะแนนสูงสุดที่เกิดขึ้นในช่วง C2 ถึง C31", "จำนวนเซลล์ในช่วง C2 ถึง C31 ที่มีคะแนนตั้งแต่ 80 คะแนนขึ้นไป", "ค่าเฉลี่ยของคะแนนในช่วง C2 ถึง C31 ที่มีค่าเท่ากับ 80", "ผลรวมคะแนนทั้งหมดของนักเรียนที่ได้มากกว่า 80 คะแนน"]}, {"id": "q5", "question": "เมื่อตั้ง Conditional Formatting ให้คะแนน `< 50` ขึ้นสีแดง แล้วต่อมานักเรียนสอบซ่อมได้ `65` สีของเซลล์จะเป็นอย่างไร?", "choices": ["สีแดงจะหายไปโดยอัตโนมัติทันทีที่ตัวเลขเปลี่ยนเป็น 65", "ตัวเลข 65 จะถูกเปลี่ยนกลับเป็น 49 โดยอัตโนมัติ", "โปรแกรมจะแจ้งเตือน Error #VALUE! และล็อกเซลล์ทันที", "สีแดงยังคงค้างอยู่ตลอดไปจนกว่าจะลบไฟล์แล้วสร้างใหม่"]}]'::jsonb, 4
) ON CONFLICT (id) DO UPDATE SET
  title = EXCLUDED.title,
  content_md = EXCLUDED.content_md,
  image_url = EXCLUDED.image_url,
  resources_json = EXCLUDED.resources_json,
  quiz_questions_json = EXCLUDED.quiz_questions_json,
  pass_score = EXCLUDED.pass_score,
  updated_at = now();

INSERT INTO public.lms_worksheets (
  id, subject_code, grade, lesson_id, title, instructions, published, published_rooms,
  max_auto_score, max_written_score, max_total_score, schema_json, rubric_json
) VALUES (
  'EXCEL_W03', 'EXCEL', 'ทุกระดับ', 'EXCEL_L03', 'ใบงาน Excel ที่ 3 : สูตรเงื่อนไข IF, COUNTIF, SUMIF และใส่สีอัตโนมัติ', 'ฝึกเขียนสูตรเงื่อนไข IF, COUNTIF, SUMIF และวางแผน Conditional Formatting สำหรับตารางคะแนน/รายจ่าย (K=4, P=4, A=2 รวม 10 คะแนน)',
  false, ARRAY['ทั้งหมด'],
  3, 7, 10,
  '[{"id": "ew3_sec1", "type": "section_header", "label": "ตอนที่ 1 : ออกแบบสูตรวิเคราะห์เงื่อนไข 2 งานจริง", "description": "กำหนดสูตร COUNTIF และ SUMIF สำหรับวิเคราะห์ตารางคะแนนหรือตารางบัญชีรายจ่าย"}, {"id": "ew3_table", "type": "table_fill", "label": "ตารางออกแบบสูตร COUNTIF และ SUMIF (2 งาน)", "required": true, "points": 3, "grading": "ai_rubric", "columns": [{"key": "task", "label": "โจทย์ที่ต้องการทราบ", "placeholder": "1. นับคนได้คะแนน >=80 / 2. รวมเงินหมวดอาหาร"}, {"key": "formula", "label": "สูตร Excel ที่เขียน", "placeholder": "เช่น =COUNTIF(C2:C31,\">=80\") / =SUMIF(...)"}, {"key": "benefit", "label": "ประโยชน์ในการนำผลไปใช้", "placeholder": "เช่น รู้จำนวนคนได้เกรด 4 / คุมงบค่าอาหาร"}], "presetRows": [{"task": "", "formula": "", "benefit": ""}, {"task": "", "formula": "", "benefit": ""}]}, {"id": "ew3_sec2", "type": "section_header", "label": "ตอนที่ 2 : ฟังก์ชัน IF และ Conditional Formatting", "description": "เลือกคำตอบที่ถูกต้องและเขียนสูตร IF"}, {"id": "ew3_auto1", "type": "choice_single", "label": "สูตร `=IF(C2>=50, \"ผ่าน\", \"ปรับปรุง\")` หาก C2 มีค่า 48 จะแสดงคำใด?", "options": ["ปรับปรุง", "ผ่าน", "#NAME?"], "required": true, "points": 2, "grading": "auto"}, {"id": "ew3_auto2", "type": "choice_single", "label": "เครื่องมือใดช่วยให้เซลล์ที่มีคะแนนต่ำกว่า 50 เปลี่ยนเป็นสีแดงอ่อนโดยอัตโนมัติ?", "options": ["Conditional Formatting", "AutoFill", "Merge & Center"], "required": true, "points": 1, "grading": "auto"}, {"id": "ew3_short", "type": "short_text", "label": "เขียนสูตร `IF` ตรวจสอบยอดขายใน `B2`: ถ้าตั้งแต่ 1000 ขึ้นไปได้โบนัส `100` มิฉะนั้นได้ `0`", "placeholder": "=IF(B2>=1000, 100, 0)", "required": true, "points": 1, "grading": "ai_rubric"}, {"id": "ew3_long", "type": "long_text", "label": "วางแผนตั้งค่า Conditional Formatting 2 สี ให้ตารางคะแนนสอบของห้อง เพื่อช่วยครูมองเห็นกลุ่มเก่งและกลุ่มต้องช่วยเหลือทันที", "placeholder": "สีเขียวสำหรับเกณฑ์... / สีแดงสำหรับเกณฑ์...", "required": true, "points": 1, "grading": "ai_rubric"}, {"id": "ew3_sec3", "type": "section_header", "label": "ตอนที่ 3 : สะท้อนคิดหลังปฏิบัติการ (Reflection & AAR)", "description": "เขียนสรุปทักษะโปรแกรมสำนักงานที่ทำได้สำเร็จในคาบนี้ (ด้านคุณลักษณะ A : 2 คะแนน)"}, {"id": "ew3_aar_proud", "type": "long_text", "label": "1. ทักษะใหม่ที่ทำสำเร็จและสามารถนำไปประยุกต์ใช้ในงานเรียนหรือชีวิตจริงได้คืออะไร?", "placeholder": "เล่าสิ่งที่ทำสำเร็จ ปุ่มลัดหรือเครื่องมือที่ชอบ และแนวทางนำไปใช้งานจริง...", "required": true, "points": 2, "grading": "ai_rubric"}, {"id": "ew3_aar_feel", "type": "choice_single", "label": "2. ความมั่นใจในการใช้งานเครื่องมือบทนี้", "options": ["มั่นใจมาก ทำเองได้คล่อง", "ทำได้ส่วนใหญ่ แต่อยากฝึกซ้ำเพิ่ม", "อยากให้ครูสาธิตซ้ำเพิ่มเติม"], "required": true, "points": 0}]'::jsonb, '[{"block_id": "ew3_table", "title": "เขียนสูตร COUNTIF และ SUMIF ถูกต้องครบ 2 งาน", "kpa_dim": "P", "max_score": 3, "grading_owner": "ai", "criteria_levels": {"excellent": "กรอกครบ 2 รายการ ถูกต้อง สอดคล้องกับการปฏิบัติจริง", "good": "กรอกครบ 2 รายการ แต่รายละเอียดบางช่องยังสั้น", "improve": "กรอกไม่ครบหรือคลาดเคลื่อนจากหลักการ"}}, {"block_id": "ew3_short", "title": "เขียนสูตร IF คำนวณโบนัสถูกต้อง", "kpa_dim": "K", "max_score": 1, "grading_owner": "ai", "criteria_levels": {"excellent": "ตอบถูกต้องชัดเจน", "good": "ตอบใกล้เคียง", "improve": "ไม่ถูกต้อง"}}, {"block_id": "ew3_long", "title": "ออกแบบกฎสี Conditional Formatting 2 เกณฑ์ชัดเจน", "kpa_dim": "K", "max_score": 1, "grading_owner": "ai", "criteria_levels": {"excellent": "อธิบายขั้นตอนหรือเหตุผลชัดเจน", "good": "อธิบายได้พอเข้าใจ", "improve": "ขาดรายละเอียด"}}, {"block_id": "ew3_aar_proud", "title": "สะท้อนคิด AAR ท้ายคาบ", "kpa_dim": "A", "max_score": 2, "grading_owner": "ai", "criteria_levels": {"excellent": "สะท้อนความสำเร็จและแนวทางประยุกต์ชัดเจน", "good": "สะท้อนคิดตรงกิจกรรม", "improve": "สั้นเกินไป"}}]'::jsonb
) ON CONFLICT (id) DO UPDATE SET
  subject_code = EXCLUDED.subject_code,
  grade = EXCLUDED.grade,
  title = EXCLUDED.title,
  instructions = EXCLUDED.instructions,
  max_auto_score = EXCLUDED.max_auto_score,
  max_written_score = EXCLUDED.max_written_score,
  max_total_score = EXCLUDED.max_total_score,
  schema_json = EXCLUDED.schema_json,
  rubric_json = EXCLUDED.rubric_json,
  updated_at = now();

INSERT INTO public.lms_lessons (
  id, subject_code, grade, unit_no, unit_title, lesson_no, title, indicators,
  summary_md, cover_image_url, resources_json, pre_exam_id, post_exam_id,
  published, published_rooms, require_worksheet_for_post
) VALUES (
  'EXCEL_L04', 'EXCEL', 'ทุกระดับ', 2, 'หน่วยที่ 2 : การวิเคราะห์ข้อมูล แผนภูมิ และโครงงานแดชบอร์ด Excel', 4,
  'การเรียงลำดับ (Sort), การกรอง (Filter) และแผนภูมิสื่อสารข้อมูล', 'ว 4.2 (โปรแกรมตารางคำนวณ • แผนที่ 4)', '### สรุปสาระสำคัญ
- **Sort (เรียงลำดับ):** เรียงชื่อ ก–ฮ หรือเรียงคะแนนมาก→น้อย (ต้องเลือกทั้งตารางเพื่อไม่ให้ชื่อกับคะแนนสลับแถวกัน!)
- **Filter (กรองข้อมูล — `Ctrl+Shift+L`):** ซ่อนแถวที่ไม่ตรงเงื่อนไขชั่วคราว เช่น กรองดูเฉพาะห้อง `ม.1/2` หรือเฉพาะรายการหมวด `ค่าอาหาร` โดยไม่ลบข้อมูลจริง
- **แผนภูมิ (Insert → Charts):** คอลัมน์/แท่ง (เทียบกลุ่ม), เส้น (แนวโน้มตามเวลา), วงกลม (สัดส่วน 100%) พร้อมใส่ชื่อกราฟ ชื่อแกน/หน่วย และ Data Labels',
  'illustrations/excel-l04.svg', '[{"title": "Microsoft Excel — การเรียงลำดับ กรองข้อมูล และสร้างแผนภูมิ", "url": "https://support.microsoft.com/th-th/excel/", "provider": "Microsoft", "type": "article", "description": "เทคนิค Sort, Filter และ Chart Visualization"}]'::jsonb,
  'EXCEL_P04_PRE', 'EXCEL_P04_POST',
  false, ARRAY['ทั้งหมด'], false
) ON CONFLICT (id) DO UPDATE SET
  subject_code = EXCLUDED.subject_code,
  grade = EXCLUDED.grade,
  title = EXCLUDED.title,
  indicators = EXCLUDED.indicators,
  summary_md = EXCLUDED.summary_md,
  cover_image_url = EXCLUDED.cover_image_url,
  resources_json = EXCLUDED.resources_json,
  pre_exam_id = EXCLUDED.pre_exam_id,
  post_exam_id = EXCLUDED.post_exam_id,
  updated_at = now();

INSERT INTO public.lms_lesson_topics (
  id, lesson_id, topic_no, title, content_md, image_url, resources_json, quiz_questions_json, pass_score
) VALUES (
  'EXCEL_L04_T1', 'EXCEL_L04', 1, 'หัวข้อที่ 1 : การเรียงลำดับ (Sort) และการกรองข้อมูล (Filter) อย่างปลอดภัย',
  '#### 1. ข้อควรระวังสำคัญของการเรียงลำดับ (Sort)
- **ห้ามคลุมเฉพาะคอลัมน์คะแนนแล้วกด Sort แยกคอลัมน์เดียว!** เพราะคะแนนจะสลับไปอยู่กับชื่อเพื่อนคนอื่นทันที!
- วิธีที่ถูกต้อง: คลิกในตาราง (หรือคลุมทั้งตารางทุกคอลัมน์) แล้วใช้ **ข้อมูล (Data) → เรียงลำดับ (Sort)** โดยเลือก **Expand the selection** เสมอ!

#### 2. การกรองข้อมูล (Filter)
- เปิดปุ่มลูกศรหัวตารางด้วย **`Ctrl + Shift + L`**
- Filter แค่ **ซ่อนแถวอื่นชั่วคราว** เพื่อโฟกัสข้อมูลที่ต้องการ (ไม่ได้ลบข้อมูลทิ้ง!) กด **Clear Filter** ข้อมูลทั้งหมดจะกลับมาครบ', 'illustrations/excel-l04.svg', '[{"title": "Microsoft Excel — Sort & Filter ข้อมูลในตาราง", "url": "https://support.microsoft.com/th-th/excel/", "provider": "Microsoft", "type": "article", "description": "เรียงลำดับหลายเงื่อนไขและกรองข้อมูลอย่างปลอดภัย"}]'::jsonb,
  '[{"id": "q1", "question": "หากนักเรียนคลุมเฉพาะคอลัมน์ ''คะแนน'' คอลัมน์เดียวแล้วกดเรียงลำดับจากมากไปน้อยโดยไม่ขยายช่วงเลือก (Continue with current selection) จะเกิดผลเสียใด?", "choices": ["โปรแกรมจะคำนวณเกรดสี่ให้นักเรียนทุกคนในห้องโดยอัตโนมัติ", "ไฟล์เอกสารจะถูกบันทึกเป็นไฟล์ PDF ให้อัตโนมัติทันที", "คะแนนจะสลับไม่ตรงกับชื่อนักเรียนในแถวข้างเคียงจนข้อมูลผิด", "คอลัมน์ชื่อนักเรียนจะเปลี่ยนเป็นสีเขียวและเรียงตามตัวอักษรเอง"]}, {"id": "q2", "question": "เมื่อกดใช้คำสั่ง ''กรองข้อมูล (Filter)'' เพื่อดูเฉพาะนักเรียนห้อง ม.1/2 ข้อมูลของห้องอื่นจะเป็นอย่างไร?", "choices": ["ถูกลบออกจากไฟล์ถาวรไม่สามารถกู้กลับคืนมาได้อีก", "ถูกซ่อนการแสดงผลไว้ชั่วคราวเท่านั้น ไม่ได้ถูกลบหายไปจากไฟล์", "ถูกนำคะแนนไปบวกรวมเข้ากับนักเรียนห้อง ม.1/2 ทั้งหมด", "ถูกย้ายไปบันทึกไว้ในไฟล์ Microsoft Word อัตโนมัติ"]}, {"id": "q3", "question": "คีย์ลัดใดใช้เปิดหรือปิดปุ่มตัวกรองข้อมูล (Filter) ที่แถวหัวตาราง Excel ได้รวดเร็วที่สุด?", "choices": ["Ctrl + Z", "Ctrl + P", "Ctrl + Shift + L", "Alt + F4"]}, {"id": "q4", "question": "หากต้องการเรียงลำดับตารางนักเรียนโดยให้เรียง ''ตามห้องเรียนก่อน'' แล้วในห้องเดียวกันเรียง ''คะแนนจากมากไปน้อย'' ต้องทำอย่างไร?", "choices": ["ใช้หน้าต่าง Custom Sort แล้วกด Add Level เพื่อกำหนดเงื่อนไขเรียง 2 ระดับ", "พิมพ์เลขลำดับสลับแถวใหม่ด้วยมือทีละคนจนครบทั้งโรงเรียน", "สร้างไฟล์ Excel แยกไฟล์ละหนึ่งคนแล้วเรียงชื่อไฟล์ในโฟลเดอร์", "ลบชื่อห้องเรียนทั้งหมดออกก่อนแล้วค่อยเรียงเฉพาะคะแนน"]}, {"id": "q5", "question": "เหตุใดแถวหัวตารางของข้อมูลที่ต้องใช้ Sort/Filter จึงควรตั้งค่า ''ตรึงแนว (Freeze Top Row)'' ควบคู่ไปด้วย?", "choices": ["เพื่อสั่งพิมพ์เฉพาะแถวที่หนึ่งออกมาเพียงบรรทัดเดียว", "ให้แถวหัวคอลัมน์ค้างอยู่ด้านบนเสมอแม้เลื่อนดูแถวล่างๆ", "เพื่อเปลี่ยนสีหัวตารางให้กะพริบเตือนเมื่อมีข้อมูลผิดพลาด", "เพื่อล็อกไม่ให้ใครสามารถกรอกตัวเลขใหม่ลงในแถวด้านล่างได้"]}]'::jsonb, 4
) ON CONFLICT (id) DO UPDATE SET
  title = EXCLUDED.title,
  content_md = EXCLUDED.content_md,
  image_url = EXCLUDED.image_url,
  resources_json = EXCLUDED.resources_json,
  quiz_questions_json = EXCLUDED.quiz_questions_json,
  pass_score = EXCLUDED.pass_score,
  updated_at = now();

INSERT INTO public.lms_lesson_topics (
  id, lesson_id, topic_no, title, content_md, image_url, resources_json, quiz_questions_json, pass_score
) VALUES (
  'EXCEL_L04_T2', 'EXCEL_L04', 2, 'หัวข้อที่ 2 : การสร้างแผนภูมิสื่อสารข้อมูล (Column, Line, Pie Charts)',
  '#### เลือกชนิดกราฟให้ตรงคำถาม
- **แผนภูมิคอลัมน์/แท่ง (Column/Bar):** เปรียบเทียบปริมาณระหว่างกลุ่ม (เช่น ยอดขายขนมแต่ละชนิด, คะแนนเฉลี่ยแต่ละห้อง)
- **แผนภูมิเส้น (Line):** ดูแนวโน้มการเปลี่ยนแปลงตามเวลา (เช่น รายรับรายเดือน ม.ค.–ธ.ค., อุณหภูมิรายวัน)
- **แผนภูมิวงกลม (Pie):** แสดงสัดส่วนร้อยละรวมเป็น 100% (เช่น สัดส่วนค่าใช้จ่าย 4 หมวด)

#### ตกแต่งแผนภูมิให้อ่านง่ายใน 3 วินาที
คลิกปุ่ม `+` ข้างกราฟ → ติ๊ก **Chart Title** (ตั้งชื่อสื่อประเด็น), **Axis Titles** (ใส่หน่วยวัด), และ **Data Labels** (แสดงตัวเลขกำกับชัดเจน)', 'illustrations/excel-l04.svg', '[{"title": "Microsoft Excel — สร้างแผนภูมิที่เหมาะกับข้อมูล", "url": "https://support.microsoft.com/th-th/excel/", "provider": "Microsoft", "type": "article", "description": "คู่มือสร้าง Column, Line และ Pie Chart พร้อม Data Labels"}]'::jsonb,
  '[{"id": "q1", "question": "ต้องการแสดง ''สัดส่วนค่าใช้จ่าย 4 หมวด (อาหาร เดินทาง อุปกรณ์ ออม) รวมเป็น 100%'' ควรเลือกแผนภูมิใด?", "choices": ["แผนภูมิวงกลม (Pie Chart) พร้อมแสดงเปอร์เซ็นต์กำกับ", "แผนภูมิกระจาย (Scatter Plot) สองแกนต่อเนื่อง", "แผนภูมิเส้นต่อเนื่อง (Line Chart) เรียงตามชั่วโมง", "ตารางตัวอักษรล้วนโดยไม่ต้องใส่ตัวเลขสัดส่วน"]}, {"id": "q2", "question": "ต้องการแสดง ''แนวโน้มยอดเงินออมรายเดือนตั้งแต่ มกราคม ถึง ธันวาคม'' ควรเลือกแผนภูมิใด?", "choices": ["แผนภูมิรูปภาพแบบไม่มีแกนตั้งแสดงจำนวนเงิน", "แผนภูมิโดนัทสามมิติแบบซ่อนตัวเลขทั้งหมด", "แผนภูมิวงกลมแบ่งสิบสองชิ้นที่ขนาดใกล้เคียงกันมาก", "แผนภูมิเส้น (Line Chart) เพื่อเห็นแนวโน้มตามเวลาชัดเจน"]}, {"id": "q3", "question": "หากตัวเลขในตารางต้นทางของแผนภูมิถูกแก้ไขใหม่ แผนภูมิใน Excel ที่ผูกกับตารางนั้นจะเป็นอย่างไร?", "choices": ["ปรับความสูงของแท่งหรือจุดบนเส้นกราฟให้อัปเดตตามข้อมูลใหม่ทันที", "ค้างรูปภาพเดิมไว้ต้องลบกราฟทิ้งแล้วสร้างใหม่ทุกครั้ง", "หายไปจากแผ่นงานทันทีจนกว่าจะกดคำสั่ง Undo", "เปลี่ยนชนิดกราฟจากกราฟแท่งเป็นกราฟวงกลมโดยอัตโนมัติ"]}, {"id": "q4", "question": "ปุ่มเครื่องหมายบวก (`+` Chart Elements) ด้านขวาบนของแผนภูมิใน Excel ใช้ทำหน้าที่ใด?", "choices": ["เปิด-ปิดส่วนประกอบกราฟ เช่น ชื่อแกนและป้ายตัวเลข", "บวกตัวเลขทุกช่องในตารางเข้าด้วยกันโดยอัตโนมัติ", "ขยายขนาดหน้าต่างโปรแกรมให้เต็มหน้าจอคอมพิวเตอร์", "เพิ่มจำนวนแผ่นงานใหม่ในไฟล์ Excel อีกสิบแผ่น"]}, {"id": "q5", "question": "เหตุใดการทำแผนภูมิคอลัมน์จึงควรตั้งค่าแกนตั้ง (Y-Axis) ให้เริ่มต้นที่ `0` เสมอ?", "choices": ["เพื่อซ่อนแท่งข้อมูลที่มีค่าน้อยที่สุดไม่ให้แสดงบนกราฟ", "เพื่อแสดงสัดส่วนความแตกต่างของแต่ละแท่งตามความจริงไม่หลอกตาผู้ชม", "เพื่อทำให้กราฟมีสีสันสวยงามมากขึ้นกว่าปกติ", "เพราะโปรแกรม Excel ไม่อนุญาตให้พิมพ์เลขอื่นนอกจากศูนย์"]}]'::jsonb, 4
) ON CONFLICT (id) DO UPDATE SET
  title = EXCLUDED.title,
  content_md = EXCLUDED.content_md,
  image_url = EXCLUDED.image_url,
  resources_json = EXCLUDED.resources_json,
  quiz_questions_json = EXCLUDED.quiz_questions_json,
  pass_score = EXCLUDED.pass_score,
  updated_at = now();

INSERT INTO public.lms_worksheets (
  id, subject_code, grade, lesson_id, title, instructions, published, published_rooms,
  max_auto_score, max_written_score, max_total_score, schema_json, rubric_json
) VALUES (
  'EXCEL_W04', 'EXCEL', 'ทุกระดับ', 'EXCEL_L04', 'ใบงาน Excel ที่ 4 : Sort, Filter และแผนภูมิสื่อสารข้อมูล', 'วางแผนการกรอง เรียงลำดับ และเลือกชนิดแผนภูมิที่เหมาะสมกับข้อมูลจริง (K=4, P=4, A=2 รวม 10 คะแนน)',
  false, ARRAY['ทั้งหมด'],
  3, 7, 10,
  '[{"id": "ew4_sec1", "type": "section_header", "label": "ตอนที่ 1 : จับคู่โจทย์ข้อมูลกับชนิดแผนภูมิที่เหมาะสม", "description": "เลือกโจทย์ข้อมูลจริง 2 โจทย์ แล้วระบุชนิดแผนภูมิ Excel และองค์ประกอบที่ต้องเปิดใช้"}, {"id": "ew4_table", "type": "table_fill", "label": "ตารางวางแผนสร้างแผนภูมิใน MS Excel (2 โจทย์)", "required": true, "points": 3, "grading": "ai_rubric", "columns": [{"key": "data", "label": "ชุดข้อมูลที่ต้องการนำเสนอ", "placeholder": "เช่น 1. เงินออมรายเดือน / 2. สัดส่วนรายจ่าย 4 หมวด"}, {"key": "chart", "label": "ชนิดแผนภูมิที่เลือก", "placeholder": "เช่น กราฟเส้น / กราฟวงกลม / กราฟคอลัมน์"}, {"key": "elem", "label": "ส่วนประกอบที่เพิ่ม (Title/Axis/Label)", "placeholder": "เช่น ชื่อกราฟ + หน่วยบาทที่แกน Y + Data Labels"}], "presetRows": [{"data": "", "chart": "", "elem": ""}, {"data": "", "chart": "", "elem": ""}]}, {"id": "ew4_sec2", "type": "section_header", "label": "ตอนที่ 2 : ความเข้าใจเรื่อง Sort, Filter และ Freeze Panes", "description": "เลือกคำตอบที่ถูกต้องและอธิบายข้อควรระวัง"}, {"id": "ew4_auto1", "type": "choice_single", "label": "เมื่อกดใช้ Filter เพื่อแสดงเฉพาะข้อมูลหมวด ''อาหาร'' ข้อมูลหมวดอื่นจะเป็นอย่างไร?", "options": ["ถูกซ่อนไว้ชั่วคราว ไม่ได้ถูกลบหายไป", "ถูกลบออกจากไฟล์ถาวร", "ถูกบวกรวมเข้ากับหมวดอาหาร"], "required": true, "points": 2, "grading": "auto"}, {"id": "ew4_auto2", "type": "choice_single", "label": "คำสั่งใดช่วยตรึงแถวหัวตารางให้อยู่ด้านบนเสมอเมื่อเลื่อนดูข้อมูลยาวหลายร้อยแถว?", "options": ["Freeze Top Row (ตรึงแถวบนสุด)", "Remove Duplicates", "Merge & Center"], "required": true, "points": 1, "grading": "auto"}, {"id": "ew4_short", "type": "short_text", "label": "คีย์ลัดสำหรับเปิด-ปิดปุ่ม Filter ที่แถวหัวตาราง Excel คือปุ่มใด?", "placeholder": "Ctrl + Shift + L", "required": true, "points": 1, "grading": "ai_rubric"}, {"id": "ew4_long", "type": "long_text", "label": "อธิบายผลเสียที่อาจเกิดขึ้นหากคลุมเฉพาะคอลัมน์ ''คะแนน'' เพียงคอลัมน์เดียวแล้วสั่ง Sort โดยไม่เลือกทั้งตาราง", "placeholder": "หากเรียงเฉพาะคอลัมน์เดียวจะเกิดปัญหาคือ...", "required": true, "points": 1, "grading": "ai_rubric"}, {"id": "ew4_sec3", "type": "section_header", "label": "ตอนที่ 3 : สะท้อนคิดหลังปฏิบัติการ (Reflection & AAR)", "description": "เขียนสรุปทักษะโปรแกรมสำนักงานที่ทำได้สำเร็จในคาบนี้ (ด้านคุณลักษณะ A : 2 คะแนน)"}, {"id": "ew4_aar_proud", "type": "long_text", "label": "1. ทักษะใหม่ที่ทำสำเร็จและสามารถนำไปประยุกต์ใช้ในงานเรียนหรือชีวิตจริงได้คืออะไร?", "placeholder": "เล่าสิ่งที่ทำสำเร็จ ปุ่มลัดหรือเครื่องมือที่ชอบ และแนวทางนำไปใช้งานจริง...", "required": true, "points": 2, "grading": "ai_rubric"}, {"id": "ew4_aar_feel", "type": "choice_single", "label": "2. ความมั่นใจในการใช้งานเครื่องมือบทนี้", "options": ["มั่นใจมาก ทำเองได้คล่อง", "ทำได้ส่วนใหญ่ แต่อยากฝึกซ้ำเพิ่ม", "อยากให้ครูสาธิตซ้ำเพิ่มเติม"], "required": true, "points": 0}]'::jsonb, '[{"block_id": "ew4_table", "title": "เลือกชนิดแผนภูมิและส่วนประกอบกราฟครบ 2 โจทย์ถูกต้อง", "kpa_dim": "P", "max_score": 3, "grading_owner": "ai", "criteria_levels": {"excellent": "กรอกครบ 2 รายการ ถูกต้อง สอดคล้องกับการปฏิบัติจริง", "good": "กรอกครบ 2 รายการ แต่รายละเอียดบางช่องยังสั้น", "improve": "กรอกไม่ครบหรือคลาดเคลื่อนจากหลักการ"}}, {"block_id": "ew4_short", "title": "ระบุคีย์ลัดเปิด-ปิด Filter ถูกต้อง", "kpa_dim": "K", "max_score": 1, "grading_owner": "ai", "criteria_levels": {"excellent": "ตอบถูกต้องชัดเจน", "good": "ตอบใกล้เคียง", "improve": "ไม่ถูกต้อง"}}, {"block_id": "ew4_long", "title": "อธิบายความเสี่ยงของการ Sort แยกคอลัมน์ได้ถูกต้อง", "kpa_dim": "K", "max_score": 1, "grading_owner": "ai", "criteria_levels": {"excellent": "อธิบายขั้นตอนหรือเหตุผลชัดเจน", "good": "อธิบายได้พอเข้าใจ", "improve": "ขาดรายละเอียด"}}, {"block_id": "ew4_aar_proud", "title": "สะท้อนคิด AAR ท้ายคาบ", "kpa_dim": "A", "max_score": 2, "grading_owner": "ai", "criteria_levels": {"excellent": "สะท้อนความสำเร็จและแนวทางประยุกต์ชัดเจน", "good": "สะท้อนคิดตรงกิจกรรม", "improve": "สั้นเกินไป"}}]'::jsonb
) ON CONFLICT (id) DO UPDATE SET
  subject_code = EXCLUDED.subject_code,
  grade = EXCLUDED.grade,
  title = EXCLUDED.title,
  instructions = EXCLUDED.instructions,
  max_auto_score = EXCLUDED.max_auto_score,
  max_written_score = EXCLUDED.max_written_score,
  max_total_score = EXCLUDED.max_total_score,
  schema_json = EXCLUDED.schema_json,
  rubric_json = EXCLUDED.rubric_json,
  updated_at = now();

INSERT INTO public.lms_lessons (
  id, subject_code, grade, unit_no, unit_title, lesson_no, title, indicators,
  summary_md, cover_image_url, resources_json, pre_exam_id, post_exam_id,
  published, published_rooms, require_worksheet_for_post
) VALUES (
  'EXCEL_L05', 'EXCEL', 'ทุกระดับ', 2, 'หน่วยที่ 2 : การวิเคราะห์ข้อมูล แผนภูมิ และโครงงานแดชบอร์ด Excel', 5,
  'โครงงานบัญชีรายรับ-รายจ่าย แดชบอร์ดสรุปผล & ตั้งค่าพิมพ์ A4', 'ว 4.2 (โปรแกรมตารางคำนวณ • แผนที่ 5)', '### สรุปสาระสำคัญ
- **โครงงานบัญชีรายรับ-รายจ่ายส่วนตัว / กิจกรรมห้องเรียน:** บูรณาการครบทุกทักษะ (วันที่, รายการ, หมวดหมู่, รายรับ, รายจ่าย, คงเหลือสะสม) ใช้สูตร `SUM`, `SUMIF`, `IF` และแผนภูมิวงกลมสรุปสัดส่วนค่าใช้จ่าย
- **การตรวจสอบข้อมูล (Data Validation):** สร้างปุ่ม Dropdown ให้เลือกหมวดหมู่ได้ทันที ป้องกันการพิมพ์ชื่อหมวดผิดจนสูตร `SUMIF` นับตกหล่น!
- **การตั้งค่าพิมพ์ A4 ไม่ให้ตารางขาดครึ่ง (Page Layout → Scale to Fit):** เลือกแนวนอน (Landscape) + **`Fit All Columns on One Page`** และตั้ง **Print Titles** ซ้ำแถวหัวตารางทุกหน้าพิมพ์',
  'illustrations/excel-l05.svg', '[{"title": "Microsoft Excel — ตั้งค่าพิมพ์แผ่นงานให้พอดีหน้ากระดาษ A4", "url": "https://support.microsoft.com/th-th/excel/", "provider": "Microsoft", "type": "article", "description": "Fit All Columns on One Page, Print Area และ Print Titles"}]'::jsonb,
  'EXCEL_P05_PRE', 'EXCEL_P05_POST',
  false, ARRAY['ทั้งหมด'], false
) ON CONFLICT (id) DO UPDATE SET
  subject_code = EXCLUDED.subject_code,
  grade = EXCLUDED.grade,
  title = EXCLUDED.title,
  indicators = EXCLUDED.indicators,
  summary_md = EXCLUDED.summary_md,
  cover_image_url = EXCLUDED.cover_image_url,
  resources_json = EXCLUDED.resources_json,
  pre_exam_id = EXCLUDED.pre_exam_id,
  post_exam_id = EXCLUDED.post_exam_id,
  updated_at = now();

INSERT INTO public.lms_lesson_topics (
  id, lesson_id, topic_no, title, content_md, image_url, resources_json, quiz_questions_json, pass_score
) VALUES (
  'EXCEL_L05_T1', 'EXCEL_L05', 1, 'หัวข้อที่ 1 : โครงสร้างตารางบัญชีรายรับ-รายจ่าย & Data Validation Dropdown',
  '#### 1. สูตรยอดคงเหลือสะสม (Running Balance)
- แถวแรก (`F2`): `=D2-E2` (รายรับ - รายจ่าย)
- แถวถัดไป (`F3`): **`=F2+D3-E3`** (ยอดคงเหลือเดิม + รายรับใหม่ - รายจ่ายใหม่) แล้วลาก AutoFill ลงได้ทุกแถว!

#### 2. ทำไมต้องใช้ Data Validation (Dropdown List)?
หากบางแถวพิมพ์ว่า `ค่าอาหาร` แต่บางแถวพิมพ์ `อาหาร ` (มีวรรคต่อท้าย) สูตร `SUMIF` จะมองเป็นคนละคำ! การตั้ง **Data → Data Validation → List** ให้กดเลือกหมวดหมู่จากรายการช่วยตัดปัญหาพิมพ์ผิด 100%', 'illustrations/excel-l05.svg', '[{"title": "Microsoft Excel — สร้างรายการแบบเลื่อนลง (Dropdown List)", "url": "https://support.microsoft.com/th-th/excel/", "provider": "Microsoft", "type": "article", "description": "ป้องกันการพิมพ์หมวดหมู่ผิดพลาดด้วย Data Validation"}]'::jsonb,
  '[{"id": "q1", "question": "ในตารางบัญชี (คอลัมน์ D=รายรับ, E=รายจ่าย, F=คงเหลือ) สูตรคำนวณยอดคงเหลือสะสมในเซลล์ `F3` คือข้อใด?", "choices": ["=MAX(F2:E3) (หาค่ามากที่สุดระหว่างยอดเดิมกับรายจ่าย)", "=AVERAGE(D2:E3) (หาค่าเฉลี่ยของรายรับและรายจ่าย)", "=F2+D3-E3 (นำยอดคงเหลือแถวก่อน บวกรายรับใหม่ ลบรายจ่ายใหม่)", "=D3+E3 (นำรายรับบวกกับรายจ่ายในแถวเดียวกัน)"]}, {"id": "q2", "question": "เครื่องมือ ''Data Validation → List'' (สร้าง Dropdown เลือกหมวดหมู่) มีข้อดีสำคัญอย่างไรต่อสูตร `SUMIF`?", "choices": ["ช่วยเปลี่ยนค่าเงินบาทให้กลายเป็นสกุลเงินดอลลาร์อัตโนมัติ", "ป้องกันการพิมพ์ชื่อหมวดหมู่สะกดผิดหรือเคาะวรรคเกินจนสูตร SUMIF นับตกหล่น", "ช่วยสร้างแผนภูมิสามมิติให้เองทุกครั้งที่เลือกหมวดหมู่", "ช่วยลบรายการรายจ่ายที่มีมูลค่าสูงกว่าห้าร้อยบาททิ้งอัตโนมัติ"]}, {"id": "q3", "question": "หากยอดรายรับรวมอยู่ใน `D22` และรายจ่ายรวมอยู่ใน `E22` สูตรตรวจสถานะการเงิน `=IF(D22>=E22, \"มีเงินออม\", \"ใช้เกินงบ\")` ทำงานอย่างไร?", "choices": ["นำรายรับรวมมาคูณกับรายจ่ายรวมแล้วแสดงเป็นข้อความ", "ลบรายการใช้จ่ายที่เกินงบออกจากตารางโดยอัตโนมัติ", "แสดง ''มีเงินออม'' ถ้ารายรับมากกว่ารายจ่าย ไม่งั้น ''ใช้เกินงบ''", "คำนวณดอกเบี้ยเงินฝากธนาคารให้เองทุกสิ้นเดือน"]}, {"id": "q4", "question": "การออกแบบหน้า ''Dashboard สรุปผล'' ในไฟล์ Excel ที่ดีควรมีลักษณะอย่างไร?", "choices": ["ใช้ตัวอักษรขนาด 8 พอยต์และสีพื้นหลังสิบสีตัดกันทุกตาราง", "รวมข้อมูลดิบหลายพันแถวมาอัดไว้ในหน้าเดียวกันโดยไม่สรุปตัวเลขเลย", "รวบรวมตัวเลขสรุปสำคัญ (KPI) คู่กับแผนภูมิที่อ่านเข้าใจภาพรวมได้จบในหน้าเดียว", "ซ่อนตัวเลขผลรวมทั้งหมดและใส่เฉพาะรูปการ์ตูนตกแต่งเต็มหน้า"]}, {"id": "q5", "question": "การทำบัญชีรายรับ-รายจ่ายด้วย Excel มีประโยชน์ต่อการวางแผนการเงินของนักเรียนอย่างไร?", "choices": ["ช่วยให้ไม่ต้องจดบันทึกรายการซื้อของเลยตลอดทั้งเดือน", "เห็นหมวดค่าใช้จ่ายสูงสุดจากกราฟและวางแผนออมเงินได้จริง", "ทำให้จำนวนเงินค่าขนมในกระเป๋าเพิ่มขึ้นเองโดยไม่ต้องออม", "ช่วยให้สามารถสั่งซื้อสินค้าออนไลน์ได้ฟรีโดยไม่ต้องจ่ายเงิน"]}]'::jsonb, 4
) ON CONFLICT (id) DO UPDATE SET
  title = EXCLUDED.title,
  content_md = EXCLUDED.content_md,
  image_url = EXCLUDED.image_url,
  resources_json = EXCLUDED.resources_json,
  quiz_questions_json = EXCLUDED.quiz_questions_json,
  pass_score = EXCLUDED.pass_score,
  updated_at = now();

INSERT INTO public.lms_lesson_topics (
  id, lesson_id, topic_no, title, content_md, image_url, resources_json, quiz_questions_json, pass_score
) VALUES (
  'EXCEL_L05_T2', 'EXCEL_L05', 2, 'หัวข้อที่ 2 : การตั้งค่าพิมพ์ Excel ให้พอดีหน้ากระดาษ A4 (ไม่ขาดคอลัมน์!)',
  '#### แก้ปัญหาพิมพ์ Excel แล้วคอลัมน์สุดท้ายหลุดไปอีกแผ่น!
1. **เลือกแนวกระดาษ:** ตารางหลายคอลัมน์ให้ตั้ง **แนวนอน (Landscape)** ที่แท็บ เค้าโครงหน้ากระดาษ (Page Layout)
2. **ย่อให้พอดีความกว้าง 1 หน้า:** ในหน้าต่าง Print (`Ctrl+P`) เลือก Scaling → **`Fit All Columns on One Page`** (จัดคอลัมน์ทั้งหมดให้อยู่ในหน้าเดียว)
3. **Print Titles (Rows to repeat at top):** เมื่อพิมพ์ตารางยาวหลายหน้า ตั้งให้แถวหัวตารางพิมพ์ซ้ำบนสุดทุกหน้ากระดาษ
4. **Gridlines / Borders:** ใส่เส้นตาราง (Borders) ให้เรียบร้อยก่อนพิมพ์หรือส่งออก PDF เพราะเส้นตารางจางๆ บนจอจะไม่ติดกระดาษหากไม่ได้ใส่ Border!', 'illustrations/excel-l05.svg', '[{"title": "Microsoft Excel — แก้ปัญหาตารางตกหน้าตอนพิมพ์ A4", "url": "https://support.microsoft.com/th-th/excel/", "provider": "Microsoft", "type": "article", "description": "Fit All Columns on One Page และ Print Titles"}]'::jsonb,
  '[{"id": "q1", "question": "ปัญหาตาราง Excel ที่มี 10 คอลัมน์เวลาสั่งพิมพ์แล้ว 2 คอลัมน์สุดท้ายหลุดไปอยู่อีกแผ่น ควรแก้ด้วยคำสั่งใดเร็วที่สุด?", "choices": ["ลบ 2 คอลัมน์สุดท้ายออกจากตารางทิ้งก่อนกดสั่งพิมพ์", "พิมพ์ออกมาสองแผ่นแล้วนำกรรไกรมาตัดแปะเทปกาวต่อกันเอง", "เปลี่ยนชื่อแผ่นงานให้สั้นลงเหลือเพียงหนึ่งตัวอักษร", "ตั้งหน้าแนวนอนและเลือก Fit All Columns on One Page"]}, {"id": "q2", "question": "เหตุใดเมื่อสั่งพิมพ์แผ่นงาน Excel ออกกระดาษแล้วจึงไม่เห็นเส้นตาราง ทั้งที่บนหน้าจอคอมพิวเตอร์มองเห็นช่องตาราง?", "choices": ["เพราะตารางยังมีจำนวนแถวไม่ครบห้าสิบแถวตามเงื่อนไขของโปรแกรม", "เพราะเครื่องพิมพ์ไม่มีหมึกสำหรับพิมพ์เส้นตรงในแนวตั้งและแนวนอน", "ต้องใส่เส้นขอบ (Borders) หรือติ๊ก Print Gridlines ก่อนพิมพ์", "เพราะโปรแกรม Excel ไม่อนุญาตให้พิมพ์เส้นตารางลงบนกระดาษขนาด A4"]}, {"id": "q3", "question": "คำสั่ง ''Print Titles → Rows to repeat at top'' ในแท็บ Page Layout มีประโยชน์อย่างไร?", "choices": ["สั่งให้ยกเลิกการพิมพ์แถวที่หนึ่งออกจากกระดาษทุกแผ่น", "สั่งให้เปลี่ยนฟอนต์ของแถวบนสุดเป็นภาษาอังกฤษทั้งหมด", "สั่งให้แถวหัวตารางพิมพ์ซ้ำด้านบนสุดของกระดาษทุกหน้าโดยอัตโนมัติ", "สั่งให้พิมพ์เฉพาะชื่อไฟล์ตัวใหญ่ไว้กลางหน้ากระดาษแผ่นแรก"]}, {"id": "q4", "question": "หากในแผ่นงานมีทั้งตารางคำนวณและตารางทดเลข แต่ต้องการสั่งพิมพ์เฉพาะช่วง `A1:G25` ควรใช้คำสั่งใด?", "choices": ["ลบตารางทดเลขทั้งหมดทิ้งถาวรโดยไม่ต้องสำรองไว้", "กำหนดพื้นที่พิมพ์ (Set Print Area) เฉพาะช่วง A1:G25", "ย้ายตารางทดเลขไปวางทับด้านบนตารางหลัก", "เปลี่ยนสีตัวอักษรในตารางทดเลขเป็นสีแดงสด"]}, {"id": "q5", "question": "มุมมอง ''Page Break Preview'' (มุมมองตัวแบ่งหน้า) ที่มุมขวาล่างของ Excel ช่วยงานพิมพ์อย่างไร?", "choices": ["เปลี่ยนหน้าต่าง Excel ให้กลายเป็นสไลด์นำเสนอเต็มหน้าจอ", "แสดงเส้นประขอบเขตแต่ละหน้าพิมพ์และลากปรับแบ่งหน้าได้", "แสดงประวัติการแก้ไขสูตรคำนวณทั้งหมดตั้งแต่เริ่มสร้างไฟล์", "ปิดการใช้งานสูตรคำนวณทั้งหมดชั่วคราวเพื่อประหยัดแบตเตอรี่"]}]'::jsonb, 4
) ON CONFLICT (id) DO UPDATE SET
  title = EXCLUDED.title,
  content_md = EXCLUDED.content_md,
  image_url = EXCLUDED.image_url,
  resources_json = EXCLUDED.resources_json,
  quiz_questions_json = EXCLUDED.quiz_questions_json,
  pass_score = EXCLUDED.pass_score,
  updated_at = now();

INSERT INTO public.lms_worksheets (
  id, subject_code, grade, lesson_id, title, instructions, published, published_rooms,
  max_auto_score, max_written_score, max_total_score, schema_json, rubric_json
) VALUES (
  'EXCEL_W05', 'EXCEL', 'ทุกระดับ', 'EXCEL_L05', 'ใบงาน Excel ที่ 5 : โครงงานบัญชีรายรับ-รายจ่าย แดชบอร์ด & พิมพ์ A4', 'ออกแบบโครงสร้างตารางบัญชีรายรับ-รายจ่าย สูตรยอดคงเหลือสะสม และตั้งค่าพิมพ์ A4 พอดีหน้า (K=4, P=4, A=2 รวม 10 คะแนน)',
  false, ARRAY['ทั้งหมด'],
  3, 7, 10,
  '[{"id": "ew5_sec1", "type": "section_header", "label": "ตอนที่ 1 : ออกแบบตารางบัญชีรายรับ-รายจ่ายและแดชบอร์ดสรุปผล", "description": "ระบุหมวดหมู่ Dropdown และสูตรคำนวณหลัก 2 ส่วนของโครงงานบัญชีรายรับ-รายจ่าย"}, {"id": "ew5_table", "type": "table_fill", "label": "ตารางออกแบบระบบบัญชีรายรับ-รายจ่ายใน MS Excel (2 ส่วน)", "required": true, "points": 3, "grading": "ai_rubric", "columns": [{"key": "part", "label": "ส่วนของระบบบัญชี", "placeholder": "1. ตารางบันทึก (คงเหลือสะสม) / 2. สรุปยอดแยกหมวด"}, {"key": "formula", "label": "สูตรหรือเครื่องมือที่ใช้", "placeholder": "เช่น =F2+D3-E3 + Data Validation / =SUMIF(...) + Pie Chart"}, {"key": "check", "label": "สิ่งที่ตรวจสอบความถูกต้อง", "placeholder": "เช่น ยอดคงเหลือตรงเงินจริง / สัดส่วนรวมครบ 100%"}], "presetRows": [{"part": "", "formula": "", "check": ""}, {"part": "", "formula": "", "check": ""}]}, {"id": "ew5_sec2", "type": "section_header", "label": "ตอนที่ 2 : Data Validation และการตั้งค่าพิมพ์ A4", "description": "เลือกคำตอบที่ถูกต้องและสรุปการตั้งค่าพิมพ์"}, {"id": "ew5_auto1", "type": "choice_single", "label": "หากตารางบัญชีมี 9 คอลัมน์แล้ว 2 คอลัมน์ท้ายหลุดไปอีกแผ่น ควรตั้งค่า Scaling แบบใด?", "options": ["Fit All Columns on One Page", "No Scaling", "Zoom 200%"], "required": true, "points": 2, "grading": "auto"}, {"id": "ew5_auto2", "type": "choice_single", "label": "เหตุใดจึงควรทำ Dropdown ด้วย Data Validation สำหรับคอลัมน์ ''หมวดหมู่''?", "options": ["ป้องกันพิมพ์ชื่อหมวดผิดจนสูตร SUMIF/COUNTIF นับตกหล่น", "ทำให้ฟอนต์ใหญ่ขึ้นอัตโนมัติ", "เพื่อซ่อนตัวเลขรายจ่าย"], "required": true, "points": 1, "grading": "auto"}, {"id": "ew5_short", "type": "short_text", "label": "เขียนสูตรยอดคงเหลือสะสมในช่อง `F3` เมื่อ `F2` คือยอดเดิม, `D3` คือรายรับ และ `E3` คือรายจ่าย", "placeholder": "=F2+D3-E3", "required": true, "points": 1, "grading": "ai_rubric"}, {"id": "ew5_long", "type": "long_text", "label": "สรุป 3 ขั้นตอนตั้งค่าหน้าพิมพ์ Excel ก่อนสั่งพิมพ์ A4 หรือส่งออก PDF เพื่อไม่ให้ตารางขาดคอลัมน์และมีเส้นขอบชัดเจน", "placeholder": "1. ใส่เส้นขอบ Borders... 2. ตั้งแนวนอน/Fit All Columns... 3. ตั้ง Print Titles...", "required": true, "points": 1, "grading": "ai_rubric"}, {"id": "ew5_sec3", "type": "section_header", "label": "ตอนที่ 3 : สะท้อนคิดหลังปฏิบัติการ (Reflection & AAR)", "description": "เขียนสรุปทักษะโปรแกรมสำนักงานที่ทำได้สำเร็จในคาบนี้ (ด้านคุณลักษณะ A : 2 คะแนน)"}, {"id": "ew5_aar_proud", "type": "long_text", "label": "1. ทักษะใหม่ที่ทำสำเร็จและสามารถนำไปประยุกต์ใช้ในงานเรียนหรือชีวิตจริงได้คืออะไร?", "placeholder": "เล่าสิ่งที่ทำสำเร็จ ปุ่มลัดหรือเครื่องมือที่ชอบ และแนวทางนำไปใช้งานจริง...", "required": true, "points": 2, "grading": "ai_rubric"}, {"id": "ew5_aar_feel", "type": "choice_single", "label": "2. ความมั่นใจในการใช้งานเครื่องมือบทนี้", "options": ["มั่นใจมาก ทำเองได้คล่อง", "ทำได้ส่วนใหญ่ แต่อยากฝึกซ้ำเพิ่ม", "อยากให้ครูสาธิตซ้ำเพิ่มเติม"], "required": true, "points": 0}]'::jsonb, '[{"block_id": "ew5_table", "title": "ออกแบบโครงสร้างบัญชีและสูตรสรุปผลครบ 2 ส่วนถูกต้อง", "kpa_dim": "P", "max_score": 3, "grading_owner": "ai", "criteria_levels": {"excellent": "กรอกครบ 2 รายการ ถูกต้อง สอดคล้องกับการปฏิบัติจริง", "good": "กรอกครบ 2 รายการ แต่รายละเอียดบางช่องยังสั้น", "improve": "กรอกไม่ครบหรือคลาดเคลื่อนจากหลักการ"}}, {"block_id": "ew5_short", "title": "เขียนสูตร Running Balance ถูกต้อง", "kpa_dim": "K", "max_score": 1, "grading_owner": "ai", "criteria_levels": {"excellent": "ตอบถูกต้องชัดเจน", "good": "ตอบใกล้เคียง", "improve": "ไม่ถูกต้อง"}}, {"block_id": "ew5_long", "title": "สรุป 3 ขั้นตอนตั้งค่าพิมพ์ Excel A4 ครบถ้วนถูกต้อง", "kpa_dim": "K", "max_score": 1, "grading_owner": "ai", "criteria_levels": {"excellent": "อธิบายขั้นตอนหรือเหตุผลชัดเจน", "good": "อธิบายได้พอเข้าใจ", "improve": "ขาดรายละเอียด"}}, {"block_id": "ew5_aar_proud", "title": "สะท้อนคิด AAR ท้ายคาบ", "kpa_dim": "A", "max_score": 2, "grading_owner": "ai", "criteria_levels": {"excellent": "สะท้อนความสำเร็จและแนวทางประยุกต์ชัดเจน", "good": "สะท้อนคิดตรงกิจกรรม", "improve": "สั้นเกินไป"}}]'::jsonb
) ON CONFLICT (id) DO UPDATE SET
  subject_code = EXCLUDED.subject_code,
  grade = EXCLUDED.grade,
  title = EXCLUDED.title,
  instructions = EXCLUDED.instructions,
  max_auto_score = EXCLUDED.max_auto_score,
  max_written_score = EXCLUDED.max_written_score,
  max_total_score = EXCLUDED.max_total_score,
  schema_json = EXCLUDED.schema_json,
  rubric_json = EXCLUDED.rubric_json,
  updated_at = now();

INSERT INTO public.lms_lessons (
  id, subject_code, grade, unit_no, unit_title, lesson_no, title, indicators,
  summary_md, cover_image_url, resources_json, pre_exam_id, post_exam_id,
  published, published_rooms, require_worksheet_for_post
) VALUES (
  'PPT_L01', 'PPT', 'ทุกระดับ', 1, 'หน่วยที่ 1 : หลักการออกแบบสไลด์มืออาชีพ สื่อภาพ และ SmartArt', 1,
  'หลักออกแบบสไลด์มืออาชีพ (1 สไลด์ 1 ประเด็น), Layout & คู่สี', 'ว 4.2 (โปรแกรมนำเสนอ • แผนที่ 1)', '### สรุปสาระสำคัญ
- **กฎทองของการออกแบบสไลด์:** **1 สไลด์ 1 ประเด็นหลัก**, ใช้หัวข้อย่อยสั้นกระชับ (Bullet Points แทนย่อหน้ายาวเป็นพืด) และเว้นพื้นที่ว่าง (White Space) ให้สไลด์หายใจได้
- **ขนาดฟอนต์และคู่สี (Contrast):** หัวข้อสไลด์ `36–44 pt`, เนื้อหา `>= 24 pt` เพื่อให้คนนั่งหลังห้องอ่านชัด และเลือกสีพื้นหลัง-ตัวอักษรที่ตัดกันชัดเจน (เช่น พื้นอ่อน-อักษรเข้ม หรือพื้นเข้ม-อักษรขาว)
- **Slide Master & Layout:** ใช้ Layout มาตรฐานและ Slide Master จัดธีม โลโก้ และฟอนต์ให้สม่ำเสมอทั้งไฟล์ในครั้งเดียว',
  'illustrations/ppt-l01.svg', '[{"title": "Microsoft Support — สร้างงานนำเสนอ PowerPoint ที่น่าสนใจ", "url": "https://support.microsoft.com/th-th/powerpoint/", "provider": "Microsoft", "type": "article", "description": "พื้นฐาน Layout, ธีม, คู่สี และ Slide Master"}]'::jsonb,
  'PPT_P01_PRE', 'PPT_P01_POST',
  true, ARRAY['ทั้งหมด'], false
) ON CONFLICT (id) DO UPDATE SET
  subject_code = EXCLUDED.subject_code,
  grade = EXCLUDED.grade,
  title = EXCLUDED.title,
  indicators = EXCLUDED.indicators,
  summary_md = EXCLUDED.summary_md,
  cover_image_url = EXCLUDED.cover_image_url,
  resources_json = EXCLUDED.resources_json,
  pre_exam_id = EXCLUDED.pre_exam_id,
  post_exam_id = EXCLUDED.post_exam_id,
  updated_at = now();

INSERT INTO public.lms_lesson_topics (
  id, lesson_id, topic_no, title, content_md, image_url, resources_json, quiz_questions_json, pass_score
) VALUES (
  'PPT_L01_T1', 'PPT_L01', 1, 'หัวข้อที่ 1 : กฎ 1 สไลด์ 1 ประเด็น ขนาดฟอนต์ และความต่างสี (Contrast)',
  '#### ทำไมสไลด์ที่ก๊อปข้อความจาก Word มาวางทั้งหน้าถึง ''น่าเบื่อ''?
- สไลด์คือ **สื่อช่วยสายตาประกอบการพูด** ไม่ใช่หนังสือให้ผู้ฟังมานั่งอ่านเอง!
- **กฎง่ายๆ จำขึ้นใจ (6×6 / Bullet Points):** แต่ละสไลด์มี 1 ประเด็นหลัก เนื้อหาสั้นกระชับ 3–5 ข้อสั้นๆ
- **ขนาดฟอนต์สำหรับห้องเรียน/โปรเจกเตอร์:** หัวข้อ `36–44 pt`, เนื้อหาหลัก **`>= 24 pt`**
- **คู่สี (Color Contrast):** พื้นหลังขาว/ครีม คู่ตัวอักษรกรมท่า/ดำ หรือพื้นหลังน้ำเงินเข้ม คู่ตัวอักษรขาว/เหลืองอ่อน — ห้ามใช้เหลืองบนขาว หรือแดงบนน้ำเงินเข้ม!', 'illustrations/ppt-l01.svg', '[{"title": "Microsoft PowerPoint — แนวทางจัดหน้าสไลด์ให้อ่านง่าย", "url": "https://support.microsoft.com/th-th/powerpoint/", "provider": "Microsoft", "type": "article", "description": "หลักความต่างสี พื้นที่ว่าง และลำดับสายตา"}]'::jsonb,
  '[{"id": "q1", "question": "ลักษณะของสไลด์นำเสนอ PowerPoint ที่ดีและดึงดูดความสนใจผู้ฟังมากที่สุดคือข้อใด?", "choices": ["คัดลอกเนื้อหาจากรายงาน Word มาวางเต็มทุกตารางนิ้วด้วยฟอนต์ขนาด 11 พอยต์", "ยึด 1 สไลด์ 1 ประเด็นหลัก ใช้คำสำคัญสั้นกระชับคู่ภาพประกอบและฟอนต์ใหญ่", "ใส่เอฟเฟกต์หมุนตีลังกาและเสียงดังทุกครั้งที่ขึ้นบรรทัดใหม่", "ใช้สีตัวอักษรสีเหลืองอ่อนวางบนพื้นหลังสีขาวเพื่อความสว่างสดใสทุกหน้า"]}, {"id": "q2", "question": "ขนาดตัวอักษรเนื้อหาหลักบนสไลด์ PowerPoint ที่เหมาะสมสำหรับฉายโปรเจกเตอร์ในห้องเรียนควรเป็นเท่าใด?", "choices": ["ตั้งแต่ 24 พอยต์ขึ้นไป (และหัวข้อประมาณ 36–44 พอยต์)", "ขนาด 72 พอยต์ ทุกตัวอักษรทั้งหัวข้อและข้อความเชิงอรรถ", "ขนาด 8 พอยต์ เพื่อให้ใส่ข้อความได้ครบสามย่อหน้าในหน้าเดียว", "ขนาด 10–12 พอยต์ เท่ากับตัวอักษรในหนังสือพิมพ์รายวัน"]}, {"id": "q3", "question": "คู่สีระหว่างพื้นหลังสไลด์กับตัวอักษรในข้อใดมีค่าความต่างสี (Contrast) สูงและอ่านสบายตาที่สุด?", "choices": ["พื้นหลังสีขาวหรือเทาอ่อน คู่กับตัวอักษรสีน้ำเงินเข้มหรือดำเข้ม", "พื้นหลังสีเหลืองสว่าง คู่กับตัวอักษรสีขาวบริสุทธิ์", "พื้นหลังสีแดงสด คู่กับตัวอักษรสีเขียวสะท้อนแสง", "พื้นหลังสีน้ำเงินเข้ม คู่กับตัวอักษรสีดำสนิท"]}, {"id": "q4", "question": "คำว่า ''พื้นที่ว่าง (White Space)'' ในงานออกแบบสไลด์มีความสำคัญอย่างไร?", "choices": ["ทำให้ขนาดไฟล์งานนำเสนอใหญ่ขึ้นจนไม่สามารถเปิดบนคอมพิวเตอร์ได้", "แสดงว่าผู้ออกแบบยังทำสไลด์ไม่เสร็จและควรหาข้อความมายัดเพิ่มให้เต็ม", "ใช้ได้เฉพาะกับสไลด์ที่มีพื้นหลังเป็นสีขาวล้วนเท่านั้น", "ช่วยให้สายตาผู้ฟังโฟกัสที่ประเด็นสำคัญได้ทันทีและทำให้สไลด์ดูโปร่งสะอาดตา"]}, {"id": "q5", "question": "สัดส่วนหน้าจอสไลด์มาตรฐานของโปรเจกเตอร์และทีวีรุ่นใหม่ (Widescreen) ใน PowerPoint คือข้อใด?", "choices": ["สัดส่วนจอกว้าง 16:9", "สัดส่วนจัตุรัส 1:1", "สัดส่วนแนวตั้งแคบ 2:9", "สัดส่วนกระดาษนามบัตร 5:2"]}]'::jsonb, 4
) ON CONFLICT (id) DO UPDATE SET
  title = EXCLUDED.title,
  content_md = EXCLUDED.content_md,
  image_url = EXCLUDED.image_url,
  resources_json = EXCLUDED.resources_json,
  quiz_questions_json = EXCLUDED.quiz_questions_json,
  pass_score = EXCLUDED.pass_score,
  updated_at = now();

INSERT INTO public.lms_lesson_topics (
  id, lesson_id, topic_no, title, content_md, image_url, resources_json, quiz_questions_json, pass_score
) VALUES (
  'PPT_L01_T2', 'PPT_L01', 2, 'หัวข้อที่ 2 : Slide Layout, ธีมสี และ Slide Master คุมสไตล์ทั้งไฟล์',
  '#### 1. ใช้ Slide Layout ให้ถูกประเภท
แทนที่จะแทรก Text Box วางเองทุกหน้า ให้เลือก **เค้าโครง (Layout)** เช่น Title Slide (หน้าปก), Title and Content, Two Content (เปรียบเทียบ 2 ฝั่ง), Section Header (คั่นบท)

#### 2. Slide Master (มุมมอง → ต้นแบบภาพนิ่ง)
อยากใส่ **โลโก้โรงเรียนแม่ต๋ำตาดควันวิทยาคม** หรือตั้งฟอนต์เดียวกันให้โผล่ทุกสไลด์ 20 หน้าพร้อมกันไหม?
- แค่เข้าไปแก้ครั้งเดียวใน **Slide Master** ทุกสไลด์จะอัปเดตพร้อมกันทั้งไฟล์และไม่เผลอคลิกเลื่อนโลโก้หลุดตำแหน่ง!', 'illustrations/ppt-l01.svg', '[{"title": "Microsoft PowerPoint — การใช้งาน Slide Master", "url": "https://support.microsoft.com/th-th/powerpoint/", "provider": "Microsoft", "type": "article", "description": "ตั้งโลโก้ ฟอนต์ และคู่สีหลักทั้งไฟล์ในครั้งเดียว"}]'::jsonb,
  '[{"id": "q1", "question": "หากต้องการให้ ''โลโก้โรงเรียน'' และ ''รูปแบบฟอนต์หัวข้อ'' ปรากฏเหมือนกันทุกหน้าทั้ง 25 สไลด์ ควรตั้งค่าที่ใดเร็วที่สุด?", "choices": ["สั่งพิมพ์สไลด์ออกมาก่อนแล้วค่อยใช้ตราปั๊มปั๊มโลโก้ลงบนกระดาษ", "ตั้งค่าครั้งเดียวใน ต้นแบบภาพนิ่ง (Slide Master) ในแท็บมุมมอง (View)", "ตั้งค่าในโปรแกรมตารางคำนวณ Excel แล้วค่อยส่งมาเปิดใน PowerPoint", "คัดลอกรูปโลโก้แล้วลากวางด้วยมือทีละสไลด์จนครบทั้งยี่สิบห้าหน้า"]}, {"id": "q2", "question": "หากต้องการสร้างสไลด์ ''เปรียบเทียบข้อดีกับข้อเสีย 2 ฝั่งคู่กัน'' ควรเลือก Slide Layout แบบใด?", "choices": ["แบบชื่อเรื่องอย่างเดียว (Title Only)", "แบบเนื้อหาสองส่วน (Two Content หรือ Comparison)", "แบบหน้าปกเริ่มต้น (Title Slide)", "แบบหน้าว่างเปล่าที่ไม่มีกรอบใดๆ เลย"]}, {"id": "q3", "question": "คีย์ลัด `F5` และ `Shift + F5` ในโปรแกรม PowerPoint แตกต่างกันอย่างไร?", "choices": ["F5 ฉายตั้งแต่หน้าแรก ส่วน Shift+F5 ฉายจากหน้าปัจจุบัน", "F5 เปลี่ยนสีพื้นหลัง ส่วน Shift + F5 ใส่เสียงประกอบ", "F5 เพิ่มสไลด์ใหม่ ส่วน Shift + F5 ปิดโปรแกรมทันที", "F5 บันทึกไฟล์งาน ส่วน Shift + F5 ลบสไลด์หน้าปัจจุบันทิ้ง"]}, {"id": "q4", "question": "คีย์ลัดใดใช้เพิ่ม ''สไลด์หน้าใหม่ (New Slide)'' ได้รวดเร็วที่สุดขณะกำลังทำงานใน PowerPoint?", "choices": ["Ctrl + Z", "Ctrl + M", "Ctrl + P", "Ctrl + X"]}, {"id": "q5", "question": "มุมมอง ''ตัวเรียงลำดับภาพนิ่ง (Slide Sorter)'' มีประโยชน์มากที่สุดในขั้นตอนใด?", "choices": ["ใช้ตัดต่อปรับความสว่างของไฟล์วิดีโอความละเอียดสูง", "ใช้เขียนสูตรคำนวณค่าเฉลี่ยตัวเลขในแต่ละหน้าสไลด์", "ใช้ตรวจสอบรหัสผ่านอินเทอร์เน็ตของห้องประชุม", "เห็นสไลด์ทุกหน้าพร้อมกัน ช่วยลากสลับลำดับหน้าได้ง่าย"]}]'::jsonb, 4
) ON CONFLICT (id) DO UPDATE SET
  title = EXCLUDED.title,
  content_md = EXCLUDED.content_md,
  image_url = EXCLUDED.image_url,
  resources_json = EXCLUDED.resources_json,
  quiz_questions_json = EXCLUDED.quiz_questions_json,
  pass_score = EXCLUDED.pass_score,
  updated_at = now();

INSERT INTO public.lms_worksheets (
  id, subject_code, grade, lesson_id, title, instructions, published, published_rooms,
  max_auto_score, max_written_score, max_total_score, schema_json, rubric_json
) VALUES (
  'PPT_W01', 'PPT', 'ทุกระดับ', 'PPT_L01', 'ใบงาน PowerPoint ที่ 1 : หลักออกแบบสไลด์มืออาชีพ คู่สี และ Slide Master', 'วิเคราะห์ข้อผิดพลาดของสไลด์ที่อ่านยาก และวางแผนธีมสี/ฟอนต์สำหรับงานนำเสนอของตนเอง (K=4, P=4, A=2 รวม 10 คะแนน)',
  true, ARRAY['ทั้งหมด'],
  3, 7, 10,
  '[{"id": "pw1_sec1", "type": "section_header", "label": "ตอนที่ 1 : คลินิกซ่อมสไลด์น่าเบื่อให้สวยอ่านชัด", "description": "ระบุปัญหาที่พบบ่อยบนสไลด์ 2 ข้อ (เช่น ตัวหนังสือยาวเป็นพืด, สีจางอ่านไม่ออก) พร้อมวิธีปรับแก้"}, {"id": "pw1_table", "type": "table_fill", "label": "ตารางวิเคราะห์และปรับปรุงการออกแบบสไลด์ PowerPoint (2 ปัญหา)", "required": true, "points": 3, "grading": "ai_rubric", "columns": [{"key": "bad", "label": "ปัญหาที่พบบนสไลด์เดิม", "placeholder": "เช่น 1. ก๊อปเนื้อหา Word เต็มหน้า / 2. พื้นขาวอักษรเหลือง"}, {"key": "impact", "label": "ผลเสียต่อผู้ฟัง", "placeholder": "เช่น ผู้ฟังอ่านไม่ทันและไม่ฟังคนพูด / อ่านไม่ออกปวดตา"}, {"key": "fix", "label": "วิธีปรับแก้ให้เป็นมืออาชีพ", "placeholder": "เช่น สรุปเหลือ 3-5 หัวข้อย่อย 24pt+ / เปลี่ยนคู่สี Contrast สูง"}], "presetRows": [{"bad": "", "impact": "", "fix": ""}, {"bad": "", "impact": "", "fix": ""}]}, {"id": "pw1_sec2", "type": "section_header", "label": "ตอนที่ 2 : Slide Master และคีย์ลัด PowerPoint", "description": "เลือกคำตอบที่ถูกต้องและวางแผนธีมสไลด์ของตนเอง"}, {"id": "pw1_auto1", "type": "choice_single", "label": "หากต้องการใส่โลโก้โรงเรียนให้แสดงเหมือนกันทั้ง 20 หน้าโดยตั้งค่าครั้งเดียว ควรทำที่เมนูใด?", "options": ["Slide Master (ต้นแบบภาพนิ่ง)", "Slide Sorter", "Review"], "required": true, "points": 2, "grading": "auto"}, {"id": "pw1_auto2", "type": "choice_single", "label": "คีย์ลัดใดใช้เริ่มฉายสไลด์เต็มหน้าจอตั้งแต่สไลด์หน้าแรก?", "options": ["F5", "Ctrl + Z", "Ctrl + B"], "required": true, "points": 1, "grading": "auto"}, {"id": "pw1_short", "type": "short_text", "label": "ระบุคีย์ลัดสำหรับเพิ่มสไลด์หน้าใหม่ และขนาดฟอนต์เนื้อหาขั้นต่ำที่แนะนำบนสไลด์ห้องเรียน", "placeholder": "เพิ่มสไลด์: ... / ขนาดฟอนต์เนื้อหาขั้นต่ำ: ...", "required": true, "points": 1, "grading": "ai_rubric"}, {"id": "pw1_long", "type": "long_text", "label": "ออกแบบ ''ธีมสี 3 สี'' (สีพื้นหลัง, สีตัวอักษรหลัก, สีเน้นจุดสำคัญ) สำหรับสไลด์นำเสนอเรื่อง ''โรงเรียนสีเขียวของฉัน'' พร้อมอธิบายเหตุผล", "placeholder": "สีพื้นหลัง: ... / สีตัวอักษร: ... / สีเน้น: ... เหตุผล: ...", "required": true, "points": 1, "grading": "ai_rubric"}, {"id": "pw1_sec3", "type": "section_header", "label": "ตอนที่ 3 : สะท้อนคิดหลังปฏิบัติการ (Reflection & AAR)", "description": "เขียนสรุปทักษะโปรแกรมสำนักงานที่ทำได้สำเร็จในคาบนี้ (ด้านคุณลักษณะ A : 2 คะแนน)"}, {"id": "pw1_aar_proud", "type": "long_text", "label": "1. ทักษะใหม่ที่ทำสำเร็จและสามารถนำไปประยุกต์ใช้ในงานเรียนหรือชีวิตจริงได้คืออะไร?", "placeholder": "เล่าสิ่งที่ทำสำเร็จ ปุ่มลัดหรือเครื่องมือที่ชอบ และแนวทางนำไปใช้งานจริง...", "required": true, "points": 2, "grading": "ai_rubric"}, {"id": "pw1_aar_feel", "type": "choice_single", "label": "2. ความมั่นใจในการใช้งานเครื่องมือบทนี้", "options": ["มั่นใจมาก ทำเองได้คล่อง", "ทำได้ส่วนใหญ่ แต่อยากฝึกซ้ำเพิ่ม", "อยากให้ครูสาธิตซ้ำเพิ่มเติม"], "required": true, "points": 0}]'::jsonb, '[{"block_id": "pw1_table", "title": "วิเคราะห์ปัญหาสไลด์และเสนอวิธีแก้ครบ 2 ข้อถูกต้อง", "kpa_dim": "P", "max_score": 3, "grading_owner": "ai", "criteria_levels": {"excellent": "กรอกครบ 2 รายการ ถูกต้อง สอดคล้องกับการปฏิบัติจริง", "good": "กรอกครบ 2 รายการ แต่รายละเอียดบางช่องยังสั้น", "improve": "กรอกไม่ครบหรือคลาดเคลื่อนจากหลักการ"}}, {"block_id": "pw1_short", "title": "ระบุ Ctrl+M และฟอนต์ >= 24pt ถูกต้อง", "kpa_dim": "K", "max_score": 1, "grading_owner": "ai", "criteria_levels": {"excellent": "ตอบถูกต้องชัดเจน", "good": "ตอบใกล้เคียง", "improve": "ไม่ถูกต้อง"}}, {"block_id": "pw1_long", "title": "ออกแบบชุดสี 3 สีที่มี Contrast สูงและสอดคล้องหัวข้อ", "kpa_dim": "K", "max_score": 1, "grading_owner": "ai", "criteria_levels": {"excellent": "อธิบายขั้นตอนหรือเหตุผลชัดเจน", "good": "อธิบายได้พอเข้าใจ", "improve": "ขาดรายละเอียด"}}, {"block_id": "pw1_aar_proud", "title": "สะท้อนคิด AAR ท้ายคาบ", "kpa_dim": "A", "max_score": 2, "grading_owner": "ai", "criteria_levels": {"excellent": "สะท้อนความสำเร็จและแนวทางประยุกต์ชัดเจน", "good": "สะท้อนคิดตรงกิจกรรม", "improve": "สั้นเกินไป"}}]'::jsonb
) ON CONFLICT (id) DO UPDATE SET
  subject_code = EXCLUDED.subject_code,
  grade = EXCLUDED.grade,
  title = EXCLUDED.title,
  instructions = EXCLUDED.instructions,
  max_auto_score = EXCLUDED.max_auto_score,
  max_written_score = EXCLUDED.max_written_score,
  max_total_score = EXCLUDED.max_total_score,
  schema_json = EXCLUDED.schema_json,
  rubric_json = EXCLUDED.rubric_json,
  updated_at = now();

INSERT INTO public.lms_lessons (
  id, subject_code, grade, unit_no, unit_title, lesson_no, title, indicators,
  summary_md, cover_image_url, resources_json, pre_exam_id, post_exam_id,
  published, published_rooms, require_worksheet_for_post
) VALUES (
  'PPT_L02', 'PPT', 'ทุกระดับ', 1, 'หน่วยที่ 1 : หลักการออกแบบสไลด์มืออาชีพ สื่อภาพ และ SmartArt', 2,
  'ภาพประกอบ, ไอคอน, รูปทรง (Shapes) และ SmartArt เล่าเรื่อง', 'ว 4.2 (โปรแกรมนำเสนอ • แผนที่ 2)', '### สรุปสาระสำคัญ
- **ภาพหนึ่งภาพแทนคำนับพัน:** ใช้ภาพความละเอียดคมชัดไม่ติดลายน้ำ ครอบตัดเป็นรูปทรง (**Crop to Shape**) หรือตัดพื้นหลัง (**Remove Background**) ให้กลมกลืนกับสไลด์
- **จัดระเบียบวัตถุแบบเป๊ะเว่อร์:** ใช้คำสั่ง **Align (จัดแนว)**, **Distribute (กระจายระยะห่างเท่ากัน)**, และ **Group (`Ctrl+G`)** รวมหลายชิ้นเป็นก้อนเดียว
- **SmartArt & Icons:** เปลี่ยนรายการหัวข้อย่อยธรรมดาเป็นแผนภาพ Process / Cycle / Hierarchy ด้วยคำสั่ง **Convert to SmartArt** พร้อมอ้างอิงแหล่งภาพ CC อย่างถูกต้อง',
  'illustrations/ppt-l02.svg', '[{"title": "Microsoft PowerPoint — Align, Group, Crop to Shape และ SmartArt", "url": "https://support.microsoft.com/th-th/powerpoint/", "provider": "Microsoft", "type": "article", "description": "จัดวางวัตถุบนสไลด์ให้สมดุลระดับนักออกแบบ"}]'::jsonb,
  'PPT_P02_PRE', 'PPT_P02_POST',
  false, ARRAY['ทั้งหมด'], false
) ON CONFLICT (id) DO UPDATE SET
  subject_code = EXCLUDED.subject_code,
  grade = EXCLUDED.grade,
  title = EXCLUDED.title,
  indicators = EXCLUDED.indicators,
  summary_md = EXCLUDED.summary_md,
  cover_image_url = EXCLUDED.cover_image_url,
  resources_json = EXCLUDED.resources_json,
  pre_exam_id = EXCLUDED.pre_exam_id,
  post_exam_id = EXCLUDED.post_exam_id,
  updated_at = now();

INSERT INTO public.lms_lesson_topics (
  id, lesson_id, topic_no, title, content_md, image_url, resources_json, quiz_questions_json, pass_score
) VALUES (
  'PPT_L02_T1', 'PPT_L02', 1, 'หัวข้อที่ 1 : จัดการภาพประกอบ, Crop to Shape, Align และ Group',
  '#### 4 เครื่องมือลับที่ทำให้สไลด์ดูสวยเหมือนมือโปร
1. **Crop to Shape:** ครอบตัดรูปสี่เหลี่ยมธรรมดาให้เป็นวงกลม หกเหลี่ยม หรือมุมโค้งมนได้ทันที
2. **Remove Background:** ตัดฉากหลังรูปบุคคลหรือชิ้นงานออกให้ดูโปร่งสะอาด
3. **Align & Distribute:** จัดรูป 3 รูปให้ตรงแนวเดียวกันและเว้นช่องไฟห่างเท่ากันเป๊ะโดยไม่ต้องกะด้วยสายตา!
4. **Group (`Ctrl + G`):** มัดรวมไอคอน + กล่องข้อความ + รูปทรง เข้าเป็นชิ้นเดียวกัน เวลาขยับหรือใส่ Animation จะไปพร้อมกันไม่กระจัดกระจาย', 'illustrations/ppt-l02.svg', '[{"title": "Microsoft PowerPoint — การจัดแนวและจัดกลุ่มวัตถุ", "url": "https://support.microsoft.com/th-th/powerpoint/", "provider": "Microsoft", "type": "article", "description": "ใช้ Align, Distribute และ Ctrl + G"}]'::jsonb,
  '[{"id": "q1", "question": "หากมีกล่องรูปภาพ 3 ใบวางเยื้องไม่ตรงแนวและห่างไม่เท่ากัน เครื่องมือใดช่วยจัดให้ตรงเป๊ะและห่างเท่ากันทันที?", "choices": ["คำสั่ง Spell Check (ตรวจสอบตัวสะกดภาษาไทย)", "คำสั่ง Change Case (เปลี่ยนตัวพิมพ์ใหญ่-เล็ก)", "คำสั่ง Align (จัดแนว) และ Distribute (กระจายระยะ)", "คำสั่ง Record Audio (บันทึกเสียงพูดบรรยาย)"]}, {"id": "q2", "question": "คีย์ลัด `Ctrl + G` ใน PowerPoint ใช้ทำหน้าที่ใดเมื่อเลือกไอคอนคู่กับกล่องข้อความพร้อมกัน?", "choices": ["เปลี่ยนสีของวัตถุทุกชิ้นให้กลายเป็นสีเขียวทั้งหมด", "สั่งส่งออกสไลด์หน้านี้ออกเป็นไฟล์ภาพเคลื่อนไหว GIF", "ลบวัตถุทั้งหมดที่เลือกออกจากสไลด์หน้านี้ทันที", "จัดกลุ่ม (Group) รวมวัตถุที่เลือกให้ขยับพร้อมกันได้"]}, {"id": "q3", "question": "คำสั่ง ''Crop to Shape'' ในแถบ Picture Format ช่วยตกแต่งรูปภาพบนสไลด์อย่างไร?", "choices": ["แปลข้อความภาษาอังกฤษที่อยู่ในรูปภาพให้เป็นภาษาไทย", "ครอบตัดรูปภาพให้เป็นรูปทรง เช่น วงกลมหรือหกเหลี่ยม", "เพิ่มความเร็วในการเปิดไฟล์งานนำเสนอบนเครื่องรุ่นเก่า", "เปลี่ยนรูปภาพนิ่งให้กลายเป็นคลิปวิดีโอความยาวสิบวินาที"]}, {"id": "q4", "question": "หากวางรูปทรงทับตัวอักษรจนมองไม่เห็นข้อความ ควรใช้คำสั่งใดเพื่อย้ายรูปทรงไปอยู่ด้านหลังข้อความ?", "choices": ["ลบกล่องข้อความเดิมทิ้งแล้วพิมพ์ข้อความลงในหน้าใหม่", "ส่งไปไว้ข้างหลังสุด (Send to Back) ในแถบจัดเรียง (Arrange)", "ย่อขนาดรูปทรงให้เล็กเหลือหนึ่งจุดจนมองไม่เห็น", "ปิดการใช้งานหน้าจอแสดงผลแล้วเปิดโปรแกรมใหม่"]}, {"id": "q5", "question": "ข้อใดคือเกณฑ์สำคัญในการเลือกภาพประกอบสไลด์ให้ดูเป็นมืออาชีพและถูกกฎหมาย?", "choices": ["เลือกภาพที่สีสันฉูดฉาดไม่เกี่ยวข้องกับเนื้อหาที่กำลังพูดเลย", "ภาพคมชัดไม่แตก ไม่มีลายน้ำโฆษณา และเลือกใช้ภาพที่ถูกลิขสิทธิ์พร้อมอ้างอิง", "เลือกภาพที่มีลายน้ำคำว่า Sample คาดกลางหน้าเต็มรูป", "เลือกภาพขนาดเล็กมากแล้วดึงขยายจนแตกเบลอเต็มหน้าจอ"]}]'::jsonb, 4
) ON CONFLICT (id) DO UPDATE SET
  title = EXCLUDED.title,
  content_md = EXCLUDED.content_md,
  image_url = EXCLUDED.image_url,
  resources_json = EXCLUDED.resources_json,
  quiz_questions_json = EXCLUDED.quiz_questions_json,
  pass_score = EXCLUDED.pass_score,
  updated_at = now();

INSERT INTO public.lms_lesson_topics (
  id, lesson_id, topic_no, title, content_md, image_url, resources_json, quiz_questions_json, pass_score
) VALUES (
  'PPT_L02_T2', 'PPT_L02', 2, 'หัวข้อที่ 2 : Convert to SmartArt และการใช้ไอคอนแทนข้อความยาวๆ',
  '#### เปลี่ยน Bullet Points น่าเบื่อให้เป็นภาพใน 2 คลิก!
- คลิกขวาที่กล่องรายการหัวข้อย่อย → **`Convert to SmartArt`**
- เลือกรูปแบบให้ตรงความหมาย:
  - **Process (กระบวนการ):** แสดงลำดับขั้นตอน `1 → 2 → 3 → 4`
  - **Cycle (วัฏจักร):** แสดงวงจรที่วนต่อเนื่อง (เช่น Design Thinking, วัฏจักรน้ำ)
  - **Hierarchy (ลำดับชั้น):** แสดงผังโครงสร้างองค์กร/คณะกรรมการห้องเรียน
  - **Comparison / Matrix:** เปรียบเทียบความแตกต่าง
- **Icons (Insert → Icons):** ใส่ไอคอนเรียบง่ายสไตล์เดียวกันทั้งไฟล์ (ปรับสีให้เข้ากับธีมสีได้ทันที!)', 'illustrations/ppt-l02.svg', '[{"title": "Microsoft PowerPoint — แปลงข้อความเป็น SmartArt", "url": "https://support.microsoft.com/th-th/powerpoint/", "provider": "Microsoft", "type": "article", "description": "เลือกชนิด SmartArt ให้สื่อความหมายตรงกับเนื้อหา"}]'::jsonb,
  '[{"id": "q1", "question": "หากต้องการนำเสนอ ''ขั้นตอนการสร้างโครงงาน 5 ขั้นเรียงจากต้นจนจบ'' ควรเลือก SmartArt หมวดใด?", "choices": ["หมวดตารางรายชื่อเรียงลำดับตามตัวอักษรภาษาอังกฤษ", "หมวดลำดับชั้น (Hierarchy) ที่ใช้แสดงผังผู้บริหารองค์กร", "หมวดกระบวนการ (Process) ที่มีลูกศรแสดงทิศทางจากขั้นที่ 1 ถึง 5", "หมวดพีระมิด (Pyramid) ที่แสดงสัดส่วนฐานกว้างยอดแหลม"]}, {"id": "q2", "question": "หากต้องการนำเสนอ ''แผนผังโครงสร้างคณะกรรมการนักเรียนของโรงเรียน'' ควรเลือก SmartArt หมวดใด?", "choices": ["หมวดกระบวนการเส้นตรง (Process)", "หมวดลำดับชั้น (Hierarchy)", "หมวดวัฏจักร (Cycle)", "หมวดรูปภาพเรียงต่อกันแบบสุ่ม"]}, {"id": "q3", "question": "คำสั่ง ''Convert to SmartArt'' ในแท็บหน้าแรกของ PowerPoint ช่วยลดเวลาออกแบบได้อย่างไร?", "choices": ["แปลงภาพถ่ายทิวทัศน์ให้กลายเป็นตารางตัวเลขสถิติ", "แปลงรายการข้อความ Bullet Points ที่มีอยู่แล้วให้เป็นแผนภาพ SmartArt ทันที", "แปลงข้อความภาษาไทยให้กลายเป็นเสียงอ่านภาษาอังกฤษอัตโนมัติ", "แปลงสไลด์ทั้งหมดให้กลายเป็นไฟล์เอกสารรายงาน Word โดยอัตโนมัติ"]}, {"id": "q4", "question": "หลักการใช้ ''ไอคอน (Icons)'' บนสไลด์นำเสนอให้สวยงามและเป็นเอกภาพคือข้อใด?", "choices": ["ใช้ไอคอนสีเทาอ่อนจางๆ วางบนพื้นหลังสีขาวจนมองไม่เห็น", "เลือกไอคอนสไตล์เดียวกัน (เช่น เส้นขอบเหมือนกัน) และใช้สีให้เข้ากับธีมสไลด์", "ผสมไอคอนการ์ตูนสามมิติ ลายเส้นดินสอ และภาพถ่ายจริงปนกันในหน้าเดียว", "ขยายไอคอนให้ใหญ่เต็มสไลด์จนทับหัวข้อและข้อความทั้งหมด"]}, {"id": "q5", "question": "หากนำภาพจากอินเทอร์เน็ตที่มีสัญญาอนุญาต `CC BY` มาใช้บนสไลด์ ควรปฏิบัติอย่างไร?", "choices": ["ระบุชื่อเจ้าของภาพหรือแหล่งที่มาไว้มุมล่างสไลด์หรือหน้าอ้างอิงท้ายชุด", "ไม่ต้องอ้างอิงเพราะใช้ประกอบการนำเสนอในห้องเรียนเท่านั้น", "นำไปพิมพ์ขายเป็นโปสเตอร์โดยไม่ระบุแหล่งที่มาใดๆ", "ลบชื่อผู้ถ่ายภาพออกแล้วเขียนว่าภาพนี้สร้างขึ้นเองทั้งหมด"]}]'::jsonb, 4
) ON CONFLICT (id) DO UPDATE SET
  title = EXCLUDED.title,
  content_md = EXCLUDED.content_md,
  image_url = EXCLUDED.image_url,
  resources_json = EXCLUDED.resources_json,
  quiz_questions_json = EXCLUDED.quiz_questions_json,
  pass_score = EXCLUDED.pass_score,
  updated_at = now();

INSERT INTO public.lms_worksheets (
  id, subject_code, grade, lesson_id, title, instructions, published, published_rooms,
  max_auto_score, max_written_score, max_total_score, schema_json, rubric_json
) VALUES (
  'PPT_W02', 'PPT', 'ทุกระดับ', 'PPT_L02', 'ใบงาน PowerPoint ที่ 2 : ภาพประกอบ, Align/Group และ SmartArt เล่าเรื่อง', 'เลือกใช้ SmartArt ให้ตรงเนื้อหา และวางแผนจัดองค์ประกอบภาพและไอคอนบนสไลด์อย่างมืออาชีพ (K=4, P=4, A=2 รวม 10 คะแนน)',
  false, ARRAY['ทั้งหมด'],
  3, 7, 10,
  '[{"id": "pw2_sec1", "type": "section_header", "label": "ตอนที่ 1 : จับคู่เนื้อหาสไลด์กับหมวด SmartArt ที่เหมาะสม", "description": "เลือกเนื้อหาที่จะนำเสนอ 2 เรื่อง แล้วระบุหมวด SmartArt และไอคอนที่ใช้ประกอบ"}, {"id": "pw2_table", "type": "table_fill", "label": "ตารางออกแบบการใช้ SmartArt เล่าเรื่องแทนข้อความยาว (2 สไลด์)", "required": true, "points": 3, "grading": "ai_rubric", "columns": [{"key": "content", "label": "เนื้อหาสไลด์ที่นำเสนอ", "placeholder": "เช่น 1. โครงสร้างห้องเรียน / 2. วงจร Design Thinking"}, {"key": "smartart", "label": "หมวด SmartArt ที่เลือก", "placeholder": "เช่น Hierarchy / Cycle / Process"}, {"key": "visual", "label": "ภาพ/ไอคอนและวิธีจัดแนว", "placeholder": "เช่น Crop to Shape วงกลม + Align กึ่งกลาง"}], "presetRows": [{"content": "", "smartart": "", "visual": ""}, {"content": "", "smartart": "", "visual": ""}]}, {"id": "pw2_sec2", "type": "section_header", "label": "ตอนที่ 2 : เครื่องมือจัดการวัตถุบนสไลด์", "description": "เลือกคำตอบที่ถูกต้องและตอบคำถามสั้น"}, {"id": "pw2_auto1", "type": "choice_single", "label": "คีย์ลัดใดใช้รวมกลุ่ม (Group) รูปทรง ไอคอน และข้อความหลายชิ้นให้เคลื่อนที่พร้อมกัน?", "options": ["Ctrl + G", "Ctrl + M", "Ctrl + S"], "required": true, "points": 2, "grading": "auto"}, {"id": "pw2_auto2", "type": "choice_single", "label": "หากกล่องสี่เหลี่ยมวางบังตัวอักษร ต้องกดคำสั่งใดเพื่อย้ายกล่องไปไว้หลังข้อความ?", "options": ["Send to Back (ส่งไปไว้ข้างหลังสุด)", "Bring to Front", "Crop to Shape"], "required": true, "points": 1, "grading": "auto"}, {"id": "pw2_short", "type": "short_text", "label": "หากมีภาพ 3 รูปวางเยื้องกันและช่องไฟไม่เท่ากัน ต้องใช้คำสั่ง 2 คำสั่งใดในแถบ Arrange แก้ไข?", "placeholder": "1. Align (จัดแนว) / 2. Distribute (กระจายระยะห่างเท่ากัน)", "required": true, "points": 1, "grading": "ai_rubric"}, {"id": "pw2_long", "type": "long_text", "label": "อธิบาย 3 หลักการเลือกใช้รูปภาพและไอคอนบนสไลด์ให้สวย คมชัด และถูกกฎหมายลิขสิทธิ์", "placeholder": "1. ... 2. ... 3. ...", "required": true, "points": 1, "grading": "ai_rubric"}, {"id": "pw2_sec3", "type": "section_header", "label": "ตอนที่ 3 : สะท้อนคิดหลังปฏิบัติการ (Reflection & AAR)", "description": "เขียนสรุปทักษะโปรแกรมสำนักงานที่ทำได้สำเร็จในคาบนี้ (ด้านคุณลักษณะ A : 2 คะแนน)"}, {"id": "pw2_aar_proud", "type": "long_text", "label": "1. ทักษะใหม่ที่ทำสำเร็จและสามารถนำไปประยุกต์ใช้ในงานเรียนหรือชีวิตจริงได้คืออะไร?", "placeholder": "เล่าสิ่งที่ทำสำเร็จ ปุ่มลัดหรือเครื่องมือที่ชอบ และแนวทางนำไปใช้งานจริง...", "required": true, "points": 2, "grading": "ai_rubric"}, {"id": "pw2_aar_feel", "type": "choice_single", "label": "2. ความมั่นใจในการใช้งานเครื่องมือบทนี้", "options": ["มั่นใจมาก ทำเองได้คล่อง", "ทำได้ส่วนใหญ่ แต่อยากฝึกซ้ำเพิ่ม", "อยากให้ครูสาธิตซ้ำเพิ่มเติม"], "required": true, "points": 0}]'::jsonb, '[{"block_id": "pw2_table", "title": "เลือกหมวด SmartArt และวิธีจัดวางภาพครบ 2 สไลด์ถูกต้อง", "kpa_dim": "P", "max_score": 3, "grading_owner": "ai", "criteria_levels": {"excellent": "กรอกครบ 2 รายการ ถูกต้อง สอดคล้องกับการปฏิบัติจริง", "good": "กรอกครบ 2 รายการ แต่รายละเอียดบางช่องยังสั้น", "improve": "กรอกไม่ครบหรือคลาดเคลื่อนจากหลักการ"}}, {"block_id": "pw2_short", "title": "ระบุคำสั่ง Align และ Distribute ถูกต้อง", "kpa_dim": "K", "max_score": 1, "grading_owner": "ai", "criteria_levels": {"excellent": "ตอบถูกต้องชัดเจน", "good": "ตอบใกล้เคียง", "improve": "ไม่ถูกต้อง"}}, {"block_id": "pw2_long", "title": "สรุปหลักเลือกภาพและไอคอนครบ 3 ข้อ (คมชัด-สไตล์เดียวกัน-ถูกลิขสิทธิ์)", "kpa_dim": "K", "max_score": 1, "grading_owner": "ai", "criteria_levels": {"excellent": "อธิบายขั้นตอนหรือเหตุผลชัดเจน", "good": "อธิบายได้พอเข้าใจ", "improve": "ขาดรายละเอียด"}}, {"block_id": "pw2_aar_proud", "title": "สะท้อนคิด AAR ท้ายคาบ", "kpa_dim": "A", "max_score": 2, "grading_owner": "ai", "criteria_levels": {"excellent": "สะท้อนความสำเร็จและแนวทางประยุกต์ชัดเจน", "good": "สะท้อนคิดตรงกิจกรรม", "improve": "สั้นเกินไป"}}]'::jsonb
) ON CONFLICT (id) DO UPDATE SET
  subject_code = EXCLUDED.subject_code,
  grade = EXCLUDED.grade,
  title = EXCLUDED.title,
  instructions = EXCLUDED.instructions,
  max_auto_score = EXCLUDED.max_auto_score,
  max_written_score = EXCLUDED.max_written_score,
  max_total_score = EXCLUDED.max_total_score,
  schema_json = EXCLUDED.schema_json,
  rubric_json = EXCLUDED.rubric_json,
  updated_at = now();

INSERT INTO public.lms_lessons (
  id, subject_code, grade, unit_no, unit_title, lesson_no, title, indicators,
  summary_md, cover_image_url, resources_json, pre_exam_id, post_exam_id,
  published, published_rooms, require_worksheet_for_post
) VALUES (
  'PPT_L03', 'PPT', 'ทุกระดับ', 2, 'หน่วยที่ 2 : ภาพเคลื่อนไหว มัลติมีเดีย Interactive และ Pitch Deck 3 นาที', 3,
  'Transition, Animation & Morph อย่างพอเหมาะไม่ลายตา', 'ว 4.2 (โปรแกรมนำเสนอ • แผนที่ 3)', '### สรุปสาระสำคัญ
- **Transition vs Animation:** **Transition** = การเปลี่ยนผ่านระหว่างหน้าสไลด์ (1 หน้ามีได้ 1 แบบ) | **Animation** = การเคลื่อนไหวของวัตถุภายในหน้านั้น (4 สี: เขียว Entrance เข้ามา, เหลือง Emphasis เน้น, แดง Exit ออกไป, Motion Paths เส้นทาง)
- **Morph Transition:** เอฟเฟกต์เปลี่ยนสไลด์สุดลื่นระดับมืออาชีพที่ย้าย-ขยาย-หมุนวัตถุชิ้นเดียวกันจากสไลด์ 1 ไปสไลด์ 2 อย่างนุ่มนวล
- **กฎความพอดี:** ใช้เอฟเฟกต์เรียบหรู (Fade / Wipe / Morph) คุมความเร็วสั้นกระชับ `0.3–0.5 วิ` และใช้ **Animation Pane** จัดลำดับจังหวะการพูด',
  'illustrations/ppt-l03.svg', '[{"title": "Microsoft PowerPoint — ใช้ Morph Transition และ Animation Pane", "url": "https://support.microsoft.com/th-th/powerpoint/", "provider": "Microsoft", "type": "article", "description": "สร้างสไลด์เคลื่อนไหวนุ่มนวลระดับมืออาชีพ"}]'::jsonb,
  'PPT_P03_PRE', 'PPT_P03_POST',
  false, ARRAY['ทั้งหมด'], false
) ON CONFLICT (id) DO UPDATE SET
  subject_code = EXCLUDED.subject_code,
  grade = EXCLUDED.grade,
  title = EXCLUDED.title,
  indicators = EXCLUDED.indicators,
  summary_md = EXCLUDED.summary_md,
  cover_image_url = EXCLUDED.cover_image_url,
  resources_json = EXCLUDED.resources_json,
  pre_exam_id = EXCLUDED.pre_exam_id,
  post_exam_id = EXCLUDED.post_exam_id,
  updated_at = now();

INSERT INTO public.lms_lesson_topics (
  id, lesson_id, topic_no, title, content_md, image_url, resources_json, quiz_questions_json, pass_score
) VALUES (
  'PPT_L03_T1', 'PPT_L03', 1, 'หัวข้อที่ 1 : ความต่าง Transition กับ Animation 4 ประเภท และ Morph',
  '#### 1. แยกให้ออก: Transition vs Animation
- **Transitions (การเปลี่ยน):** ใช้ตอนเปลี่ยนจากสไลด์แผ่นที่ 1 → แผ่นที่ 2 (แนะนำ: `Fade`, `Push`, **`Morph`**)
- **Animations (ภาพเคลื่อนไหว):** ใช้กับข้อความ/รูป/กราฟในสไลด์ แบ่ง 4 กลุ่มสี:
  - 🟢 **Entrance (เข้า):** ให้หัวข้อค่อยๆ ปรากฏเมื่อพูดถึง
  - 🟡 **Emphasis (เน้น):** ขยาย/กะพริบเน้นจุดสำคัญ
  - 🔴 **Exit (ออก):** ซ่อนวัตถุเมื่อพูดจบ
  - ➰ **Motion Paths:** เคลื่อนที่ตามเส้นทางที่กำหนด

#### 2. Morph Transition ทำอย่างไร?
Duplicate สไลด์ที่ 1 → ขยับ/ขยายรูปในสไลด์ที่ 2 → ใส่ Transition แบบ **Morph** ที่สไลด์ที่ 2 → รูปจะลอยเลื่อนไปตำแหน่งใหม่อย่างนุ่มนวล!', 'illustrations/ppt-l03.svg', '[{"title": "Microsoft PowerPoint — วิธีสร้างเอฟเฟกต์ Morph", "url": "https://support.microsoft.com/th-th/powerpoint/", "provider": "Microsoft", "type": "article", "description": "3 ขั้นตอนสร้าง Morph Transition สุดว้าว"}]'::jsonb,
  '[{"id": "q1", "question": "ความแตกต่างหลักระหว่าง ''Transition'' กับ ''Animation'' ใน Microsoft PowerPoint คือข้อใด?", "choices": ["Transition ใช้ได้เฉพาะหน้าสุดท้าย ส่วน Animation ใช้ได้เฉพาะหน้าปก", "Transition ใช้เปลี่ยนผ่านระหว่างหน้าสไลด์ ส่วน Animation ใช้กับวัตถุ", "Transition ใช้กับตัวอักษรภาษาไทย ส่วน Animation ใช้กับตัวเลขภาษาอังกฤษ", "Transition ใช้แทรกเสียงเพลง ส่วน Animation ใช้แทรกตารางข้อมูล"]}, {"id": "q2", "question": "ภาพเคลื่อนไหว Animation กลุ่มสีเขียว (Entrance) มีลักษณะการทำงานอย่างไร?", "choices": ["ทำให้สไลด์ปิดตัวเองลงแล้วบันทึกไฟล์อัตโนมัติ", "ทำให้วัตถุที่แสดงอยู่แล้วหายออกไปจากหน้าจอสไลด์", "ทำให้วัตถุหรือหัวข้อค่อยๆ ปรากฏเข้ามาบนสไลด์เมื่อถึงจังหวะที่กำหนด", "ทำให้วัตถุที่อยู่บนสไลด์เดิมกระพริบหรือเปลี่ยนสีเน้นความสำคัญ"]}, {"id": "q3", "question": "หากต้องการให้รูปภาพเดิมบนสไลด์ที่ 1 ค่อยๆ เลื่อนและขยายตัวไปอยู่ตำแหน่งใหม่บนสไลด์ที่ 2 อย่างนุ่มนวล ควรใช้ Transition ใด?", "choices": ["การเปลี่ยนแบบนกกระดาษบิน (Origami)", "การเปลี่ยนแบบผ้าม่านเปิด (Curtains)", "การเปลี่ยนแบบ Morph (มอร์ฟ)", "การเปลี่ยนแบบกระดาษขยำทิ้ง (Crush)"]}, {"id": "q4", "question": "หลักการใช้เอฟเฟกต์ Transition และ Animation ที่ดีในการนำเสนอวิชาการคือข้อใด?", "choices": ["ใส่ Animation ให้ตัวอักษรทีละตัววิ่งเข้ามาทุกคำจนจบทั้งสไลด์", "เลือกใช้แบบเรียบง่ายสม่ำเสมอ ความเร็วสั้นกระชับ (0.3–0.5 วิ) ไม่ลายตา", "เปลี่ยนเอฟเฟกต์ให้ไม่ซ้ำกันเลยทั้งยี่สิบสไลด์พร้อมเสียงปรบมือทุกหน้า", "ตั้งความเร็วการเคลื่อนไหวให้ช้ามากครั้งละห้าวินาทีทุกบรรทัด"]}, {"id": "q5", "question": "การตั้ง Animation ให้หัวข้อ 3 ข้อปรากฏ ''ทีละข้อเมื่อคลิก (On Click)'' มีข้อดีต่อผู้พูดอย่างไร?", "choices": ["ช่วยให้ผู้พูดไม่ต้องเตรียมตัวซ้อมพูดก่อนขึ้นเวที", "ช่วยคุมจังหวะให้ผู้ฟังโฟกัสทีละประเด็นตามเสียงพูดโดยไม่อ่านข้ามล่วงหน้า", "ช่วยทำให้ไฟล์งานนำเสนอมีขนาดเล็กลงครึ่งหนึ่งโดยอัตโนมัติ", "ช่วยลดจำนวนหน้าสไลด์ทั้งหมดให้เหลือเพียงหนึ่งหน้า"]}]'::jsonb, 4
) ON CONFLICT (id) DO UPDATE SET
  title = EXCLUDED.title,
  content_md = EXCLUDED.content_md,
  image_url = EXCLUDED.image_url,
  resources_json = EXCLUDED.resources_json,
  quiz_questions_json = EXCLUDED.quiz_questions_json,
  pass_score = EXCLUDED.pass_score,
  updated_at = now();

INSERT INTO public.lms_lesson_topics (
  id, lesson_id, topic_no, title, content_md, image_url, resources_json, quiz_questions_json, pass_score
) VALUES (
  'PPT_L03_T2', 'PPT_L03', 2, 'หัวข้อที่ 2 : จัดลำดับจังหวะด้วย Animation Pane (On Click / With / After Previous)',
  '#### คุมจังหวะเวลาด้วย `Animation Pane` (บานหน้าต่างภาพเคลื่อนไหว)
เลือกเงื่อนไขการเริ่ม (Start) ได้ 3 แบบ:
1. **`On Click` (เมื่อคลิก):** รอผู้พูดกดคลิก/ปุ่มลูกศร จึงจะเล่น (เหมาะกับเปลี่ยนหัวข้อใหม่)
2. **`With Previous` (พร้อมก่อนหน้า):** เล่น **พร้อมกัน** กับตัวก่อนหน้า (เช่น ให้รูปภาพโผล่พร้อมชื่อคำอธิบาย)
3. **`After Previous` (หลังก่อนหน้า):** เล่น **ต่ออัตโนมัติ** ทันทีเมื่อตัวก่อนหน้าเล่นจบ (ไม่ต้องกดคลิกหลายรอบ!)
- หากอยากใส่มากกว่า 1 Animation ให้วัตถุชิ้นเดียว (เช่น เข้า → เน้น → ออก) ต้องกดปุ่ม **`Add Animation`** ห้ามไปคลิกเปลี่ยนตรงแกลเลอรีหลักเพราะจะไปทับของเดิม!', 'illustrations/ppt-l03.svg', '[{"title": "Microsoft PowerPoint — จัดลำดับใน Animation Pane", "url": "https://support.microsoft.com/th-th/powerpoint/", "provider": "Microsoft", "type": "article", "description": "ตั้งค่า On Click, With Previous และ After Previous"}]'::jsonb,
  '[{"id": "q1", "question": "หากต้องการให้ ''ไอคอน'' กับ ''ชื่อหัวข้อ'' ปรากฏขึ้นมาบนสไลด์ ''พร้อมกันในคลิกเดียว'' ต้องตั้งค่า Start ของตัวที่สองเป็นแบบใด?", "choices": ["Manual Delay 10 Minutes", "With Previous (พร้อมก่อนหน้า)", "On Click (เมื่อคลิก)", "After Exit (หลังปิดโปรแกรม)"]}, {"id": "q2", "question": "คำสั่ง ''After Previous (หลังก่อนหน้า)'' ใน Animation Pane มีการทำงานอย่างไร?", "choices": ["เริ่มเล่นเอฟเฟกต์ถัดไปโดยอัตโนมัติทันทีที่เอฟเฟกต์ก่อนหน้าเล่นจบ", "หยุดการฉายสไลด์ชั่วคราวจนกว่าจะกดปุ่ม Escape", "รอให้ผู้พูดกดปุ่มคลิกเมาส์ซ้ำอีกสองครั้งจึงจะเริ่มเล่น", "เล่นเอฟเฟกต์ย้อนกลับจากหน้าสุดท้ายมาหน้าแรก"]}, {"id": "q3", "question": "หากรูปภาพมี Animation ''เข้ามา (Entrance)'' อยู่แล้ว และต้องการเพิ่ม ''เน้น (Emphasis)'' ต่อเข้าไปอีก 1 อัน ต้องกดปุ่มใด?", "choices": ["ปุ่ม เพิ่มภาพเคลื่อนไหว (Add Animation) เพื่อไม่ให้ทับของเดิม", "ลบสไลด์หน้านี้ทิ้งแล้วสร้างใหม่สองหน้าซ้อนกัน", "คลิกเลือกจากแถบแกลเลอรี Animation เดิมทับลงไปตรงๆ", "กดปุ่ม Transition แล้วเลือกแบบ Fade แทน"]}, {"id": "q4", "question": "หน้าต่าง ''Animation Pane (บานหน้าต่างภาพเคลื่อนไหว)'' ช่วยผู้สร้างสไลด์ในเรื่องใดมากที่สุด?", "choices": ["ดูลำดับ ลากสลับคิว และตั้งเวลา Duration/Delay ได้", "ใช้เปลี่ยนสัดส่วนสไลด์จาก 16:9 เป็น 4:3", "ใช้พิมพ์เนื้อหาบทพูดความยาวสิบหน้ากระดาษแนบท้ายสไลด์", "ใช้ค้นหาและแทนที่คำสะกดผิดภาษาไทยทุกหน้าพร้อมกัน"]}, {"id": "q5", "question": "หากตั้ง Duration ของ Animation เป็น `3.50 วินาที` สำหรับหัวข้อธรรมดา จะเกิดผลกระทบใดขณะนำเสนอ?", "choices": ["สีของตัวอักษรจะค่อยๆ จางหายไปจากไฟล์ถาวร", "ตัวอักษรจะโผล่ขึ้นมาเร็วมากจนมองด้วยตาเปล่าไม่ทัน", "ตัวอักษรเคลื่อนที่ช้าเกินไปจนผู้พูดต้องยืนรอนาน", "โปรแกรมจะสั่งปิดเสียงไมโครโฟนในห้องประชุมชั่วคราว"]}]'::jsonb, 4
) ON CONFLICT (id) DO UPDATE SET
  title = EXCLUDED.title,
  content_md = EXCLUDED.content_md,
  image_url = EXCLUDED.image_url,
  resources_json = EXCLUDED.resources_json,
  quiz_questions_json = EXCLUDED.quiz_questions_json,
  pass_score = EXCLUDED.pass_score,
  updated_at = now();

INSERT INTO public.lms_worksheets (
  id, subject_code, grade, lesson_id, title, instructions, published, published_rooms,
  max_auto_score, max_written_score, max_total_score, schema_json, rubric_json
) VALUES (
  'PPT_W03', 'PPT', 'ทุกระดับ', 'PPT_L03', 'ใบงาน PowerPoint ที่ 3 : Transition, Animation Pane และ Morph', 'วางแผนการใส่ Transition และจัดลำดับ Animation ให้สอดคล้องจังหวะการพูดไม่ลายตา (K=4, P=4, A=2 รวม 10 คะแนน)',
  false, ARRAY['ทั้งหมด'],
  3, 7, 10,
  '[{"id": "pw3_sec1", "type": "section_header", "label": "ตอนที่ 1 : ออกแบบไทม์ไลน์ Animation Pane สำหรับสไลด์ 1 หน้า", "description": "วางแผนลำดับการปรากฏของวัตถุ 2 ลำดับในสไลด์ พร้อมเลือกชนิด Animation และเงื่อนไข Start"}, {"id": "pw3_table", "type": "table_fill", "label": "ตารางออกแบบลำดับ Animation บนสไลด์ (2 ลำดับ)", "required": true, "points": 3, "grading": "ai_rubric", "columns": [{"key": "obj", "label": "วัตถุบนสไลด์", "placeholder": "1. รูปภาพหลัก + ชื่อเรื่อง / 2. หัวข้อย่อยข้อที่ 1-3"}, {"key": "anim", "label": "เอฟเฟกต์และเวลา (Duration)", "placeholder": "เช่น Fade 0.4 วิ / Wipe 0.3 วิ"}, {"key": "start", "label": "เงื่อนไขเริ่ม (On Click/With/After)", "placeholder": "เช่น With Previous / On Click ทีละข้อ"}], "presetRows": [{"obj": "", "anim": "", "start": ""}, {"obj": "", "anim": "", "start": ""}]}, {"id": "pw3_sec2", "type": "section_header", "label": "ตอนที่ 2 : ความเข้าใจ Transition, Morph และ Add Animation", "description": "เลือกคำตอบที่ถูกต้องและอธิบายขั้นตอน Morph"}, {"id": "pw3_auto1", "type": "choice_single", "label": "หากต้องการให้รูปภาพและคำอธิบายโผล่ ''พร้อมกัน'' ในจังหวะเดียว ต้องตั้งค่า Start ของตัวที่สองเป็นแบบใด?", "options": ["With Previous (พร้อมก่อนหน้า)", "On Click (เมื่อคลิก)", "After Exit"], "required": true, "points": 2, "grading": "auto"}, {"id": "pw3_auto2", "type": "choice_single", "label": "หากวัตถุมี Animation เข้ามาอยู่แล้ว ต้องการใส่ Animation เน้นเพิ่มอีก 1 อัน ต้องกดปุ่มใดเพื่อไม่ให้ทับของเดิม?", "options": ["Add Animation", "Reset Slide", "Clear Formatting"], "required": true, "points": 1, "grading": "auto"}, {"id": "pw3_short", "type": "short_text", "label": "ระบุ Transition ยอดนิยมที่ช่วยให้วัตถุเดิมในสไลด์ 1 เลื่อนและขยายไปตำแหน่งใหม่ในสไลด์ 2 อย่างนุ่มนวล", "placeholder": "Morph (มอร์ฟ)", "required": true, "points": 1, "grading": "ai_rubric"}, {"id": "pw3_long", "type": "long_text", "label": "อธิบายความแตกต่างระหว่าง Transition กับ Animation พร้อมยกตัวอย่างการใช้ที่ ''พอเหมาะ'' 1 ตัวอย่าง", "placeholder": "Transition คือ... ส่วน Animation คือ... ตัวอย่างการใช้ที่พอเหมาะคือ...", "required": true, "points": 1, "grading": "ai_rubric"}, {"id": "pw3_sec3", "type": "section_header", "label": "ตอนที่ 3 : สะท้อนคิดหลังปฏิบัติการ (Reflection & AAR)", "description": "เขียนสรุปทักษะโปรแกรมสำนักงานที่ทำได้สำเร็จในคาบนี้ (ด้านคุณลักษณะ A : 2 คะแนน)"}, {"id": "pw3_aar_proud", "type": "long_text", "label": "1. ทักษะใหม่ที่ทำสำเร็จและสามารถนำไปประยุกต์ใช้ในงานเรียนหรือชีวิตจริงได้คืออะไร?", "placeholder": "เล่าสิ่งที่ทำสำเร็จ ปุ่มลัดหรือเครื่องมือที่ชอบ และแนวทางนำไปใช้งานจริง...", "required": true, "points": 2, "grading": "ai_rubric"}, {"id": "pw3_aar_feel", "type": "choice_single", "label": "2. ความมั่นใจในการใช้งานเครื่องมือบทนี้", "options": ["มั่นใจมาก ทำเองได้คล่อง", "ทำได้ส่วนใหญ่ แต่อยากฝึกซ้ำเพิ่ม", "อยากให้ครูสาธิตซ้ำเพิ่มเติม"], "required": true, "points": 0}]'::jsonb, '[{"block_id": "pw3_table", "title": "วางลำดับ Animation, Duration และ Start ครบ 2 ลำดับเหมาะสม", "kpa_dim": "P", "max_score": 3, "grading_owner": "ai", "criteria_levels": {"excellent": "กรอกครบ 2 รายการ ถูกต้อง สอดคล้องกับการปฏิบัติจริง", "good": "กรอกครบ 2 รายการ แต่รายละเอียดบางช่องยังสั้น", "improve": "กรอกไม่ครบหรือคลาดเคลื่อนจากหลักการ"}}, {"block_id": "pw3_short", "title": "ระบุชื่อ Morph Transition ถูกต้อง", "kpa_dim": "K", "max_score": 1, "grading_owner": "ai", "criteria_levels": {"excellent": "ตอบถูกต้องชัดเจน", "good": "ตอบใกล้เคียง", "improve": "ไม่ถูกต้อง"}}, {"block_id": "pw3_long", "title": "แยก Transition กับ Animation และยกตัวอย่างพอเหมาะชัดเจน", "kpa_dim": "K", "max_score": 1, "grading_owner": "ai", "criteria_levels": {"excellent": "อธิบายขั้นตอนหรือเหตุผลชัดเจน", "good": "อธิบายได้พอเข้าใจ", "improve": "ขาดรายละเอียด"}}, {"block_id": "pw3_aar_proud", "title": "สะท้อนคิด AAR ท้ายคาบ", "kpa_dim": "A", "max_score": 2, "grading_owner": "ai", "criteria_levels": {"excellent": "สะท้อนความสำเร็จและแนวทางประยุกต์ชัดเจน", "good": "สะท้อนคิดตรงกิจกรรม", "improve": "สั้นเกินไป"}}]'::jsonb
) ON CONFLICT (id) DO UPDATE SET
  subject_code = EXCLUDED.subject_code,
  grade = EXCLUDED.grade,
  title = EXCLUDED.title,
  instructions = EXCLUDED.instructions,
  max_auto_score = EXCLUDED.max_auto_score,
  max_written_score = EXCLUDED.max_written_score,
  max_total_score = EXCLUDED.max_total_score,
  schema_json = EXCLUDED.schema_json,
  rubric_json = EXCLUDED.rubric_json,
  updated_at = now();

INSERT INTO public.lms_lessons (
  id, subject_code, grade, unit_no, unit_title, lesson_no, title, indicators,
  summary_md, cover_image_url, resources_json, pre_exam_id, post_exam_id,
  published, published_rooms, require_worksheet_for_post
) VALUES (
  'PPT_L04', 'PPT', 'ทุกระดับ', 2, 'หน่วยที่ 2 : ภาพเคลื่อนไหว มัลติมีเดีย Interactive และ Pitch Deck 3 นาที', 4,
  'แทรกตาราง กราฟ วิดีโอ & สร้างสไลด์ Interactive (ปุ่มลิงก์ข้ามหน้า)', 'ว 4.2 (โปรแกรมนำเสนอ • แผนที่ 4)', '### สรุปสาระสำคัญ
- **การนำเสนอข้อมูลด้วยกราฟและตารางบนสไลด์:** แทรก Chart หรือคัดลอกกราฟจาก Excel มาวางโดยเน้นเฉพาะตัวเลขสำคัญ (ไม่ยกตาราง 50 แถวมาแปะ!)
- **สื่อมัลติมีเดีย (Video & Audio):** แทรกคลิปสาธิตชิ้นงาน ใช้คำสั่ง **Trim Video** ตัดเอาเฉพาะช่วง 15–30 วินาทีสำคัญ และตั้งค่าเล่นอัตโนมัติหรือเมื่อคลิก
- **สไลด์ Interactive (Hyperlink / Action / Zoom):** สร้างปุ่มกดเชื่อมโยงไปยังหน้าสไลด์อื่น (`Place in This Document`) เพื่อทำเมนูนำทางหรือเกมตอบคำถามโต้ตอบในห้องเรียน!',
  'illustrations/ppt-l04.svg', '[{"title": "Microsoft PowerPoint — แทรกวิดีโอ ตัดคลิป และสร้างลิงก์ Interactive", "url": "https://support.microsoft.com/th-th/powerpoint/", "provider": "Microsoft", "type": "article", "description": "สร้างปุ่ม Hyperlink, Action Buttons และ Slide Zoom"}]'::jsonb,
  'PPT_P04_PRE', 'PPT_P04_POST',
  false, ARRAY['ทั้งหมด'], false
) ON CONFLICT (id) DO UPDATE SET
  subject_code = EXCLUDED.subject_code,
  grade = EXCLUDED.grade,
  title = EXCLUDED.title,
  indicators = EXCLUDED.indicators,
  summary_md = EXCLUDED.summary_md,
  cover_image_url = EXCLUDED.cover_image_url,
  resources_json = EXCLUDED.resources_json,
  pre_exam_id = EXCLUDED.pre_exam_id,
  post_exam_id = EXCLUDED.post_exam_id,
  updated_at = now();

INSERT INTO public.lms_lesson_topics (
  id, lesson_id, topic_no, title, content_md, image_url, resources_json, quiz_questions_json, pass_score
) VALUES (
  'PPT_L04_T1', 'PPT_L04', 1, 'หัวข้อที่ 1 : การนำตาราง กราฟ และคลิปวิดีโอสาธิตมาใช้บนสไลด์อย่างมีพลัง',
  '#### 1. วางกราฟและตารางบนสไลด์อย่างไรให้คนดูเข้าใจใน 5 วินาที?
- **สรุปตารางให้เหลือเฉพาะตัวเลขหลัก** (ไม่เกิน 4–5 แถว × 4 คอลัมน์) และไฮไลต์สีแถวที่เป็นข้อค้นพบสำคัญ
- คัดลอกกราฟจาก Excel มาวางแบบ **Keep Source Formatting & Embed** หรือ **Picture** พร้อมตั้งชื่อสไลด์บอกผลสรุปทันที

#### 2. แทรกคลิปวิดีโอสาธิต (`Insert → Video`)
- ใช้ **Playback → Trim Video** ตัดเอาเฉพาะช่วงไฮไลต์ 15–30 วินาที (เช่น ช่วงกล่อง IoT ร้องเตือนและแอป Blynk ทำงาน) เพื่อให้กระชับและคุมเวลาได้ดี', 'illustrations/ppt-l04.svg', '[{"title": "Microsoft PowerPoint — แทรกและตัดต่อความยาววิดีโอ (Trim Video)", "url": "https://support.microsoft.com/th-th/powerpoint/", "provider": "Microsoft", "type": "article", "description": "ตัดคลิปสาธิตให้พอดีกับเวลานำเสนอใน PowerPoint"}]'::jsonb,
  '[{"id": "q1", "question": "หากมีตารางข้อมูลใน Excel ยาว 40 แถว ต้องการนำมาเสนอใน PowerPoint วิธีใดสื่อสารได้ดีที่สุด?", "choices": ["อ่านตัวเลขทั้ง 40 แถวให้ผู้ฟังจดลงกระดาษเองโดยไม่ต้องแสดงภาพ", "แบ่งตารางออกเป็นสิบสไลด์โดยไม่ใส่ชื่อหัวคอลัมน์ในหน้าถัดไป", "สรุปเฉพาะตัวเลขสำคัญหรือแปลงเป็นแผนภูมิที่เข้าใจง่าย", "คัดลอกทั้ง 40 แถวมาย่อฟอนต์เหลือ 6 พอยต์แปะลงในสไลด์หน้าเดียว"]}, {"id": "q2", "question": "คำสั่ง ''Trim Video'' ในแท็บ Playback ของ PowerPoint มีประโยชน์อย่างไร?", "choices": ["ตัดเลือกเฉพาะช่วงไฮไลต์ของคลิปวิดีโอมาเล่นในสไลด์", "ลบเสียงพูดทั้งหมดออกจากไฟล์งานนำเสนอทุกสไลด์", "แปลงคลิปวิดีโอให้กลายเป็นตารางคำนวณใน Excel อัตโนมัติ", "เปลี่ยนความละเอียดของวิดีโอให้กลายเป็นภาพขาวดำทั้งหมด"]}, {"id": "q3", "question": "การนำไฟล์วิดีโอสาธิตชิ้นงานมาฝังไว้ในสไลด์ PowerPoint โดยตรงมีข้อดีอย่างไรเมื่อไปนำเสนอหน้าห้อง?", "choices": ["ช่วยให้ไม่ต้องเชื่อมต่อเครื่องโปรเจกเตอร์กับเครื่องคอมพิวเตอร์", "ช่วยลดความยาวของเนื้อหาในรายงานฉบับกระดาษลงครึ่งหนึ่ง", "ช่วยให้ผู้ฟังสามารถกดแก้ไขโค้ดโปรแกรมบนหน้าจอโปรเจกเตอร์ได้", "เล่นคลิปได้ทันทีแม้อินเทอร์เน็ตในห้องประชุมขัดข้องหรืออุปกรณ์สาธิตสดมีปัญหา"]}, {"id": "q4", "question": "หากแทรกเพลงบรรเลงเบาๆ ประกอบสไลด์เปิดงาน ควรตั้งค่าเสียงในแท็บ Playback อย่างไรให้เหมาะสม?", "choices": ["เปิดระดับเสียงดังสุด (High) ตลอดการพูดเพื่อให้ผู้ฟังได้ยินเพลงชัดกว่าคนพูด", "ตั้งให้เสียงเพลงเล่นเฉพาะตอนปิดโปรแกรมออกจากเครื่องแล้วเท่านั้น", "ปรับเสียงเป็น Low และตั้ง Play Across Slides / Fade Out ไม่กลบเสียงพูด", "ใส่ไฟล์เพลงห้าเพลงซ้อนเล่นพร้อมกันในสไลด์หน้าเดียว"]}, {"id": "q5", "question": "เมื่อแทรกแผนภูมิใน PowerPoint แล้วต้องการแก้ไขตัวเลขในกราฟ ต้องคลิกที่ปุ่มใด?", "choices": ["ปุ่ม แก้ไขข้อมูล (Edit Data) ในแท็บ Chart Design", "ปุ่ม บันทึกเสียง (Record Audio)", "ปุ่ม เปลี่ยนภาพพื้นหลัง (Format Background)", "ปุ่ม ตรวจสอบตัวสะกด (Spelling) ในแท็บ Review"]}]'::jsonb, 4
) ON CONFLICT (id) DO UPDATE SET
  title = EXCLUDED.title,
  content_md = EXCLUDED.content_md,
  image_url = EXCLUDED.image_url,
  resources_json = EXCLUDED.resources_json,
  quiz_questions_json = EXCLUDED.quiz_questions_json,
  pass_score = EXCLUDED.pass_score,
  updated_at = now();

INSERT INTO public.lms_lesson_topics (
  id, lesson_id, topic_no, title, content_md, image_url, resources_json, quiz_questions_json, pass_score
) VALUES (
  'PPT_L04_T2', 'PPT_L04', 2, 'หัวข้อที่ 2 : สร้างปุ่มลิงก์ข้ามหน้า (Hyperlink / Action) และเกมควิซ Interactive',
  '#### เปลี่ยนสไลด์ธรรมดาให้เป็นแอป/เกมโต้ตอบได้!
- **Hyperlink ข้ามหน้า (`Ctrl + K` → Place in This Document):** คลิกที่รูปทรงปุ่ม → เลือกปลายทางว่าจะให้กระโดดไปสไลด์หน้าไหน!
- **Action Buttons (Insert → Shapes → Action Buttons):** ปุ่มสำเร็จรูป เช่น ปุ่มบ้าน (กลับหน้าเมนูหลัก), ปุ่มลูกศรย้อนกลับ
- **ประยุกต์ทำเกมตอบคำถาม (Quiz Game):**
  - ปุ่มคำตอบถูก → ลิงก์ไปสไลด์ **"✅ ถูกต้อง! เก่งมาก"** (พร้อมปุ่มไปข้อถัดไป)
  - ปุ่มคำตอบผิด → ลิงก์ไปสไลด์ **"❌ ลองใหม่อีกครั้ง"** (พร้อมปุ่มกลับไปหน้าคำถาม)
- **Slide Zoom (Insert → Zoom):** สร้างหน้าเมนูรวมภาพย่อ กดซูมเข้าแต่ละหัวข้อแล้วเด้งกลับมาหน้าเมนูหลักอย่างเท่!', 'illustrations/ppt-l04.svg', '[{"title": "Microsoft PowerPoint — การเชื่อมโยงหลายมิติ (Hyperlink) และ Zoom", "url": "https://support.microsoft.com/th-th/powerpoint/", "provider": "Microsoft", "type": "article", "description": "สร้างสื่อ Interactive และเกมตอบคำถามใน PowerPoint"}]'::jsonb,
  '[{"id": "q1", "question": "หากต้องการให้ปุ่ม ''เมนูหลัก (Home)'' บนสไลด์ทุกหน้ากดแล้วกระโดดกลับไปที่สไลด์ที่ 1 ทันที ต้องใช้คำสั่งใด?", "choices": ["Insert → New Slide แล้วพิมพ์คำว่าหน้าหนึ่งลงไปกลางจอ", "Insert → Link (Ctrl + K) แล้วเลือก Place in This Document → Slide 1", "Transitions → Fade แล้วตั้งเวลาเป็นสิบวินาที", "Review → Word Count เพื่อนับจำนวนสไลด์ทั้งหมด"]}, {"id": "q2", "question": "ในการสร้างเกมตอบคำถามแบบ Interactive ใน PowerPoint ปุ่ม ''ตัวเลือกที่ผิด'' ควรลิงก์ไปที่ใด?", "choices": ["ลิงก์ไปปิดโปรแกรม PowerPoint ออกจากเครื่องทันที", "ลิงก์ไปเปิดเว็บไซต์โฆษณาภายนอกที่ไม่มีส่วนเกี่ยวข้องกับบทเรียน", "ลิงก์ไปสไลด์แจ้งผล ''ลองใหม่อีกครั้ง'' ที่มีปุ่มกดย้อนกลับไปหน้าคำถามเดิม", "ไม่ต้องใส่ลิงก์ใดๆ และปล่อยให้ผู้เล่นกดข้ามไปหน้าสุดท้ายเลย"]}, {"id": "q3", "question": "คีย์ลัดสำหรับเปิดหน้าต่างแทรกการเชื่อมโยงหลายมิติ (Insert Hyperlink) ใน PowerPoint คือปุ่มใด?", "choices": ["Ctrl + E", "Ctrl + B", "Ctrl + K", "Ctrl + U"]}, {"id": "q4", "question": "ฟีเจอร์ ''Summary Zoom'' ในแท็บแทรก (Insert → Zoom) ช่วยสร้างงานนำเสนอแบบใด?", "choices": ["การเชื่อมต่อกล้องเว็บแคมเพื่อประชุมออนไลน์โดยตรง", "การขยายขนาดตัวอักษรทุกหน้าให้ใหญ่เกินขอบกระดาษ", "การลบสไลด์ที่มีรูปภาพออกทั้งหมดเพื่อลดขนาดไฟล์", "หน้าสารบัญภาพย่อที่คลิกซูมเข้าแต่ละหมวดได้อย่างอิสระ"]}, {"id": "q5", "question": "เมื่อสร้างสไลด์ Interactive ที่มีปุ่มกดเลือกเอง เพื่อไม่ให้เผลอคลิกพื้นที่ว่างแล้วสไลด์เลื่อนไปหน้าถัดไปโดยไม่ตั้งใจ ควรตั้งค่าใด?", "choices": ["เอาติ๊กถูกหน้า On Mouse Click ออก (หรือตั้งโหมด Kiosk)", "ตั้งเวลาเปลี่ยนหน้าอัตโนมัติทุกหนึ่งวินาทีแทนการคลิก", "ถอดสายเมาส์และปิดการใช้งานทัชแพดก่อนเริ่มฉายสไลด์", "ซ่อนปุ่มคำตอบทั้งหมดไม่ให้ผู้เล่นมองเห็นบนหน้าจอ"]}]'::jsonb, 4
) ON CONFLICT (id) DO UPDATE SET
  title = EXCLUDED.title,
  content_md = EXCLUDED.content_md,
  image_url = EXCLUDED.image_url,
  resources_json = EXCLUDED.resources_json,
  quiz_questions_json = EXCLUDED.quiz_questions_json,
  pass_score = EXCLUDED.pass_score,
  updated_at = now();

INSERT INTO public.lms_worksheets (
  id, subject_code, grade, lesson_id, title, instructions, published, published_rooms,
  max_auto_score, max_written_score, max_total_score, schema_json, rubric_json
) VALUES (
  'PPT_W04', 'PPT', 'ทุกระดับ', 'PPT_L04', 'ใบงาน PowerPoint ที่ 4 : มัลติมีเดีย กราฟ และสไลด์เกม Interactive', 'ออกแบบผังการเชื่อมโยง (Hyperlink Map) สำหรับสไลด์ Interactive และวางแผนการใช้สื่อกราฟ/วิดีโอ (K=4, P=4, A=2 รวม 10 คะแนน)',
  false, ARRAY['ทั้งหมด'],
  3, 7, 10,
  '[{"id": "pw4_sec1", "type": "section_header", "label": "ตอนที่ 1 : ออกแบบแผนผังปุ่มลิงก์ Interactive (Hyperlink Map)", "description": "กำหนดปุ่ม Interactive 2 ปุ่มบนสไลด์เกมตอบคำถามหรือสื่อการสอน พร้อมระบุสไลด์ปลายทาง"}, {"id": "pw4_table", "type": "table_fill", "label": "ตารางออกแบบการเชื่อมโยงปุ่ม Interactive ใน PowerPoint (2 ปุ่ม)", "required": true, "points": 3, "grading": "ai_rubric", "columns": [{"key": "btn", "label": "ชื่อปุ่ม / ตำแหน่งสไลด์", "placeholder": "เช่น 1. ปุ่มคำตอบ ก (สไลด์ 2) / 2. ปุ่มกลับเมนูหลัก"}, {"key": "target", "label": "ปลายทางที่ลิงก์ไป (Slide)", "placeholder": "เช่น สไลด์ 3 (เฉลยถูกต้อง) / สไลด์ 1 (เมนูหลัก)"}, {"key": "why", "label": "ประโยชน์ต่อผู้ใช้งาน", "placeholder": "เช่น รู้ผลทันทีและกดไปข้อต่อไปหรือกลับเมนูได้สะดวก"}], "presetRows": [{"btn": "", "target": "", "why": ""}, {"btn": "", "target": "", "why": ""}]}, {"id": "pw4_sec2", "type": "section_header", "label": "ตอนที่ 2 : สื่อมัลติมีเดียและคีย์ลัด Hyperlink", "description": "เลือกคำตอบที่ถูกต้องและตอบคำถามสั้น"}, {"id": "pw4_auto1", "type": "choice_single", "label": "คีย์ลัดใดใช้เปิดหน้าต่างแทรกลิงก์ (Insert Hyperlink) ให้กับปุ่มบนสไลด์?", "options": ["Ctrl + K", "Ctrl + M", "Ctrl + H"], "required": true, "points": 2, "grading": "auto"}, {"id": "pw4_auto2", "type": "choice_single", "label": "คำสั่งใดในแถบ Playback ใช้ตัดเอาเฉพาะช่วง 20 วินาทีสำคัญของคลิปวิดีโอสาธิต?", "options": ["Trim Video", "Remove Background", "Merge Cells"], "required": true, "points": 1, "grading": "auto"}, {"id": "pw4_short", "type": "short_text", "label": "หากทำเกม Interactive บน PowerPoint แล้วไม่อยากให้คลิกพื้นที่ว่างแล้วสไลด์เด้งข้ามหน้า ต้องปิดการตั้งค่าใด?", "placeholder": "เอาเครื่องหมายถูกหน้า On Mouse Click ในแถบ Transitions ออก", "required": true, "points": 1, "grading": "ai_rubric"}, {"id": "pw4_long", "type": "long_text", "label": "หากต้องนำตารางผลสำรวจ 50 แถวจาก Excel มานำเสนอใน PowerPoint ควรปรับรูปแบบอย่างไรเพื่อให้ผู้ฟังเข้าใจใน 5 วินาที?", "placeholder": "แทนที่จะวางตาราง 50 แถว ควร...", "required": true, "points": 1, "grading": "ai_rubric"}, {"id": "pw4_sec3", "type": "section_header", "label": "ตอนที่ 3 : สะท้อนคิดหลังปฏิบัติการ (Reflection & AAR)", "description": "เขียนสรุปทักษะโปรแกรมสำนักงานที่ทำได้สำเร็จในคาบนี้ (ด้านคุณลักษณะ A : 2 คะแนน)"}, {"id": "pw4_aar_proud", "type": "long_text", "label": "1. ทักษะใหม่ที่ทำสำเร็จและสามารถนำไปประยุกต์ใช้ในงานเรียนหรือชีวิตจริงได้คืออะไร?", "placeholder": "เล่าสิ่งที่ทำสำเร็จ ปุ่มลัดหรือเครื่องมือที่ชอบ และแนวทางนำไปใช้งานจริง...", "required": true, "points": 2, "grading": "ai_rubric"}, {"id": "pw4_aar_feel", "type": "choice_single", "label": "2. ความมั่นใจในการใช้งานเครื่องมือบทนี้", "options": ["มั่นใจมาก ทำเองได้คล่อง", "ทำได้ส่วนใหญ่ แต่อยากฝึกซ้ำเพิ่ม", "อยากให้ครูสาธิตซ้ำเพิ่มเติม"], "required": true, "points": 0}]'::jsonb, '[{"block_id": "pw4_table", "title": "ออกแบบผังลิงก์ Interactive ครบ 2 ปุ่มเชื่อมโยงถูกต้อง", "kpa_dim": "P", "max_score": 3, "grading_owner": "ai", "criteria_levels": {"excellent": "กรอกครบ 2 รายการ ถูกต้อง สอดคล้องกับการปฏิบัติจริง", "good": "กรอกครบ 2 รายการ แต่รายละเอียดบางช่องยังสั้น", "improve": "กรอกไม่ครบหรือคลาดเคลื่อนจากหลักการ"}}, {"block_id": "pw4_short", "title": "ระบุวิธีปิด Advance Slide On Mouse Click ถูกต้อง", "kpa_dim": "K", "max_score": 1, "grading_owner": "ai", "criteria_levels": {"excellent": "ตอบถูกต้องชัดเจน", "good": "ตอบใกล้เคียง", "improve": "ไม่ถูกต้อง"}}, {"block_id": "pw4_long", "title": "อธิบายแนวทางสรุปตารางและใช้กราฟบนสไลด์ได้ถูกต้อง", "kpa_dim": "K", "max_score": 1, "grading_owner": "ai", "criteria_levels": {"excellent": "อธิบายขั้นตอนหรือเหตุผลชัดเจน", "good": "อธิบายได้พอเข้าใจ", "improve": "ขาดรายละเอียด"}}, {"block_id": "pw4_aar_proud", "title": "สะท้อนคิด AAR ท้ายคาบ", "kpa_dim": "A", "max_score": 2, "grading_owner": "ai", "criteria_levels": {"excellent": "สะท้อนความสำเร็จและแนวทางประยุกต์ชัดเจน", "good": "สะท้อนคิดตรงกิจกรรม", "improve": "สั้นเกินไป"}}]'::jsonb
) ON CONFLICT (id) DO UPDATE SET
  subject_code = EXCLUDED.subject_code,
  grade = EXCLUDED.grade,
  title = EXCLUDED.title,
  instructions = EXCLUDED.instructions,
  max_auto_score = EXCLUDED.max_auto_score,
  max_written_score = EXCLUDED.max_written_score,
  max_total_score = EXCLUDED.max_total_score,
  schema_json = EXCLUDED.schema_json,
  rubric_json = EXCLUDED.rubric_json,
  updated_at = now();

INSERT INTO public.lms_lessons (
  id, subject_code, grade, unit_no, unit_title, lesson_no, title, indicators,
  summary_md, cover_image_url, resources_json, pre_exam_id, post_exam_id,
  published, published_rooms, require_worksheet_for_post
) VALUES (
  'PPT_L05', 'PPT', 'ทุกระดับ', 2, 'หน่วยที่ 2 : ภาพเคลื่อนไหว มัลติมีเดีย Interactive และ Pitch Deck 3 นาที', 5,
  'โครงงาน Pitch Deck 3 นาที, ฝังฟอนต์ (Embed Fonts) & ส่งออก PDF/MP4', 'ว 4.2 (โปรแกรมนำเสนอ • แผนที่ 5)', '### สรุปสาระสำคัญ
- **โครงสร้าง Pitch Deck 5 สไลด์ใน 3 นาที:** 1) ปก + Hook ชวนติดตาม 2) ปัญหาจริงที่พบ 3) แนวทางแก้/นวัตกรรม 4) หลักฐานผลทดสอบ/กราฟ 5) สรุปคุณค่า + อ้างอิง + ขอบคุณ
- **Presenter View & Speaker Notes:** จดสคริปต์ช่วยจำไว้ในช่อง **Notes** ด้านล่างสไลด์ (เห็นเฉพาะบนจอมุมมองผู้พูด ไม่โผล่ขึ้นจอโปรเจกเตอร์!)
- **กันพลาดก่อนขึ้นเวที:** ตั้งค่า **Embed Fonts** (ฝังฟอนต์ใน `.pptx`), ส่งออกสำรองเป็น **PDF**, และสามารถบันทึกเสียงบรรยายส่งออกเป็นวิดีโอ **`.mp4`** ส่งออนไลน์ได้!',
  'illustrations/ppt-l05.svg', '[{"title": "Microsoft PowerPoint — ฝังฟอนต์, Presenter View และส่งออกวิดีโอ MP4", "url": "https://support.microsoft.com/th-th/powerpoint/", "provider": "Microsoft", "type": "article", "description": "เตรียมไฟล์นำเสนอไม่ให้ฟอนต์เพี้ยนและส่งออกเป็นคลิป MP4"}]'::jsonb,
  'PPT_P05_PRE', 'PPT_P05_POST',
  false, ARRAY['ทั้งหมด'], false
) ON CONFLICT (id) DO UPDATE SET
  subject_code = EXCLUDED.subject_code,
  grade = EXCLUDED.grade,
  title = EXCLUDED.title,
  indicators = EXCLUDED.indicators,
  summary_md = EXCLUDED.summary_md,
  cover_image_url = EXCLUDED.cover_image_url,
  resources_json = EXCLUDED.resources_json,
  pre_exam_id = EXCLUDED.pre_exam_id,
  post_exam_id = EXCLUDED.post_exam_id,
  updated_at = now();

INSERT INTO public.lms_lesson_topics (
  id, lesson_id, topic_no, title, content_md, image_url, resources_json, quiz_questions_json, pass_score
) VALUES (
  'PPT_L05_T1', 'PPT_L05', 1, 'หัวข้อที่ 1 : โครงสร้าง Pitch Deck 5 สไลด์ และการใช้ Speaker Notes / Presenter View',
  '#### 1. สูตร Pitch Deck 5 แผ่นจบครบใน 3 นาที
- **สไลด์ 1 (Cover & Hook):** ชื่อเรื่องสั้นทรงพลัง + ภาพดึงสายตา
- **สไลด์ 2 (Problem):** ปัญหาจริงที่เกิดขึ้น (ใส่ตัวเลขหรือภาพจริงให้ผู้ฟังอิน)
- **สไลด์ 3 (Solution):** วิธีแก้ปัญหา/โครงงานของเรา (ใช้ SmartArt หรือรูปต้นแบบ)
- **สไลด์ 4 (Proof / Result):** ผลทดสอบจริงหรือกราฟเปรียบเทียบ
- **สไลด์ 5 (Impact & Credits):** สรุปประโยชน์ แหล่งอ้างอิง CC และกล่าวขอบคุณ

#### 2. Speaker Notes + Presenter View
พิมพ์หัวข้อกันลืมไว้ในช่อง **บันทึกย่อ (Notes)** ด้านล่างสไลด์ เมื่อต่อจอโปรเจกเตอร์แบบ Extend จะเปิด **Presenter View** เห็นสคริปต์และนาฬิกาจับเวลาบนจอโน้ตบุ๊กของเรา ขณะที่ผู้ชมเห็นเฉพาะสไลด์สวยๆ!', 'illustrations/ppt-l05.svg', '[{"title": "Microsoft PowerPoint — ใช้มุมมองผู้นำเสนอ (Presenter View)", "url": "https://support.microsoft.com/th-th/powerpoint/", "provider": "Microsoft", "type": "article", "description": "ดูบันทึกย่อ สไลด์ถัดไป และนาฬิกาจับเวลาขณะพูด"}]'::jsonb,
  '[{"id": "q1", "question": "ช่อง ''บันทึกย่อ (Speaker Notes)'' ด้านล่างสไลด์ PowerPoint มีประโยชน์สำคัญอย่างไร?", "choices": ["ใช้พิมพ์เนื้อหาเพิ่มเติมเพื่อให้แสดงตัวอักษรใหญ่บนจอโปรเจกเตอร์ให้ผู้ชมอ่าน", "ใช้คำนวณสูตรผลรวมของตัวเลขทั้งหมดในไฟล์", "ใช้ใส่รหัสผ่านป้องกันไม่ให้เพื่อนเปิดไฟล์งานนำเสนอ", "ใช้จดประเด็นกันลืมสำหรับผู้พูดโดยไม่ทำให้ข้อความบนสไลด์รก และดูผ่าน Presenter View ได้"]}, {"id": "q2", "question": "มุมมอง ''Presenter View (มุมมองผู้นำเสนอ)'' แสดงข้อมูลช่วยผู้พูดใดบ้างบนหน้าจอโน้ตบุ๊กของผู้บรรยาย?", "choices": ["รายชื่อไฟล์ทั้งหมดที่อยู่ในไดรฟ์ C ของเครื่องคอมพิวเตอร์", "เฉพาะภาพหน้าจอว่างเปล่าสีดำเพื่อไม่ให้รบกวนสายตาผู้พูด", "สไลด์ปัจจุบัน ภาพย่อสไลด์ถัดไป บันทึกย่อ (Notes) และนาฬิกาจับเวลา", "ตารางสูตรคำนวณของโปรแกรม Excel ทุกไฟล์ในเครื่อง"]}, {"id": "q3", "question": "โครงสร้าง Pitch Deck 3 นาทีควรเรียงลำดับการเล่าเรื่องอย่างไรให้ตรึงใจผู้ฟังมากที่สุด?", "choices": ["เปิดดึงความสนใจ (Hook) → ปัญหาจริง → แนวทางแก้ → หลักฐานผลลัพธ์ → สรุปคุณค่า", "แสดงรายการอ้างอิงก่อน → อ่านตารางตัวเลขยาวๆ → ยังไม่บอกปัญหาที่แก้", "อ่านประวัติส่วนตัวผู้พูดสองนาที → ข้ามเนื้อหาหลัก → จบสไลด์ทันที", "เปิดคลิปเพลงยาวสามนาทีโดยไม่ต้องพูดอธิบายโครงงานเลย"]}, {"id": "q4", "question": "ฟีเจอร์ ''Rehearse Timings (ซ้อมจับเวลา)'' ในแท็บ Slide Show ช่วยเตรียมตัวนำเสนออย่างไร?", "choices": ["ลดจำนวนตัวอักษรในสไลด์ลงครึ่งหนึ่งโดยอัตโนมัติ", "สั่งพิมพ์สคริปต์พูดออกทางเครื่องพิมพ์สีทันที", "จับเวลาการพูดในแต่ละสไลด์และเวลารวมทั้งหมดเพื่อปรับให้พอดีกับกรอบ 3 นาที", "เปลี่ยนเวลาบนนาฬิกาของระบบปฏิบัติการ Windows ให้อัตโนมัติ"]}, {"id": "q5", "question": "พฤติกรรมการนำเสนอหน้าชั้นเรียนข้อใดแสดงถึงความเป็นมืออาชีพมากที่สุด?", "choices": ["ก้มหน้าอ่านโทรศัพท์มือถือโดยไม่มองผู้ชมและไม่เปิดสไลด์ที่เตรียมมา", "ยืนหันหลังให้ผู้ชมตลอดเวลาและอ่านทุกตัวอักษรบนจอด้วยเสียงเบาเรียบ", "รีบกดข้ามสไลด์ทุกหน้าให้จบภายในสิบวินาทีโดยไม่อธิบายภาพใดๆ", "สบตาผู้ฟัง ใช้น้ำเสียงชัดเจน เล่าเรื่องประกอบสไลด์โดยไม่ยืนหันหลังอ่านทุกคำบนจอ"]}]'::jsonb, 4
) ON CONFLICT (id) DO UPDATE SET
  title = EXCLUDED.title,
  content_md = EXCLUDED.content_md,
  image_url = EXCLUDED.image_url,
  resources_json = EXCLUDED.resources_json,
  quiz_questions_json = EXCLUDED.quiz_questions_json,
  pass_score = EXCLUDED.pass_score,
  updated_at = now();

INSERT INTO public.lms_lesson_topics (
  id, lesson_id, topic_no, title, content_md, image_url, resources_json, quiz_questions_json, pass_score
) VALUES (
  'PPT_L05_T2', 'PPT_L05', 2, 'หัวข้อที่ 2 : การฝังฟอนต์ (Embed Fonts) และการส่งออกเป็น PDF / วิดีโอ MP4',
  '#### 3 วิธีส่งออกและกันพลาดระดับมืออาชีพ
1. **ฝังฟอนต์ในไฟล์ `.pptx` (Embed Fonts):**
   ไปที่ **ไฟล์ (File) → ตัวเลือก (Options) → บันทึก (Save) → ติ๊ก Embed fonts in the file** เพื่อไม่ให้ฟอนต์ไทยสวยๆ เพี้ยนเมื่อเอาไปเปิดบนคอมพิวเตอร์เครื่องอื่น!
2. **ส่งออกไฟล์สำรอง PDF (`File → Export → Create PDF`):** ไว้ใช้เปิดนำเสนอฉุกเฉินหรือส่งให้ครูตรวจได้ทุกอุปกรณ์
3. **ส่งออกเป็นคลิปวิดีโอ MP4 (`File → Export → Create a Video`):** สามารถบันทึกเสียงบรรยายใน PowerPoint แล้วส่งออกเป็นไฟล์วิดีโอ `.mp4` ส่งงานออนไลน์หรืออัปโหลดนำเสนอได้เลย!', 'illustrations/ppt-l05.svg', '[{"title": "Microsoft PowerPoint — บันทึกงานนำเสนอเป็นวิดีโอ MP4", "url": "https://support.microsoft.com/th-th/powerpoint/", "provider": "Microsoft", "type": "article", "description": "สร้างคลิปนำเสนอพร้อมเสียงพากย์ด้วย Export to Video"}]'::jsonb,
  '[{"id": "q1", "question": "วิธีป้องกันปัญหา ''ฟอนต์ภาษาไทยเพี้ยนและข้อความล้นกรอบ'' เมื่อนำไฟล์ `.pptx` ไปเปิดบนคอมพิวเตอร์ห้องประชุมคือข้อใด?", "choices": ["ย่อขนาดตัวอักษรทุกหน้าลงเหลือ 8 พอยต์เพื่อไม่ให้ล้นกรอบ", "ลบข้อความภาษาไทยทั้งหมดออกจากสไลด์ก่อนนำไปเปิดในห้องประชุม", "เปลี่ยนนามสกุลไฟล์จาก .pptx เป็น .xlsx เพื่อให้เปิดง่ายขึ้น", "เปิดฝังฟอนต์ (Embed Fonts) และส่งออกไฟล์ PDF สำรองไว้"]}, {"id": "q2", "question": "หากต้องการเปลี่ยนชุดสไลด์ PowerPoint พร้อมเสียงบรรยายและภาพเคลื่อนไหวให้เป็นคลิปวิดีโอส่งครู ต้องใช้นามสกุลไฟล์ใด?", "choices": ["ไฟล์วิดีโอ .mp4 (ผ่าน File → Export → Create a Video)", "ไฟล์ตาราง .csv (ผ่านคำสั่ง Export CSV)", "ไฟล์เอกสาร .docx (ผ่านคำสั่ง Save As Word)", "ไฟล์ข้อความ .txt (ผ่านคำสั่ง Plain Text)"]}, {"id": "q3", "question": "ตัวเลือกการพิมพ์แบบ ''Handouts (เอกสารประกอบคำบรรยาย — 3 หรือ 6 สไลด์ต่อหน้า)'' มีประโยชน์อย่างไร?", "choices": ["พิมพ์เฉพาะสไลด์หน้าปกขนาดใหญ่เต็มแผ่นเพียงหน้าเดียว", "ลบเนื้อหาตัวอักษรทั้งหมดออกเหลือเฉพาะเส้นกรอบสไลด์", "พิมพ์หลายสไลด์ลงหน้า A4 เดียว ประหยัดกระดาษและจดโน้ตได้", "พิมพ์ไฟล์งานนำเสนอออกเป็นไฟล์เสียง MP3"]}, {"id": "q4", "question": "คำสั่ง ''ฝังฟอนต์ในไฟล์ (Embed fonts in the file)'' อยู่ที่เส้นทางเมนูใดของ PowerPoint?", "choices": ["File → Options → Save → Embed fonts", "Review → Language → Translate", "Transitions → Sound → Applause", "Insert → Table → Draw Table"]}, {"id": "q5", "question": "หากส่งออกสไลด์เป็นไฟล์ `.pdf` สำหรับเป็นแผนสำรอง สิ่งใดที่จะ ''ไม่ทำงาน'' ในไฟล์ PDF แต่หน้าตายังคงเป๊ะเหมือนต้นฉบับ?", "choices": ["จำนวนหน้าสไลด์จะถูกรวมย่อลงเหลือเพียงหนึ่งหน้าเท่านั้น", "รูปภาพประกอบทั้งหมดจะถูกลบออกจากเอกสารอัตโนมัติ", "ฟอนต์ภาษาไทยและสีพื้นหลังทั้งหมดจะหายไปเหลือสีขาวดำ", "ภาพเคลื่อนไหว (Animation), Transition และคลิปวิดีโอจะหยุดเป็นภาพนิ่ง"]}]'::jsonb, 4
) ON CONFLICT (id) DO UPDATE SET
  title = EXCLUDED.title,
  content_md = EXCLUDED.content_md,
  image_url = EXCLUDED.image_url,
  resources_json = EXCLUDED.resources_json,
  quiz_questions_json = EXCLUDED.quiz_questions_json,
  pass_score = EXCLUDED.pass_score,
  updated_at = now();

INSERT INTO public.lms_worksheets (
  id, subject_code, grade, lesson_id, title, instructions, published, published_rooms,
  max_auto_score, max_written_score, max_total_score, schema_json, rubric_json
) VALUES (
  'PPT_W05', 'PPT', 'ทุกระดับ', 'PPT_L05', 'ใบงาน PowerPoint ที่ 5 : โครงงาน Pitch Deck 3 นาที, Embed Fonts & ส่งออก', 'วางโครงร่างสไลด์ Pitch Deck 5 แผ่นพร้อม Speaker Notes และสรุปวิธีส่งออกไฟล์กันพลาด (K=4, P=4, A=2 รวม 10 คะแนน)',
  false, ARRAY['ทั้งหมด'],
  3, 7, 10,
  '[{"id": "pw5_sec1", "type": "section_header", "label": "ตอนที่ 1 : วางโครงร่าง Pitch Deck 3 นาที + Speaker Notes", "description": "ออกแบบโครงร่าง 2 สไลด์สำคัญ (สไลด์เปิดปัญหา/Hook และ สไลด์โชว์วิธีแก้/ผลลัพธ์) พร้อมคำพูดย่อใน Notes"}, {"id": "pw5_table", "type": "table_fill", "label": "ตารางออกแบบ Pitch Deck และบันทึกย่อผู้พูด (2 สไลด์สำคัญ)", "required": true, "points": 3, "grading": "ai_rubric", "columns": [{"key": "slide", "label": "หน้าที่และหัวข้อสไลด์", "placeholder": "เช่น 1. สไลด์ 2: ปัญหาจริง / 2. สไลด์ 4: ผลลัพธ์ & กราฟ"}, {"key": "visual", "label": "สิ่งที่จะแสดงบนจอ (สั้นกระชับ)", "placeholder": "เช่น ภาพปัญหา + ตัวเลข 1 ตัวใหญ่ / กราฟแท่งเปรียบเทียบ"}, {"key": "notes", "label": "คำพูดช่วยจำใน Speaker Notes", "placeholder": "เช่น เล่าเหตุการณ์จริง 30 วิ ชี้จุดพีคบนกราฟ..."}], "presetRows": [{"slide": "", "visual": "", "notes": ""}, {"slide": "", "visual": "", "notes": ""}]}, {"id": "pw5_sec2", "type": "section_header", "label": "ตอนที่ 2 : ฝังฟอนต์ Presenter View และการส่งออกไฟล์", "description": "เลือกคำตอบที่ถูกต้องและสรุปแผนกันพลาดก่อนขึ้นเวที"}, {"id": "pw5_auto1", "type": "choice_single", "label": "วิธีป้องกันฟอนต์ไทยเพี้ยนเมื่อนำไฟล์ `.pptx` ไปเปิดบนเครื่องคอมพิวเตอร์ห้องประชุมคือข้อใด?", "options": ["ตั้งค่า Embed Fonts ในไฟล์ และส่งออก PDF สำรองไว้ด้วย", "เปลี่ยนนามสกุลเป็น .docx", "ย่อฟอนต์เป็น 8 pt"], "required": true, "points": 2, "grading": "auto"}, {"id": "pw5_auto2", "type": "choice_single", "label": "หากต้องการส่งออกสไลด์พร้อมเสียงพากย์และ Animation เป็นคลิปวิดีโอ ต้องใช้คำสั่งใด?", "options": ["File → Export → Create a Video (.mp4)", "Ctrl + P → Handouts", "Slide Sorter"], "required": true, "points": 1, "grading": "auto"}, {"id": "pw5_short", "type": "short_text", "label": "ระบุ 2 ข้อมูลสำคัญที่ผู้พูดมองเห็นในมุมมอง ''Presenter View'' แต่ผู้ชมบนจอโปรเจกเตอร์มองไม่เห็น", "placeholder": "เช่น 1. Speaker Notes (บันทึกย่อ) / 2. ภาพย่อสไลด์ถัดไปและนาฬิกาจับเวลา", "required": true, "points": 1, "grading": "ai_rubric"}, {"id": "pw5_long", "type": "long_text", "label": "สรุปเช็กลิสต์ 3 ข้อก่อนขึ้นเวทีนำเสนอ Pitch Deck 3 นาที เพื่อให้งานราบรื่นและมั่นใจที่สุด", "placeholder": "1. ด้านไฟล์ (Embed Fonts/PDF)... 2. ด้านเวลา (ซ้อมจับเวลา)... 3. ด้านการพูด...", "required": true, "points": 1, "grading": "ai_rubric"}, {"id": "pw5_sec3", "type": "section_header", "label": "ตอนที่ 3 : สะท้อนคิดหลังปฏิบัติการ (Reflection & AAR)", "description": "เขียนสรุปทักษะโปรแกรมสำนักงานที่ทำได้สำเร็จในคาบนี้ (ด้านคุณลักษณะ A : 2 คะแนน)"}, {"id": "pw5_aar_proud", "type": "long_text", "label": "1. ทักษะใหม่ที่ทำสำเร็จและสามารถนำไปประยุกต์ใช้ในงานเรียนหรือชีวิตจริงได้คืออะไร?", "placeholder": "เล่าสิ่งที่ทำสำเร็จ ปุ่มลัดหรือเครื่องมือที่ชอบ และแนวทางนำไปใช้งานจริง...", "required": true, "points": 2, "grading": "ai_rubric"}, {"id": "pw5_aar_feel", "type": "choice_single", "label": "2. ความมั่นใจในการใช้งานเครื่องมือบทนี้", "options": ["มั่นใจมาก ทำเองได้คล่อง", "ทำได้ส่วนใหญ่ แต่อยากฝึกซ้ำเพิ่ม", "อยากให้ครูสาธิตซ้ำเพิ่มเติม"], "required": true, "points": 0}]'::jsonb, '[{"block_id": "pw5_table", "title": "วางโครงร่าง Pitch Deck สั้นกระชับคู่กับ Speaker Notes ครบ 2 สไลด์", "kpa_dim": "P", "max_score": 3, "grading_owner": "ai", "criteria_levels": {"excellent": "กรอกครบ 2 รายการ ถูกต้อง สอดคล้องกับการปฏิบัติจริง", "good": "กรอกครบ 2 รายการ แต่รายละเอียดบางช่องยังสั้น", "improve": "กรอกไม่ครบหรือคลาดเคลื่อนจากหลักการ"}}, {"block_id": "pw5_short", "title": "ระบุองค์ประกอบ Presenter View 2 อย่างถูกต้อง", "kpa_dim": "K", "max_score": 1, "grading_owner": "ai", "criteria_levels": {"excellent": "ตอบถูกต้องชัดเจน", "good": "ตอบใกล้เคียง", "improve": "ไม่ถูกต้อง"}}, {"block_id": "pw5_long", "title": "สรุปเช็กลิสต์เตรียมตัวนำเสนอ 3 ด้านครบถ้วนชัดเจน", "kpa_dim": "K", "max_score": 1, "grading_owner": "ai", "criteria_levels": {"excellent": "อธิบายขั้นตอนหรือเหตุผลชัดเจน", "good": "อธิบายได้พอเข้าใจ", "improve": "ขาดรายละเอียด"}}, {"block_id": "pw5_aar_proud", "title": "สะท้อนคิด AAR ท้ายคาบ", "kpa_dim": "A", "max_score": 2, "grading_owner": "ai", "criteria_levels": {"excellent": "สะท้อนความสำเร็จและแนวทางประยุกต์ชัดเจน", "good": "สะท้อนคิดตรงกิจกรรม", "improve": "สั้นเกินไป"}}]'::jsonb
) ON CONFLICT (id) DO UPDATE SET
  subject_code = EXCLUDED.subject_code,
  grade = EXCLUDED.grade,
  title = EXCLUDED.title,
  instructions = EXCLUDED.instructions,
  max_auto_score = EXCLUDED.max_auto_score,
  max_written_score = EXCLUDED.max_written_score,
  max_total_score = EXCLUDED.max_total_score,
  schema_json = EXCLUDED.schema_json,
  rubric_json = EXCLUDED.rubric_json,
  updated_at = now();

INSERT INTO public.lms_gradebook_configs (
  grade, subject_code, academic_year, term, weights_json, include_standalone_worksheets,
  school_name, subject_name, teacher_name
) VALUES (
  'ม.1', 'WORD', '2569', '1',
  '{"worksheets":30,"post_tests":10,"unit_tests":10,"midterm":20,"final":30}'::jsonb,
  true,
  'โรงเรียนแม่ต๋ำตาดควันวิทยาคม',
  'วิชาการใช้งานโปรแกรมประมวลผลคำ (Microsoft Word) (ม.1)',
  'นายนิรุด ไชยเกษม'
) ON CONFLICT (grade, subject_code, academic_year, term) DO UPDATE SET
  subject_name = EXCLUDED.subject_name,
  teacher_name = EXCLUDED.teacher_name,
  updated_at = now();

INSERT INTO public.lms_gradebook_configs (
  grade, subject_code, academic_year, term, weights_json, include_standalone_worksheets,
  school_name, subject_name, teacher_name
) VALUES (
  'ม.2', 'WORD', '2569', '1',
  '{"worksheets":30,"post_tests":10,"unit_tests":10,"midterm":20,"final":30}'::jsonb,
  true,
  'โรงเรียนแม่ต๋ำตาดควันวิทยาคม',
  'วิชาการใช้งานโปรแกรมประมวลผลคำ (Microsoft Word) (ม.2)',
  'นายนิรุด ไชยเกษม'
) ON CONFLICT (grade, subject_code, academic_year, term) DO UPDATE SET
  subject_name = EXCLUDED.subject_name,
  teacher_name = EXCLUDED.teacher_name,
  updated_at = now();

INSERT INTO public.lms_gradebook_configs (
  grade, subject_code, academic_year, term, weights_json, include_standalone_worksheets,
  school_name, subject_name, teacher_name
) VALUES (
  'ม.3', 'WORD', '2569', '1',
  '{"worksheets":30,"post_tests":10,"unit_tests":10,"midterm":20,"final":30}'::jsonb,
  true,
  'โรงเรียนแม่ต๋ำตาดควันวิทยาคม',
  'วิชาการใช้งานโปรแกรมประมวลผลคำ (Microsoft Word) (ม.3)',
  'นายนิรุด ไชยเกษม'
) ON CONFLICT (grade, subject_code, academic_year, term) DO UPDATE SET
  subject_name = EXCLUDED.subject_name,
  teacher_name = EXCLUDED.teacher_name,
  updated_at = now();

INSERT INTO public.lms_announcements (grade, subject_code, target_rooms, title, body_md, pinned, published)
SELECT 'ทุกระดับ', 'WORD', ARRAY['ทั้งหมด'],
  'ยินดีต้อนรับสู่รายวิชา วิชาการใช้งานโปรแกรมประมวลผลคำ (Microsoft Word)',
  'กดลงทะเบียนเรียนรายวิชานี้แล้วเริ่มเรียนตามลำดับด่าน:\n1. ทำแบบทดสอบก่อนเรียน (Pre-Test)\n2. ศึกษาหัวข้อย่อยและผ่านด่านทดสอบ 5 ข้อ (≥ 4/5)\n3. ทำใบงานไร้กระดาษส่งออนไลน์\n4. ทำแบบทดสอบหลังเรียน (Post-Test) รวมถึงแบบทดสอบท้ายหน่วย กลางภาค และปลายภาค',
  true, true
WHERE NOT EXISTS (SELECT 1 FROM public.lms_announcements WHERE title = 'ยินดีต้อนรับสู่รายวิชา วิชาการใช้งานโปรแกรมประมวลผลคำ (Microsoft Word)');

INSERT INTO public.lms_gradebook_configs (
  grade, subject_code, academic_year, term, weights_json, include_standalone_worksheets,
  school_name, subject_name, teacher_name
) VALUES (
  'ม.1', 'EXCEL', '2569', '1',
  '{"worksheets":30,"post_tests":10,"unit_tests":10,"midterm":20,"final":30}'::jsonb,
  true,
  'โรงเรียนแม่ต๋ำตาดควันวิทยาคม',
  'วิชาการใช้งานโปรแกรมตารางคำนวณ (Microsoft Excel) (ม.1)',
  'นายนิรุด ไชยเกษม'
) ON CONFLICT (grade, subject_code, academic_year, term) DO UPDATE SET
  subject_name = EXCLUDED.subject_name,
  teacher_name = EXCLUDED.teacher_name,
  updated_at = now();

INSERT INTO public.lms_gradebook_configs (
  grade, subject_code, academic_year, term, weights_json, include_standalone_worksheets,
  school_name, subject_name, teacher_name
) VALUES (
  'ม.2', 'EXCEL', '2569', '1',
  '{"worksheets":30,"post_tests":10,"unit_tests":10,"midterm":20,"final":30}'::jsonb,
  true,
  'โรงเรียนแม่ต๋ำตาดควันวิทยาคม',
  'วิชาการใช้งานโปรแกรมตารางคำนวณ (Microsoft Excel) (ม.2)',
  'นายนิรุด ไชยเกษม'
) ON CONFLICT (grade, subject_code, academic_year, term) DO UPDATE SET
  subject_name = EXCLUDED.subject_name,
  teacher_name = EXCLUDED.teacher_name,
  updated_at = now();

INSERT INTO public.lms_gradebook_configs (
  grade, subject_code, academic_year, term, weights_json, include_standalone_worksheets,
  school_name, subject_name, teacher_name
) VALUES (
  'ม.3', 'EXCEL', '2569', '1',
  '{"worksheets":30,"post_tests":10,"unit_tests":10,"midterm":20,"final":30}'::jsonb,
  true,
  'โรงเรียนแม่ต๋ำตาดควันวิทยาคม',
  'วิชาการใช้งานโปรแกรมตารางคำนวณ (Microsoft Excel) (ม.3)',
  'นายนิรุด ไชยเกษม'
) ON CONFLICT (grade, subject_code, academic_year, term) DO UPDATE SET
  subject_name = EXCLUDED.subject_name,
  teacher_name = EXCLUDED.teacher_name,
  updated_at = now();

INSERT INTO public.lms_announcements (grade, subject_code, target_rooms, title, body_md, pinned, published)
SELECT 'ทุกระดับ', 'EXCEL', ARRAY['ทั้งหมด'],
  'ยินดีต้อนรับสู่รายวิชา วิชาการใช้งานโปรแกรมตารางคำนวณ (Microsoft Excel)',
  'กดลงทะเบียนเรียนรายวิชานี้แล้วเริ่มเรียนตามลำดับด่าน:\n1. ทำแบบทดสอบก่อนเรียน (Pre-Test)\n2. ศึกษาหัวข้อย่อยและผ่านด่านทดสอบ 5 ข้อ (≥ 4/5)\n3. ทำใบงานไร้กระดาษส่งออนไลน์\n4. ทำแบบทดสอบหลังเรียน (Post-Test) รวมถึงแบบทดสอบท้ายหน่วย กลางภาค และปลายภาค',
  true, true
WHERE NOT EXISTS (SELECT 1 FROM public.lms_announcements WHERE title = 'ยินดีต้อนรับสู่รายวิชา วิชาการใช้งานโปรแกรมตารางคำนวณ (Microsoft Excel)');

INSERT INTO public.lms_gradebook_configs (
  grade, subject_code, academic_year, term, weights_json, include_standalone_worksheets,
  school_name, subject_name, teacher_name
) VALUES (
  'ม.1', 'PPT', '2569', '1',
  '{"worksheets":30,"post_tests":10,"unit_tests":10,"midterm":20,"final":30}'::jsonb,
  true,
  'โรงเรียนแม่ต๋ำตาดควันวิทยาคม',
  'วิชาการใช้งานโปรแกรมนำเสนอ (Microsoft PowerPoint) (ม.1)',
  'นายนิรุด ไชยเกษม'
) ON CONFLICT (grade, subject_code, academic_year, term) DO UPDATE SET
  subject_name = EXCLUDED.subject_name,
  teacher_name = EXCLUDED.teacher_name,
  updated_at = now();

INSERT INTO public.lms_gradebook_configs (
  grade, subject_code, academic_year, term, weights_json, include_standalone_worksheets,
  school_name, subject_name, teacher_name
) VALUES (
  'ม.2', 'PPT', '2569', '1',
  '{"worksheets":30,"post_tests":10,"unit_tests":10,"midterm":20,"final":30}'::jsonb,
  true,
  'โรงเรียนแม่ต๋ำตาดควันวิทยาคม',
  'วิชาการใช้งานโปรแกรมนำเสนอ (Microsoft PowerPoint) (ม.2)',
  'นายนิรุด ไชยเกษม'
) ON CONFLICT (grade, subject_code, academic_year, term) DO UPDATE SET
  subject_name = EXCLUDED.subject_name,
  teacher_name = EXCLUDED.teacher_name,
  updated_at = now();

INSERT INTO public.lms_gradebook_configs (
  grade, subject_code, academic_year, term, weights_json, include_standalone_worksheets,
  school_name, subject_name, teacher_name
) VALUES (
  'ม.3', 'PPT', '2569', '1',
  '{"worksheets":30,"post_tests":10,"unit_tests":10,"midterm":20,"final":30}'::jsonb,
  true,
  'โรงเรียนแม่ต๋ำตาดควันวิทยาคม',
  'วิชาการใช้งานโปรแกรมนำเสนอ (Microsoft PowerPoint) (ม.3)',
  'นายนิรุด ไชยเกษม'
) ON CONFLICT (grade, subject_code, academic_year, term) DO UPDATE SET
  subject_name = EXCLUDED.subject_name,
  teacher_name = EXCLUDED.teacher_name,
  updated_at = now();

INSERT INTO public.lms_announcements (grade, subject_code, target_rooms, title, body_md, pinned, published)
SELECT 'ทุกระดับ', 'PPT', ARRAY['ทั้งหมด'],
  'ยินดีต้อนรับสู่รายวิชา วิชาการใช้งานโปรแกรมนำเสนอ (Microsoft PowerPoint)',
  'กดลงทะเบียนเรียนรายวิชานี้แล้วเริ่มเรียนตามลำดับด่าน:\n1. ทำแบบทดสอบก่อนเรียน (Pre-Test)\n2. ศึกษาหัวข้อย่อยและผ่านด่านทดสอบ 5 ข้อ (≥ 4/5)\n3. ทำใบงานไร้กระดาษส่งออนไลน์\n4. ทำแบบทดสอบหลังเรียน (Post-Test) รวมถึงแบบทดสอบท้ายหน่วย กลางภาค และปลายภาค',
  true, true
WHERE NOT EXISTS (SELECT 1 FROM public.lms_announcements WHERE title = 'ยินดีต้อนรับสู่รายวิชา วิชาการใช้งานโปรแกรมนำเสนอ (Microsoft PowerPoint)');

COMMIT;
