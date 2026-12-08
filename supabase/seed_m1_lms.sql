-- =========================================================================
-- seed_m1_lms.sql — Curated M.1 Lessons (10), Sub-Topics (20),
-- 100 Brand-New Length-Balanced Checkpoint Quizzes, 10 Paperless Worksheets,
-- Default Hybrid Gradebook Config, and Welcome Stream Announcement
-- =========================================================================
BEGIN;

INSERT INTO public.lms_lessons (
  id, grade, unit_no, unit_title, lesson_no, title, indicators,
  summary_md, cover_image_url, resources_json, pre_exam_id, post_exam_id,
  published, published_rooms, require_worksheet_for_post
) VALUES (
  'M1_L01', 'ม.1', 1, 'หน่วยที่ 1 : ระบบทางเทคโนโลยีและการคิดเชิงนามธรรม', 1,
  'นักสืบเทคโนโลยีใกล้ตัว & ฝึกนิ้วซิ่งแป้นเหย้า (MS Word)', 'ว 4.1 ม.1/1, ว 4.2 ม.1/3', '### สรุปสาระสำคัญ (อ้างอิง อจท. น.1 หน้า 2–18 & สสวท. Project 14)
- **เทคโนโลยี** คือ สิ่งที่มนุษย์สร้างหรือพัฒนาขึ้นเพื่อช่วยแก้ปัญหาและสนองความต้องการ ทั้ง **Needs (สิ่งจำเป็นพื้นฐาน)** และ **Wants (ความต้องการเพื่อความสะดวกสบาย)**
- **ระบบทางเทคโนโลยี (Technological System)** ประกอบด้วย 3 ส่วนหลักคือ **ตัวป้อน (Input) → กระบวนการ (Process) → ผลผลิต (Output)** และอาจมี **ข้อมูลย้อนกลับ (Feedback)**
- **การพิมพ์สัมผัสแป้นเหย้า:** มือซ้ายวางบนแป้น **ฟ ห ก ด** มือขวาวางบนแป้น **่ า ส ว** ช่วยให้พิมพ์เอกสารใน MS Word ได้เร็วและแม่นยำโดยไม่ต้องก้มมองแป้น',
  'illustrations/m1-l01.svg', '[{"title": "สสวท. Project 14 — เทคโนโลยีรอบตัวและระบบทางเทคโนโลยี ม.1", "url": "https://proj14.ipst.ac.th/m1/m1-dt/", "provider": "สสวท. Project 14", "type": "video", "description": "วิดีโอสอนบทที่ 1–3 เรื่องความหมายของเทคโนโลยีและระบบ IPO"}, {"title": "เว็บฝึกพิมพ์สัมผัสภาษาไทย & มินิเกม 3 เกม (แม่ต๋ำตาดควันฯ)", "url": "https://kimman130gh.github.io/thai-typing-practice/", "provider": "Maetamwit Typing", "type": "practice", "description": "ฝึกวางนิ้วแป้นเหย้า ฟ ห ก ด – ่ า ส ว และทดสอบความเร็ว WPM บนเว็บของโรงเรียน"}, {"title": "คู่มือใช้งาน Microsoft Word พื้นฐานสำหรับนักเรียน", "url": "https://support.microsoft.com/th-th/word/", "provider": "Microsoft Support", "type": "article", "description": "วิธีจัดรูปแบบตัวอักษร ตั้งค่าหน้ากระดาษ และบันทึกไฟล์ .docx"}]'::jsonb,
  'M1_P01_PRE', 'M1_P01_POST',
  true, ARRAY['ทั้งหมด'], false
) ON CONFLICT (id) DO UPDATE SET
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
  'M1_L01_T1', 'M1_L01', 1, 'หัวข้อที่ 1 : เทคโนโลยีรอบตัว, Needs vs Wants และระบบ IPO',
  '#### 1. Needs กับ Wants ต่างกันอย่างไร?
- **Needs (ความจำเป็นพื้นฐาน):** ปัจจัยที่ขาดไม่ได้ต่อการดำรงชีวิต เช่น อาหาร น้ำดื่ม เสื้อผ้า ยารักษาโรค ที่อยู่อาศัย
- **Wants (ความต้องการเพิ่มเติม):** สิ่งที่ช่วยอำนวยความสะดวกหรือความพึงพอใจ เช่น สมาร์ตโฟนรุ่นใหม่ หูฟังไร้สาย เกมคอนโซล

#### 2. ระบบทางเทคโนโลยี (IPO + Feedback)
อุปกรณ์ทุกชนิดทำงานเป็นระบบ ตัวอย่าง **พัดลมไฟฟ้า**:
- **Input (ตัวป้อน):** พลังงานไฟฟ้าและการกดปุ่มเลือกระดับความแรง
- **Process (กระบวนการ):** มอเตอร์หมุนขับใบพัดให้เคลื่อนที่
- **Output (ผลผลิต):** กระแสลมเย็นที่พัดออกมา', 'illustrations/m1-l01.svg', '[{"title": "Project 14 — ระบบทางเทคโนโลยี ม.1", "url": "https://proj14.ipst.ac.th/m1/m1-dt/", "provider": "สสวท.", "type": "video", "description": "ดูตัวอย่างการแยกระบบ IPO ของอุปกรณ์ใกล้ตัว"}]'::jsonb,
  '[{"id": "q1", "question": "ข้อใดอธิบายความหมายของเทคโนโลยีได้ถูกต้องที่สุดตามหลักการออกแบบ?", "choices": ["สิ่งที่มนุษย์สร้างหรือพัฒนาขึ้นเพื่อแก้ปัญหาและอำนวยความสะดวก", "เครื่องใช้ไฟฟ้าทุกชนิดที่ต้องเสียบปลั๊กไฟจึงจะสามารถทำงานได้", "อุปกรณ์คอมพิวเตอร์และสมาร์ตโฟนที่เชื่อมต่อระบบอินเทอร์เน็ตได้", "สิ่งของที่มีอยู่เองตามธรรมชาติโดยที่มนุษย์ไม่ได้เข้าไปดัดแปลง"]}, {"id": "q2", "question": "ข้อใดจัดเป็นความจำเป็นพื้นฐาน (Needs) ของมนุษย์ทั้งหมด?", "choices": ["สมาร์ตโฟนรุ่นใหม่ นาฬิกาอัจฉริยะ และหูฟังตัดเสียงรบกวน", "น้ำดื่มสะอาด ยารักษาโรค และเครื่องนุ่งห่มสำหรับกันหนาว", "รองเท้าผ้าใบรุ่นสะสม กระเป๋าแบรนด์เนม และเครื่องเล่นเกม", "พัดลมไอน้ำราคาแพง เครื่องทำกาแฟสด และลำโพงบลูทูธพกพา"]}, {"id": "q3", "question": "ในระบบการทำงานของหม้อหุงข้าวไฟฟ้า ข้อใดคือส่วนกระบวนการ (Process)?", "choices": ["พลังงานไฟฟ้า น้ำสะอาด และข้าวสารที่ใส่ลงในหม้อหุงข้าว", "ข้าวสวยสุกร้อนพร้อมรับประทานและไอน้ำที่ลอยออกจากฝาหม้อ", "การเปลี่ยนพลังงานไฟฟ้าเป็นความร้อนเพื่อต้มน้ำและหุงข้าวให้สุก", "สัญญาณไฟเตือนเมื่อปุ่มกดดีดขึ้นเพื่อบอกว่าข้าวสุกเรียบร้อยแล้ว"]}, {"id": "q4", "question": "หากวิเคราะห์เครื่องปรับอากาศอัตโนมัติ ข้อมูลย้อนกลับ (Feedback) คือข้อใด?", "choices": ["การเสียบปลั๊กจ่ายพลังงานไฟฟ้าและกดปุ่มเปิดด้วยรีโมตคอนโทรล", "ลมเย็นที่เป่ากระจายออกมาทั่วห้องนอนเพื่อลดความร้อนในอากาศ", "เซนเซอร์วัดอุณหภูมิห้องส่งค่ากลับไปสั่งตัดการทำงานของคอมเพรสเซอร์", "โครงสร้างพลาสติกและแผ่นกรองฝุ่นที่ติดตั้งอยู่ด้านหน้าของตัวเครื่อง"]}, {"id": "q5", "question": "เหตุใดเทคโนโลยีจึงมีการเปลี่ยนแปลงและพัฒนาอย่างต่อเนื่องจากอดีตถึงปัจจุบัน?", "choices": ["เพราะมนุษย์มีปัญหาและความต้องการใหม่ๆ ที่ต้องการความสะดวกยิ่งขึ้น", "เพราะเทคโนโลยีรุ่นเก่าทุกชนิดไม่สามารถนำกลับมาซ่อมแซมใช้งานได้อีก", "เพราะกฎหมายบังคับให้ผู้ใช้ต้องเปลี่ยนอุปกรณ์ใหม่ทุกปีตามกำหนดเวลา", "เพราะทรัพยากรธรรมชาติในปัจจุบันมีราคาถูกลงกว่าในสมัยโบราณมาก"]}]'::jsonb, 4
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
  'M1_L01_T2', 'M1_L01', 2, 'หัวข้อที่ 2 : การพิมพ์สัมผัสแป้นเหย้าและการจัดเอกสารใน MS Word',
  '#### 1. ตำแหน่งวางนิ้วบนแป้นเหย้า (Home Row)
- **มือซ้าย (นิ้วก้อย → นิ้วชี้):** แป้น **ฟ – ห – ก – ด**
- **มือขวา (นิ้วชี้ → นิ้วก้อย):** แป้น **่ – า – ส – ว**
- **นิ้วหัวแม่มือทั้งสองข้าง:** วางพักบนปุ่ม **Spacebar (เคาะวรรค)**
- สังเกตปุ่มนูนเล็กๆ บนแป้น **ด (F)** และ **่ (J)** เพื่อให้วางนิ้วชี้ได้ถูกต้องโดยไม่ต้องก้มมอง

#### 2. การจัดทำและบันทึกเอกสารใน MS Word
- ตั้งชื่อไฟล์ให้สื่อความหมาย เช่น `M1_1_12345_Intro.docx`
- ใช้ปุ่ม **บันทึก (Ctrl + S)** เป็นระยะเพื่อป้องกันข้อมูลสูญหาย', 'illustrations/m1-l01.svg', '[{"title": "ฝึกพิมพ์สัมผัสออนไลน์ (TypingClub)", "url": "https://www.typingclub.com", "provider": "TypingClub", "type": "practice", "description": "ฝึกวางนิ้วบนแป้นเหย้าและทดสอบความแม่นยำ"}]'::jsonb,
  '[{"id": "q1", "question": "ตำแหน่งแป้นเหย้าภาษาไทยสำหรับนิ้วมือซ้าย (ก้อย นาง กลาง ชี้) คือชุดใด?", "choices": ["แป้น ฟ ห ก ด โดยให้นิ้วชี้ซ้ายวางอยู่ที่แป้น ด ซึ่งมีปุ่มนูน", "แป้น ่ า ส ว โดยให้นิ้วชี้ซ้ายวางอยู่ที่แป้น ว ทางด้านขวามือ", "แป้น ผ ป แ อ โดยให้นิ้วชี้ซ้ายวางอยู่ที่แป้น อ แถวล่างสุด", "แป้น ๆ ไ ำ พ โดยให้นิ้วชี้ซ้ายวางอยู่ที่แป้น พ แถวบนสุด"]}, {"id": "q2", "question": "ตำแหน่งแป้นเหย้าภาษาไทยสำหรับนิ้วมือขวา (ชี้ กลาง นาง ก้อย) คือชุดใด?", "choices": ["แป้น ฟ ห ก ด ซึ่งวางเรียงต่อกันอยู่ทางฝั่งซ้ายของแป้นพิมพ์", "แป้น ่ า ส ว โดยให้นิ้วชี้ขวาวางอยู่ที่แป้น ่ ซึ่งมีปุ่มนูน", "แป้น ะ ั ี ร โดยให้นิ้วชี้ขวาวางอยู่ที่แป้น ร ในแถวด้านบน", "แป้น ิ ื ท ม โดยให้นิ้วชี้ขวาวางอยู่ที่แป้น ิ ในแถวด้านล่าง"]}, {"id": "q3", "question": "ปุ่มนูนขนาดเล็กบนแป้น ด (F) และแป้น ่ (J) มีประโยชน์หลักเพื่อสิ่งใด?", "choices": ["ช่วยตกแต่งแป้นพิมพ์ให้มีความสวยงามและแยกสีระหว่างแป้นภาษาไทย", "ช่วยให้ผู้พิมพ์ใช้นิ้วชี้สัมผัสหาตำแหน่งแป้นเหย้าได้โดยไม่ต้องก้มมอง", "ช่วยให้กดเปลี่ยนภาษาไทยและภาษาอังกฤษสลับกันได้รวดเร็วมากขึ้น", "ช่วยป้องกันไม่ให้ตัวอักษรบนแป้นพิมพ์ทั้งสองปุ่มหลุดลอกเมื่อใช้งาน"]}, {"id": "q4", "question": "นิ้วใดที่เหมาะสมที่สุดสำหรับการกดปุ่ม Spacebar เพื่อเว้นวรรคข้อความ?", "choices": ["ใช้นิ้วก้อยข้างขวาเอื้อมลงมากดด้านข้างของปุ่มเว้นวรรคทุกครั้ง", "ใช้นิ้วชี้ข้างซ้ายสลับกับนิ้วกลางกดตรงกลางของปุ่มเว้นวรรคเสมอ", "ใช้นิ้วหัวแม่มือวางพักไว้บนปุ่มเว้นวรรคแล้วกดเมื่อต้องการเว้นช่องว่าง", "ใช้นิ้วนางข้างซ้ายเลื่อนลงจากแป้นเหย้ามากดปุ่มเว้นวรรคเป็นประจำ"]}, {"id": "q5", "question": "คีย์ลัดใดใน Microsoft Word ที่ใช้สำหรับบันทึกงานลงเครื่องได้รวดเร็วที่สุด?", "choices": ["กดปุ่ม Ctrl + S เพื่อบันทึกความเปลี่ยนแปลงของเอกสารลงในไฟล์เดิม", "กดปุ่ม Ctrl + P เพื่อเปิดหน้าต่างตั้งค่าเครื่องพิมพ์ออกทางกระดาษ", "กดปุ่ม Ctrl + X เพื่อตัดข้อความที่เลือกไว้ไปเก็บในคลิปบอร์ดชั่วคราว", "กดปุ่ม Ctrl + Z เพื่อยกเลิกคำสั่งล่าสุดที่เพิ่งพิมพ์ผิดพลาดไปเมื่อครู่"]}]'::jsonb, 4
) ON CONFLICT (id) DO UPDATE SET
  title = EXCLUDED.title,
  content_md = EXCLUDED.content_md,
  image_url = EXCLUDED.image_url,
  resources_json = EXCLUDED.resources_json,
  quiz_questions_json = EXCLUDED.quiz_questions_json,
  pass_score = EXCLUDED.pass_score,
  updated_at = now();

INSERT INTO public.lms_worksheets (
  id, grade, lesson_id, title, instructions, published, published_rooms,
  max_auto_score, max_written_score, max_total_score, schema_json, rubric_json
) VALUES (
  'M1_W01', 'ม.1', 'M1_L01', 'ใบงานที่ 1 : นักสืบเทคโนโลยีใกล้ตัว & ฝึกนิ้วซิ่งแป้นเหย้า (MS Word)', 'ปฏิบัติการจริงตามกิจกรรม Active Learning 2 กิจกรรมหลัก แล้วพิมพ์คำตอบและเลือกตัวเลือกลงในใบงานออนไลน์ให้ครบถ้วน (K=4, P=4, A=2 รวม 10 คะแนน)',
  true, ARRAY['ทั้งหมด'],
  3, 7, 10,
  '[{"id": "w1_sec1", "type": "section_header", "label": "ตอนที่ 1 : กิจกรรมนักสืบเทคโนโลยีรอบตัว (Tech Detective)", "description": "สำรวจของใช้จริงใกล้ตัว 2 ชิ้น (ในกระเป๋าหรือห้องเรียน) แล้วเติมข้อมูลลงตาราง"}, {"id": "w1_tech_table", "type": "table_fill", "label": "ตารางวิเคราะห์เทคโนโลยีใกล้ตัว 2 ชิ้น (Input → Process → Output)", "required": true, "points": 3, "grading": "ai_rubric", "columns": [{"key": "item", "label": "ชื่อสิ่งของ / อุปกรณ์", "placeholder": "เช่น ปากกาลูกลื่น / พัดลม"}, {"key": "problem", "label": "ช่วยแก้ปัญหาอะไรในชีวิต?", "placeholder": "อธิบายปัญหาที่ช่วยแก้"}, {"key": "ipo", "label": "ระบบทำงาน (Input → Process → Output)", "placeholder": "เข้า:... → ทำ:... → ผล:..."}], "presetRows": [{"item": "", "problem": "", "ipo": ""}, {"item": "", "problem": "", "ipo": ""}]}, {"id": "w1_sec2", "type": "section_header", "label": "ตอนที่ 2 : ฝึกนิ้วซิ่งแป้นเหย้า (MS Word) & เกร็ดเสริม อจท. หน้า 6", "description": "ฝึกวางนิ้ว ฟ ห ก ด | ่ า ส ว แล้วพิมพ์แนะนำตัว 3 บรรทัด จากนั้นตอบคำถามให้ครบ"}, {"id": "w1_word_file", "type": "short_text", "label": "ชื่อไฟล์การ์ดแนะนำตัวที่ฉันบันทึกใน MS Word", "placeholder": "เช่น M1_1_12345_Intro.docx", "required": true, "points": 1, "grading": "ai_rubric"}, {"id": "w1_home_row_q", "type": "choice_single", "label": "แป้นเหย้ามือซ้ายและมือขวาที่ถูกต้องคือข้อใด?", "options": ["มือซ้าย ฟ ห ก ด | มือขวา ่ า ส ว", "มือซ้าย ผ ป แ อ | มือขวา ิ ื ท ม", "มือซ้าย ๆ ไ ำ พ | มือขวา ะ ั ี ร"], "required": true, "points": 2, "grading": "auto"}, {"id": "w1_needs_def_q", "type": "choice_single", "label": "ตามเกร็ดเสริม อจท. หน้า 6 ข้อใดคือความหมายของ Needs?", "options": ["สิ่งจำเป็นพื้นฐานต่อการดำรงชีวิต เช่น อาหาร น้ำดื่ม เสื้อผ้า", "สิ่งของที่ซื้อเพื่อความหรูหราและความสะดวกสบายเพิ่มเติม"], "required": true, "points": 1, "grading": "auto"}, {"id": "w1_needs_reason", "type": "long_text", "label": "ระบุว่าของใช้ทั้ง 2 ชิ้นที่สำรวจในตอนที่ 1 เป็น Needs หรือ Wants พร้อมอธิบายเหตุผล", "placeholder": "ชิ้นที่ 1 เป็น ... เพราะ ... / ชิ้นที่ 2 เป็น ... เพราะ ...", "required": true, "points": 1, "grading": "ai_rubric"}, {"id": "w1_sec3", "type": "section_header", "label": "ตอนที่ 3 : สะท้อนคิดหลังปฏิบัติการ (Reflection & AAR)", "description": "เขียนสรุปสิ่งที่ได้เรียนรู้และความรู้สึกหลังปฏิบัติกิจกรรม (ประเมินด้านคุณลักษณะ A : 2 คะแนน)"}, {"id": "w1_aar_proud", "type": "long_text", "label": "1. สิ่งที่ฉันทำสำเร็จและภูมิใจที่สุดในคาบนี้คืออะไร?", "placeholder": "เล่าสิ่งที่ทำสำเร็จ ปัญหาที่แก้ได้ หรือทักษะใหม่ที่ได้เรียนรู้ในคาบนี้...", "required": true, "points": 2, "grading": "ai_rubric"}, {"id": "w1_aar_feel", "type": "choice_single", "label": "2. ความรู้สึกหลังทำกิจกรรมในคาบนี้", "options": ["สนุกและทำได้จริง", "พอใช้ เข้าใจส่วนใหญ่", "อยากให้ครูช่วยอธิบายเพิ่มเติม"], "required": true, "points": 0}]'::jsonb, '[{"block_id": "w1_tech_table", "title": "วิเคราะห์ของใช้ 2 ชิ้นและระบบ IPO", "kpa_dim": "P", "max_score": 3, "grading_owner": "ai", "criteria_levels": {"excellent": "ระบุครบ 2 ชิ้น เชื่อมโยงปัญหาและแยก Input-Process-Output ถูกต้องชัดเจน", "good": "ระบุครบ 2 ชิ้น แต่ส่วน IPO ยังขาดรายละเอียดเล็กน้อย", "improve": "ระบุไม่ครบ 2 ชิ้น หรือแยก IPO ไม่สอดคล้อง"}}, {"block_id": "w1_word_file", "title": "บันทึกชิ้นงาน MS Word แป้นเหย้า", "kpa_dim": "P", "max_score": 1, "grading_owner": "ai", "criteria_levels": {"excellent": "ตั้งชื่อไฟล์ชัดเจนสอดคล้องกับงาน", "good": "ระบุชื่อไฟล์ครบ", "improve": "ไม่ระบุชื่อไฟล์"}}, {"block_id": "w1_needs_reason", "title": "แยก Needs vs Wants พร้อมเหตุผล", "kpa_dim": "K", "max_score": 1, "grading_owner": "ai", "criteria_levels": {"excellent": "จำแนก Needs/Wants ได้ถูกต้องพร้อมเหตุผลสมเหตุสมผล", "good": "จำแนกได้แต่เหตุผลสั้น", "improve": "จำแนกผิดหรือไม่ให้เหตุผล"}}, {"block_id": "w1_aar_proud", "title": "สะท้อนคิด AAR ท้ายคาบ", "kpa_dim": "A", "max_score": 2, "grading_owner": "ai", "criteria_levels": {"excellent": "สะท้อนความสำเร็จและบทเรียนที่ได้ชัดเจนจริงใจ", "good": "เขียนสะท้อนคิดได้ตรงประเด็น", "improve": "เขียนสั้นมากหรือไม่ตรงกิจกรรม"}}]'::jsonb
) ON CONFLICT (id) DO UPDATE SET
  title = EXCLUDED.title,
  instructions = EXCLUDED.instructions,
  max_auto_score = EXCLUDED.max_auto_score,
  max_written_score = EXCLUDED.max_written_score,
  max_total_score = EXCLUDED.max_total_score,
  schema_json = EXCLUDED.schema_json,
  rubric_json = EXCLUDED.rubric_json,
  updated_at = now();

INSERT INTO public.lms_lessons (
  id, grade, unit_no, unit_title, lesson_no, title, indicators,
  summary_md, cover_image_url, resources_json, pre_exam_id, post_exam_id,
  published, published_rooms, require_worksheet_for_post
) VALUES (
  'M1_L02', 'ม.1', 1, 'หน่วยที่ 1 : ระบบทางเทคโนโลยีและการคิดเชิงนามธรรม', 2,
  'นักคิดเชิงนามธรรม & ผังงานหุ่นยนต์เดินตามคำสั่ง (Flowchart)', 'ว 4.2 ม.1/1, ว 4.1 ม.1/1', '### สรุปสาระสำคัญ (อ้างอิง อจท. วิทยาการคำนวณ ม.1 น.1 หน้า 2–25 & สสวท. Project 14)
- **แนวคิดเชิงนามธรรม (Abstraction):** การคัดแยกเฉพาะองค์ประกอบสำคัญที่จำเป็นต่อการแก้ปัญหา และตัดรายละเอียดที่ไม่จำเป็นออก
- **อัลกอริทึม (Algorithm):** ลำดับขั้นตอนการแก้ปัญหาที่ชัดเจน ทำตามแล้วได้ผลลัพธ์ถูกต้อง
- **ผังงาน (Flowchart) 4 สัญลักษณ์พื้นฐาน:** วงรี (เริ่ม/จบ), สี่เหลี่ยมผืนผ้า (ปฏิบัติงาน), ข้าวหลามตัด (ตัดสินใจ จริง/เท็จ), ลูกศร (ทิศทางการทำงาน)',
  'illustrations/m1-l02.svg', '[{"title": "สสวท. Project 14 — แนวคิดเชิงนามธรรมและผังงาน ม.1", "url": "https://proj14.ipst.ac.th/m1/m1-cs/", "provider": "สสวท. Project 14", "type": "video", "description": "บทที่ 1 แนวคิดเชิงนามธรรม และบทที่ 2 การแก้ปัญหาด้วยผังงาน"}, {"title": "Draw.io (diagrams.net) — เครื่องมือวาดผังงานฟรีบนเว็บ", "url": "https://app.diagrams.net", "provider": "diagrams.net", "type": "practice", "description": "ฝึกวางสัญลักษณ์ Flowchart วงรี สี่เหลี่ยม ข้าวหลามตัด ออนไลน์"}]'::jsonb,
  'M1_P02_PRE', 'M1_P02_POST',
  false, ARRAY['ทั้งหมด'], false
) ON CONFLICT (id) DO UPDATE SET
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
  'M1_L02_T1', 'M1_L02', 1, 'หัวข้อที่ 1 : แนวคิดเชิงนามธรรม (Abstraction) และอัลกอริทึม',
  '#### แนวคิดเชิงนามธรรม (Abstraction)
