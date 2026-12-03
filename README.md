# Maetamwit LMS (`maetamwit-lms`) — ห้องเรียนออนไลน์ไร้กระดาษ

เว็บแอปการเรียนการสอนออนไลน์แบบผ่านด่าน (Mastery Path) พร้อมใบงานไร้กระดาษ สมุดพกคะแนนแบบผสม (คะแนนดิบ + ตัดเกรด 0–4) และระบบตรวจข้อเขียน AI สองช่องทาง (**Antigravity** + **Cyrus Local Pull-Worker**) สำหรับโรงเรียนแม่ต๋ำตาดควันวิทยาคม

## ความสามารถหลัก
1. **Mastery Learning Path รายบทเรียน (ครบทั้ง ม.1, ม.2 และ ม.3 รวม 30 แผน 60 หัวข้อย่อย 300 ข้อสอบผ่านด่าน):**
   - ขั้น 1: แบบทดสอบก่อนเรียน (`Pre-Test` เชื่อมระบบสอบ `onet-cbt-supabase` เดิม — ม.1 `M1_P01_PRE`.., ม.2 `P01_PRE`.., ม.3 `M3_P01_PRE`..)
   - ขั้น 2: หัวข้อย่อยพร้อมเนื้อหาอ้างอิง **อจท. + สสวท. Project 14**, ภาพประกอบ SVG 30 ภาพ, แหล่งเรียนรู้เชื่อมโยง (`Code.org`, `Scratch`, `Tinkercad`, `Wokwi`, `Blynk`, `Blockly Games`, `เว็บฝึกพิมพ์สัมผัสไทย`) และ **ด่านทดสอบท้ายหัวข้อ 5 ข้อ (ต้องผ่าน ≥ 4/5 ข้อ)** จึงปลดล็อกหัวข้อถัดไป (ข้อสอบใหม่ 300 ข้อ ปรับความยาวตัวเลือกสมดุลทุกข้อ)
   - ขั้น 3: **ใบงานออนไลน์ไร้กระดาษ (30 ใบงาน)** นักเรียนพิมพ์คำตอบ ติ๊กตัวเลือก กรอกตาราง แนบลิงก์ หรืออัปโหลดภาพชิ้นงาน (ย่อขนาดอัตโนมัติ <= 300 KB) พร้อมพิมพ์ A4 ฟอนต์ **`TH SarabunPSK 16pt`**
   - ขั้น 4: แบบทดสอบหลังเรียน (`Post-Test`) เทียบพัฒนาการ Pre → Post
2. **หลังบ้านครู (`#/teacher`):**
   - เพิ่ม/แก้ไข/ปักหมุด **ประกาศหน้าสตรีม** (แนบลิงก์หรือ PDF/รูป)
   - เพิ่ม/แก้ไข **บทเรียน** และเปิด–ปิดสวิตช์รายห้อง + ปรับเกณฑ์ผ่านด่าน 4/5
   - **Visual Worksheet Builder** สร้าง/แก้ใบงานใหม่ได้เองโดยไม่ต้องแก้โค้ด
   - **คิวอนุมัติคะแนน AI** พร้อมปุ่มกดอนุมัติทั้งหมด หรือส่งกลับแก้ไข
   - **สมุดพกคะแนนแบบผสม (A + B):** ดึงรายชื่อจริงจาก `public.students`, ดูคะแนนดิบ + คำนวณน้ำหนักตัดเกรด `0–4`, ส่งออก Excel (CSV) และพิมพ์ ปพ.5 A4 (`TH SarabunPSK 16pt`)
3. **ระบบตรวจข้อเขียนด้วย Cyrus บนเครื่องครู (Offline-Tolerant Pull-Worker):**
   - เมื่อเครื่องครูปิดอยู่ งานนักเรียนจะรอใน Supabase สถานะ `pending_ai_grade` อย่างปลอดภัย
   - เมื่อเปิดเครื่องหรือรัน `scripts\start_cyrus_worker.bat` Cyrus จะดึงงานค้างมาตรวจอัตโนมัติด้วย Atomic Claim Lock กันตรวจซ้ำ

## การเริ่มต้นใช้งาน & Deploy
1. **รัน Migration และ Seed บน Supabase (`mpkmxhxvcoowemjfdhcu`):**
   - รัน `supabase/migrations/202612030001_init_lms_schema.sql`
   - รันไฟล์บทเรียนและใบงาน: `supabase/seed_m1_lms.sql`, `supabase/seed_m2_lms.sql`, `supabase/seed_m3_lms.sql`
   - รันไฟล์เฉลยส่วนตัว (สงวนสิทธิ์ไม่อัปโหลดขึ้น GitHub): `supabase/seed_m1_keys.sql`, `supabase/seed_m2_keys.sql`, `supabase/seed_m3_keys.sql`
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
