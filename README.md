# Maetamwit LMS (`maetamwit-lms`) — ห้องเรียนออนไลน์ไร้กระดาษ

เว็บแอปการเรียนการสอนออนไลน์แบบผ่านด่าน (Mastery Path) พร้อมใบงานไร้กระดาษ สมุดพกคะแนนแบบผสม (คะแนนดิบ + ตัดเกรด 0–4) และระบบตรวจข้อเขียน AI สองช่องทาง (**Antigravity** + **Cyrus Local Pull-Worker**) สำหรับโรงเรียนแม่ต๋ำตาดควันวิทยาคม

## ความสามารถหลัก
1. **แยกรายวิชาชัดเจน 4 รายวิชา + ระบบลงทะเบียนเรียนรายวิชา (`lms_student_courses`) รวม 45 แผน 90 หัวข้อย่อย 450 ข้อสอบผ่านด่าน:**
   - **วิชาวิทยาการคำนวณ (`TECH` — ม.1, ม.2, ม.3):** 30 แผน 60 หัวข้อย่อย 300 ข้อสอบผ่านด่าน 30 ใบงาน 30 ภาพ SVG เชื่อม Pre/Post-Test (`M1_P01_PRE`.., `P01_PRE`.., `M3_P01_PRE`..)
   - **วิชา Microsoft Word (`WORD` — ทุกระดับ):** 5 แผน 10 หัวข้อย่อย 50 ข้อสอบผ่านด่าน 5 ใบงาน 5 ภาพ SVG + ชุดข้อสอบ CBT 14 ชุด (Pre/Post 5 บท, เก็บคะแนน 2 หน่วย, กลางภาค, ปลายภาค) + ลิงก์เว็บฝึกพิมพ์สัมผัสไทย & มินิเกม 3 เกม
   - **วิชา Microsoft Excel (`EXCEL` — ทุกระดับ):** 5 แผน 10 หัวข้อย่อย 50 ข้อสอบผ่านด่าน 5 ใบงาน 5 ภาพ SVG + ชุดข้อสอบ CBT 14 ชุด (Pre/Post 5 บท, เก็บคะแนน 2 หน่วย, กลางภาค, ปลายภาค)
   - **วิชา Microsoft PowerPoint (`PPT` — ทุกระดับ):** 5 แผน 10 หัวข้อย่อย 50 ข้อสอบผ่านด่าน 5 ใบงาน 5 ภาพ SVG + ชุดข้อสอบ CBT 14 ชุด (Pre/Post 5 บท, เก็บคะแนน 2 หน่วย, กลางภาค, ปลายภาค)
   - นักเรียนล็อกอินครั้งเดียว เลือกลงทะเบียนเรียนแต่ละวิชาที่ต้องการ และติดตามผลคะแนน แยก Pre-Test / ใบงาน / Post-Test / เก็บคะแนนหน่วย / กลางภาค / ปลายภาค อิสระรายวิชา
   - **Mastery Learning Path:** หัวข้อย่อยพร้อมด่านทดสอบ 5 ข้อ (ต้องผ่าน ≥ 4/5 ข้อ, ข้อสอบใหม่ 450 ข้อ ปรับความยาวตัวเลือกสมดุลทุกข้อ) + **ใบงานออนไลน์ไร้กระดาษ (45 ใบงาน)** พร้อมพิมพ์ A4 ฟอนต์ **`TH SarabunPSK 16pt`**
2. **หลังบ้านครู (`#/teacher`):**
   - เพิ่ม/แก้ไข/ปักหมุด **ประกาศหน้าสตรีม** แยกรายวิชาและระดับชั้น (แนบลิงก์หรือ PDF/รูป)
   - เพิ่ม/แก้ไข **บทเรียน** และ **Visual Worksheet Builder** แยกรายวิชา (`TECH` / `WORD` / `EXCEL` / `PPT`)
   - **คิวอนุมัติคะแนน AI** กรองแยกรายวิชาได้ พร้อมปุ่มอนุมัติทั้งหมด หรือส่งกลับแก้ไข
   - **สมุดพกคะแนนแบบผสม (A + B) แยกรายวิชา:** ดึงรายชื่อจริงจาก `public.students` พร้อมแสดงสถานะ/จำนวนผู้ลงทะเบียนแต่ละวิชา คำนวณน้ำหนักตัดเกรด `0–4` อิสระรายวิชา ส่งออก Excel (CSV) และพิมพ์ ปพ.5 A4 (`TH SarabunPSK 16pt`)
3. **ระบบตรวจข้อเขียนด้วย Cyrus บนเครื่องครู (Offline-Tolerant Pull-Worker):**
   - เมื่อเครื่องครูปิดอยู่ งานนักเรียนจะรอใน Supabase สถานะ `pending_ai_grade` อย่างปลอดภัย
   - เมื่อเปิดเครื่องหรือรัน `scripts\start_cyrus_worker.bat` Cyrus จะดึงงานค้างมาตรวจอัตโนมัติด้วย Atomic Claim Lock กันตรวจซ้ำ

## การเริ่มต้นใช้งาน & Deploy
1. **รัน Migration และ Seed บน Supabase (`mpkmxhxvcoowemjfdhcu`) ตามลำดับ:**
   - รันโครงสร้างฐานข้อมูล:
     1. `supabase/migrations/202612030001_init_lms_schema.sql`
     2. `supabase/migrations/202612030002_add_subjects_and_enrollments.sql`
   - รันไฟล์บทเรียนและใบงาน (Public):
     3. `supabase/seed_m1_lms.sql`, `supabase/seed_m2_lms.sql`, `supabase/seed_m3_lms.sql`
     4. `supabase/seed_office_exams.sql` (ชุดข้อสอบ CBT 42 ชุดสำหรับ Word/Excel/PowerPoint)
     5. `supabase/seed_office_lms.sql` (15 บทเรียน 30 หัวข้อย่อย 15 ใบงาน สำหรับ Word/Excel/PowerPoint)
   - รันไฟล์เฉลยส่วนตัว (สงวนสิทธิ์ไม่อัปโหลดขึ้น GitHub):
     6. `supabase/seed_m1_keys.sql`, `supabase/seed_m2_keys.sql`, `supabase/seed_m3_keys.sql`
     7. `supabase/seed_office_exam_keys.sql`, `supabase/seed_office_keys.sql`
   - Deploy Edge Function `supabase/functions/lms-api` (`--no-verify-jwt`)
2. **ทดสอบบนเครื่อง:**
   ```powershell
   copy .env.example .env.local
   npm install
   npm test
   npm run dev
   ```
3. **เปิด Cyrus Local Grader Worker (เมื่อเปิดเครื่องครู):**
   ```powershell
   copy scripts\.env.worker.example scripts\.env.worker
   pip install -r scripts\requirements-worker.txt
   scripts\start_cyrus_worker.bat
   ```
   *(สามารถนำชอร์ตคัตของ `scripts\start_cyrus_worker.bat` ไปวางใน `shell:startup` ของ Windows เพื่อให้ Cyrus กวาดตรวจงานค้างอัตโนมัติทุกครั้งที่เปิดเครื่อง)*