เมื่อต้องบอกทางให้เพื่อนเดินไปหยิบของบนโต๊ะครู:
- **สิ่งที่ต้องเก็บไว้ (สำคัญ):** ทิศทาง (เดินตรง, เลี้ยวซ้าย/ขวา) และจำนวนก้าว
- **สิ่งที่ตัดทิ้ง (ไม่จำเป็น):** สีเสื้อของเพื่อน เสียงนกร้องนอกหน้าต่าง ยี่ห้อรองเท้า

#### อัลกอริทึม (Algorithm)
คือการเรียงลำดับคำสั่งทีละขั้นอย่างชัดเจน เช่น 1. เดินตรง 3 ก้าว → 2. เลี้ยวขวา → 3. เดินตรง 2 ก้าว → 4. หยิบดินสอ', 'illustrations/m1-l02.svg', '[{"title": "Project 14 — แนวคิดเชิงนามธรรม ม.1", "url": "https://proj14.ipst.ac.th/m1/m1-cs/", "provider": "สสวท.", "type": "video", "description": "ตัวอย่างการคัดกรองข้อมูลสำคัญออกจากรายละเอียดปลีกย่อย"}]'::jsonb,
  '[{"id": "q1", "question": "ข้อใดอธิบายความหมายของแนวคิดเชิงนามธรรม (Abstraction) ได้ตรงที่สุด?", "choices": ["การคัดเลือกเฉพาะข้อมูลสำคัญที่จำเป็นต่อการแก้ปัญหาและตัดส่วนเกินออก", "การจดบันทึกรายละเอียดทุกอย่างที่มองเห็นรอบตัวโดยไม่ตัดสิ่งใดทิ้งเลย", "การนำเครื่องคอมพิวเตอร์มาคำนวณตัวเลขหลายหลักแทนการคิดด้วยกระดาษ", "การแบ่งกลุ่มเพื่อนหลายคนให้ช่วยกันทำงานเดียวกันพร้อมกันในเวลาเดียว"]}, {"id": "q2", "question": "หากต้องการวาดแผนที่เดินจากห้องเรียนไปโรงอาหาร ข้อมูลใดควรตัดทิ้ง?", "choices": ["ตำแหน่งประตูทางออก บันไดลงอาคาร และทางเลี้ยวไปยังโรงอาหาร", "ระยะทางคร่าวๆ และชื่ออาคารเรียนหลักที่ต้องเดินผ่านระหว่างทาง", "สีกระเป๋าของนักเรียนที่เดินสวนมาและเมนูอาหารที่ขายในวันนั้น", "ทิศทางการเลี้ยวซ้ายหรือเลี้ยวขวาตรงทางแยกบริเวณสนามโรงเรียน"]}, {"id": "q3", "question": "โจทย์แบ่งเค้ก 1 ก้อนให้เพื่อน 4 คนเท่าๆ กัน จุดสำคัญแรกที่ต้องพิจารณาก่อนคือข้อใด?", "choices": ["รูปทรงและขนาดของเค้กเพื่อวางแผนแนวตัดแบ่งให้ได้ 4 ชิ้นเท่ากัน", "ชื่อร้านเบเกอรี่ที่ซื้อเค้กและสีของกล่องกระดาษที่ใส่ขนมเค้กมา", "วันเดือนปีเกิดของเพื่อนแต่ละคนที่มานั่งรอรับประทานเค้กด้วยกัน", "ราคาของเทียนวันเกิดและสีของริบบิ้นที่ผูกอยู่ด้านบนกล่องขนมเค้ก"]}, {"id": "q4", "question": "คำว่า อัลกอริทึม (Algorithm) มีความหมายตรงกับข้อใดมากที่สุด?", "choices": ["โปรแกรมสำเร็จรูปสำหรับตกแต่งภาพถ่ายและตัดต่อวิดีโอในคอมพิวเตอร์", "ลำดับขั้นตอนการแก้ปัญหาที่ชัดเจนเป็นระบบและนำไปปฏิบัติตามได้จริง", "อุปกรณ์อิเล็กทรอนิกส์ที่ทำหน้าที่เก็บข้อมูลสำรองไว้ภายในเครื่องแม่ข่าย", "ตารางสรุปคะแนนสอบของนักเรียนทั้งระดับชั้นที่จัดเรียงตามเลขประจำตัว"]}, {"id": "q5", "question": "ลักษณะของคำสั่งอัลกอริทึมที่ดีสำหรับสั่งหุ่นยนต์เดินควรเป็นอย่างไร?", "choices": ["เขียนสั้นๆ กว้างๆ ว่าให้เดินไปเรื่อยๆ จนกว่าจะถึงโต๊ะครูเอง", "ใช้คำสั่งที่ชัดเจนระบุทิศทางและจำนวนก้าวทีละขั้นไม่กำกวม", "เขียนสลับลำดับขั้นตอนก่อนหลังได้ตามใจโดยไม่ต้องเรียงลำดับ", "ใส่รายละเอียดสีโต๊ะและเสียงคุยในห้องเพื่อให้คำสั่งยาวขึ้น"]}]'::jsonb, 4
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
  'M1_L02_T2', 'M1_L02', 2, 'หัวข้อที่ 2 : สัญลักษณ์ผังงาน (Flowchart) 4 รูปทรงพื้นฐาน',
  '#### 4 สัญลักษณ์ผังงานมาตรฐาน (อจท. หน้า 13–14)
1. **วงรี (Terminator):** จุดเริ่มต้น (Start) และจุดสิ้นสุด (End) — ทุกผังงานต้องมี!
2. **สี่เหลี่ยมผืนผ้า (Process):** ขั้นตอนการปฏิบัติงานหรือการคำนวณ เช่น `ต้มน้ำให้เดือด`, `เดินตรง 3 ก้าว`
3. **สี่เหลี่ยมข้าวหลามตัด (Decision):** จุดตัดสินใจเงื่อนไข มีทางแยก **จริง (Yes)** และ **เท็จ (No)**
4. **ลูกศร (Flowline):** ชี้ทิศทางการไหลของงานจากบนลงล่างหรือซ้ายไปขวา', 'illustrations/m1-l02.svg', '[{"title": "วาดผังงานออนไลน์ฟรี (diagrams.net)", "url": "https://app.diagrams.net", "provider": "diagrams.net", "type": "practice", "description": "ทดลองต่อสัญลักษณ์ผังงาน 4 แบบด้วยตนเอง"}]'::jsonb,
  '[{"id": "q1", "question": "สัญลักษณ์รูปวงรี (Terminator) ในผังงานทำหน้าที่ใด?", "choices": ["ระบุจุดเริ่มต้นและจุดสิ้นสุดของการทำงานในผังงานทั้งหมด", "ระบุขั้นตอนการคำนวณตัวเลขหรือการปฏิบัติงานทั่วไปในระบบ", "ระบุเงื่อนไขตรวจสอบคำตอบว่าเป็นจริงหรือเป็นเท็จเพื่อแยกทาง", "ระบุทิศทางการเชื่อมโยงจากขั้นตอนก่อนหน้าไปยังขั้นตอนถัดไป"]}, {"id": "q2", "question": "หากต้องการเขียนขั้นตอน ''ใส่น้ำลงหม้อแล้วเปิดเตา'' ควรใช้สัญลักษณ์ใด?", "choices": ["รูปวงรีเพื่อแสดงจุดเริ่มต้นของการประกอบอาหารในห้องครัว", "รูปสี่เหลี่ยมผืนผ้าเพื่อแสดงขั้นตอนการปฏิบัติงาน (Process)", "รูปสี่เหลี่ยมข้าวหลามตัดเพื่อแสดงการตรวจสอบเงื่อนไขจริงเท็จ", "รูปลูกศรเพียงอย่างเดียวโดยไม่ต้องใส่กรอบข้อความรอบขั้นตอน"]}, {"id": "q3", "question": "สัญลักษณ์รูปสี่เหลี่ยมข้าวหลามตัด (Decision) มีลักษณะเด่นอย่างไร?", "choices": ["มีเส้นทางออกเพียงเส้นเดียวเพื่อวิ่งตรงไปยังจุดสิ้นสุดของผังงาน", "ใช้เขียนข้อความคำสั่งยาวๆ สำหรับอธิบายหัวเรื่องของผังงานนั้น", "ใช้ตั้งคำถามตรวจสอบเงื่อนไขและแยกเส้นทางออกเป็น จริง หรือ เท็จ", "ใช้แทนการเชื่อมต่อหน้ากระดาษเมื่อผังงานยาวเกินหนึ่งหน้ากระดาษ"]}, {"id": "q4", "question": "เส้นลูกศร (Flowline) ในผังงานมีความสำคัญอย่างไร?", "choices": ["ช่วยตกแต่งกรอบสี่เหลี่ยมให้มีสีสันสวยงามน่าอ่านมากยิ่งขึ้น", "ช่วยแสดงลำดับและทิศทางการไหลของขั้นตอนการทำงานให้ชัดเจน", "ช่วยเก็บตัวแปรคะแนนและผลลัพธ์สุดท้ายหลังจบการทำงานทั้งหมด", "ช่วยลบขั้นตอนที่ไม่จำเป็นออกจากแผนภาพผังงานได้โดยอัตโนมัติ"]}, {"id": "q5", "question": "ข้อใดเรียงลำดับองค์ประกอบผังงานขั้นตอนต้มไข่ได้ถูกต้องที่สุด?", "choices": ["สี่เหลี่ยมผืนผ้า (ต้มไข่) → วงรี (เริ่มต้น) → วงรี (จบการทำงาน)", "วงรี (เริ่มต้น) → สี่เหลี่ยมผืนผ้า (ต้มไข่ในน้ำเดือด) → วงรี (จบ)", "ข้าวหลามตัด (เริ่มต้น) → ลูกศร → ข้าวหลามตัด (จบการทำงาน)", "วงรี (ต้มไข่ในน้ำเดือด) → ข้าวหลามตัด (เริ่มต้น) → สี่เหลี่ยม (จบ)"]}]'::jsonb, 4
) ON CONFLICT (id) DO UPDATE SET
  title = EXCLUDED.title,
  content_md = EXCLUDED.content_md,
  image_url = EXCLUDED.image_url,
  resources_json = EXCLUDED.resources_json,
  quiz_questions_json = EXCLUDED.quiz_questions_json,
  pass_score = EXCLUDED.pass_score,
  updated_at = now();

INSERT INTO public.lms_worksheets (
  id, grade, lesson_id, title, instructions, published, published_rooms,
  max_auto_score, max_written_score, max_total_score, schema_json, rubric_json
) VALUES (
  'M1_W02', 'ม.1', 'M1_L02', 'ใบงานที่ 2 : นักคิดเชิงนามธรรม & ผังงานหุ่นยนต์เดินตามคำสั่ง (Flowchart)', 'ปฏิบัติการ Unplugged Game เพื่อนรักหุ่นยนต์ และวิเคราะห์สัญลักษณ์ผังงาน 4 รูปทรงลงในแบบฟอร์มออนไลน์ให้ครบถ้วน',
  false, ARRAY['ทั้งหมด'],
  4, 6, 10,
  '[{"id": "w2_sec1", "type": "section_header", "label": "ตอนที่ 1 : กิจกรรมเพื่อนรักหุ่นยนต์ & นักสืบนามธรรม", "description": "คัดกรองรายละเอียดไม่จำเป็นออก แล้วเขียนคำสั่งหุ่นยนต์ทีละขั้น"}, {"id": "w2_robot_table", "type": "table_fill", "label": "ตารางคัดกรองข้อมูลและเขียนอัลกอริทึมพาเพื่อนเดินไปหยิบของบนโต๊ะครู", "required": true, "points": 2, "grading": "ai_rubric", "columns": [{"key": "task", "label": "โจทย์ภารกิจ", "readOnly": true}, {"key": "ignore", "label": "รายละเอียดไม่จำเป็นที่ตัดทิ้ง", "placeholder": "เช่น สีเสื้อเพื่อน, เสียงคุย"}, {"key": "algo", "label": "คำสั่งหุ่นยนต์ทีละขั้น (Algorithm)", "placeholder": "1. ... 2. ... 3. ..."}], "presetRows": [{"task": "พาเพื่อนเดินไปหยิบของบนโต๊ะครู", "ignore": "สีเสื้อเพื่อน, เสียงคุยในห้อง", "algo": ""}]}, {"id": "w2_sec2", "type": "section_header", "label": "ตอนที่ 2 : สัญลักษณ์ผังงาน 4 รูปทรงพื้นฐาน (อจท. หน้า 13–14)", "description": "ตรวจสอบความเข้าใจความหมายสัญลักษณ์ผังงานและโจทย์แบ่งขนมเค้ก"}, {"id": "w2_oval_q", "type": "choice_single", "label": "สัญลักษณ์ วงรี (Oval) ในผังงานหมายถึงข้อใด?", "options": ["จุดเริ่มต้น / จุดสิ้นสุด", "คำสั่งปฏิบัติงาน", "ชี้ทิศทางการทำงาน"], "required": true, "points": 2, "grading": "auto"}, {"id": "w2_rect_q", "type": "choice_single", "label": "สัญลักษณ์ สี่เหลี่ยมผืนผ้า (Process) ในผังงานหมายถึงข้อใด?", "options": ["จุดเริ่มต้น / จุดสิ้นสุด", "คำสั่งปฏิบัติงาน", "จุดตัดสินใจ จริง/เท็จ"], "required": true, "points": 2, "grading": "auto"}, {"id": "w2_word_example", "type": "short_text", "label": "ยกตัวอย่างข้อความที่จะใส่ในกล่อง สี่เหลี่ยมผืนผ้า (Process) ในผังงานของคุณใน MS Word", "placeholder": "เช่น เดินตรงไปข้างหน้า 3 ก้าว / ต้มน้ำให้เดือด", "required": true, "points": 1, "grading": "ai_rubric"}, {"id": "w2_cake_abs", "type": "long_text", "label": "เกร็ดเสริม อจท. : ถ้าเจอโจทย์ ''แบ่งขนมเค้กให้เพื่อน 4 คนเท่าๆ กัน'' นักเรียนจะเลือกจุดสำคัญใดก่อน?", "placeholder": "ระบุข้อมูลสำคัญที่ต้องรู้ก่อนแบ่งเค้ก...", "required": true, "points": 1, "grading": "ai_rubric"}, {"id": "w2_sec3", "type": "section_header", "label": "ตอนที่ 3 : สะท้อนคิดหลังปฏิบัติการ (Reflection & AAR)", "description": "เขียนสรุปสิ่งที่ได้เรียนรู้และความรู้สึกหลังปฏิบัติกิจกรรม (ประเมินด้านคุณลักษณะ A : 2 คะแนน)"}, {"id": "w2_aar_proud", "type": "long_text", "label": "1. สิ่งที่ฉันทำสำเร็จและภูมิใจที่สุดในคาบนี้คืออะไร?", "placeholder": "เล่าสิ่งที่ทำสำเร็จ ปัญหาที่แก้ได้ หรือทักษะใหม่ที่ได้เรียนรู้ในคาบนี้...", "required": true, "points": 2, "grading": "ai_rubric"}, {"id": "w2_aar_feel", "type": "choice_single", "label": "2. ความรู้สึกหลังทำกิจกรรมในคาบนี้", "options": ["สนุกและทำได้จริง", "พอใช้ เข้าใจส่วนใหญ่", "อยากให้ครูช่วยอธิบายเพิ่มเติม"], "required": true, "points": 0}]'::jsonb, '[{"block_id": "w2_robot_table", "title": "เขียนอัลกอริทึมหุ่นยนต์ทีละขั้น", "kpa_dim": "P", "max_score": 2, "grading_owner": "ai", "criteria_levels": {"excellent": "ลำดับคำสั่งชัดเจน >= 3 ขั้น ระบุทิศทาง/จำนวนก้าว", "good": "เขียนขั้นตอนได้แต่ยังไม่ระบุรายละเอียดครบ", "improve": "เขียนไม่เป็นลำดับขั้น"}}, {"block_id": "w2_word_example", "title": "ตัวอย่างข้อความในกล่อง Process", "kpa_dim": "P", "max_score": 1, "grading_owner": "ai", "criteria_levels": {"excellent": "เป็นคำสั่งกริยาปฏิบัติงานชัดเจน", "good": "สื่อความหมายการกระทำได้", "improve": "ไม่ตรงกับ Process"}}, {"block_id": "w2_cake_abs", "title": "คัดกรองจุดสำคัญโจทย์แบ่งเค้ก", "kpa_dim": "K", "max_score": 1, "grading_owner": "ai", "criteria_levels": {"excellent": "ระบุขนาด/รูปทรง/จำนวนคนได้อย่างถูกต้อง", "good": "ระบุประเด็นสำคัญได้บางส่วน", "improve": "เลือกเฉพาะสิ่งไม่จำเป็น"}}, {"block_id": "w2_aar_proud", "title": "สะท้อนคิด AAR ท้ายคาบ", "kpa_dim": "A", "max_score": 2, "grading_owner": "ai", "criteria_levels": {"excellent": "สะท้อนสิ่งที่ทำสำเร็จและแนวคิดที่ได้ชัดเจน", "good": "สะท้อนคิดตรงกิจกรรม", "improve": "เขียนสั้นหรือไม่เกี่ยวข้อง"}}]'::jsonb
) ON CONFLICT (id) DO UPDATE SET
  title = EXCLUDED.title,
  instructions = EXCLUDED.instructions,
  max_auto_score = EXCLUDED.max_auto_score,
  max_written_score = EXCLUDED.max_written_score,
  max_total_score = EXCLUDED.max_total_score,
  schema_json = EXCLUDED.schema_json,
  rubric_json = EXCLUDED.rubric_json,
  updated_at = now();

INSERT INTO public.lms_lessons (
  id, grade, unit_no, unit_title, lesson_no, title, indicators,
  summary_md, cover_image_url, resources_json, pre_exam_id, post_exam_id,
  published, published_rooms, require_worksheet_for_post
) VALUES (
  'M1_L03', 'ม.1', 2, 'หน่วยที่ 2 : การเขียนโปรแกรมแบบวนซ้ำ และคู่หู AI', 3,
  'ผจญภัยเขาวงกต Code.org (ลำดับคำสั่งและการวนซ้ำ Loops)', 'ว 4.2 ม.1/2, ว 4.2 ม.1/1', '### สรุปสาระสำคัญ (อ้างอิง อจท. วิทยาการคำนวณ น.2 หน้า 26–43 & Code.org)
- **โครงสร้างแบบลำดับ (Sequence):** คำสั่งทำงานเรียงต่อกันจากบนลงล่างทีละบล็อก
- **โครงสร้างทำซ้ำ (Repeat Loop):** สั่งให้ชุดคำสั่งเดิมทำงานซ้ำตามจำนวนรอบที่กำหนด ช่วยลดความซ้ำซ้อนและจำนวนบล็อก
- **การแก้บั๊ก (Debugging):** กระบวนการหาจุดผิดพลาดในโค้ดและแก้ไขให้ทำงานตรงเป้าหมาย',
  'illustrations/m1-l03.svg', '[{"title": "Code.org — Classic Maze (Angry Birds)", "url": "https://studio.code.org/hoc/1", "provider": "Code.org", "type": "practice", "description": "ด่านฝึกเขียนโปรแกรมลำดับคำสั่งและ Repeat Loop ไม่ต้องล็อกอิน"}, {"title": "สสวท. Project 14 — การเขียนโปรแกรมเบื้องต้นและการวนซ้ำ", "url": "https://proj14.ipst.ac.th/m1/m1-cs/", "provider": "สสวท. Project 14", "type": "video", "description": "อธิบายหลักการทำงานของ Sequence และ Loop"}]'::jsonb,
  'M1_P03_PRE', 'M1_P03_POST',
  false, ARRAY['ทั้งหมด'], false
) ON CONFLICT (id) DO UPDATE SET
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
  'M1_L03_T1', 'M1_L03', 1, 'หัวข้อที่ 1 : โครงสร้างลำดับคำสั่ง (Sequence) ในเขาวงกต',
  '#### โครงสร้างลำดับ (Sequence)
คอมพิวเตอร์จะอ่านและทำตามบล็อกคำสั่ง **จากบนลงล่างทีละบล็อก**
- ตัวอย่างใน Code.org: `move forward` → `turn left` → `move forward`
- ต้องสังเกต **ทิศทางที่ตัวละครหันหน้าอยู่** เสมอ เพราะซ้าย/ขวาอ้างอิงจากมุมมองของตัวละคร ไม่ใช่มุมมองคนดู!', 'illustrations/m1-l03.svg', '[{"title": "ฝึกด่าน Angry Birds บน Code.org", "url": "https://studio.code.org/hoc/1", "provider": "Code.org", "type": "practice", "description": "ทดลองเรียงบล็อก move forward และ turn left/right"}]'::jsonb,
  '[{"id": "q1", "question": "โครงสร้างโปรแกรมแบบลำดับ (Sequence) มีลักษณะการทำงานอย่างไร?", "choices": ["ทำงานเรียงต่อเนื่องทีละคำสั่งจากบล็อกบนสุดลงไปยังบล็อกล่างสุด", "สุ่มเลือกบล็อกคำสั่งขึ้นมาทำงานทีละอันโดยไม่สนลำดับที่วางไว้", "ทำงานวนซ้ำคำสั่งเดิมไปเรื่อยๆ ไม่มีวันหยุดจนกว่าจะปิดหน้าเว็บ", "ข้ามบล็อกคำสั่งตรงกลางทั้งหมดแล้วไปทำเฉพาะบล็อกสุดท้ายก่อน"]}, {"id": "q2", "question": "เมื่อสั่งตัวละครเลี้ยวซ้าย (Turn Left) เราต้องยึดทิศทางจากมุมมองของใคร?", "choices": ["ยึดตามทิศทางมือซ้ายของตัวละครที่กำลังยืนหันหน้าอยู่ในเขาวงกต", "ยึดตามด้านซ้ายของขอบจอภาพคอมพิวเตอร์ไม่ว่าตัวละครหันทางไหน", "ยึดตามทิศตะวันตกของห้องเรียนคอมพิวเตอร์ที่นักเรียนนั่งเรียนอยู่", "ยึดตามตำแหน่งของปุ่มเมาส์ด้านซ้ายที่นักเรียนใช้คลิกลากบล็อกมาวาง"]}, {"id": "q3", "question": "หากนก Angry Bird ต้องเดินตรง 2 ช่อง เลี้ยวขวา แล้วเดินตรง 1 ช่อง ข้อใดถูก?", "choices": ["เดินหน้า → เดินหน้า → เลี้ยวขวา → เดินหน้า", "เลี้ยวขวา → เดินหน้า → เดินหน้า → เลี้ยวซ้าย", "เดินหน้า → เลี้ยวขวา → เดินหน้า → เดินหน้า", "เดินหน้า → เดินหน้า → เดินหน้า → เลี้ยวขวา"]}, {"id": "q4", "question": "ถ้าวางบล็อกคำสั่งไม่ติดกับบล็อก ''when run'' บน Code.org จะเกิดอะไรขึ้น?", "choices": ["คำสั่งที่ลอยอยู่ด้านนอกจะไม่ถูกเรียกทำงานเมื่อกดปุ่มเริ่มรันโปรแกรม", "ระบบจะดึงบล็อกที่วางลอยไว้มาต่อเข้ากับส่วนบนให้อัตโนมัติทันที", "ตัวละครจะเดินถอยหลังกลับไปยังจุดเริ่มต้นแทนการเดินไปข้างหน้า", "หน้าเว็บจะปิดตัวเองทันทีเนื่องจากมีบล็อกคำสั่งเกินจำนวนที่กำหนด"]}, {"id": "q5", "question": "ปุ่ม ''Step (ทีละขั้น)'' ใน Code.org มีประโยชน์ต่อนักเรียนอย่างไร?", "choices": ["ช่วยรันคำสั่งทีละบล็อกเพื่อดูว่าตัวละครเริ่มเดินผิดพลาดตรงจุดไหน", "ช่วยข้ามด่านที่ยากไปยังด่านสุดท้ายทันทีโดยไม่ต้องต่อบล็อกคำสั่ง", "ช่วยเปลี่ยนรูปตัวละครนกสีแดงให้กลายเป็นตัวละครอื่นในคลังภาพ", "ช่วยบันทึกคะแนนการเล่นทั้งหมดส่งเข้าอีเมลส่วนตัวโดยอัตโนมัติ"]}]'::jsonb, 4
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
  'M1_L03_T2', 'M1_L03', 2, 'หัวข้อที่ 2 : โครงสร้างทำซ้ำ (Repeat Loops) และการแก้บั๊ก (Debugging)',
  '#### ทำไมต้องใช้ Repeat Loop?
- แทนที่จะลาก `move forward` ซ้ำ 5 บล็อก ใช้แค่ `repeat 5 times { move forward }` ใช้เพียง **2 บล็อก** (ประหยัดไป 3 บล็อก!)
- โค้ดสั้นลง อ่านง่าย และแก้ไขจำนวนก้าวได้ในจุดเดียว

#### การแก้บั๊ก (Debugging)
1. สังเกตอาการที่ผิด (เช่น ผึ้งเดินชนกำแพงหรือเก็บน้ำหวานไม่ครบ)
2. กด Step ดูทีละบล็อกว่าจุดไหนผิด
3. แก้ไขจำนวนรอบหรือทิศทางแล้วทดสอบซ้ำ', 'illustrations/m1-l03.svg', '[{"title": "Code.org — ฝึกด่าน Loop", "url": "https://studio.code.org/hoc/6", "provider": "Code.org", "type": "practice", "description": "เริ่มใช้บล็อก Repeat Loop ลดความซ้ำซ้อน"}]'::jsonb,
  '[{"id": "q1", "question": "ประโยชน์สำคัญที่สุดของบล็อกทำซ้ำ (Repeat Loop) คือข้อใด?", "choices": ["ช่วยลดการวางบล็อกคำสั่งซ้ำๆ ทำให้โค้ดสั้น กระชับ และแก้ไขได้ง่ายขึ้น", "ช่วยเพิ่มความเร็วของสัญญาณอินเทอร์เน็ตในห้องเรียนคอมพิวเตอร์ให้สูงขึ้น", "ช่วยเปลี่ยนเกมเขาวงกตให้กลายเป็นโปรแกรมพิมพ์เอกสารแบบอัตโนมัติ", "ช่วยให้ตัวละครสามารถเดินทะลุกำแพงหินได้โดยไม่ต้องเลี้ยวหลบสิ่งกีดขวาง"]}, {"id": "q2", "question": "หากต้องเดินตรงไปข้างหน้า 5 ช่อง ใช้บล็อก Repeat 5 + Move 1 บล็อก จะประหยัดไปกี่บล็อก?", "choices": ["ประหยัดไปได้ 3 บล็อก เพราะลดจาก 5 บล็อกเหลือเพียง 2 บล็อก", "ประหยัดไปได้ 1 บล็อก เพราะลดจาก 5 บล็อกเหลือเพียง 4 บล็อก", "ไม่ประหยัดบล็อกเลย เพราะต้องวางบล็อกรวมกันทั้งหมด 5 บล็อกเท่าเดิม", "ต้องใช้บล็อกเพิ่มขึ้นเป็น 6 บล็อกจึงจะเดินครบระยะทาง 5 ช่องพอดี"]}, {"id": "q3", "question": "คำว่า ''บั๊ก (Bug)'' ในการเขียนโปรแกรมหมายถึงข้อใด?", "choices": ["ข้อผิดพลาดในคำสั่งโปรแกรมที่ทำให้ผลลัพธ์ไม่ตรงตามที่ออกแบบไว้", "ตัวละครแมลงหรือผึ้งน้อยที่ใช้เป็นตัวเอกในเกมฝึกเขียนโค้ดออนไลน์", "ปุ่มสีเขียวขนาดใหญ่ที่ใช้กดเริ่มต้นการทดสอบโค้ดบนหน้าเว็บไซต์", "โบนัสคะแนนพิเศษที่ระบบแจกเพิ่มเมื่อนักเรียนผ่านด่านได้เร็วกว่าเพื่อน"]}, {"id": "q4", "question": "ถ้าผึ้งเดินถึงดอกไม้แล้วแต่ไม่เก็บน้ำหวาน ปัญหาน่าจะเกิดจากสาเหตุใด?", "choices": ["ลืมใส่บล็อกคำสั่งเก็บน้ำหวาน (get nectar) ไว้ในตำแหน่งที่ถึงดอกไม้", "เลือกสีพื้นหลังของเขาวงกตเข้มเกินไปจนผึ้งมองไม่เห็นตำแหน่งดอกไม้", "เปิดลำโพงคอมพิวเตอร์เบาเกินไปจนโปรแกรมไม่ได้ยินเสียงคำสั่งเริ่มเกม", "ใช้เมาส์คลิกปุ่มเริ่มทำงานเร็วเกินไปก่อนที่หน้าเว็บจะโหลดเสร็จสมบูรณ์"]}, {"id": "q5", "question": "เมื่อรันโค้ดแล้วตัวละครชนกำแพง นักเรียนควรทำขั้นตอนใดเป็นอันดับแรก?", "choices": ["ไล่ตรวจสอบทีละบล็อกเพื่อหาจุดที่เลี้ยวผิดหรือจำนวนรอบมากเกินไป", "ปิดเบราว์เซอร์และรีสตาร์ตเครื่องคอมพิวเตอร์ใหม่ทันทีโดยไม่ดูโค้ด", "ลบโค้ดทั้งหมดทิ้งทันทีโดยไม่ตรวจสอบว่าบล็อกส่วนใดทำงานถูกต้องอยู่แล้ว", "กดปุ่ม Run ซ้ำๆ หลายครั้งเผื่อตัวละครจะเปลี่ยนเส้นทางเดินเองได้"]}]'::jsonb, 4
) ON CONFLICT (id) DO UPDATE SET
  title = EXCLUDED.title,
  content_md = EXCLUDED.content_md,
  image_url = EXCLUDED.image_url,
  resources_json = EXCLUDED.resources_json,
  quiz_questions_json = EXCLUDED.quiz_questions_json,
  pass_score = EXCLUDED.pass_score,
  updated_at = now();

INSERT INTO public.lms_worksheets (
  id, grade, lesson_id, title, instructions, published, published_rooms,
  max_auto_score, max_written_score, max_total_score, schema_json, rubric_json
) VALUES (
  'M1_W03', 'ม.1', 'M1_L03', 'ใบงานที่ 3 : ผจญภัยเขาวงกต Code.org (ลำดับคำสั่งและการวนซ้ำ Loops)', 'ปฏิบัติการพิชิตด่าน Angry Birds และ Bee Loops บน Code.org แล้วบันทึกผลและตอบคำถามในใบงานออนไลน์',
  false, ARRAY['ทั้งหมด'],
  4, 6, 10,
  '[{"id": "w3_sec1", "type": "section_header", "label": "ตอนที่ 1 : ภารกิจเจ้านก Angry Birds พิชิตหมูเขียว (Sequence)"}, {"id": "w3_max_level", "type": "short_text", "label": "ด่านสูงสุดที่ฉันพิชิตได้ใน Code.org Angry Birds คือด่านที่", "placeholder": "เช่น ด่านที่ 5", "required": true, "points": 1, "grading": "ai_rubric"}, {"id": "w3_blocks_used", "type": "short_text", "label": "ตัวอย่างบล็อกลำดับคำสั่งที่ใช้บ่อยในด่านที่เล่น", "placeholder": "เช่น move forward, turn left, turn right", "required": true, "points": 1, "grading": "ai_rubric"}, {"id": "w3_sec2", "type": "section_header", "label": "ตอนที่ 2 : ภารกิจผึ้งน้อยวนลูป & เปรียบเทียบความประหยัด (Loops & Debug)"}, {"id": "w3_repeat_blocks", "type": "short_text", "label": "หากใช้บล็อก Repeat 5 ครั้ง แทนการวางบล็อกเดินหน้า 5 อัน จะใช้บล็อกทั้งหมดกี่บล็อก? (ตอบเป็นตัวเลข)", "placeholder": "พิมพ์ตัวเลข เช่น 2", "required": true, "points": 2, "grading": "auto_exact"}, {"id": "w3_saved_blocks", "type": "short_text", "label": "สรุปความประหยัด (อจท. หน้า 28–33) : ช่วยลดจำนวนบล็อกลงไปได้กี่บล็อก? (ตอบเป็นตัวเลข)", "placeholder": "พิมพ์ตัวเลข เช่น 3", "required": true, "points": 2, "grading": "auto_exact"}, {"id": "w3_bug_hunter", "type": "long_text", "label": "บัก (Bug) ที่พบบ่อยตอนเล่นและวิธีที่ฉันแก้บักสำเร็จคืออะไร?", "placeholder": "เล่าจุดที่ผิดพลาดและวิธีแก้ไข...", "required": true, "points": 2, "grading": "ai_rubric"}, {"id": "w3_code_link", "type": "artifact_link", "label": "ลิงก์ด่าน Code.org หรือภาพแคปหน้าจอ (ถ้ามี)", "placeholder": "https://studio.code.org/...", "required": false, "points": 0, "grading": "teacher"}, {"id": "w3_sec3", "type": "section_header", "label": "ตอนที่ 3 : สะท้อนคิดหลังปฏิบัติการ (Reflection & AAR)", "description": "เขียนสรุปสิ่งที่ได้เรียนรู้และความรู้สึกหลังปฏิบัติกิจกรรม (ประเมินด้านคุณลักษณะ A : 2 คะแนน)"}, {"id": "w3_aar_proud", "type": "long_text", "label": "1. สิ่งที่ฉันทำสำเร็จและภูมิใจที่สุดในคาบนี้คืออะไร?", "placeholder": "เล่าสิ่งที่ทำสำเร็จ ปัญหาที่แก้ได้ หรือทักษะใหม่ที่ได้เรียนรู้ในคาบนี้...", "required": true, "points": 2, "grading": "ai_rubric"}, {"id": "w3_aar_feel", "type": "choice_single", "label": "2. ความรู้สึกหลังทำกิจกรรมในคาบนี้", "options": ["สนุกและทำได้จริง", "พอใช้ เข้าใจส่วนใหญ่", "อยากให้ครูช่วยอธิบายเพิ่มเติม"], "required": true, "points": 0}]'::jsonb, '[{"block_id": "w3_max_level", "title": "บันทึกความก้าวหน้าด่าน Code.org", "kpa_dim": "P", "max_score": 1, "grading_owner": "ai", "criteria_levels": {"excellent": "ระบุด่านที่ผ่านชัดเจน", "good": "ระบุผลปฏิบัติได้", "improve": "ไม่ระบุ"}}, {"block_id": "w3_blocks_used", "title": "ระบุบล็อกคำสั่งลำดับ", "kpa_dim": "K", "max_score": 1, "grading_owner": "ai", "criteria_levels": {"excellent": "ระบุบล็อกลำดับได้ถูกต้องตั้งแต่ 2 บล็อกขึ้นไป", "good": "ระบุได้ 1 บล็อก", "improve": "ไม่ถูกต้อง"}}, {"block_id": "w3_bug_hunter", "title": "วิเคราะห์ Bug และวิธีแก้ (Debugging)", "kpa_dim": "P", "max_score": 2, "grading_owner": "ai", "criteria_levels": {"excellent": "ระบุทั้งอาการบั๊กและวิธีแก้ที่เป็นเหตุเป็นผลชัดเจน", "good": "ระบุได้แต่อธิบายสั้น", "improve": "ไม่สอดคล้องกับการแก้บัก"}}, {"block_id": "w3_aar_proud", "title": "สะท้อนคิด AAR ท้ายคาบ", "kpa_dim": "A", "max_score": 2, "grading_owner": "ai", "criteria_levels": {"excellent": "สะท้อนความภูมิใจและสิ่งที่เรียนรู้ชัดเจน", "good": "สะท้อนคิดตรงกิจกรรม", "improve": "สั้นเกินไป"}}]'::jsonb
) ON CONFLICT (id) DO UPDATE SET
  title = EXCLUDED.title,
  instructions = EXCLUDED.instructions,
  max_auto_score = EXCLUDED.max_auto_score,
  max_written_score = EXCLUDED.max_written_score,
  max_total_score = EXCLUDED.max_total_score,
  schema_json = EXCLUDED.schema_json,
  rubric_json = EXCLUDED.rubric_json,
  updated_at = now();

INSERT INTO public.lms_lessons (
  id, grade, unit_no, unit_title, lesson_no, title, indicators,
  summary_md, cover_image_url, resources_json, pre_exam_id, post_exam_id,
  published, published_rooms, require_worksheet_for_post
) VALUES (
  'M1_L04', 'ม.1', 2, 'หน่วยที่ 2 : การเขียนโปรแกรมแบบวนซ้ำ และคู่หู AI', 4,
  'คู่คิด AI เพื่อนรัก & บรรณาธิการการ์ดนิทานใน MS Word', 'ว 4.2 ม.1/3, ว 4.2 ม.1/4', '### สรุปสาระสำคัญ (อ้างอิง อจท. น.3–4 หน้า 81–111 & จริยธรรม AI)
- **การใช้ AI อย่างมีจริยธรรม:** ใช้ AI เป็นคู่คิดช่วยจุดประกายไอเดีย แต่ต้อง **ตรวจสอบข้อเท็จจริง ปรับสำนวนด้วยตนเอง และให้เครดิตแหล่งที่มา** ห้ามคัดลอกส่งงานโดยไม่ทำความเข้าใจ
- **สัญญาอนุญาต Creative Commons (CC) 4 สัญลักษณ์:** **BY** (ต้องอ้างอิงเจ้าของ), **NC** (ห้ามใช้เพื่อการค้า), **ND** (ห้ามดัดแปลง), **SA** (เผยแพร่ต่อด้วยสัญญาเดิม)',
  'illustrations/m1-l04.svg', '[{"title": "สสวท. Project 14 — การใช้เทคโนโลยีอย่างปลอดภัยและมีจริยธรรม", "url": "https://proj14.ipst.ac.th/m1/m1-cs/", "provider": "สสวท. Project 14", "type": "video", "description": "ความรับผิดชอบต่อสังคมออนไลน์และลิขสิทธิ์สื่อ"}, {"title": "Creative Commons — รู้จักป้ายลิขสิทธิ์ CC 4 แบบ", "url": "https://creativecommons.org/cc-licenses/", "provider": "Creative Commons", "type": "article", "description": "ความหมายของ BY, NC, ND, SA ในการนำภาพและสื่อไปใช้"}]'::jsonb,
  'M1_P04_PRE', 'M1_P04_POST',
  false, ARRAY['ทั้งหมด'], false
) ON CONFLICT (id) DO UPDATE SET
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
  'M1_L04_T1', 'M1_L04', 1, 'หัวข้อที่ 1 : การเขียนคำสั่ง Prompt และการใช้ AI อย่างรับผิดชอบ',
  '#### องค์ประกอบของ Prompt ที่ดี
1. **หัวข้อชัดเจน:** อยากให้ช่วยเรื่องอะไร เช่น นิทานเรื่องความซื่อสัตย์
2. **กลุ่มเป้าหมาย:** สำหรับนักเรียน ม.1 ภาษาเข้าใจง่าย
3. **ความยาวและรูปแบบ:** ความยาว 5 บรรทัด มีข้อคิดตอนท้าย

#### กฎเหล็ก 3 ข้อของบรรณาธิการตัวน้อย
- อ่านตรวจสอบความถูกต้องทุกครั้ง (AI อาจแต่งข้อมูลผิดหรือ Hallucinate ได้)
- ปรับสำนวนให้เป็นภาษาของตัวเอง
- ไม่คัดลอกส่งตรงโดยไม่อ้างอิง', 'illustrations/m1-l04.svg', '[{"title": "Project 14 — ความรับผิดชอบต่อการใช้เทคโนโลยีสารสนเทศ", "url": "https://proj14.ipst.ac.th/m1/m1-cs/", "provider": "สสวท.", "type": "video", "description": "หลักการใช้ข้อมูลและสื่ออย่างถูกต้อง"}]'::jsonb,
  '[{"id": "q1", "question": "คำสั่ง Prompt แบบใดที่จะช่วยให้ AI ตอบได้ตรงประเด็นมากที่สุด?", "choices": ["แต่งนิทานสั้นเรื่องความสามัคคี สำหรับเด็ก ม.1 ยาว 5 บรรทัดพร้อมข้อคิด", "แต่งเรื่องอะไรก็ได้มาหนึ่งเรื่องโดยไม่ต้องระบุหัวข้อหรือความยาวเลย", "ช่วยทำการบ้านทุกวิชาให้เสร็จทั้งหมดโดยไม่ต้องอธิบายวิธีคิดใดๆ เลย", "พิมพ์คำสั้นๆ แค่คำว่า นิทาน เพียงคำเดียวแล้วกดส่งทันทีทุกครั้ง"]}, {"id": "q2", "question": "เหตุใดจึงไม่ควรคัดลอกคำตอบของ AI ส่งงานครูโดยไม่อ่านตรวจสอบก่อน?", "choices": ["เพราะ AI อาจให้ข้อมูลคลาดเคลื่อนและทำให้ผู้เรียนไม่เกิดความเข้าใจจริง", "เพราะโปรแกรม Microsoft Word ไม่อนุญาตให้วางข้อความที่คัดลอกจากเว็บ", "เพราะข้อความจาก AI จะหายไปจากไฟล์เอกสารเองภายในเวลาหนึ่งชั่วโมง", "เพราะการอ่านตรวจสอบก่อนจะทำให้คอมพิวเตอร์ทำงานช้าลงกว่าปกติมาก"]}, {"id": "q3", "question": "บทบาทที่เหมาะสมที่สุดของ AI สำหรับนักเรียนในชั้นเรียนคือข้อใด?", "choices": ["เป็นผู้ช่วยระดมไอเดียและให้คำแนะนำเพื่อนำมาปรับปรุงเป็นงานของตนเอง", "เป็นผู้ทำข้อสอบและเขียนใบงานแทนนักเรียนทั้งหมดเพื่อประหยัดเวลา", "เป็นแหล่งข้อมูลเดียวที่ถูกต้องร้อยเปอร์เซ็นต์โดยไม่ต้องตรวจสอบซ้ำ", "เป็นผู้ตัดสินให้เกรดแทนครูผู้สอนโดยไม่ต้องตรวจดูผลงานจริงในห้อง"]}, {"id": "q4", "question": "ข้อมูลส่วนตัวใดที่นักเรียน ''ไม่ควร'' พิมพ์ป้อนลงในแชตบอต AI สาธารณะ?", "choices": ["เลขบัตรประชาชน รหัสผ่านบัญชีส่วนตัว และที่อยู่บ้านของครอบครัว", "หัวข้อนิทานเรื่องสัตว์ป่าและคำศัพท์ภาษาอังกฤษที่อยากฝึกแปลความหมาย", "คำถามเกี่ยวกับขั้นตอนการทำผังงานและการตั้งสูตรคำนวณอย่างง่าย", "แนวคิดการออกแบบของเล่นรีไซเคิลจากกล่องนมและกระดาษลังเหลือใช้"]}, {"id": "q5", "question": "เมื่อนำเนื้อหาที่ช่วยคิดร่วมกับ AI มาปรับทำเป็นการ์ดนิทาน สิ่งที่ควรทำคือข้อใด?", "choices": ["อ่านทบทวน ปรับสำนวนให้น่าอ่าน และระบุเครดิตแหล่งที่มาท้ายการ์ด", "ลบชื่อเจ้าของภาพประกอบทั้งหมดออกเพื่อให้การ์ดดูสะอาดตามากขึ้น", "ส่งข้อความดิบที่ได้จากหน้าจอทันทีโดยไม่ต้องตรวจตัวสะกดภาษาไทย", "แอบอ้างว่าแต่งและวาดภาพทุกชิ้นด้วยตนเองทั้งหมดร้อยเปอร์เซ็นต์"]}]'::jsonb, 4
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
  'M1_L04_T2', 'M1_L04', 2, 'หัวข้อที่ 2 : สัญญาอนุญาต Creative Commons (CC) 4 แบบ',
  '#### รู้จักป้าย Creative Commons (อจท. หน้า 108–109)
- **BY (Attribution):** ต้องระบุชื่อเจ้าของผลงาน/แหล่งที่มา
- **NC (Non-Commercial):** ห้ามนำไปใช้เพื่อการค้า/แสวงหากำไร
- **ND (No Derivatives):** ห้ามดัดแปลง แก้ไข หรือตัดต่อผลงาน
- **SA (Share Alike):** หากนำไปดัดแปลง ต้องเผยแพร่ต่อภายใต้สัญญาอนุญาตแบบเดียวกัน', 'illustrations/m1-l04.svg', '[{"title": "ทำความเข้าใจ Creative Commons Licenses", "url": "https://creativecommons.org/cc-licenses/", "provider": "Creative Commons", "type": "article", "description": "รายละเอียดเงื่อนไข BY, NC, ND, SA"}]'::jsonb,
  '[{"id": "q1", "question": "สัญลักษณ์ BY ในสัญญาอนุญาต Creative Commons กำหนดเงื่อนไขใด?", "choices": ["ต้องให้เครดิตระบุชื่อเจ้าของผลงานและแหล่งที่มาเมื่อนำไปใช้งาน", "ห้ามนำผลงานไปใช้สร้างรายได้หรือจำหน่ายเพื่อวัตถุประสงค์ทางการค้า", "ห้ามนำผลงานไปแก้ไข ปรับแต่ง หรือดัดแปลงจากต้นฉบับเดิมเด็ดขาด", "ต้องจ่ายค่าลิขสิทธิ์เป็นรายเดือนให้แก่เจ้าของภาพก่อนดาวน์โหลดทุกครั้ง"]}, {"id": "q2", "question": "สัญลักษณ์ NC (Non-Commercial) มีความหมายตรงกับข้อใด?", "choices": ["ห้ามนำผลงานไปใช้เพื่อการค้าหรือแสวงหาผลกำไรทางธุรกิจ", "สามารถนำผลงานไปพิมพ์ขายทำกำไรได้ทันทีโดยไม่ต้องขออนุญาต", "ต้องระบุชื่อเจ้าของผลงานไว้ตรงมุมขวาบนของภาพด้วยตัวอักษรสีแดง", "ห้ามนำผลงานไปใช้ประกอบการเรียนการสอนในห้องเรียนของโรงเรียน"]}, {"id": "q3", "question": "หากภาพการ์ตูนมีป้าย CC BY-ND นักเรียนสามารถทำสิ่งใดได้ถูกต้อง?", "choices": ["นำภาพต้นฉบับไปใช้ประกอบการ์ดได้โดยไม่แก้ไขภาพและระบุเครดิตเจ้าของ", "นำภาพไปตัดต่อเปลี่ยนสีและเติมข้อความทับภาพแล้วส่งต่อโดยไม่อ้างอิง", "นำภาพไปพิมพ์สกรีนลงบนเสื้อยืดวางขายโดยตัดลายน้ำเจ้าของออก", "นำภาพไปใช้ได้เฉพาะในเวลากลางคืนและต้องลบไฟล์ทิ้งภายในวันเดียว"]}, {"id": "q4", "question": "สัญลักษณ์ SA (Share Alike) กำหนดให้ผู้ที่นำผลงานไปดัดแปลงทำอย่างไร?", "choices": ["ต้องเผยแพร่ผลงานที่ดัดแปลงแล้วภายใต้สัญญาอนุญาตแบบเดียวกับต้นฉบับ", "ต้องส่งไฟล์ต้นฉบับกลับไปให้เจ้าของเดิมผ่านทางไปรษณีย์ลงทะเบียนเท่านั้น", "ห้ามแบ่งปันผลงานที่สร้างเสร็จแล้วให้ผู้อื่นดูบนอินเทอร์เน็ตทุกกรณี", "สามารถจดลิขสิทธิ์หวงห้ามเฉพาะส่วนตัวเพื่อไม่ให้คนอื่นนำไปใช้ต่อได้"]}, {"id": "q5", "question": "ข้อใดคือการเขียนบรรทัดเครดิตท้ายการ์ดนิทานที่ถูกต้องเหมาะสมที่สุด?", "choices": ["ที่มาภาพ : ภาพการ์ตูนจาก Pixabay (CC0) / เรียบเรียงโดย ด.ช.กิตติ ม.1/1", "ที่มาภาพ : เอามาจากอินเทอร์เน็ตในคอมพิวเตอร์ห้องสมุดเมื่อวานนี้", "ที่มาภาพ : กูเกิล (Google) ซึ่งค้นหาได้จากคำว่าภาพการ์ตูนน่ารัก", "ไม่ต้องเขียนบรรทัดเครดิตเพราะเป็นการส่งงานภายในโรงเรียนเท่านั้น"]}]'::jsonb, 4
) ON CONFLICT (id) DO UPDATE SET
  title = EXCLUDED.title,
  content_md = EXCLUDED.content_md,
  image_url = EXCLUDED.image_url,
  resources_json = EXCLUDED.resources_json,
  quiz_questions_json = EXCLUDED.quiz_questions_json,
  pass_score = EXCLUDED.pass_score,
  updated_at = now();

INSERT INTO public.lms_worksheets (
  id, grade, lesson_id, title, instructions, published, published_rooms,
  max_auto_score, max_written_score, max_total_score, schema_json, rubric_json
) VALUES (
  'M1_W04', 'ม.1', 'M1_L04', 'ใบงานที่ 4 : คู่คิด AI เพื่อนรัก & บรรณาธิการการ์ดนิทานใน MS Word', 'ออกแบบ Prompt ของกลุ่ม ปรับสำนวนการ์ดนิทานใน MS Word และตรวจสอบเงื่อนไขลิขสิทธิ์ Creative Commons',
  false, ARRAY['ทั้งหมด'],
  4, 6, 10,
  '[{"id": "w4_sec1", "type": "section_header", "label": "ตอนที่ 1 : ศึกประลอง Prompt Battle"}, {"id": "w4_prompt", "type": "long_text", "label": "ข้อความ Prompt ที่กลุ่มฉันแต่งเอง (ระบุหัวข้อ + กลุ่มเป้าหมาย + ความยาว)", "placeholder": "เช่น ช่วยแต่งนิทานสั้นเรื่อง... สำหรับเด็ก ม.1 ความยาว...", "required": true, "points": 2, "grading": "ai_rubric"}, {"id": "w4_edit_note", "type": "long_text", "label": "จุดที่พี่ AI ตอบได้ดี หรือจุดที่กลุ่มเราปรับแต่งสำนวนใหม่ให้น่ารักและถูกต้องขึ้น", "placeholder": "เล่าสิ่งที่ปรับแก้จากคำตอบของ AI...", "required": true, "points": 1, "grading": "ai_rubric"}, {"id": "w4_sec2", "type": "section_header", "label": "ตอนที่ 2 : บรรณาธิการการ์ดนิทาน & ป้ายลิขสิทธิ์ CC (อจท. หน้า 108–109)"}, {"id": "w4_cc_by", "type": "choice_single", "label": "ป้ายลิขสิทธิ์ CC ใดหมายถึง ''ต้องบอกชื่อเจ้าของภาพ / แหล่งที่มา''?", "options": ["BY (Attribution)", "NC (Non-Commercial)", "ND (No Derivatives)", "SA (Share Alike)"], "required": true, "points": 2, "grading": "auto"}, {"id": "w4_cc_nc", "type": "choice_single", "label": "ป้ายลิขสิทธิ์ CC ใดหมายถึง ''ห้ามนำไปใช้เพื่อการค้า''?", "options": ["BY (Attribution)", "NC (Non-Commercial)", "ND (No Derivatives)", "SA (Share Alike)"], "required": true, "points": 2, "grading": "auto"}, {"id": "w4_credit", "type": "short_text", "label": "บรรทัดให้เครดิตท้ายการ์ดนิทานของฉัน (ที่มาภาพ / ผู้เรียบเรียง)", "placeholder": "ที่มาภาพ : ...", "required": true, "points": 1, "grading": "ai_rubric"}, {"id": "w4_card_photo", "type": "image_upload", "label": "อัปโหลดภาพแคปหน้าจอการ์ดนิทานใน MS Word (ถ้ามี)", "required": false, "points": 0, "grading": "teacher"}, {"id": "w4_sec3", "type": "section_header", "label": "ตอนที่ 3 : สะท้อนคิดหลังปฏิบัติการ (Reflection & AAR)", "description": "เขียนสรุปสิ่งที่ได้เรียนรู้และความรู้สึกหลังปฏิบัติกิจกรรม (ประเมินด้านคุณลักษณะ A : 2 คะแนน)"}, {"id": "w4_aar_proud", "type": "long_text", "label": "1. สิ่งที่ฉันทำสำเร็จและภูมิใจที่สุดในคาบนี้คืออะไร?", "placeholder": "เล่าสิ่งที่ทำสำเร็จ ปัญหาที่แก้ได้ หรือทักษะใหม่ที่ได้เรียนรู้ในคาบนี้...", "required": true, "points": 2, "grading": "ai_rubric"}, {"id": "w4_aar_feel", "type": "choice_single", "label": "2. ความรู้สึกหลังทำกิจกรรมในคาบนี้", "options": ["สนุกและทำได้จริง", "พอใช้ เข้าใจส่วนใหญ่", "อยากให้ครูช่วยอธิบายเพิ่มเติม"], "required": true, "points": 0}]'::jsonb, '[{"block_id": "w4_prompt", "title": "ออกแบบ Prompt ชัดเจนครบองค์ประกอบ", "kpa_dim": "P", "max_score": 2, "grading_owner": "ai", "criteria_levels": {"excellent": "ระบุหัวข้อ กลุ่มเป้าหมาย และความยาวครบถ้วน", "good": "ระบุหัวข้อชัดแต่ขาดความยาว/รูปแบบ", "improve": "Prompt กว้างเกินไป"}}, {"block_id": "w4_edit_note", "title": "ตรวจสอบและปรับสำนวนด้วยตนเอง", "kpa_dim": "P", "max_score": 1, "grading_owner": "ai", "criteria_levels": {"excellent": "อธิบายจุดที่ปรับแก้จาก AI ชัดเจน", "good": "ระบุการปรับแก้ได้บางส่วน", "improve": "ไม่ระบุการปรับแก้"}}, {"block_id": "w4_credit", "title": "เขียนเครดิตแหล่งที่มาอย่างถูกต้อง", "kpa_dim": "K", "max_score": 1, "grading_owner": "ai", "criteria_levels": {"excellent": "ระบุแหล่งที่มาและผู้จัดทำชัดเจน ไม่ใช่แค่คำว่า Google", "good": "ระบุแหล่งที่มาได้", "improve": "ไม่ระบุเครดิต"}}, {"block_id": "w4_aar_proud", "title": "สะท้อนคิด AAR ท้ายคาบ", "kpa_dim": "A", "max_score": 2, "grading_owner": "ai", "criteria_levels": {"excellent": "สะท้อนคิดด้านจริยธรรม AI และความภูมิใจชัดเจน", "good": "สะท้อนคิดตรงประเด็น", "improve": "สั้นเกินไป"}}]'::jsonb
) ON CONFLICT (id) DO UPDATE SET
  title = EXCLUDED.title,
  instructions = EXCLUDED.instructions,
  max_auto_score = EXCLUDED.max_auto_score,
  max_written_score = EXCLUDED.max_written_score,
  max_total_score = EXCLUDED.max_total_score,
  schema_json = EXCLUDED.schema_json,
  rubric_json = EXCLUDED.rubric_json,
  updated_at = now();

INSERT INTO public.lms_lessons (
  id, grade, unit_no, unit_title, lesson_no, title, indicators,
  summary_md, cover_image_url, resources_json, pre_exam_id, post_exam_id,
  published, published_rooms, require_worksheet_for_post
) VALUES (
  'M1_L05', 'ม.1', 3, 'หน่วยที่ 3 : กลไกของเล่นรีไซเคิล วงจรไฟฟ้า LED และเซนเซอร์แสง', 5,
  'นักสำรวจปัญหา & นักสร้างสรรค์ของเล่นรีไซเคิล (กลไกอย่างง่าย)', 'ว 4.1 ม.1/2, ว 4.1 ม.1/3, ว 4.1 ม.1/5', '### สรุปสาระสำคัญ (อ้างอิง อจท. การออกแบบฯ น.2–3 หน้า 19–45 & สสวท. Project 14)
- **กระบวนการออกแบบเชิงวิศวกรรม 6 ขั้นตอน:** 1. ระบุปัญหา → 2. รวบรวมข้อมูล → 3. ออกแบบวิธีการแก้ปัญหา (ร่างภาพ 2 มิติ) → 4. วางแผนและดำเนินการสร้าง → 5. ทดสอบ ประเมินผล และปรับปรุง → 6. นำเสนอ
- **สมบัติวัสดุรีไซเคิล:** กระดาษลัง (เบา พับตัดง่าย), พลาสติก (กันน้ำ เหนียว), ไม้ไอติม (แข็งแรงรับแรงได้)
- **ความปลอดภัยในการใช้เครื่องมือช่าง:** ส่งกรรไกรด้านด้ามจับ เก็บใบมีดคัตเตอร์หลังใช้ ถอดปลั๊กปืนกาว และทำความสะอาดพื้นที่',
  'illustrations/m1-l05.svg', '[{"title": "สสวท. Project 14 — วัสดุ เครื่องมือช่าง และกระบวนการออกแบบ ม.1", "url": "https://proj14.ipst.ac.th/m1/m1-dt/", "provider": "สสวท. Project 14", "type": "video", "description": "บทที่ 4 วัสดุและเครื่องมือช่าง และบทที่ 6 กระบวนการออกแบบเชิงวิศวกรรม"}]'::jsonb,
  'M1_P05_PRE', 'M1_P05_POST',
  false, ARRAY['ทั้งหมด'], false
) ON CONFLICT (id) DO UPDATE SET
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
  'M1_L05_T1', 'M1_L05', 1, 'หัวข้อที่ 1 : กระบวนการออกแบบเชิงวิศวกรรม 6 ขั้นตอน',
  '#### 6 ขั้นตอนการออกแบบเชิงวิศวกรรม (Engineering Design Process)
1. **ระบุปัญหา:** สังเกตปัญหาจริงรอบตัว เช่น โต๊ะเรียนรกไม่มีที่ใส่ปากกา
2. **รวบรวมข้อมูลและแนวคิด:** ศึกษาวัสดุรีไซเคิลและแบบที่มีอยู่แล้ว
3. **ออกแบบวิธีการแก้ปัญหา:** ร่างภาพ 2 มิติ ระบุขนาด กว้าง × ยาว และวัสดุ
4. **วางแผนและดำเนินการแก้ปัญหา:** แบ่งหน้าที่แล้วลงมือตัด ประกอบชิ้นงาน
5. **ทดสอบ ประเมินผล และปรับปรุง:** ลองใช้งานจริง เจอจุดอ่อนแล้วเสริมความแข็งแรง
6. **นำเสนอวิธีการแก้ปัญหา:** อธิบายการทำงานและจุดเด่นให้เพื่อนฟัง', 'illustrations/m1-l05.svg', '[{"title": "Project 14 — กระบวนการออกแบบเชิงวิศวกรรม ม.1", "url": "https://proj14.ipst.ac.th/m1/m1-dt/", "provider": "สสวท.", "type": "video", "description": "อธิบายครบทั้ง 6 ขั้นตอนพร้อมกรณีศึกษา"}]'::jsonb,
  '[{"id": "q1", "question": "ขั้นตอนแรกสุดของกระบวนการออกแบบเชิงวิศวกรรม 6 ขั้นตอนคือข้อใด?", "choices": ["ระบุปัญหาหรือความต้องการที่พบจริงในชีวิตประจำวันให้ชัดเจน", "ลงมือตัดกระดาษและติดกาวสร้างชิ้นงานต้นแบบทันทีโดยไม่ร่างแบบ", "นำเสนอชิ้นงานหน้าชั้นเรียนเพื่อให้เพื่อนช่วยประเมินความสวยงาม", "จัดซื้อวัสดุอุปกรณ์ราคาแพงจากร้านค้ามาเตรียมไว้ให้ครบทุกชนิด"]}, {"id": "q2", "question": "การร่างภาพ 2 มิติพร้อมระบุขนาด กว้าง × ยาว อยู่ในขั้นตอนใด?", "choices": ["ขั้นระบุปัญหาและสาเหตุของความยุ่งยากที่เกิดขึ้นในห้องเรียน", "ขั้นออกแบบวิธีการแก้ปัญหาก่อนลงมือสร้างชิ้นงานต้นแบบจริง", "ขั้นนำเสนอผลการแก้ปัญหาและตอบข้อซักถามของเพื่อนร่วมชั้น", "ขั้นทำความสะอาดโต๊ะทำงานและคัดแยกเศษวัสดุหลังสร้างเสร็จ"]}, {"id": "q3", "question": "หากทดสอบกล่องใส่เครื่องเขียนแล้วพบว่าก้นกล่องหลุด ควรทำขั้นตอนใดต่อ?", "choices": ["ปรับปรุงแก้ไขโดยเสริมกระดาษลังและติดกาวให้แข็งแรงแล้วทดสอบซ้ำ", "ทิ้งชิ้นงานทั้งหมดลงถังขยะแล้วหยุดการทำกิจกรรมกลุ่มทันที", "ซ่อนจุดที่หลุดไว้ด้านล่างแล้วรีบนำไปส่งครูโดยไม่ต้องซ่อมแซม", "เขียนรายงานว่าชิ้นงานแข็งแรงสมบูรณ์ดีโดยไม่ต้องลองใส่ของจริง"]}, {"id": "q4", "question": "เหตุใดจึงควรวางแผนแบ่งหน้าที่และร่างแบบก่อนลงมือตัดวัสดุจริง?", "choices": ["ช่วยลดความผิดพลาด ลดการสิ้นเปลืองวัสดุ และทำงานเสร็จตามเวลา", "ช่วยให้ได้ชิ้นงานที่มีขนาดใหญ่กว่าโต๊ะเรียนของกลุ่มเพื่อนมากที่สุด", "ช่วยหลีกเลี่ยงไม่ต้องทดสอบความแข็งแรงของชิ้นงานหลังประกอบเสร็จ", "ช่วยให้สมาชิกเพียงคนเดียวทำงานทั้งหมดแทนเพื่อนคนอื่นในกลุ่มได้"]}, {"id": "q5", "question": "ข้อใดคือเป้าหมายหลักของการนำเสนอผลงานในขั้นที่ 6?", "choices": ["สื่อสารแนวคิด ขั้นตอนการสร้าง และผลการใช้งานให้ผู้อื่นเข้าใจชัดเจน", "เปรียบเทียบราคาต้นทุนเพื่อแข่งขันว่ากลุ่มใดใช้งบประมาณสูงที่สุด", "ปิดบังวิธีสร้างไม่ให้กลุ่มอื่นนำแนวคิดไปพัฒนาต่อยอดได้ในอนาคต", "เน้นตกแต่งสไลด์ให้มีตัวหนังสือมากที่สุดโดยไม่ต้องแสดงชิ้นงานจริง"]}]'::jsonb, 4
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
  'M1_L05_T2', 'M1_L05', 2, 'หัวข้อที่ 2 : สมบัติวัสดุรีไซเคิลและการใช้เครื่องมือช่างอย่างปลอดภัย',
  '#### สมบัติของวัสดุเหลือใช้ยอดนิยม (อจท. หน้า 39–45)
- **กระดาษลัง / กล่องนม:** น้ำหนักเบา ตัดและพับขึ้นรูปง่าย กล่องนมมีชั้นกันน้ำด้านใน
- **ขวดพลาสติก (PET):** เหนียว กันน้ำ โปร่งใส เหมาะทำภาชนะหรือล้อ
- **ไม้ไอติม / ตะเกียบ:** แข็งแรง ทนแรงดัด เหมาะทำโครงคานหรือด้ามกลไก

#### กฎความปลอดภัยเครื่องมือช่าง
- ส่งกรรไกรให้เพื่อนโดยยื่น **ด้านด้ามจับ**
- เลื่อนเก็บใบมีดคัตเตอร์ทุกครั้งหลังตัดเสร็จ และวางบนแผ่นรองตัด
- ถอดปลั๊กปืนกาวร้อนทันทีเมื่อเลิกใช้และไม่แตะปลายหัวโลหะ', 'illustrations/m1-l05.svg', '[{"title": "Project 14 — วัสดุและเครื่องมือช่างพื้นฐาน ม.1", "url": "https://proj14.ipst.ac.th/m1/m1-dt/", "provider": "สสวท.", "type": "video", "description": "เลือกใช้วัสดุและเครื่องมือช่างอย่างถูกต้องและปลอดภัย"}]'::jsonb,
  '[{"id": "q1", "question": "หากต้องการทำกระถางต้นไม้รีไซเคิลที่ต้องสัมผัสน้ำทุกวัน วัสดุใดเหมาะที่สุด?", "choices": ["ขวดพลาสติกเหลือใช้เพราะมีสมบัติกันน้ำได้ดีและไม่เปื่อยยุ่ยง่าย", "กระดาษหนังสือพิมพ์พับหลายชั้นเพราะดูดซับน้ำไว้ด้านในได้จำนวนมาก", "แผ่นกระดาษทิชชูม้วนซ้อนกันเพราะมีน้ำหนักเบาและหาได้ง่ายในห้อง", "กล่องกระดาษลูกฟูกที่ไม่เคลือบผิวเพราะย่อยสลายได้ทันทีเมื่อโดนน้ำ"]}, {"id": "q2", "question": "ข้อใดคือวิธีส่งกรรไกรให้เพื่อนที่ปลอดภัยที่สุดในห้องปฏิบัติการ?", "choices": ["หุบปลายกรรไกรให้ชิดกันแล้วจับด้านคมยื่นด้านด้ามจับส่งให้เพื่อน", "กางใบมีดกรรไกรออกกว้างแล้วยื่นปลายแหลมชี้ตรงไปยังมือของเพื่อน", "โยนกรรไกรข้ามโต๊ะเรียนไปให้เพื่อนรับเพื่อประหยัดเวลาในการเดิน", "ถือกรรไกรวิ่งผ่านกลางห้องเรียนพร้อมชูปลายแหลมขึ้นระดับสายตา"]}, {"id": "q3", "question": "การใช้มีดคัตเตอร์ตัดกระดาษลังอย่างปลอดภัยควรปฏิบัติตามข้อใด?", "choices": ["วางกระดาษบนแผ่นรองตัด เลื่อนใบมีดสั้นพอเหมาะ และวางมือห่างแนวตัด", "เลื่อนใบมีดคัตเตอร์ออกจนสุดความยาวและตัดบนหน้าโต๊ะไม้โดยตรง", "ออกแรงกดมีดคัตเตอร์เข้าหาลำตัวเพื่อให้ตัดกระดาษลังขาดได้เร็วขึ้น", "วางมีดคัตเตอร์ที่เปิดใบมีดค้างไว้ปะปนกับเศษกระดาษหลังใช้งานเสร็จ"]}, {"id": "q4", "question": "เหตุใดไม้ไอติมจึงเหมาะสำหรับนำมาทำโครงสร้างคานของของเล่นกลไก?", "choices": ["เพราะมีความแข็งแรง คงรูป รับแรงกดได้ดี และติดกาวประกอบได้ง่าย", "เพราะมีความยืดหยุ่นเหมือนยางยืดสามารถดึงยืดความยาวได้หลายเท่า", "เพราะสามารถนำไฟฟ้าได้ดีเหมือนสายทองแดงเมื่อต่อกับถ่านไฟฉาย", "เพราะมีลักษณะโปร่งใสคล้ายกระจกทำให้มองทะลุเห็นด้านในได้ชัดเจน"]}, {"id": "q5", "question": "เมื่อใช้งานปืนกาวร้อนเสร็จเรียบร้อยแล้ว ขั้นตอนแรกที่ต้องทำคือข้อใด?", "choices": ["ถอดปลั๊กไฟออก วางพักบนขาตั้งให้เย็นตัว และไม่แตะหัวโลหะร้อน", "นำปลายหัวโลหะของปืนกาวจุ่มลงในน้ำเย็นทันทีเพื่อให้ความร้อนลดลง", "เสียบปลั๊กไฟทิ้งไว้ทั้งวันเผื่อกลุ่มถัดไปเข้ามาใช้งานต่อได้ทันที", "พันสายไฟรอบหัวโลหะที่ยังร้อนจัดแล้วรีบเก็บใส่กล่องพลาสติกทันที"]}]'::jsonb, 4
) ON CONFLICT (id) DO UPDATE SET
  title = EXCLUDED.title,
  content_md = EXCLUDED.content_md,
  image_url = EXCLUDED.image_url,
  resources_json = EXCLUDED.resources_json,
  quiz_questions_json = EXCLUDED.quiz_questions_json,
  pass_score = EXCLUDED.pass_score,
  updated_at = now();

INSERT INTO public.lms_worksheets (
  id, grade, lesson_id, title, instructions, published, published_rooms,
  max_auto_score, max_written_score, max_total_score, schema_json, rubric_json
) VALUES (
  'M1_W05', 'ม.1', 'M1_L05', 'ใบงานที่ 5 : นักสำรวจปัญหา & นักสร้างสรรค์ของเล่นรีไซเคิล (กลไกอย่างง่าย)', 'ออกแบบของเล่นหรือของใช้รีไซเคิลตามกระบวนการออกแบบเชิงวิศวกรรม บันทึกตาราง ตรวจสอบความปลอดภัย และถ่ายภาพชิ้นงานส่งในระบบ',
  false, ARRAY['ทั้งหมด'],
  4, 6, 10,
  '[{"id": "w5_sec1", "type": "section_header", "label": "ตอนที่ 1 : นักสำรวจปัญหาห้องเรียน & วางแผนออกแบบ"}, {"id": "w5_design_table", "type": "table_fill", "label": "ตารางระบุปัญหา ชื่อสิ่งประดิษฐ์ และวัสดุรีไซเคิลที่เลือก", "required": true, "points": 3, "grading": "ai_rubric", "columns": [{"key": "problem", "label": "ปัญหาที่กลุ่มต้องการแก้", "placeholder": "เช่น โต๊ะเรียนไม่มีที่เก็บปากกา"}, {"key": "invention", "label": "ชื่อสิ่งประดิษฐ์ของเรา", "placeholder": "เช่น กล่องจัดระเบียบอัจฉริยะ"}, {"key": "material", "label": "วัสดุเหลือใช้และสมบัติเด่น", "placeholder": "เช่น กล่องนม (เบา กันน้ำ พับง่าย)"}], "presetRows": [{"problem": "", "invention": "", "material": ""}]}, {"id": "w5_sec2", "type": "section_header", "label": "ตอนที่ 2 : ความปลอดภัยเครื่องมือช่าง & อัปโหลดภาพชิ้นงาน (อจท. หน้า 39–45)"}, {"id": "w5_safety_q", "type": "choice_multi", "label": "เลือกกฎความปลอดภัยที่ต้องปฏิบัติในการสร้างชิ้นงาน (เลือกทุกข้อที่ถูก)", "options": ["ส่งกรรไกรด้านด้ามจับ", "เก็บปลอกมีดคัตเตอร์หลังใช้", "ถอดปลั๊กปืนกาวเมื่อเลิกใช้", "วิ่งถือกรรไกรข้ามห้องเพื่อความเร็ว"], "required": true, "points": 2, "grading": "auto"}, {"id": "w5_step_q", "type": "choice_single", "label": "ขั้นตอนแรกสุดของกระบวนการออกแบบเชิงวิศวกรรม 6 ขั้นคือข้อใด?", "options": ["ระบุปัญหา", "ลงมือสร้างทันที", "นำเสนอผลงาน"], "required": true, "points": 2, "grading": "auto"}, {"id": "w5_sketch_desc", "type": "long_text", "label": "อธิบายแบบร่าง 2 มิติ (ขนาด กว้าง x ยาว และจุดติดตั้งกลไกหรือช่องเจาะ)", "placeholder": "กว้าง ... ซม. ยาว ... ซม. ประกอบส่วนกลไกตรง...", "required": true, "points": 1, "grading": "ai_rubric"}, {"id": "w5_craft_photo", "type": "image_upload", "label": "ถ่ายรูปภาพร่าง 2 มิติ หรือชิ้นงานรีไซเคิลของกลุ่ม (ระบบย่อขนาดอัตโนมัติ <= 300 KB)", "required": false, "points": 0, "grading": "teacher"}, {"id": "w5_sec3", "type": "section_header", "label": "ตอนที่ 3 : สะท้อนคิดหลังปฏิบัติการ (Reflection & AAR)", "description": "เขียนสรุปสิ่งที่ได้เรียนรู้และความรู้สึกหลังปฏิบัติกิจกรรม (ประเมินด้านคุณลักษณะ A : 2 คะแนน)"}, {"id": "w5_aar_proud", "type": "long_text", "label": "1. สิ่งที่ฉันทำสำเร็จและภูมิใจที่สุดในคาบนี้คืออะไร?", "placeholder": "เล่าสิ่งที่ทำสำเร็จ ปัญหาที่แก้ได้ หรือทักษะใหม่ที่ได้เรียนรู้ในคาบนี้...", "required": true, "points": 2, "grading": "ai_rubric"}, {"id": "w5_aar_feel", "type": "choice_single", "label": "2. ความรู้สึกหลังทำกิจกรรมในคาบนี้", "options": ["สนุกและทำได้จริง", "พอใช้ เข้าใจส่วนใหญ่", "อยากให้ครูช่วยอธิบายเพิ่มเติม"], "required": true, "points": 0}]'::jsonb, '[{"block_id": "w5_design_table", "title": "ระบุปัญหา สิ่งประดิษฐ์ และสมบัติวัสดุ", "kpa_dim": "P", "max_score": 3, "grading_owner": "ai", "criteria_levels": {"excellent": "ปัญหา-ชิ้นงาน-สมบัติวัสดุสอดคล้องกันดีเยี่ยม", "good": "ระบุครบ 3 ช่องแต่สมบัติวัสดุยังสั้น", "improve": "ระบุไม่ครบหรือไม่สอดคล้อง"}}, {"block_id": "w5_sketch_desc", "title": "อธิบายแบบร่าง 2 มิติและสัดส่วน", "kpa_dim": "P", "max_score": 1, "grading_owner": "ai", "criteria_levels": {"excellent": "ระบุขนาดและตำแหน่งโครงสร้างชัดเจน", "good": "อธิบายรูปแบบชิ้นงานได้", "improve": "ไม่อธิบายรายละเอียด"}}, {"block_id": "w5_aar_proud", "title": "สะท้อนคิด AAR ท้ายคาบ", "kpa_dim": "A", "max_score": 2, "grading_owner": "ai", "criteria_levels": {"excellent": "สะท้อนการร่วมมือและความปลอดภัยชัดเจน", "good": "สะท้อนคิดตรงกิจกรรม", "improve": "สั้นเกินไป"}}]'::jsonb
) ON CONFLICT (id) DO UPDATE SET
  title = EXCLUDED.title,
  instructions = EXCLUDED.instructions,
  max_auto_score = EXCLUDED.max_auto_score,
  max_written_score = EXCLUDED.max_written_score,
  max_total_score = EXCLUDED.max_total_score,
  schema_json = EXCLUDED.schema_json,
  rubric_json = EXCLUDED.rubric_json,
  updated_at = now();

INSERT INTO public.lms_lessons (
  id, grade, unit_no, unit_title, lesson_no, title, indicators,
  summary_md, cover_image_url, resources_json, pre_exam_id, post_exam_id,
  published, published_rooms, require_worksheet_for_post
) VALUES (
  'M1_L06', 'ม.1', 3, 'หน่วยที่ 3 : กลไกของเล่นรีไซเคิล วงจรไฟฟ้า LED และเซนเซอร์แสง', 6,
  'การ์ดไฟกระพริบ LED วิเศษ & สำรวจเซนเซอร์ IoT ใกล้ตัว', 'ว 4.1 ม.1/5, ว 4.1 ม.1/1', '### สรุปสาระสำคัญ (อ้างอิง อจท. น.3 หน้า 46+ กรณีศึกษาหมวกจักรยานอัจฉริยะ & PhET DC)
- **หลอดไฟ LED (Light Emitting Diode):** ยอมให้กระแสไฟฟ้าไหลได้เพียงทิศทางเดียว **ขายาว = ขั้วบวก (+)** และ **ขาสั้น = ขั้วลบ (-)** หากต่อสลับขั้วไฟจะไม่สว่าง (ปลอดภัยกับถ่านกระดุม 3V)
- **เซนเซอร์แสง (LDR — Light Dependent Resistor):** ตรวจวัดความเข้มแสงรอบตัว ใช้เป็น **Input** ในระบบโคมไฟถนนอัจฉริยะ เมื่อฟ้ามืดระบบจะสั่งเปิดไฟ (**Output**) อัตโนมัติ',
  'illustrations/m1-l06.svg', '[{"title": "PhET — ชุดทดลองจำลองวงจรไฟฟ้ากระแสตรง (DC)", "url": "https://phet.colorado.edu/th/simulations/circuit-construction-kit-dc", "provider": "PhET Colorado", "type": "practice", "description": "ทดลองต่อถ่าน สวิตช์ และหลอดไฟแบบโต้ตอบฟรีบนเว็บ"}, {"title": "Tinkercad Circuits — จำลองต่อวงจร LED และเซนเซอร์ LDR", "url": "https://www.tinkercad.com/circuits", "provider": "Autodesk Tinkercad", "type": "practice", "description": "ทดลองต่อวงจรอิเล็กทรอนิกส์และเซนเซอร์เสมือนจริง"}, {"title": "สสวท. Project 14 — ไฟฟ้าและอิเล็กทรอนิกส์เบื้องต้น ม.1", "url": "https://proj14.ipst.ac.th/m1/m1-dt/", "provider": "สสวท. Project 14", "type": "video", "description": "บทที่ 5 กลไก ไฟฟ้า และอิเล็กทรอนิกส์เบื้องต้น"}]'::jsonb,
  'M1_P06_PRE', 'M1_P06_POST',
  false, ARRAY['ทั้งหมด'], false
) ON CONFLICT (id) DO UPDATE SET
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
  'M1_L06_T1', 'M1_L06', 1, 'หัวข้อที่ 1 : หลักการต่อวงจรหลอดไฟ LED 3V อย่างปลอดภัย',
  '#### รู้จักขั้วของหลอด LED
- **ขายาว (Anode):** ต่อกับด้าน **ขั้วบวก (+)** ของถ่านกระดุม 3V (ด้านเรียบที่มีเครื่องหมาย +)
- **ขาสั้น (Cathode):** ต่อกับด้าน **ขั้วลบ (-)** ของถ่านกระดุม 3V (ด้านที่มีลายขรุขระ)
- **วงจรปิด vs วงจรเปิด:** เมื่อกดสวิตช์กระดาษให้ครบวงจร (วงจรปิด) กระแสไฟไหลผ่าน LED ทำให้ไฟสว่าง!', 'illustrations/m1-l06.svg', '[{"title": "ทดลองต่อวงจรไฟฟ้าบน PhET DC", "url": "https://phet.colorado.edu/th/simulations/circuit-construction-kit-dc", "provider": "PhET", "type": "practice", "description": "ลองสลับขั้วและเปิด-ปิดสวิตช์ด้วยตัวเอง"}]'::jsonb,
  '[{"id": "q1", "question": "ข้อใดระบุขั้วของหลอดไฟ LED ได้ถูกต้องที่สุด?", "choices": ["ขายาวคือขั้วบวก (+) และขาสั้นคือขั้วลบ (-) กระแสไหลทางเดียว", "ขายาวคือขั้วลบ (-) และขาสั้นคือขั้วบวก (+) กระแสไหลทางเดียว", "ทั้งสองขามีความยาวเท่ากันและสามารถต่อสลับขั้วให้ไฟสว่างได้เสมอ", "ขายาวใช้สำหรับยึดติดกับกระดาษเท่านั้นไม่ได้ทำหน้าที่นำไฟฟ้าเลย"]}, {"id": "q2", "question": "หากนำขาสั้น (-) ของหลอด LED ไปแตะขั้วบวก (+) ของถ่าน 3V จะเกิดผลใด?", "choices": ["หลอดไฟ LED จะไม่สว่างเพราะต่อกลับขั้ว แต่ไม่ระเบิดแค่สลับขั้วใหม่", "หลอดไฟ LED จะสว่างจ้ามากกว่าปกติสองเท่าแล้วเปลี่ยนสีไปเรื่อยๆ", "ถ่านกระดุมจะชาร์จพลังงานไฟฟ้ากลับเข้าไปเพิ่มขึ้นเองโดยอัตโนมัติ", "กระดาษการ์ดจะเกิดประกายไฟลุกไหม้ทันทีแม้ใช้แรงดันเพียง 3 โวลต์"]}, {"id": "q3", "question": "สวิตช์กระดาษในการ์ดไฟ LED วิเศษทำหน้าที่ใดในวงจรไฟฟ้า?", "choices": ["ควบคุมการเปิด-ปิดวงจรเพื่อให้กระแสไฟฟ้าไหลครบวงจรเมื่อกดการ์ด", "ทำหน้าที่ผลิตพลังงานไฟฟ้าแทนถ่านกระดุม 3 โวลต์ในกรณีถ่านหมด", "ทำหน้าที่เปลี่ยนสีของแสงไฟ LED จากสีแดงเป็นสีน้ำเงินโดยอัตโนมัติ", "ทำหน้าที่ตรวจวัดอุณหภูมิของห้องเรียนแล้วส่งค่าขึ้นอินเทอร์เน็ต"]}, {"id": "q4", "question": "เหตุใดกิจกรรมในห้องเรียน ม.1 จึงใช้ถ่านกระดุม 3V แทนไฟบ้าน 220V?", "choices": ["เพราะแรงดันต่ำ 3V ปลอดภัยต่อนักเรียนไม่เกิดอันตรายจากไฟฟ้าดูด", "เพราะถ่านกระดุมสามารถจ่ายไฟให้เครื่องปรับอากาศทั้งห้องทำงานได้", "เพราะหลอด LED ขนาดเล็กไม่สามารถทำงานได้หากมีสวิตช์ตัดต่อวงจร", "เพราะไฟบ้าน 220V ไม่สามารถใช้กับหลอดไฟทุกชนิดภายในโรงเรียนได้"]}, {"id": "q5", "question": "เมื่อต่อวงจรครบแล้วไฟไม่ติด สิ่งแรกที่ควรตรวจสอบคือข้อใด?", "choices": ["ตรวจสอบการต่อขั้วบวก-ลบของหลอด LED และความแน่นของจุดสัมผัส", "โยนหลอด LED และถ่านกระดุมทั้งหมดทิ้งโดยไม่ต้องลองสลับขั้วก่อน", "นำสายไฟไปเสียบเข้ากับปลั๊กไฟผนังห้องเพื่อเพิ่มแรงดันให้สูงขึ้น", "ฉีกกระดาษการ์ดทิ้งทั้งหมดแล้วเปลี่ยนไปใช้สีเทียนระบายแทนหลอดไฟ"]}]'::jsonb, 4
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
  'M1_L06_T2', 'M1_L06', 2, 'หัวข้อที่ 2 : เซนเซอร์แสง LDR และระบบอัจฉริยะ (IoT เบื้องต้น)',
  '#### โคมไฟถนนอัจฉริยะทำงานแบบ IPO อย่างไร?
- **Input (ตัวป้อน):** เซนเซอร์แสง **LDR** ตรวจวัดปริมาณแสงสว่างจากดวงอาทิตย์
- **Process (กระบวนการ):** วงจรควบคุมเปรียบเทียบค่าแสง (ถ้ามืดกว่าเกณฑ์ → สั่งเปิดสวิตช์จ่ายไฟ)
- **Output (ผลผลิต):** โคมไฟถนนสว่างขึ้นอัตโนมัติในเวลากลางคืน และดับเองในตอนเช้า

#### เกร็ดเสริม อจท. หน้า 46+ : หมวกจักรยานอัจฉริยะ
ใช้ **ไฟ LED สัญญาณ** ร่วมกับ **เซนเซอร์** ช่วยเพิ่มความปลอดภัยให้นักปั่นในเวลากลางคืน', 'illustrations/m1-l06.svg', '[{"title": "Tinkercad Circuits — ทดลองเซนเซอร์แสง LDR", "url": "https://www.tinkercad.com/circuits", "provider": "Tinkercad", "type": "practice", "description": "ลองจำลองวงจรตรวจจับแสงสว่าง"}]'::jsonb,
  '[{"id": "q1", "question": "เซนเซอร์แสง LDR (Light Dependent Resistor) ทำหน้าที่รับข้อมูลประเภทใด?", "choices": ["ตรวจวัดความเข้มหรือปริมาณแสงสว่างของสภาพแวดล้อมโดยรอบ", "ตรวจวัดความเร็วลมและทิศทางของพายุฝนที่กำลังพัดผ่านโรงเรียน", "ตรวจวัดระดับความดังของเสียงพูดคุยภายในห้องประชุมของโรงเรียน", "ตรวจวัดน้ำหนักของรถยนต์ที่วิ่งผ่านบนสะพานข้ามแม่น้ำขนาดใหญ่"]}, {"id": "q2", "question": "ในระบบโคมไฟถนนอัจฉริยะ สิ่งใดทำหน้าที่เป็นตัวป้อน (Input)?", "choices": ["ความสว่างของแสงธรรมชาติที่เซนเซอร์แสง LDR ตรวจรับได้ในแต่ละช่วงเวลา", "แสงสว่างสีเหลืองนวลที่เปล่งออกมาจากหลอดไฟถนนในเวลากลางคืน", "เสาเหล็กความสูงมาตรฐานที่ตั้งเรียงรายอยู่บริเวณริมทางเท้าทั้งสองฝั่ง", "ค่าไฟฟ้าประจำเดือนที่เทศบาลต้องชำระให้แก่การไฟฟ้าส่วนภูมิภาค"]}, {"id": "q3", "question": "เมื่อนำมือไปบังแสงที่ตัวเซนเซอร์ LDR ของชุดสาธิต ผลผลิต (Output) ควรเป็นอย่างไร?", "choices": ["ระบบรับรู้ว่าสภาพแวดล้อมมืดลงจึงสั่งให้หลอดไฟ LED สว่างขึ้นอัตโนมัติ", "ระบบรับรู้ว่ามีแสงจ้ามากเกินไปจึงสั่งปิดสวิตช์ตัดไฟทันทีตลอดเวลา", "ระบบจะส่งเสียงเพลงปลุกตอนเช้าดังขึ้นแทนการเปิดหลอดไฟส่องสว่าง", "หลอดไฟ LED จะเปลี่ยนรูปร่างเป็นพัดลมระบายอากาศหมุนทำงานแทน"]}, {"id": "q4", "question": "หมวกจักรยานอัจฉริยะในหนังสือ อจท. ช่วยเพิ่มความปลอดภัยตอนกลางคืนด้วยสิ่งใด?", "choices": ["การติดตั้งไฟ LED สัญญาณและเซนเซอร์เพื่อให้รถคันหลังมองเห็นได้ชัดเจน", "การติดแผ่นกระจกเงาขนาดใหญ่ไว้ด้านหน้าหมวกเพื่อบังลมระหว่างปั่น", "การเพิ่มน้ำหนักหมวกให้หนักขึ้นหลายกิโลกรัมเพื่อลดความเร็วของรถ", "การติดลำโพงเปิดเพลงเสียงดังตลอดทางโดยไม่ต้องใส่ไฟส่องสว่างใดๆ"]}, {"id": "q5", "question": "ข้อใดคือตัวอย่างอุปกรณ์ IoT หรือระบบอัตโนมัติที่ใช้เซนเซอร์ในชีวิตประจำวัน?", "choices": ["ประตูอัตโนมัติหน้าร้านสะดวกซื้อที่เปิดเองเมื่อเซนเซอร์จับการเคลื่อนไหว", "กรรไกรเหล็กธรรมดาที่ต้องออกแรงบีบด้วยมือเพื่อตัดกระดาษทีละแผ่น", "ไม้บรรทัดพลาสติกความยาวสามสิบเซนติเมตรสำหรับขีดเส้นตรงในสมุด", "เก้าอี้ไม้สี่ขาแบบดั้งเดิมที่ไม่มีชิ้นส่วนไฟฟ้าหรือวงจรอิเล็กทรอนิกส์"]}]'::jsonb, 4
) ON CONFLICT (id) DO UPDATE SET
  title = EXCLUDED.title,
  content_md = EXCLUDED.content_md,
  image_url = EXCLUDED.image_url,
  resources_json = EXCLUDED.resources_json,
  quiz_questions_json = EXCLUDED.quiz_questions_json,
  pass_score = EXCLUDED.pass_score,
  updated_at = now();

INSERT INTO public.lms_worksheets (
  id, grade, lesson_id, title, instructions, published, published_rooms,
  max_auto_score, max_written_score, max_total_score, schema_json, rubric_json
) VALUES (
  'M1_W06', 'ม.1', 'M1_L06', 'ใบงานที่ 6 : การ์ดไฟกระพริบ LED วิเศษ & สำรวจเซนเซอร์ IoT ใกล้ตัว', 'บันทึกผลทดลองต่อวงจร LED 3V วิเคราะห์ระบบโคมไฟถนนอัจฉริยะแบบ IPO และตอบคำถามเกร็ดเสริม อจท.',
  false, ARRAY['ทั้งหมด'],
  4, 6, 10,
  '[{"id": "w6_sec1", "type": "section_header", "label": "ตอนที่ 1 : ทดลองต่อขั้วหลอด LED 3V"}, {"id": "w6_led_right", "type": "choice_single", "label": "เมื่อต่อขายาว LED (+) กับขั้วบวก (+) และขาสั้น (-) กับขั้วลบ (-) ของถ่าน 3V ผลคือ?", "options": ["ไฟสว่าง", "ไฟดับ"], "required": true, "points": 1, "grading": "auto"}, {"id": "w6_led_rev", "type": "choice_single", "label": "เมื่อสลับเอาขาสั้น LED (-) ไปแตะขั้วบวก (+) ของถ่าน 3V ผลคือ?", "options": ["ไฟสว่าง", "ไฟดับ"], "required": true, "points": 1, "grading": "auto"}, {"id": "w6_led_long", "type": "choice_single", "label": "หลักต่อวงจร 3V ปลอดภัย : ขายาวของหลอด LED คือขั้วใด?", "options": ["ขั้วบวก (+)", "ขั้วลบ (-)"], "required": true, "points": 1, "grading": "auto"}, {"id": "w6_helmet_q", "type": "choice_multi", "label": "เกร็ดเสริม อจท. หน้า 46+ : หมวกจักรยานอัจฉริยะใช้เทคโนโลยีใดช่วยให้ปลอดภัยตอนกลางคืน?", "options": ["ไฟ LED สัญญาณ", "เซนเซอร์", "เครื่องพิมพ์เลเซอร์"], "required": true, "points": 1, "grading": "auto"}, {"id": "w6_sec2", "type": "section_header", "label": "ตอนที่ 2 : นักสืบ IoT วิเคราะห์โคมไฟถนนอัจฉริยะ (LDR)"}, {"id": "w6_iot_table", "type": "table_fill", "label": "เติมระบบการทำงาน (IPO) ของโคมไฟถนนอัจฉริยะที่ใช้เซนเซอร์แสง LDR", "required": true, "points": 4, "grading": "ai_rubric", "columns": [{"key": "input", "label": "ตัวป้อน (Input / เซนเซอร์รับแสง)", "placeholder": "ระบุสิ่งที่เป็นตัวป้อน..."}, {"key": "process", "label": "กระบวนการ (Process / ตัดสินใจ)", "readOnly": true}, {"key": "output", "label": "ผลผลิต (Output / การแสดงผล)", "placeholder": "ระบุผลลัพธ์ที่เกิดขึ้น..."}], "presetRows": [{"input": "", "process": "ถ้ามืดแล้ว ให้เปิดสวิตช์จ่ายไฟอัตโนมัติ", "output": ""}]}, {"id": "w6_led_photo", "type": "image_upload", "label": "ถ่ายรูปการ์ดไฟ LED วิเศษที่ไฟสว่างแล้ว (ถ้ามี)", "required": false, "points": 0, "grading": "teacher"}, {"id": "w6_sec3", "type": "section_header", "label": "ตอนที่ 3 : สะท้อนคิดหลังปฏิบัติการ (Reflection & AAR)", "description": "เขียนสรุปสิ่งที่ได้เรียนรู้และความรู้สึกหลังปฏิบัติกิจกรรม (ประเมินด้านคุณลักษณะ A : 2 คะแนน)"}, {"id": "w6_aar_proud", "type": "long_text", "label": "1. สิ่งที่ฉันทำสำเร็จและภูมิใจที่สุดในคาบนี้คืออะไร?", "placeholder": "เล่าสิ่งที่ทำสำเร็จ ปัญหาที่แก้ได้ หรือทักษะใหม่ที่ได้เรียนรู้ในคาบนี้...", "required": true, "points": 2, "grading": "ai_rubric"}, {"id": "w6_aar_feel", "type": "choice_single", "label": "2. ความรู้สึกหลังทำกิจกรรมในคาบนี้", "options": ["สนุกและทำได้จริง", "พอใช้ เข้าใจส่วนใหญ่", "อยากให้ครูช่วยอธิบายเพิ่มเติม"], "required": true, "points": 0}]'::jsonb, '[{"block_id": "w6_iot_table", "title": "วิเคราะห์ระบบ IPO ของโคมไฟถนนอัจฉริยะ", "kpa_dim": "P", "max_score": 4, "grading_owner": "ai", "criteria_levels": {"excellent": "ระบุ Input (แสง/เซนเซอร์แสง LDR) และ Output (หลอดไฟสว่าง/ดับอัตโนมัติ) ถูกต้องครบถ้วน", "good": "ระบุได้ถูก 1 ช่องและอีกช่องใกล้เคียง", "improve": "ระบุไม่ตรงหลัก IPO"}}, {"block_id": "w6_aar_proud", "title": "สะท้อนคิด AAR ท้ายคาบ", "kpa_dim": "A", "max_score": 2, "grading_owner": "ai", "criteria_levels": {"excellent": "สะท้อนผลทดลอง LED และความเข้าใจ IoT ชัดเจน", "good": "สะท้อนคิดตรงกิจกรรม", "improve": "สั้นเกินไป"}}]'::jsonb
) ON CONFLICT (id) DO UPDATE SET
  title = EXCLUDED.title,
  instructions = EXCLUDED.instructions,
  max_auto_score = EXCLUDED.max_auto_score,
  max_written_score = EXCLUDED.max_written_score,
  max_total_score = EXCLUDED.max_total_score,
  schema_json = EXCLUDED.schema_json,
  rubric_json = EXCLUDED.rubric_json,
  updated_at = now();

INSERT INTO public.lms_lessons (
  id, grade, unit_no, unit_title, lesson_no, title, indicators,
  summary_md, cover_image_url, resources_json, pre_exam_id, post_exam_id,
  published, published_rooms, require_worksheet_for_post
) VALUES (
  'M1_L07', 'ม.1', 4, 'หน่วยที่ 4 : แอนิเมชันและมินิเกมพัฒนาด้วย Scratch', 7,
  'แอนิเมชันตัวแรกใน Scratch (เสกแมวเต้น & เปลี่ยนคอสตูม)', 'ว 4.2 ม.1/2, ว 4.1 ม.1/3', '### สรุปสาระสำคัญ (อ้างอิง อจท. น.2 หน้า 44–46 & สสวท. Project 14 บทที่ 4)
- **Scratch 3.0** คือโปรแกรมเขียนโค้ดแบบลากต่อบล็อกสี ลดข้อผิดพลาดจากการพิมพ์คำสั่ง
- **ส่วนประกอบหลัก:** ตัวละคร (**Sprite**), ฉากหลัง (**Backdrop**), เวที (**Stage**)
- **4 กลุ่มบล็อกสีสำคัญ:** Events (สีเหลือง — ธงเขียว), Control (สีส้ม — `forever`, `wait`), Motion (สีน้ำเงิน — `move 10 steps`, `if on edge, bounce`), Looks (สีม่วง — `next costume`), Sound (สีชมพู — `play sound`)',
  'illustrations/m1-l07.svg', '[{"title": "Scratch 3.0 Online Editor — สร้างแอนิเมชันทันทีไม่ต้องติดตั้ง", "url": "https://scratch.mit.edu/projects/editor/", "provider": "MIT Scratch", "type": "practice", "description": "เปิดเวที Scratch 3.0 ลากต่อบล็อกสร้างตัวละครเคลื่อนไหวได้ทันที"}, {"title": "สสวท. Project 14 — การโปรแกรมด้วย Scratch ม.1", "url": "https://proj14.ipst.ac.th/m1/m1-cs/", "provider": "สสวท. Project 14", "type": "video", "description": "บทที่ 4 รู้จัก Scratch และการวนซ้ำ"}]'::jsonb,
  'M1_P07_PRE', 'M1_P07_POST',
  false, ARRAY['ทั้งหมด'], false
) ON CONFLICT (id) DO UPDATE SET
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
  'M1_L07_T1', 'M1_L07', 1, 'หัวข้อที่ 1 : เวที Scratch, ตัวละคร (Sprite) และบล็อกการเคลื่อนที่',
  '#### คำศัพท์พื้นฐานบนเวที Scratch 3.0
- **Sprite (สไปรต์):** ตัวละครหรือวัตถุที่สั่งงานได้ (เริ่มต้นคือเจ้าแมว Scratch)
- **Backdrop (แบ็กดรอป):** ภาพฉากหลังของเวที
- **ชุดคำสั่งแมวเดินเด้งขอบเวที:**
  `when green flag clicked` → `forever` → `move 10 steps` → `if on edge, bounce`', 'illustrations/m1-l07.svg', '[{"title": "เปิดเวที Scratch 3.0 ออนไลน์", "url": "https://scratch.mit.edu/projects/editor/", "provider": "MIT Scratch", "type": "practice", "description": "ทดลองลากบล็อก Motion และ Control"}]'::jsonb,
  '[{"id": "q1", "question": "ในโปรแกรม Scratch 3.0 คำว่า ''Sprite (สไปรต์)'' หมายถึงส่วนประกอบใด?", "choices": ["ตัวละครหรือวัตถุบนเวทีที่เราสามารถวางบล็อกคำสั่งควบคุมได้", "ภาพพื้นหลังขนาดเต็มหน้าจอที่ไม่สามารถเดินเคลื่อนที่ไปมาได้", "ปุ่มธงสีเขียวด้านบนสุดที่ใช้กดเริ่มการทำงานของโปรแกรมทั้งหมด", "แถบเมนูด้านบนสุดที่ใช้สำหรับเปลี่ยนภาษาของหน้าจอโปรแกรม"]}, {"id": "q2", "question": "ข้อดีของการเขียนโปรแกรมแบบลากต่อบล็อกสีใน Scratch คือข้อใด?", "choices": ["ช่วยลดข้อผิดพลาดจากการพิมพ์คำสั่งผิดตัวสะกดและแยกหมวดหมู่ได้ง่าย", "ช่วยให้คอมพิวเตอร์ไม่ต้องใช้ไฟฟ้าในระหว่างเปิดหน้าเว็บใช้งาน", "ช่วยแปลงไฟล์เอกสารรายงานให้กลายเป็นรูปถ่ายความละเอียดสูงอัตโนมัติ", "ช่วยเปิดดูรหัสผ่านของเพื่อนที่ใช้งานเครื่องคอมพิวเตอร์เครื่องเดียวกัน"]}, {"id": "q3", "question": "บล็อก ''if on edge, bounce'' ในกลุ่ม Motion ทำหน้าที่ใด?", "choices": ["สั่งให้ตัวละครเด้งกลับทิศทางเมื่อเดินไปชนขอบของเวทีแสดงผล", "สั่งให้ตัวละครหายตัวไปจากหน้าจอทันทีเมื่อคลิกปุ่มธงสีเขียว", "สั่งให้โปรแกรมปิดตัวเองและบันทึกไฟล์ลงในเครื่องโดยอัตโนมัติ", "สั่งให้เปลี่ยนภาพฉากหลังเป็นภาพถัดไปทุกครั้งที่กดปุ่มเว้นวรรค"]}, {"id": "q4", "question": "บล็อก ''when green flag clicked'' อยู่ในกลุ่มบล็อกสีใด?", "choices": ["กลุ่ม Events สีเหลือง ทำหน้าที่กำหนดเหตุการณ์เริ่มต้นการทำงาน", "กลุ่ม Motion สีน้ำเงิน ทำหน้าที่ควบคุมพิกัดและการเดินของตัวละคร", "กลุ่ม Sound สีชมพู ทำหน้าที่เล่นเสียงดนตรีและปรับระดับความดัง", "กลุ่ม Looks สีม่วง ทำหน้าที่สลับชุดคอสตูมและเปลี่ยนขนาดตัวละคร"]}, {"id": "q5", "question": "หากต้องการให้แมวเดินไปเรื่อยๆ อย่างต่อเนื่องไม่หยุด ควรครอบด้วยบล็อกใด?", "choices": ["บล็อก forever (วนซ้ำตลอดไป) จากกลุ่มคำสั่ง Control สีส้ม", "บล็อก stop all (หยุดทั้งหมด) จากกลุ่มคำสั่ง Control สีส้ม", "บล็อก hide (ซ่อนตัวละคร) จากกลุ่มคำสั่ง Looks สีม่วงเข้ม", "บล็อก clear sound effects จากกลุ่มคำสั่ง Sound สีชมพู"]}]'::jsonb, 4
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
  'M1_L07_T2', 'M1_L07', 2, 'หัวข้อที่ 2 : การสลับชุดคอสตูม (Looks) และใส่เสียงดนตรี (Sound)',
  '#### ทำให้ตัวละครดูเหมือนกำลังเต้นหรือวิ่งจริง!
- ใช้บล็อก **`next costume`** (กลุ่ม Looks สีม่วง) สลับท่าทางของตัวละคร
- คั่นด้วย **`wait 0.2 secs`** (กลุ่ม Control) เพื่อไม่ให้สลับท่าเร็วเกินจนตาดูไม่ทัน
- เพิ่มเสียงจังหวะสนุกๆ ด้วย **`play sound ...`** (กลุ่ม Sound สีชมพู)
- ไฟล์โปรเจกต์ Scratch 3.0 จะบันทึกด้วยนามสกุล **`.sb3`**', 'illustrations/m1-l07.svg', '[{"title": "Project 14 — รู้จักคำสั่ง Looks และ Sound ใน Scratch", "url": "https://proj14.ipst.ac.th/m1/m1-cs/", "provider": "สสวท.", "type": "video", "description": "สร้างแอนิเมชันสลับคอสตูมพร้อมเสียง"}]'::jsonb,
  '[{"id": "q1", "question": "บล็อกคำสั่งใดที่ใช้เปลี่ยนท่าทางของตัวละครให้ดูเหมือนกำลังเดินหรือเต้น?", "choices": ["บล็อก next costume ในกลุ่ม Looks เพื่อสลับไปยังชุดภาพถัดไป", "บล็อก set rotation style ในกลุ่ม Motion เพื่อล็อกแนวแกนนอน", "บล็อก change volume by ในกลุ่ม Sound เพื่อเพิ่มเสียงดนตรี", "บล็อก reset timer ในกลุ่ม Sensing เพื่อล้างค่าตัวจับเวลาใหม่"]}, {"id": "q2", "question": "เหตุใดจึงต้องวางบล็อก ''wait 0.2 secs'' คู่กับ ''next costume'' ในลูป forever?", "choices": ["เพื่อหน่วงเวลาให้การสลับท่าทางดูเป็นธรรมชาติไม่เร็วเกินจนมองไม่ทัน", "เพื่อให้โปรแกรมหยุดทำงานถาวรหลังจากเปลี่ยนท่าทางครบหนึ่งครั้ง", "เพื่อให้คอมพิวเตอร์พักเครื่องและลดความสว่างของหน้าจอลงอัตโนมัติ", "เพื่อให้เสียงดนตรีหยุดเล่นชั่วคราวทุกครั้งที่ตัวละครเดินถึงกลางเวที"]}, {"id": "q3", "question": "บล็อกสำหรับเพิ่มเสียงเพลงหรือเสียงเอฟเฟกต์อยู่ในหมวดสีใดของ Scratch?", "choices": ["หมวด Sound สีชมพู-ม่วงอ่อน สำหรับควบคุมการเล่นเสียงและระดับเสียง", "หมวด Motion สีน้ำเงิน สำหรับสั่งเคลื่อนที่และหมุนองศาของตัวละคร", "หมวด Events สีเหลือง สำหรับตรวจจับการกดปุ่มบนแป้นพิมพ์หรือธงเขียว", "หมวด Operators สีเขียว สำหรับบวก ลบ คูณ หาร และสุ่มตัวเลขในเกม"]}, {"id": "q4", "question": "ไฟล์โปรเจกต์ที่บันทึกจากโปรแกรม Scratch 3.0 มีนามสกุลไฟล์ใด?", "choices": ["นามสกุล .sb3 สำหรับเปิดแก้ไขและรันโปรเจกต์ต่อใน Scratch 3.0", "นามสกุล .docx สำหรับเปิดแก้ไขเอกสารข้อความใน Microsoft Word", "นามสกุล .xlsx สำหรับสร้างตารางคำนวณตัวเลขใน Microsoft Excel", "นามสกุล .mp3 สำหรับเปิดฟังเฉพาะไฟล์เสียงเพลงโดยไม่มีภาพเคลื่อนไหว"]}, {"id": "q5", "question": "หากต้องการให้แมวเดินพร้อมเปิดเสียงเพลงไปด้วยกันโดยไม่สะดุดควรจัดสคริปต์อย่างไร?", "choices": ["แยกสคริปต์ออกเป็น 2 ชุดที่เริ่มต้นด้วยธงเขียว (when green flag clicked) พร้อมกัน", "นำบล็อกเล่นเพลงยาวๆ ไปแทรกไว้ก่อนคำสั่งเดินเพียงชุดเดียวแล้วรอจนเพลงจบ", "ลบบล็อก forever ออกจากคำสั่งเดินทั้งหมดแล้วกดคลิกธงเขียวซ้ำด้วยมือเอง", "เปลี่ยนตัวละครแมวให้กลายเป็นฉากหลังเพื่อลดภาระการประมวลผลของเวที"]}]'::jsonb, 4
) ON CONFLICT (id) DO UPDATE SET
  title = EXCLUDED.title,
  content_md = EXCLUDED.content_md,
  image_url = EXCLUDED.image_url,
  resources_json = EXCLUDED.resources_json,
  quiz_questions_json = EXCLUDED.quiz_questions_json,
  pass_score = EXCLUDED.pass_score,
  updated_at = now();

INSERT INTO public.lms_worksheets (
  id, grade, lesson_id, title, instructions, published, published_rooms,
  max_auto_score, max_written_score, max_total_score, schema_json, rubric_json
) VALUES (
  'M1_W07', 'ม.1', 'M1_L07', 'ใบงานที่ 7 : แอนิเมชันตัวแรกใน Scratch (เสกแมวเต้น & เปลี่ยนคอสตูม)', 'สร้างแอนิเมชันตัวละครเดินเด้งขอบเวทีพร้อมสลับคอสตูมและเสียงดนตรีใน Scratch 3.0 แล้วเติมข้อมูลในใบงานออนไลน์',
  false, ARRAY['ทั้งหมด'],
  4, 6, 10,
  '[{"id": "w7_sec1", "type": "section_header", "label": "ตอนที่ 1 : เปิดเวที Scratch & เสกแมวเดินเด้งขอบเวที"}, {"id": "w7_sprite_backdrop", "type": "short_text", "label": "ตัวละคร (Sprite) และฉากหลัง (Backdrop) ที่ฉันเลือกใช้คือ", "placeholder": "Sprite: ... | Backdrop: ...", "required": true, "points": 2, "grading": "ai_rubric"}, {"id": "w7_edge_fill", "type": "short_text", "label": "เติมคำภาษาอังกฤษในบล็อกเดินเด้งขอบเวที : if on ________, bounce", "placeholder": "พิมพ์คำภาษาอังกฤษ 1 คำ", "required": true, "points": 2, "grading": "auto_exact"}, {"id": "w7_sec2", "type": "section_header", "label": "ตอนที่ 2 : สลับชุดคอสตูม & กลุ่มบล็อกสีใน Scratch (อจท. หน้า 44–46)"}, {"id": "w7_costume_q", "type": "choice_single", "label": "บล็อกคำสั่งใดใช้สลับท่าเต้นของตัวละครในกลุ่ม Looks?", "options": ["next costume", "move 10 steps", "play sound"], "required": true, "points": 2, "grading": "auto"}, {"id": "w7_sound_file", "type": "short_text", "label": "เสียงดนตรีที่ฉันใส่ในแอนิเมชัน และชื่อไฟล์ (.sb3) ที่บันทึก", "placeholder": "เสียง: ... | ชื่อไฟล์: M1_...sb3", "required": true, "points": 2, "grading": "ai_rubric"}, {"id": "w7_scratch_url", "type": "artifact_link", "label": "ลิงก์โปรเจกต์ Scratch ของฉัน (ถ้าแชร์ออนไลน์)", "placeholder": "https://scratch.mit.edu/projects/...", "required": false, "points": 0, "grading": "teacher"}, {"id": "w7_sec3", "type": "section_header", "label": "ตอนที่ 3 : สะท้อนคิดหลังปฏิบัติการ (Reflection & AAR)", "description": "เขียนสรุปสิ่งที่ได้เรียนรู้และความรู้สึกหลังปฏิบัติกิจกรรม (ประเมินด้านคุณลักษณะ A : 2 คะแนน)"}, {"id": "w7_aar_proud", "type": "long_text", "label": "1. สิ่งที่ฉันทำสำเร็จและภูมิใจที่สุดในคาบนี้คืออะไร?", "placeholder": "เล่าสิ่งที่ทำสำเร็จ ปัญหาที่แก้ได้ หรือทักษะใหม่ที่ได้เรียนรู้ในคาบนี้...", "required": true, "points": 2, "grading": "ai_rubric"}, {"id": "w7_aar_feel", "type": "choice_single", "label": "2. ความรู้สึกหลังทำกิจกรรมในคาบนี้", "options": ["สนุกและทำได้จริง", "พอใช้ เข้าใจส่วนใหญ่", "อยากให้ครูช่วยอธิบายเพิ่มเติม"], "required": true, "points": 0}]'::jsonb, '[{"block_id": "w7_sprite_backdrop", "title": "เลือก Sprite และ Backdrop", "kpa_dim": "P", "max_score": 2, "grading_owner": "ai", "criteria_levels": {"excellent": "ระบุครบทั้งตัวละครและฉากหลังชัดเจน", "good": "ระบุได้ 1 อย่าง", "improve": "ไม่ระบุ"}}, {"block_id": "w7_sound_file", "title": "เพิ่มเสียงดนตรีและบันทึกไฟล์ .sb3", "kpa_dim": "P", "max_score": 2, "grading_owner": "ai", "criteria_levels": {"excellent": "ระบุทั้งชื่อเสียงและชื่อไฟล์ .sb3 ชัดเจน", "good": "ระบุได้บางส่วน", "improve": "ไม่ระบุ"}}, {"block_id": "w7_aar_proud", "title": "สะท้อนคิด AAR ท้ายคาบ", "kpa_dim": "A", "max_score": 2, "grading_owner": "ai", "criteria_levels": {"excellent": "สะท้อนความภูมิใจและสิ่งที่เรียนรู้จาก Scratch ชัดเจน", "good": "สะท้อนคิดตรงกิจกรรม", "improve": "สั้นเกินไป"}}]'::jsonb
) ON CONFLICT (id) DO UPDATE SET
  title = EXCLUDED.title,
  instructions = EXCLUDED.instructions,
  max_auto_score = EXCLUDED.max_auto_score,
  max_written_score = EXCLUDED.max_written_score,
  max_total_score = EXCLUDED.max_total_score,
  schema_json = EXCLUDED.schema_json,
  rubric_json = EXCLUDED.rubric_json,
  updated_at = now();

INSERT INTO public.lms_lessons (
  id, grade, unit_no, unit_title, lesson_no, title, indicators,
  summary_md, cover_image_url, resources_json, pre_exam_id, post_exam_id,
  published, published_rooms, require_worksheet_for_post
) VALUES (
  'M1_L08', 'ม.1', 4, 'หน่วยที่ 4 : แอนิเมชันและมินิเกมพัฒนาด้วย Scratch', 8,
  'มินิเกมคณิต-วิทย์ใน Scratch (ตัวแปร Score & ปรับปรุงผลงาน)', 'ว 4.2 ม.1/2, ว 4.1 ม.1/4', '### สรุปสาระสำคัญ (อ้างอิง อจท. น.2 หน้า 55–63 & สสวท. Project 14)
- **ตัวแปร (Variable):** กล่องเก็บข้อมูลที่เปลี่ยนค่าได้ระหว่างโปรแกรมทำงาน เช่น `Score` (คะแนน) เริ่มเกมด้วย `set [Score] to 0` และเพิ่มคะแนนด้วย `change [Score] by 1`
- **เงื่อนไขทางเลือก (If-Then):** ตรวจสอบเหตุการณ์ เช่น `if <touching [Star]?> then change [Score] by 1`
- **Playtest & ปรับปรุงสมดุลเกม:** ให้ผู้เล่นจริงทดลองเล่นเพื่อหาบั๊ก (เช่น คะแนนเด้งรัวเกินจริง หรือเกมยาก/ง่ายเกินไป) แล้วปรับแก้',
  'illustrations/m1-l08.svg', '[{"title": "Scratch 3.0 Editor — สร้างมินิเกมเก็บคะแนน", "url": "https://scratch.mit.edu/projects/editor/", "provider": "MIT Scratch", "type": "practice", "description": "สร้างตัวแปร Score และใช้เงื่อนไข if-touching"}, {"title": "สสวท. Project 14 — ตัวแปรและการทำงานแบบมีทางเลือกใน Scratch", "url": "https://proj14.ipst.ac.th/m1/m1-cs/", "provider": "สสวท. Project 14", "type": "video", "description": "การใช้ Variable และคำสั่ง If-Then ใน Scratch"}]'::jsonb,
  'M1_P08_PRE', 'M1_P08_POST',
  false, ARRAY['ทั้งหมด'], false
) ON CONFLICT (id) DO UPDATE SET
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
  'M1_L08_T1', 'M1_L08', 1, 'หัวข้อที่ 1 : ตัวแปร (Variables) และเงื่อนไขทางเลือก (If-Then)',
  '#### ตัวแปร Score ในเกม Scratch (อจท. หน้า 56–60)
- **`set [Score] to 0`:** รีเซ็ตคะแนนกลับเป็น 0 ทุกครั้งที่เริ่มเกมใหม่
- **`change [Score] by 1`:** บวกคะแนนเพิ่มทีละ 1 เมื่อเก็บดาว/ผลไม้สำเร็จ
- **`if <touching [Star]?> then`:** ตรวจสอบเงื่อนไขว่าตัวละครชนดาวหรือไม่ (ต้องวางไว้ใน `forever` เพื่อให้เช็กตลอดเวลา!)', 'illustrations/m1-l08.svg', '[{"title": "Project 14 — ตัวแปรและเงื่อนไขใน Scratch ม.1", "url": "https://proj14.ipst.ac.th/m1/m1-cs/", "provider": "สสวท.", "type": "video", "description": "ตัวอย่างการใช้ Variable และ If-Then"}]'::jsonb,
  '[{"id": "q1", "question": "ตัวแปร (Variable) ในการเขียนโปรแกรมทำหน้าที่หลักอย่างไร?", "choices": ["ใช้เก็บและจดจำค่าข้อมูลที่สามารถเปลี่ยนแปลงได้ระหว่างโปรแกรมทำงาน", "ใช้เปลี่ยนสีพื้นหลังของเวทีเกมให้สว่างขึ้นเมื่อเล่นในห้องมืด", "ใช้บันทึกไฟล์วิดีโอหน้าจอระหว่างเล่นเกมส่งเข้าเครื่องคอมพิวเตอร์", "ใช้ล็อกแป้นพิมพ์ไม่ให้ผู้เล่นกดปุ่มลูกศรควบคุมทิศทางของตัวละคร"]}, {"id": "q2", "question": "เหตุใดจึงต้องวางคำสั่ง ''set [Score] to 0'' ไว้ใต้บล็อกธงเขียวตอนเริ่มเกม?", "choices": ["เพื่อรีเซ็ตคะแนนจากรอบการเล่นก่อนหน้าให้กลับมาเริ่มต้นที่ 0 เสมอ", "เพื่อสั่งให้คะแนนของเกมเพิ่มขึ้นทีละหนึ่งแต้มโดยอัตโนมัติทุกวินาที", "เพื่อซ่อนตัวเลขคะแนนไม่ให้แสดงบนมุมซ้ายบนของหน้าจอเวทีเกม", "เพื่อลบตัวแปร Score ออกจากโปรเจกต์เมื่อผู้เล่นกดปุ่มเริ่มเกมใหม่"]}, {"id": "q3", "question": "คำสั่ง ''if <touching [Star]?> then change [Score] by 1'' ทำงานอย่างไร?", "choices": ["ถ้าตัวละครสัมผัสโดนดาว ระบบจะบวกค่าตัวแปรคะแนนเพิ่มอีก 1 แต้ม", "ถ้าตัวละครไม่ชนดาว ระบบจะเปลี่ยนชื่อตัวแปรคะแนนให้กลายเป็นคำว่า Star", "เมื่อกดธงเขียว ดาวจะหายไปทันทีโดยที่ค่าคะแนนยังคงเป็นศูนย์เท่าเดิม", "ระบบจะลบคะแนนออกทีละหนึ่งแต้มทุกครั้งที่ตัวละครเดินผ่านกลางหน้าจอ"]}, {"id": "q4", "question": "ถ้าวางบล็อก ''if <touching [Star]?>'' ไว้นอกลูป forever จะเกิดปัญหาใด?", "choices": ["ระบบจะตรวจเช็กการชนแค่เสี้ยววินาทีแรกตอนกดธงเขียวแล้วไม่เช็กอีกเลย", "ระบบจะเพิ่มคะแนนรัวไม่หยุดแม้ว่าตัวละครจะยังไม่ได้เดินไปแตะดาว", "ตัวละครดาวจะขยายขนาดใหญ่ขึ้นจนเต็มหน้าจอเวทีโดยไม่สามารถย่อลงได้", "ปุ่มลูกศรบนแป้นพิมพ์ทั้งหมดจะไม่สามารถบังคับตัวละครแมวเดินได้อีก"]}, {"id": "q5", "question": "หากต้องการให้ดาววาปไปเกิดที่จุดใหม่ทันทีเมื่อถูกแมวเก็บควรเพิ่มบล็อกใดใน If?", "choices": ["บล็อก go to random position เพื่อให้ดาวสุ่มย้ายไปเกิดตำแหน่งใหม่ทันที", "บล็อก stop all เพื่อให้เกมหยุดทำงานทันทีตั้งแต่เก็บดาวดวงแรกได้", "บล็อก set Score to 0 เพื่อให้คะแนนถูกล้างกลับไปเริ่มต้นที่ศูนย์ใหม่", "บล็อก next backdrop เพื่อเปลี่ยนฉากหลังอย่างเดียวโดยดาวอยู่ที่เดิม"]}]'::jsonb, 4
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
  'M1_L08_T2', 'M1_L08', 2, 'หัวข้อที่ 2 : การทดสอบเกม (Playtest) และปรับปรุงสมดุลเกม',
  '#### ทำไมนักพัฒนาเกมต้องทำ Playtest?
- การให้เพื่อนลองเล่นจริง 30 วินาทีช่วยเผยจุดบกพร่องที่ผู้สร้างอาจมองไม่เห็น เช่น:
  - แมวชนดาวครั้งเดียวแต่คะแนนพุ่งทีละ 10 แต้ม (เพราะลืมย้ายดาวหรือใส่ `wait`)
  - ดาวตกเร็วเกินไปจนเก็บไม่ได้ หรือช้าเกินไปจนไม่ท้าทาย
- นำข้อเสนอแนะมาปรับค่าความเร็ว/ขนาดตัวละคร แล้วทดสอบซ้ำจนสมดุล!', 'illustrations/m1-l08.svg', '[{"title": "ปรับปรุงมินิเกมบน Scratch 3.0", "url": "https://scratch.mit.edu/projects/editor/", "provider": "MIT Scratch", "type": "practice", "description": "ทดลองปรับสมดุลความเร็วและคะแนนในเกมของคุณ"}]'::jsonb,
  '[{"id": "q1", "question": "วัตถุประสงค์หลักของการทำกิจกรรม Playtest ให้เพื่อนทดลองเล่นเกมคือข้อใด?", "choices": ["เพื่อค้นหาข้อบกพร่องและประเมินความยากง่ายก่อนนำมาปรับปรุงเกมให้ดีขึ้น", "เพื่อแข่งกันว่าใครสามารถกดปุ่มคีย์บอร์ดได้เสียงดังที่สุดในห้องเรียน", "เพื่อบังคับให้เพื่อนทุกคนเปลี่ยนมาใช้ตัวละครแมวแบบเดียวกันทั้งหมด", "เพื่อข้ามขั้นตอนการเขียนโค้ดโดยขอให้เพื่อนเป็นคนแก้โปรแกรมให้ทั้งหมด"]}, {"id": "q2", "question": "หากเพื่อนเล่นแล้วบอกว่าชนดาวครั้งเดียวแต่คะแนนเด้งรัวทีละหลายแต้มควรแก้อย่างไร?", "choices": ["สั่งให้ดาวสุ่มย้ายตำแหน่งทันทีหลังบวกคะแนนหรือหน่วงเวลาเล็กน้อย", "ลบตัวแปร Score ทิ้งทั้งหมดเพื่อไม่ให้มีตัวเลขคะแนนแสดงบนหน้าจอ", "ลดขนาดหน้าจอเบราว์เซอร์ให้เล็กลงจนมองไม่เห็นตัวเลขคะแนนด้านบน", "เปลี่ยนคำสั่ง change Score by 1 ให้กลายเป็น change Score by 10 แทน"]}, {"id": "q3", "question": "หากเพื่อนเสนอว่าเกมง่ายเกินไปไม่ตื่นเต้น วิธีปรับสมดุลใดเหมาะสมที่สุด?", "choices": ["เพิ่มความเร็วการเคลื่อนที่ของเป้าหมายหรือเพิ่มสิ่งกีดขวางที่ต้องหลบ", "ทำให้ปุ่มควบคุมเดินซ้ายและเดินขวาสลับทิศทางกันโดยไม่แจ้งผู้เล่น", "ปิดหน้าจอแสดงผลทุกห้าวินาทีเพื่อให้ผู้เล่นมองไม่เห็นตำแหน่งของดาว", "ตั้งค่าเริ่มต้นคะแนนให้ติดลบหนึ่งร้อยแต้มตั้งแต่ยังไม่เริ่มกดเล่นเกม"]}, {"id": "q4", "question": "การปรับปรุงชิ้นงานหลังได้รับคำติชมตรงกับขั้นตอนใดของกระบวนการออกแบบ?", "choices": ["ขั้นที่ 5 ทดสอบ ประเมินผล และปรับปรุงแก้ไขวิธีการแก้ปัญหา", "ขั้นที่ 1 ระบุปัญหาและความต้องการเบื้องต้นในชีวิตประจำวัน", "ขั้นที่ 2 รวบรวมข้อมูลและศึกษาสมบัติของวัสดุรีไซเคิลรอบตัว", "ขั้นที่ 6 นำเสนอผลงานรอบสุดท้ายโดยไม่ต้องกลับไปแก้ไขโค้ดแล้ว"]}, {"id": "q5", "question": "ท่าทีที่ดีของผู้สร้างเกมเมื่อรับฟังคำแนะนำจุดบกพร่องจากเพื่อนคือข้อใด?", "choices": ["รับฟังด้วยใจเปิดกว้าง จดบันทึกข้อบกพร่อง แล้วนำไปปรับปรุงโค้ดต่อ", "โต้เถียงว่าเพื่อนเล่นเกมไม่เก่งเองและไม่ยอมปรับแก้จุดบกพร่องใดๆ", "ลบโปรเจกต์เกมของตนเองทิ้งทันทีเพราะรู้สึกว่างานยังไม่สมบูรณ์แบบ", "แอบแก้ไขคะแนนของเพื่อนในใบงานให้ต่ำลงเพื่อให้เกมดูท้าทายมากขึ้น"]}]'::jsonb, 4
) ON CONFLICT (id) DO UPDATE SET
  title = EXCLUDED.title,
  content_md = EXCLUDED.content_md,
  image_url = EXCLUDED.image_url,
  resources_json = EXCLUDED.resources_json,
  quiz_questions_json = EXCLUDED.quiz_questions_json,
  pass_score = EXCLUDED.pass_score,
  updated_at = now();

INSERT INTO public.lms_worksheets (
  id, grade, lesson_id, title, instructions, published, published_rooms,
  max_auto_score, max_written_score, max_total_score, schema_json, rubric_json
) VALUES (
  'M1_W08', 'ม.1', 'M1_L08', 'ใบงานที่ 8 : มินิเกมคณิต-วิทย์ใน Scratch (ตัวแปร Score & ปรับปรุงผลงาน)', 'สร้างมินิเกมเก็บคะแนนด้วยตัวแปร Score และ If-Then จากนั้นจับคู่ Playtest และบันทึกผลปรับปรุงเกมลงใบงานออนไลน์',
  false, ARRAY['ทั้งหมด'],
  2, 8, 10,
  '[{"id": "w8_sec1", "type": "section_header", "label": "ตอนที่ 1 : อธิบายหน้าที่คำสั่งตัวแปร Score และเงื่อนไข If-Then"}, {"id": "w8_blocks_table", "type": "table_fill", "label": "อธิบายหน้าที่ของคำสั่งโปรแกรมใน Scratch ทั้ง 2 คำสั่ง", "required": true, "points": 4, "grading": "ai_rubric", "columns": [{"key": "cmd", "label": "คำสั่งโปรแกรมใน Scratch", "readOnly": true}, {"key": "role", "label": "ทำหน้าที่อะไรในเกม?", "placeholder": "อธิบายหน้าที่ของคำสั่งนี้..."}], "presetRows": [{"cmd": "set [Score] to 0", "role": ""}, {"cmd": "if touching [Star]? then change [Score] by 1", "role": ""}]}, {"id": "w8_sec2", "type": "section_header", "label": "ตอนที่ 2 : กิจกรรม Playtest ทดสอบและปรับปรุงสมดุลเกม (อจท. หน้า 55–63)"}, {"id": "w8_var_q", "type": "choice_single", "label": "ตัวแปร (Variable) ใน Scratch ทำหน้าที่ใด?", "options": ["เก็บและจำค่าข้อมูล เช่น คะแนน Score ที่เปลี่ยนแปลงได้", "เปลี่ยนสีฉากหลังของเวทีโดยอัตโนมัติ"], "required": true, "points": 2, "grading": "auto"}, {"id": "w8_playtest", "type": "long_text", "label": "บันทึกผล Playtest : ชื่อเพื่อนที่ทดสอบให้ แต้มที่ทำได้ และจุดบกพร่องที่พบพร้อมวิธีปรับปรุงสมดุลเกม", "placeholder": "เพื่อนชื่อ ... ทำได้ ... แต้ม พบจุดบกพร่องคือ ... และฉันปรับปรุงโดย ...", "required": true, "points": 2, "grading": "ai_rubric"}, {"id": "w8_scratch_url", "type": "artifact_link", "label": "ลิงก์มินิเกม Scratch ของฉัน (ถ้าแชร์ออนไลน์)", "placeholder": "https://scratch.mit.edu/projects/...", "required": false, "points": 0, "grading": "teacher"}, {"id": "w8_sec3", "type": "section_header", "label": "ตอนที่ 3 : สะท้อนคิดหลังปฏิบัติการ (Reflection & AAR)", "description": "เขียนสรุปสิ่งที่ได้เรียนรู้และความรู้สึกหลังปฏิบัติกิจกรรม (ประเมินด้านคุณลักษณะ A : 2 คะแนน)"}, {"id": "w8_aar_proud", "type": "long_text", "label": "1. สิ่งที่ฉันทำสำเร็จและภูมิใจที่สุดในคาบนี้คืออะไร?", "placeholder": "เล่าสิ่งที่ทำสำเร็จ ปัญหาที่แก้ได้ หรือทักษะใหม่ที่ได้เรียนรู้ในคาบนี้...", "required": true, "points": 2, "grading": "ai_rubric"}, {"id": "w8_aar_feel", "type": "choice_single", "label": "2. ความรู้สึกหลังทำกิจกรรมในคาบนี้", "options": ["สนุกและทำได้จริง", "พอใช้ เข้าใจส่วนใหญ่", "อยากให้ครูช่วยอธิบายเพิ่มเติม"], "required": true, "points": 0}]'::jsonb, '[{"block_id": "w8_blocks_table", "title": "อธิบายหน้าที่ set Score และ if-touching", "kpa_dim": "K", "max_score": 4, "grading_owner": "ai", "criteria_levels": {"excellent": "อธิบายถูกครบทั้ง 2 คำสั่งชัดเจน (รีเซ็ตคะแนนเป็น 0 และบวกเพิ่ม 1 เมื่อชนดาว)", "good": "อธิบายถูกชัดเจน 1 คำสั่งและอีกคำสั่งพอเข้าใจ", "improve": "อธิบายคลาดเคลื่อนหรือไม่ครบ"}}, {"block_id": "w8_playtest", "title": "บันทึกผล Playtest และการปรับปรุงสมดุล", "kpa_dim": "P", "max_score": 2, "grading_owner": "ai", "criteria_levels": {"excellent": "ระบุผู้ทดสอบ คะแนน จุดบกพร่อง และวิธีปรับปรุงชัดเจน", "good": "ระบุผลทดสอบได้แต่แนวทางปรับแก้ยังสั้น", "improve": "ไม่ระบุจุดปรับปรุง"}}, {"block_id": "w8_aar_proud", "title": "สะท้อนคิด AAR ท้ายคาบ", "kpa_dim": "A", "max_score": 2, "grading_owner": "ai", "criteria_levels": {"excellent": "สะท้อนการพัฒนาเกมและสิ่งที่เรียนรู้ชัดเจน", "good": "สะท้อนคิดตรงกิจกรรม", "improve": "สั้นเกินไป"}}]'::jsonb
) ON CONFLICT (id) DO UPDATE SET
  title = EXCLUDED.title,
  instructions = EXCLUDED.instructions,
  max_auto_score = EXCLUDED.max_auto_score,
  max_written_score = EXCLUDED.max_written_score,
  max_total_score = EXCLUDED.max_total_score,
  schema_json = EXCLUDED.schema_json,
  rubric_json = EXCLUDED.rubric_json,
  updated_at = now();

INSERT INTO public.lms_lessons (
  id, grade, unit_no, unit_title, lesson_no, title, indicators,
  summary_md, cover_image_url, resources_json, pre_exam_id, post_exam_id,
  published, published_rooms, require_worksheet_for_post
) VALUES (
  'M1_L09', 'ม.1', 5, 'หน่วยที่ 5 : ข้อมูลปฐมภูมิ ความปลอดภัยไซเบอร์ และมินิโชว์เคส', 9,
  'นักสำรวจข้อมูลปฐมภูมิ (Word) & สายลับจับภัยไซเบอร์', 'ว 4.2 ม.1/3, ว 4.2 ม.1/4', '### สรุปสาระสำคัญ (อ้างอิง อจท. น.3–4 หน้า 64–104 & ETDA 1212)
- **ข้อมูลปฐมภูมิ (Primary Data):** ข้อมูลที่เก็บรวบรวมเองจากแหล่งกำเนิดโดยตรง เช่น การสัมภาษณ์เพื่อน 5 คน แล้วสร้างตารางใน MS Word ด้วยเมนู **แทรก (Insert) → ตาราง (Table)**
- **การเลือกกราฟ:** **กราฟแท่ง** เหมาะเปรียบเทียบจำนวนระหว่างกลุ่ม, **กราฟวงกลม** เหมาะแสดงสัดส่วนร้อยละของทั้งหมด
- **ภัยไซเบอร์ Phishing & รหัสผ่านปลอดภัย (ETDA):** ยึดหลัก **หยุด • คิด • ตรวจสอบ** ห้ามกดลิงก์แจกเงินหรือขู่ปิดบัญชี ตั้งรหัสผ่านยาว **>= 8–12 ตัว** ผสม `A-Z, a-z, 0-9, @#!` และเปิด **2FA** หากพบภัยติดต่อ **1212 ETDA** หรือตำรวจไซเบอร์ **1441**',
  'illustrations/m1-l09.svg', '[{"title": "ETDA — แนวทางป้องกันภัย Phishing และตั้งรหัสผ่านปลอดภัย", "url": "https://www.etda.or.th/th/", "provider": "ETDA (1212)", "type": "article", "description": "หลัก หยุด-คิด-ตรวจสอบ และการตั้งรหัสผ่านปลอดภัยสำหรับเยาวชน"}, {"title": "สสวท. Project 14 — ข้อมูลและการประมวลผล + ความปลอดภัยออนไลน์ ม.1", "url": "https://proj14.ipst.ac.th/m1/m1-cs/", "provider": "สสวท. Project 14", "type": "video", "description": "บทที่ 5 ข้อมูลและการประมวลผล และบทที่ 6 การใช้เทคโนโลยีอย่างปลอดภัย"}]'::jsonb,
  'M1_P09_PRE', 'M1_P09_POST',
  false, ARRAY['ทั้งหมด'], false
) ON CONFLICT (id) DO UPDATE SET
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
  'M1_L09_T1', 'M1_L09', 1, 'หัวข้อที่ 1 : ข้อมูลปฐมภูมิ การสร้างตารางใน Word และการเลือกใช้กราฟ',
  '#### ข้อมูลปฐมภูมิ vs ข้อมูลทุติยภูมิ (อจท. หน้า 64–93)
- **ข้อมูลปฐมภูมิ (Primary Data):** เก็บเองโดยตรง เช่น เดินสัมภาษณ์เพื่อน 5 คน ทำแบบสอบถาม สำรวจวัดอุณหภูมิ
- **ข้อมูลทุติยภูมิ (Secondary Data):** นำข้อมูลที่ผู้อื่นเก็บรวบรวมไว้แล้วมาใช้ เช่น สถิติจากเว็บไซต์ราชการ

#### การสรุปด้วยตารางและกราฟ
- สร้างตารางใน MS Word: เมนู **แทรก (Insert) → ตาราง (Table)**
- **กราฟแท่ง (Bar Chart):** เปรียบเทียบจำนวน/คะแนนของแต่ละรายการ
- **กราฟวงกลม (Pie Chart):** แสดงสัดส่วนร้อยละเมื่อรวมกันเป็น 100%', 'illustrations/m1-l09.svg', '[{"title": "Project 14 — ข้อมูลและการประมวลผล ม.1", "url": "https://proj14.ipst.ac.th/m1/m1-dt/", "provider": "สสวท.", "type": "video", "description": "การรวบรวมข้อมูล ประมวลผล และนำเสนอด้วยแผนภูมิ"}]'::jsonb,
  '[{"id": "q1", "question": "ข้อใดคือตัวอย่างของ ''ข้อมูลปฐมภูมิ (Primary Data)''?", "choices": ["ผลสำรวจเมนูอาหารโปรดที่ได้จากการเดินสัมภาษณ์เพื่อนในห้องด้วยตนเอง", "สถิติจำนวนประชากรทั้งประเทศที่คัดลอกมาจากรายงานของกระทรวงมหาดไทย", "ตารางสรุปอุณหภูมิเฉลี่ยของปีก่อนที่ดาวน์โหลดจากเว็บไซต์ข่าวออนไลน์", "ตัวเลขยอดขายสมาร์ตโฟนทั่วโลกที่อ่านพบจากบทความในนิตยสารไอที"]}, {"id": "q2", "question": "เมนูใดใน Microsoft Word ที่ใช้สำหรับสร้างตารางสรุปผลสำรวจ?", "choices": ["เมนู แทรก (Insert) แล้วเลือกคำสั่ง ตาราง (Table) เพื่อกำหนดแถวและคอลัมน์", "เมนู ไฟล์ (File) แล้วเลือกคำสั่ง ปิดโปรแกรม (Close) เพื่อบันทึกงาน", "เมนู ตรวจทาน (Review) แล้วเลือกคำสั่ง นับจำนวนคำทั้งหมดในหน้าเอกสาร", "เมนู มุมมอง (View) แล้วเลือกคำสั่ง ย่อขนาดหน้ากระดาษให้เหลือสิบเปอร์เซ็นต์"]}, {"id": "q3", "question": "หากต้องการเปรียบเทียบจำนวนนักเรียนที่ชอบกีฬาแต่ละชนิด ควรใช้แผนภูมิใด?", "choices": ["กราฟแท่ง (Bar Chart) เพราะเปรียบเทียบความสูงและจำนวนแต่ละกลุ่มได้ชัดเจน", "แผนที่ภูมิประเทศเพราะแสดงความสูงต่ำของภูเขาและแม่น้ำในจังหวัด", "ผังงานสี่เหลี่ยมข้าวหลามตัดเพราะใช้แสดงเงื่อนไขการทำงานของโปรแกรม", "ตารางตัวเลขดิบยาวๆ โดยไม่ต้องจัดหมวดหมู่หรือสรุปผลรวมของข้อมูล"]}, {"id": "q4", "question": "กราฟวงกลม (Pie Chart) เหมาะสำหรับการนำเสนอข้อมูลลักษณะใดมากที่สุด?", "choices": ["แสดงสัดส่วนหรือร้อยละของส่วนย่อยแต่ละส่วนเทียบกับยอดรวมทั้งหมด", "แสดงการเปลี่ยนแปลงของอุณหภูมิรายชั่วโมงต่อเนื่องตลอดทั้งสัปดาห์", "แสดงลำดับขั้นตอนการเดินของหุ่นยนต์ในเขาวงกตทีละช่องอย่างละเอียด", "แสดงความสัมพันธ์ของตำแหน่งพิกัดแกน X และแกน Y ของตัวละครเกม"]}, {"id": "q5", "question": "การหาค่ามากที่สุด (Max) และค่าเฉลี่ย (Average) จากผลสำรวจจัดเป็นขั้นตอนใด?", "choices": ["การประมวลผลข้อมูลเพื่อให้ได้สารสนเทศที่พร้อมนำไปสรุปและตัดสินใจ", "การทำลายข้อมูลต้นฉบับทิ้งเพื่อป้องกันไม่ให้เพื่อนนำไปตรวจสอบซ้ำได้", "การตกแต่งสีพื้นหลังของเอกสารให้สวยงามโดยไม่ได้วิเคราะห์ตัวเลขเลย", "การสำรองข้อมูลลงแผ่นกระดาษโดยไม่ต้องคำนวณผลรวมใดๆ ทั้งสิ้น"]}]'::jsonb, 4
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
  'M1_L09_T2', 'M1_L09', 2, 'หัวข้อที่ 2 : สายลับจับกลโกง Phishing และเกราะรหัสผ่านปลอดภัย (ETDA)',
  '#### จับโป๊ะ Phishing (ฟิชชิ่ง) ตามแนวทาง ETDA
- **สัญญาณเตือน:** ข้อความเร่งด่วน แจกเงินรางวัลฟรี ขู่ว่าจะระงับบัญชี และแนบลิงก์แปลกปลอมให้กรอกรหัสผ่าน
- **วิธีรับมือ:** **หยุด • คิด • ตรวจสอบ** ห้ามกดลิงก์เด็ดขาด ให้เข้าเว็บไซต์ทางการด้วยตนเอง

#### เกราะรหัสผ่านปลอดภัย 4 ชั้น
1. ยาวอย่างน้อย **8–12 ตัวอักษร**
2. ผสม **A–Z, a–z, ตัวเลข 0–9 และสัญลักษณ์ (@#!)**
3. ไม่ใช้ข้อมูลเดาง่าย (วันเกิด เบอร์โทร `123456`) และ **ไม่ใช้ซ้ำทุกเว็บ**
4. เปิดการยืนยันตัวตน 2 ชั้น (**2FA / OTP**)', 'illustrations/m1-l09.svg', '[{"title": "ETDA — คู่มือป้องกันภัยฟิชชิ่งและตั้งรหัสผ่านปลอดภัย", "url": "https://www.etda.or.th/th/", "provider": "ETDA (1212)", "type": "article", "description": "ศูนย์ช่วยเหลือปัญหาออนไลน์ 1212 ETDA"}]'::jsonb,
  '[{"id": "q1", "question": "ได้รับ SMS ว่า ''ยินดีด้วย! คุณได้รับเงิน 100,000 บาท กดลิงก์กรอกรหัสรับเงินด่วน'' ควรทำอย่างไร?", "choices": ["ไม่กดลิงก์และไม่กรอกข้อมูลส่วนตัว เพราะเป็นกลโกง Phishing ของมิจฉาชีพ", "รีบกดลิงก์แล้วกรอกชื่อผู้ใช้กับรหัสผ่านทันทีเพราะกลัวหมดเขตรับรางวัล", "ส่งต่อข้อความพร้อมลิงก์ดังกล่าวให้เพื่อนทั้งห้องช่วยกันกดรับเงินด้วย", "ตอบกลับข้อความด้วยเลขบัตรประชาชนและรหัส OTP เพื่อยืนยันตัวตนก่อน"]}, {"id": "q2", "question": "ข้อใดคือตัวอย่างรหัสผ่านที่ปลอดภัยแข็งแกร่งที่สุดตามหลัก ETDA?", "choices": ["M@eTam#2569! (ยาวครบ ผสมพิมพ์ใหญ่ พิมพ์เล็ก ตัวเลข และสัญลักษณ์)", "12345678 (จำง่ายและพิมพ์ได้รวดเร็วด้วยนิ้วมือเดียวบนแป้นตัวเลข)", "somchai2556 (ใช้ชื่อจริงภาษาอังกฤษต่อท้ายด้วยปีพุทธศักราชที่เกิด)", "password (ใช้คำศัพท์ภาษาอังกฤษตัวพิมพ์เล็กที่ทุกคนรู้จักกันทั่วไป)"]}, {"id": "q3", "question": "เหตุใดจึงไม่ควรใช้รหัสผ่านชุดเดียวกันกับทุกเว็บไซต์และแอปพลิเคชัน?", "choices": ["เพราะหากเว็บหนึ่งถูกเจาะข้อมูล มิจฉาชีพจะนำรหัสไปเข้าบัญชีอื่นได้ทันที", "เพราะระบบอินเทอร์เน็ตไม่อนุญาตให้พิมพ์ตัวอักษรซ้ำกันในสองเว็บไซต์", "เพราะจะทำให้โทรศัพท์มือถือใช้พลังงานแบตเตอรี่หมดเร็วขึ้นกว่าเดิม", "เพราะเว็บไซต์จะลบชื่อผู้ใช้งานออกอัตโนมัติหากรหัสผ่านเหมือนแอปอื่น"]}, {"id": "q4", "question": "การเปิดใช้งาน 2FA (Two-Factor Authentication) ช่วยเพิ่มความปลอดภัยอย่างไร?", "choices": ["เพิ่มเกราะยืนยันตัวตนชั้นที่สอง เช่น รหัส OTP แม้คนอื่นรู้รหัสผ่านก็เข้าไม่ได้", "ช่วยเปลี่ยนรหัสผ่านสั้นๆ เพียงสี่ตัวอักษรให้ปลอดภัยเท่ากับรหัสยาวสิบสองตัว", "ช่วยให้ผู้ใช้งานสามารถล็อกอินเข้าบัญชีได้โดยไม่ต้องพิมพ์รหัสผ่านอีกเลย", "ช่วยบล็อกโฆษณาและเพิ่มความเร็วการดาวน์โหลดไฟล์วิดีโอในเบราว์เซอร์"]}, {"id": "q5", "question": "หากนักเรียนหรือผู้ปกครองประสบปัญหาภัยออนไลน์สามารถโทรปรึกษาสายด่วนใด?", "choices": ["ศูนย์ช่วยเหลือปัญหาออนไลน์ 1212 ETDA หรือสายด่วนตำรวจไซเบอร์ 1441", "หมายเลขแจ้งซ่อมไฟฟ้าดับประจำหมู่บ้านเพื่อขอให้ตัดสัญญาณอินเทอร์เน็ต", "โพสต์รหัสผ่านและเลขบัญชีธนาคารลงหน้าโซเชียลเพื่อให้คนอื่นช่วยเช็ก", "เก็บเงียบไว้คนเดียวไม่บอกผู้ปกครองหรือครูเพราะกลัวถูกตำหนิในภายหลัง"]}]'::jsonb, 4
) ON CONFLICT (id) DO UPDATE SET
  title = EXCLUDED.title,
  content_md = EXCLUDED.content_md,
  image_url = EXCLUDED.image_url,
  resources_json = EXCLUDED.resources_json,
  quiz_questions_json = EXCLUDED.quiz_questions_json,
  pass_score = EXCLUDED.pass_score,
  updated_at = now();

INSERT INTO public.lms_worksheets (
  id, grade, lesson_id, title, instructions, published, published_rooms,
  max_auto_score, max_written_score, max_total_score, schema_json, rubric_json
) VALUES (
  'M1_W09', 'ม.1', 'M1_L09', 'ใบงานที่ 9 : นักสำรวจข้อมูลปฐมภูมิ (Word) & สายลับจับภัยไซเบอร์', 'สรุปผลสำรวจข้อมูลปฐมภูมิเพื่อน 5 คน วิเคราะห์การ์ด Phishing และออกแบบสูตรรหัสลับจำลองปลอดภัย (ห้ามเขียนรหัสจริงของตนเอง!)',
  false, ARRAY['ทั้งหมด'],
  6, 4, 10,
  '[{"id": "w9_sec1", "type": "section_header", "label": "ตอนที่ 1 : นักสำรวจข้อมูลปฐมภูมิ & สร้างตารางสรุปใน MS Word"}, {"id": "w9_survey", "type": "short_text", "label": "หัวข้อที่สำรวจเพื่อน 5 คน พร้อมระบุค่ามากที่สุด / ยอดนิยมที่พบ", "placeholder": "หัวข้อ: ... | มากที่สุด/ยอดนิยม: ...", "required": true, "points": 1, "grading": "ai_rubric"}, {"id": "w9_word_menu", "type": "choice_single", "label": "คำสั่งสร้างตารางใน Microsoft Word คือเมนูใด?", "options": ["แทรก (Insert) -> ตาราง (Table)", "ไฟล์ -> ปิดโปรแกรม"], "required": true, "points": 1, "grading": "auto"}, {"id": "w9_chart_q", "type": "choice_single", "label": "เกร็ดเสริม อจท. 3.2 : ถ้าจะนำผลสำรวจเพื่อนไปเปรียบเทียบจำนวน ควรเลือกใช้กราฟใด?", "options": ["กราฟแท่ง", "กราฟวงกลม"], "required": true, "points": 1, "grading": "auto"}, {"id": "w9_sec2", "type": "section_header", "label": "ตอนที่ 2 : สายลับจับกลโกง Phishing & เกราะรหัสผ่านปลอดภัย (อจท. หน้า 96–104)"}, {"id": "w9_phish1", "type": "choice_single", "label": "ข้อความ ''ยินดีด้วย! คุณได้รับเงิน 100,000 บาท กดลิงก์กรอกรหัสรับเงินด่วน'' คือ?", "options": ["อันตราย มิจฉาชีพ! (Phishing)", "ปลอดภัย"], "required": true, "points": 1, "grading": "auto"}, {"id": "w9_phish2", "type": "choice_single", "label": "ข้อความ ''แจ้งเตือนประกาศวันปิดเทอมจากเว็บไซต์ทางการโรงเรียน'' คือ?", "options": ["อันตราย มิจฉาชีพ! (Phishing)", "ปลอดภัย"], "required": true, "points": 1, "grading": "auto"}, {"id": "w9_pwd_rules", "type": "choice_multi", "label": "เช็กสูตรเกราะรหัสผ่านปลอดภัย (เลือกทุกข้อที่ถูก)", "options": ["ยาว >= 8 ตัวอักษร", "ผสม A-Z, a-z, ตัวเลข และสัญลักษณ์ (@#!)", "ใช้เลขวันเกิดหรือ 123456 เพื่อให้จำง่าย"], "required": true, "points": 2, "grading": "auto"}, {"id": "w9_demo_pwd", "type": "short_text", "label": "ตัวอย่างรหัสลับจำลองปลอดภัยของฉัน (ห้ามใช้รหัสจริง! ต้องยาว >= 8 ตัว ผสมใหญ่-เล็ก-เลข-สัญลักษณ์)", "placeholder": "เช่น Cat#M1_2569!", "required": true, "points": 1, "grading": "ai_rubric"}, {"id": "w9_sec3", "type": "section_header", "label": "ตอนที่ 3 : สะท้อนคิดหลังปฏิบัติการ (Reflection & AAR)", "description": "เขียนสรุปสิ่งที่ได้เรียนรู้และความรู้สึกหลังปฏิบัติกิจกรรม (ประเมินด้านคุณลักษณะ A : 2 คะแนน)"}, {"id": "w9_aar_proud", "type": "long_text", "label": "1. สิ่งที่ฉันทำสำเร็จและภูมิใจที่สุดในคาบนี้คืออะไร?", "placeholder": "เล่าสิ่งที่ทำสำเร็จ ปัญหาที่แก้ได้ หรือทักษะใหม่ที่ได้เรียนรู้ในคาบนี้...", "required": true, "points": 2, "grading": "ai_rubric"}, {"id": "w9_aar_feel", "type": "choice_single", "label": "2. ความรู้สึกหลังทำกิจกรรมในคาบนี้", "options": ["สนุกและทำได้จริง", "พอใช้ เข้าใจส่วนใหญ่", "อยากให้ครูช่วยอธิบายเพิ่มเติม"], "required": true, "points": 0}]'::jsonb, '[{"block_id": "w9_survey", "title": "บันทึกผลสำรวจข้อมูลปฐมภูมิ", "kpa_dim": "P", "max_score": 1, "grading_owner": "ai", "criteria_levels": {"excellent": "ระบุหัวข้อและสรุปค่ามากที่สุด/ยอดนิยมชัดเจน", "good": "ระบุได้บางส่วน", "improve": "ไม่ระบุ"}}, {"block_id": "w9_demo_pwd", "title": "ออกแบบรหัสลับจำลองครบ 4 เงื่อนไข", "kpa_dim": "P", "max_score": 1, "grading_owner": "ai", "criteria_levels": {"excellent": "ยาว >= 8 ตัว มีครบ A-Z, a-z, 0-9 และสัญลักษณ์", "good": "ยาว >= 8 ตัวแต่ขาดองค์ประกอบ 1 อย่าง", "improve": "สั้นกว่า 8 ตัวหรือเดาง่าย"}}, {"block_id": "w9_aar_proud", "title": "สะท้อนคิด AAR ท้ายคาบ", "kpa_dim": "A", "max_score": 2, "grading_owner": "ai", "criteria_levels": {"excellent": "สะท้อนความตระหนักรู้ภัยไซเบอร์ชัดเจน", "good": "สะท้อนคิดตรงกิจกรรม", "improve": "สั้นเกินไป"}}]'::jsonb
) ON CONFLICT (id) DO UPDATE SET
  title = EXCLUDED.title,
  instructions = EXCLUDED.instructions,
  max_auto_score = EXCLUDED.max_auto_score,
  max_written_score = EXCLUDED.max_written_score,
  max_total_score = EXCLUDED.max_total_score,
  schema_json = EXCLUDED.schema_json,
  rubric_json = EXCLUDED.rubric_json,
  updated_at = now();

INSERT INTO public.lms_lessons (
  id, grade, unit_no, unit_title, lesson_no, title, indicators,
  summary_md, cover_image_url, resources_json, pre_exam_id, post_exam_id,
  published, published_rooms, require_worksheet_for_post
) VALUES (
  'M1_L10', 'ม.1', 5, 'หน่วยที่ 5 : ข้อมูลปฐมภูมิ ความปลอดภัยไซเบอร์ และมินิโชว์เคส', 10,
  'คลินิกปรับปรุงผลงาน & เทศกาลโชว์เคสสร้างสุข (Showcase)', 'ว 4.1 ม.1/4, ว 4.1 ม.1/3, ว 4.2 ม.1/4', '### สรุปสาระสำคัญ (อ้างอิง อจท. น.3 หน้า 58–59 & น.4 หน้า 105–115)
- **ขั้นทดสอบและปรับปรุงก่อนนำเสนอ:** ทดลองใช้งานจริงอย่างน้อย 3 รอบเพื่อค้นหาจุดอ่อนและซ่อมแซมให้พร้อมแสดง
- **ใบสรุป Portfolio 1 หน้า (PDF):** ระบุชื่อชิ้นงาน ปัญหาที่แก้ วิธีสร้าง ผลทดสอบ และ **ใส่เครดิตแหล่งอ้างอิง** ตามหลักจริยธรรมดิจิทัล
- **ตลาดนัดนวัตกรรม (Gallery Walk & AAR):** ฝึกเล่าผลงานกระชับภายใน 2 นาที แลกเปลี่ยนคำชื่นชม และสะท้อนสิ่งที่เรียนรู้ตลอดเทอม',
  'illustrations/m1-l10.svg', '[{"title": "สสวท. Project 14 — กรณีศึกษาการออกแบบและนำเสนอผลงาน ม.1", "url": "https://proj14.ipst.ac.th/m1/m1-dt/", "provider": "สสวท. Project 14", "type": "video", "description": "บทที่ 7 กรณีศึกษาการประยุกต์กระบวนการออกแบบเชิงวิศวกรรม"}]'::jsonb,
  'M1_P10_PRE', 'M1_P10_POST',
  false, ARRAY['ทั้งหมด'], false
) ON CONFLICT (id) DO UPDATE SET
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
  'M1_L10_T1', 'M1_L10', 1, 'หัวข้อที่ 1 : คลินิกทดสอบซ่อมแซมผลงานและจัดทำใบสรุป Portfolio',
  '#### ทำไมต้องทดสอบก่อนนำเสนอ? (อจท. หน้า 58)
- ช่วยค้นพบจุดอ่อนที่ซ่อนอยู่ (เช่น ถ่านหลวม โค้ดค้าง ชิ้นงานไม่แข็งแรง) แล้วซ่อมแซมได้ทันก่อนแสดงจริง
- สร้างความมั่นใจเมื่อต้องสาธิตสดต่อหน้าเพื่อนและครู

#### การบันทึกใบสรุปเป็น PDF & ความซื่อสัตย์ทางดิจิทัล
- การบันทึกเป็น **PDF** ทำให้การจัดหน้าและฟอนต์ไม่เพี้ยนเมื่อเปิดบนเครื่องอื่น
- ต้องตรวจสอบให้แน่ใจว่าภาพและข้อมูลทุกชิ้นมีสิทธิ์ใช้งานและใส่เครดิตอ้างอิงเรียบร้อย', 'illustrations/m1-l10.svg', '[{"title": "Project 14 — ขั้นทดสอบ ปรับปรุง และนำเสนอ ม.1", "url": "https://proj14.ipst.ac.th/m1/m1-dt/", "provider": "สสวท.", "type": "video", "description": "แนวทางการทดสอบชิ้นงานและการนำเสนออย่างมีประสิทธิภาพ"}]'::jsonb,
  '[{"id": "q1", "question": "การทดสอบชิ้นงานอย่างน้อย 3 รอบก่อนนำเสนอจริงมีประโยชน์อย่างไร?", "choices": ["ช่วยให้พบจุดอ่อนที่อาจเกิดซ้ำและซ่อมแซมให้พร้อมใช้งานอย่างมั่นใจ", "ช่วยให้เสียเวลามากขึ้นจนไม่ต้องเตรียมคำอธิบายสำหรับเล่าหน้าชั้น", "ช่วยให้ได้คะแนนเต็มโดยไม่ต้องสร้างชิ้นงานหรือทำใบสรุปผลงานเลย", "ช่วยให้สามารถซ่อนความเสียหายของชิ้นงานไม่ให้ครูมองเห็นในวันงาน"]}, {"id": "q2", "question": "ข้อดีของการบันทึกใบสรุป Portfolio จาก MS Word เป็นไฟล์ PDF คือข้อใด?", "choices": ["ช่วยล็อกรูปแบบฟอนต์และตำแหน่งรูปภาพไม่ให้คลาดเคลื่อนเมื่อเปิดเครื่องอื่น", "ช่วยแปลงข้อความภาษาไทยทั้งหมดให้กลายเป็นโปรแกรมเกม Scratch อัตโนมัติ", "ช่วยให้ผู้เปิดไฟล์ทุกคนสามารถลบชื่อเจ้าของผลงานออกได้ง่ายกว่าเดิม", "ช่วยเพิ่มขนาดไฟล์ให้ใหญ่ขึ้นหลายเท่าเพื่อให้ดูมีเนื้อหาเยอะกว่าเดิม"]}, {"id": "q3", "question": "องค์ประกอบสำคัญที่ควรมีในใบสรุป Portfolio 1 หน้าคือข้อใด?", "choices": ["ชื่อชิ้นงาน ปัญหาที่แก้ ขั้นตอน/หลักการทำงาน ภาพประกอบ และเครดิตอ้างอิง", "ชื่อเพื่อนทั้งโรงเรียนพร้อมเบอร์โทรศัพท์ส่วนตัวของทุกคนในระดับชั้น", "เนื้อเพลงยอดนิยมยาวเต็มหน้ากระดาษโดยไม่มีคำอธิบายชิ้นงานของตน", "ข้อความคัดลอกจากเว็บไซต์อื่นทั้งหมดโดยไม่ระบุชื่อผู้จัดทำและแหล่งที่มา"]}, {"id": "q4", "question": "การแสดงความซื่อสัตย์ทางดิจิทัลในใบสรุป Portfolio ทำได้อย่างไร?", "choices": ["ใช้ภาพที่มีสิทธิ์ถูกต้องและเขียนอ้างอิงแหล่งที่มาของข้อมูลทุกชิ้นชัดเจน", "นำภาพผลงานของรุ่นพี่ปีก่อนมาติดชื่อตนเองแทนเพื่อความสวยงาม", "ลบชื่อเว็บไซต์ต้นทางออกจากภาพเพื่อไม่ให้ใบสรุปมีตัวหนังสือรกเกินไป", "แต่งผลการทดสอบขึ้นมาเองว่าใช้งานได้ดีเยี่ยมทั้งที่ชิ้นงานยังเปิดไม่ติด"]}, {"id": "q5", "question": "หากพบว่าหลอด LED ในชิ้นงานติดๆ ดับๆ ระหว่างทดสอบรอบที่ 2 ควรทำอย่างไร?", "choices": ["ตรวจเช็กจุดเชื่อมต่อสายไฟกับถ่าน 3V แล้วซ่อมให้แน่นก่อนทดสอบซ้ำรอบที่ 3", "ปล่อยทิ้งไว้ตามเดิมแล้วหวังว่าในวันนำเสนอจริงไฟจะติดสว่างขึ้นมาเอง", "ถอดหลอด LED ออกทั้งหมดแล้วใช้ปากกาสีแดงระบายแทนแสงไฟบนการ์ด", "ยืมชิ้นงานของกลุ่มเพื่อนมาวางแสดงแทนผลงานของกลุ่มตนเองในวันโชว์เคส"]}]'::jsonb, 4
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
  'M1_L10_T2', 'M1_L10', 2, 'หัวข้อที่ 2 : การนำเสนอ 2 นาที, Gallery Walk และสะท้อนคิด AAR',
  '#### สูตรเล่าผลงานกระชับ 2 นาที (Pitching)
1. **ปัญหา:** ชิ้นงานนี้สร้างมาแก้ปัญหาอะไร?
2. **จุดเด่น:** ใช้หลักการเทคโนโลยี/โค้ด/กลไกอะไรบ้าง?
3. **สาธิตสด:** เปิดให้เพื่อนลองเล่นหรือดูการทำงานจริง

#### กิจกรรม Gallery Walk & AAR (After Action Review)
- เดินชมผลงานเพื่อน ให้คำชื่นชมที่เจาะจง (ชมว่าดีตรงไหน เพราะอะไร)
- สะท้อนคิด AAR: **สิ่งที่ทำได้ดี • สิ่งที่ควรพัฒนาต่อ • สิ่งที่ได้เรียนรู้**', 'illustrations/m1-l10.svg', '[{"title": "Project 14 — การนำเสนอผลงานเชิงวิศวกรรม ม.1", "url": "https://proj14.ipst.ac.th/m1/m1-dt/", "provider": "สสวท.", "type": "video", "description": "เทคนิคการนำเสนอและประเมินผลงาน"}]'::jsonb,
  '[{"id": "q1", "question": "การนำเสนอชิ้นงานภายในเวลา 2 นาทีควรลำดับประเด็นอย่างไรให้เข้าใจง่ายที่สุด?", "choices": ["เล่าปัญหาที่แก้ อธิบายหลักการทำงานเด่น แล้วสาธิตชิ้นงานจริงให้ชม", "อ่านประวัติส่วนตัวของสมาชิกทุกคนอย่างละเอียดจนหมดเวลาสองนาที", "เปิดชิ้นงานทิ้งไว้เงียบๆ โดยไม่อธิบายวัตถุประสงค์หรือวิธีใช้งานใดๆ", "อ่านข้อความทั้งหมดในหนังสือเรียนหน้าแรกจนถึงหน้าสุดท้ายอย่างรวดเร็ว"]}, {"id": "q2", "question": "ข้อใดคือตัวอย่างการให้คำชื่นชมในกิจกรรม Gallery Walk ที่มีคุณค่าที่สุด?", "choices": ["ชอบเกม Scratch ที่มีการนับคะแนนและเพิ่มเสียงเตือนเมื่อเก็บดาวทำให้สนุกมาก", "ชิ้นงานดูโอเคดีเหมือนของคนอื่นๆ แต่ไม่ได้ลองเล่นหรือดูรายละเอียดเลย", "ทำไมไม่ใช้สีแดงแทนสีน้ำเงิน ผลงานแบบนี้ยังไม่น่าสนใจเท่าของกลุ่มฉัน", "วางสติกเกอร์ให้คะแนนสุ่มๆ โดยไม่ต้องเดินไปฟังเพื่อนนำเสนอผลงาน"]}, {"id": "q3", "question": "กระบวนการ AAR (After Action Review) หลังจบกิจกรรมมีเป้าหมายเพื่อสิ่งใด?", "choices": ["ทบทวนสิ่งที่ทำสำเร็จ จุดที่ควรปรับปรุง และบทเรียนที่ได้เพื่อพัฒนาครั้งต่อไป", "จับผิดและลงโทษสมาชิกในกลุ่มที่ทำงานช้ากว่าเพื่อนคนอื่นในห้องเรียน", "จดจำคะแนนสอบของเพื่อนทั้งห้องเพื่อนำไปเปรียบเทียบกันนอกห้องเรียน", "เก็บอุปกรณ์เข้ากล่องให้เร็วที่สุดโดยไม่ต้องสรุปสิ่งที่ได้เรียนรู้ในคาบ"]}, {"id": "q4", "question": "เมื่อเพื่อนให้ข้อเสนอแนะเชิงสร้างสรรค์ระหว่าง Gallery Walk นักเรียนควรทำอย่างไร?", "choices": ["กล่าวขอบคุณและจดบันทึกข้อเสนอแนะไว้เป็นแนวทางพัฒนาผลงานต่อ", "แสดงสีหน้าไม่พอใจและรีบเก็บชิ้นงานหนีไม่ให้เพื่อนคนอื่นเข้ามาดูต่อ", "โต้แย้งทันทีว่าผลงานของตนเองสมบูรณ์แบบแล้วไม่มีจุดใดต้องแก้ไขอีก", "เดินไปให้คะแนนผลงานของเพื่อนคนนั้นต่ำๆ เพื่อเป็นการเอาคืนทันที"]}, {"id": "q5", "question": "ทักษะสำคัญที่ได้จากการทำโครงงานครบตั้งแต่แผนที่ 1 ถึงแผนที่ 10 คือข้อใด?", "choices": ["การคิดแก้ปัญหาอย่างเป็นระบบ การสร้างสรรค์เทคโนโลยี และการใช้สื่ออย่างมีจริยธรรม", "การท่องจำชื่อปุ่มคำสั่งทั้งหมดโดยไม่เคยทดลองลงมือปฏิบัติจริงด้วยตนเอง", "การคัดลอกผลงานจากอินเทอร์เน็ตมาส่งให้ทันเวลาโดยไม่ต้องทำความเข้าใจ", "การเล่นเกมออนไลน์ในห้องคอมพิวเตอร์โดยไม่สนใจจุดประสงค์การเรียนรู้"]}]'::jsonb, 4
) ON CONFLICT (id) DO UPDATE SET
  title = EXCLUDED.title,
  content_md = EXCLUDED.content_md,
  image_url = EXCLUDED.image_url,
  resources_json = EXCLUDED.resources_json,
  quiz_questions_json = EXCLUDED.quiz_questions_json,
  pass_score = EXCLUDED.pass_score,
  updated_at = now();

INSERT INTO public.lms_worksheets (
  id, grade, lesson_id, title, instructions, published, published_rooms,
  max_auto_score, max_written_score, max_total_score, schema_json, rubric_json
) VALUES (
  'M1_W10', 'ม.1', 'M1_L10', 'ใบงานที่ 10 : คลินิกปรับปรุงผลงาน & เทศกาลโชว์เคสสร้างสุข (Showcase)', 'ตรวจเช็กซ่อมแซมผลงานเอก ทำใบสรุป Portfolio 1 หน้า และบันทึกคำชื่นชมจากกิจกรรม Gallery Walk',
  false, ARRAY['ทั้งหมด'],
  4, 6, 10,
  '[{"id": "w10_sec1", "type": "section_header", "label": "ตอนที่ 1 : คลินิกซ่อมแซมผลงาน & ใบสรุป Portfolio (อจท. หน้า 58)"}, {"id": "w10_project_name", "type": "short_text", "label": "ชื่อชิ้นงานเอกของฉันที่จะโชว์วันนี้ (การ์ด LED / ของเล่นรีไซเคิล / เกม Scratch)", "placeholder": "ระบุชื่อชิ้นงานเอก...", "required": true, "points": 2, "grading": "ai_rubric"}, {"id": "w10_test_why", "type": "choice_multi", "label": "เกร็ดเสริม อจท. หน้า 58 : การทดสอบก่อนนำเสนอสำคัญอย่างไร? (เลือกทุกข้อที่ถูก)", "options": ["พบจุดอ่อนและซ่อมให้ดีขึ้น", "มั่นใจเวลาเล่าโชว์เพื่อน", "ทำให้ไม่ต้องทำใบสรุป Portfolio"], "required": true, "points": 2, "grading": "auto"}, {"id": "w10_integrity", "type": "choice_single", "label": "ความซื่อสัตย์ทางดิจิทัลในใบสรุป Portfolio ข้อใดถูกต้อง?", "options": ["ใช้ภาพ/เนื้อหาที่มีสิทธิ์และเขียนเครดิตแหล่งที่มาเรียบร้อย", "คัดลอกข้อมูลจากเว็บโดยไม่ระบุแหล่งที่มา"], "required": true, "points": 2, "grading": "auto"}, {"id": "w10_sec2", "type": "section_header", "label": "ตอนที่ 2 : ตลาดนัดนวัตกรรมสร้างสุข (Gallery Walk)"}, {"id": "w10_gallery_walk", "type": "long_text", "label": "ผลงานของเพื่อนที่ฉันประทับใจที่สุดคือของใคร และเพราะเหตุใด?", "placeholder": "ประทับใจผลงานของ ... เพราะ ...", "required": true, "points": 2, "grading": "ai_rubric"}, {"id": "w10_portfolio_link", "type": "artifact_link", "label": "ลิงก์ใบสรุป Portfolio PDF / ชิ้นงานออนไลน์ (ถ้ามี)", "placeholder": "https://drive.google.com/...", "required": false, "points": 0, "grading": "teacher"}, {"id": "w10_sec3", "type": "section_header", "label": "ตอนที่ 3 : สะท้อนคิดหลังปฏิบัติการ (Reflection & AAR)", "description": "เขียนสรุปสิ่งที่ได้เรียนรู้และความรู้สึกหลังปฏิบัติกิจกรรม (ประเมินด้านคุณลักษณะ A : 2 คะแนน)"}, {"id": "w10_aar_proud", "type": "long_text", "label": "1. สิ่งที่ฉันทำสำเร็จและภูมิใจที่สุดในคาบนี้คืออะไร?", "placeholder": "เล่าสิ่งที่ทำสำเร็จ ปัญหาที่แก้ได้ หรือทักษะใหม่ที่ได้เรียนรู้ในคาบนี้...", "required": true, "points": 2, "grading": "ai_rubric"}, {"id": "w10_aar_feel", "type": "choice_single", "label": "2. ความรู้สึกหลังทำกิจกรรมในคาบนี้", "options": ["สนุกและทำได้จริง", "พอใช้ เข้าใจส่วนใหญ่", "อยากให้ครูช่วยอธิบายเพิ่มเติม"], "required": true, "points": 0}]'::jsonb, '[{"block_id": "w10_project_name", "title": "ระบุชิ้นงานเอกที่ปรับปรุงพร้อมแสดง", "kpa_dim": "P", "max_score": 2, "grading_owner": "ai", "criteria_levels": {"excellent": "ระบุชื่อชิ้นงานเอกชัดเจนสอดคล้องกับแผนที่เรียน", "good": "ระบุชื่อชิ้นงานได้", "improve": "ไม่ระบุ"}}, {"block_id": "w10_gallery_walk", "title": "สะท้อนคำชื่นชม Gallery Walk แบบเจาะจง", "kpa_dim": "P", "max_score": 2, "grading_owner": "ai", "criteria_levels": {"excellent": "ระบุเจ้าของผลงานและเหตุผลชื่นชมที่เจาะจงชัดเจน", "good": "ระบุได้แต่เหตุผลสั้น", "improve": "ไม่ระบุเหตุผล"}}, {"block_id": "w10_aar_proud", "title": "สะท้อนคิด AAR ปิดภาคเรียน", "kpa_dim": "A", "max_score": 2, "grading_owner": "ai", "criteria_levels": {"excellent": "สะท้อนการเรียนรู้และความภาคภูมิใจตลอดกิจกรรมชัดเจน", "good": "สะท้อนคิดตรงกิจกรรม", "improve": "สั้นเกินไป"}}]'::jsonb
) ON CONFLICT (id) DO UPDATE SET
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
  'ม.1', 'TECH', '2569', '1',
  '{"worksheets":30,"post_tests":10,"unit_tests":10,"midterm":20,"final":30}'::jsonb,
  true,
  'โรงเรียนแม่ต๋ำตาดควันวิทยาคม',
  'การออกแบบและเทคโนโลยี & วิทยาการคำนวณ (ม.1)',
  'นายนิรุด ไชยเกษม'
) ON CONFLICT (grade, subject_code, academic_year, term) DO UPDATE SET
  teacher_name = EXCLUDED.teacher_name,
  updated_at = now();

INSERT INTO public.lms_announcements (grade, target_rooms, title, body_md, pinned, published)
SELECT 'ม.1', ARRAY['ทั้งหมด'],
  'ยินดีต้อนรับสู่ห้องเรียนออนไลน์ไร้กระดาษ ม.1 (Maetamwit LMS)',
  'นักเรียนเข้าเรียนทีละด่านตามลำดับดังนี้:\n1. ทำแบบทดสอบก่อนเรียน (Pre-Test)\n2. ศึกษาบทเรียนทีละหัวข้อย่อย แล้วทำแบบทดสอบผ่านด่าน 5 ข้อให้ได้อย่างน้อย **4/5 ข้อ** เพื่อปลดล็อกหัวข้อถัดไป\n3. พิมพ์คำตอบลง **ใบงานออนไลน์ไร้กระดาษ** และกดส่งในระบบได้ทันที\n4. ทำแบบทดสอบหลังเรียน (Post-Test) เพื่อดูคะแนนพัฒนาการของตนเอง',
  true, true
WHERE NOT EXISTS (
  SELECT 1 FROM public.lms_announcements WHERE title = 'ยินดีต้อนรับสู่ห้องเรียนออนไลน์ไร้กระดาษ ม.1 (Maetamwit LMS)'
);

COMMIT;
