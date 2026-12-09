import { useMemo, useState } from 'react';
import {
  CheckCircle2,
  Cpu,
  FlaskConical,
  Keyboard,
  Layers,
  Play,
  RotateCcw,
  ShieldCheck,
  Sliders,
  Sparkles,
  Table2,
  Type,
} from 'lucide-react';

export type LabKind =
  | 'ipo'
  | 'typing'
  | 'logic'
  | 'loop'
  | 'circuit'
  | 'mechanics'
  | 'cyber'
  | 'excel'
  | 'word'
  | 'ppt';

export function resolveLabKind(topicId: string): LabKind {
  const id = (topicId || '').toUpperCase();
  if (id === 'M1_L01_T1') return 'ipo';
  if (id === 'M1_L01_T2' || id === 'WORD_L01_T1') return 'typing';
  if (id.startsWith('WORD_')) return 'word';
  if (id.startsWith('EXCEL_') || id.startsWith('M3_L06_') || id.startsWith('M3_L07_')) return 'excel';
  if (id.startsWith('PPT_') || id.startsWith('M2_L02_') || id.startsWith('M1_L10_') || id.startsWith('M3_L10_'))
    return 'ppt';
  if (id.startsWith('M1_L02_') || id.startsWith('M2_L05_') || id.startsWith('M3_L03_')) return 'logic';
  if (
    id.startsWith('M1_L03_') ||
    id.startsWith('M1_L07_') ||
    id.startsWith('M1_L08_') ||
    id.startsWith('M2_L06_')
  )
    return 'loop';
  if (
    id.startsWith('M1_L06_') ||
    id.startsWith('M2_L03_') ||
    id.startsWith('M2_L08_') ||
    id.startsWith('M3_L04_') ||
    id.startsWith('M3_L05_') ||
    id.startsWith('M3_L08_')
  )
    return 'circuit';
  if (
    id.startsWith('M1_L05_') ||
    id.startsWith('M2_L04_') ||
    id.startsWith('M2_L07_') ||
    id.startsWith('M2_L09_') ||
    id.startsWith('M3_L09_')
  )
    return 'mechanics';
  if (
    id.startsWith('M1_L04_') ||
    id.startsWith('M1_L09_') ||
    id.startsWith('M2_L01_') ||
    id.startsWith('M2_L10_') ||
    id.startsWith('M3_L01_') ||
    id.startsWith('M3_L02_')
  )
    return 'cyber';
  return 'ipo';
}

/* 1. IPO & Feedback System Simulator */
const IPO_DEVICES = [
  {
    name: 'หม้อหุงข้าวอัตโนมัติ',
    input: 'ข้าวสาร + น้ำ + ไฟฟ้า',
    process: 'ขดลวดความร้อนต้มน้ำจนเดือด',
    output: 'ข้าวสวยสุกพร้อมรับประทาน',
    feedback: 'เทอร์โมสตัทตรวจอุณหภูมิ > 100°C แล้วตัดเข้าสู่โหมดอุ่น',
  },
  {
    name: 'เครื่องปรับอากาศ',
    input: 'ไฟฟ้า + ค่าอุณหภูมิที่ตั้ง (25°C)',
    process: 'คอมเพรสเซอร์ดูดความร้อนและเป่าลมเย็น',
    output: 'อากาศเย็นสบายในห้องเรียน',
    feedback: 'เซนเซอร์วัดอุณหภูมิห้องถึง 25°C แล้วสั่งพักคอมเพรสเซอร์',
  },
  {
    name: 'ระบบรดน้ำแปลงผัก IoT',
    input: 'น้ำ + ค่าความชื้นดินจากเซนเซอร์',
    process: 'บอร์ดควบคุมเปิดวาล์วปั๊มน้ำเมื่อดินแห้ง',
    output: 'ละอองน้ำรดแปลงผักอัตโนมัติ',
    feedback: 'เมื่อความชื้นถึง 70% เซนเซอร์สั่งหยุดปั๊มทันที',
  },
  {
    name: 'พัดลมตั้งโต๊ะทั่วไป',
    input: 'ไฟฟ้า + กดปุ่มระดับแรงลม',
    process: 'มอเตอร์หมุนใบพัด',
    output: 'แรงลมพัดคลายร้อน',
    feedback: 'ไม่มีข้อมูลย้อนกลับ (ระบบเปิด — ต้องกดปิดเอง)',
  },
];

function IpoLab() {
  const [idx, setIdx] = useState(0);
  const [step, setStep] = useState<number>(3);
  const dev = IPO_DEVICES[idx];
  const hasFeedback = idx !== 3;

  return (
    <div className="space-y-3">
      <div className="flex flex-wrap gap-2">
        {IPO_DEVICES.map((d, i) => (
          <button
            key={d.name}
            type="button"
            onClick={() => {
              setIdx(i);
              setStep(3);
            }}
            className={`rounded-lg px-3 py-1.5 text-xs font-bold transition ${
              idx === i
                ? 'bg-indigo-600 text-white shadow-xs'
                : 'border border-slate-200 bg-white text-slate-700 hover:bg-slate-100'
            }`}
          >
            {d.name}
          </button>
        ))}
      </div>

      <div className="grid gap-2.5 sm:grid-cols-3">
        {[
          { k: 0, label: '1. ตัวป้อน (Input)', text: dev.input, color: 'border-sky-300 bg-sky-50 text-sky-950' },
          { k: 1, label: '2. กระบวนการ (Process)', text: dev.process, color: 'border-indigo-300 bg-indigo-50 text-indigo-950' },
          { k: 2, label: '3. ผลผลิต (Output)', text: dev.output, color: 'border-emerald-300 bg-emerald-50 text-emerald-950' },
        ].map((box) => (
          <button
            key={box.k}
            type="button"
            onClick={() => setStep(box.k)}
            className={`rounded-xl border-2 p-3 text-left transition ${box.color} ${
              step === box.k || step === 3 ? 'opacity-100 ring-2 ring-indigo-300' : 'opacity-50'
            }`}
          >
            <div className="text-[11px] font-extrabold uppercase tracking-wide">{box.label}</div>
            <div className="mt-1 text-xs font-semibold leading-relaxed">{box.text}</div>
          </button>
        ))}
      </div>

      <div
        className={`flex items-center justify-between gap-3 rounded-xl border px-3.5 py-2.5 text-xs ${
          hasFeedback
            ? 'border-amber-300 bg-amber-50 text-amber-950'
            : 'border-slate-200 bg-slate-100 text-slate-600'
        }`}
      >
        <div>
          <span className="font-bold">↺ ข้อมูลย้อนกลับ (Feedback): </span>
          {dev.feedback}
        </div>
        <button
          type="button"
          onClick={() => setStep((s) => (s + 1) % 4)}
          className="inline-flex shrink-0 items-center gap-1 rounded-lg bg-white px-2.5 py-1 text-[11px] font-bold text-indigo-700 shadow-xs hover:bg-indigo-50"
        >
          <Play className="h-3 w-3" /> ไล่ทีละขั้น
        </button>
      </div>
    </div>
  );
}

/* 2. Thai Home-Row Keyboard Explorer */
const HOME_KEYS = [
  { th: 'ฟ', en: 'A', finger: 'นิ้วก้อยซ้าย', hand: 'ซ้าย', color: 'bg-rose-100 border-rose-300 text-rose-900' },
  { th: 'ห', en: 'S', finger: 'นิ้วนางซ้าย', hand: 'ซ้าย', color: 'bg-amber-100 border-amber-300 text-amber-900' },
  { th: 'ก', en: 'D', finger: 'นิ้วกลางซ้าย', hand: 'ซ้าย', color: 'bg-emerald-100 border-emerald-300 text-emerald-900' },
  { th: 'ด', en: 'F', finger: 'นิ้วชี้ซ้าย (มีปุ่มนูน)', hand: 'ซ้าย', color: 'bg-sky-100 border-sky-400 text-sky-900' },
  { th: '่', en: 'J', finger: 'นิ้วชี้ขวา (มีปุ่มนูน)', hand: 'ขวา', color: 'bg-sky-100 border-sky-400 text-sky-900' },
  { th: 'า', en: 'K', finger: 'นิ้วกลางขวา', hand: 'ขวา', color: 'bg-emerald-100 border-emerald-300 text-emerald-900' },
  { th: 'ส', en: 'L', finger: 'นิ้วนางขวา', hand: 'ขวา', color: 'bg-amber-100 border-amber-300 text-amber-900' },
  { th: 'ว', en: ';', finger: 'นิ้วก้อยขวา', hand: 'ขวา', color: 'bg-rose-100 border-rose-300 text-rose-900' },
];

function TypingLab() {
  const [selected, setSelected] = useState(3);
  const [typed, setTyped] = useState('');
  const key = HOME_KEYS[selected];
  const target = 'ฟหกด่าสว';
  const matched = typed === target;

  return (
    <div className="space-y-3">
      <div className="grid grid-cols-4 gap-2 sm:grid-cols-8">
        {HOME_KEYS.map((k, i) => (
          <button
            key={k.en}
            type="button"
            onClick={() => setSelected(i)}
            className={`rounded-xl border-2 p-2 text-center transition ${k.color} ${
              selected === i ? 'scale-105 ring-2 ring-indigo-500 shadow-sm' : 'opacity-85 hover:opacity-100'
            }`}
          >
            <div className="text-lg font-extrabold">{k.th}</div>
            <div className="text-[10px] font-bold opacity-75">{k.en}</div>
          </button>
        ))}
      </div>

      <div className="flex flex-wrap items-center justify-between gap-2 rounded-xl border border-indigo-200 bg-indigo-50 px-3.5 py-2.5 text-xs text-indigo-950">
        <div>
          ปุ่ม <strong className="text-sm">"{key.th}" ({key.en})</strong> → ใช้{' '}
          <strong className="text-indigo-700">{key.finger}</strong> (มือ{key.hand})
        </div>
        <a
          href="https://kimman130gh.github.io/thai-typing-practice/"
          target="_blank"
          rel="noopener noreferrer"
          className="rounded-lg bg-indigo-600 px-3 py-1 text-[11px] font-bold text-white hover:bg-indigo-700"
        >
          เปิดเว็บฝึกพิมพ์ดีดโรงเรียน →
        </a>
      </div>

      <div className="flex flex-wrap items-center gap-2">
        <input
          type="text"
          value={typed}
          onChange={(e) => setTyped(e.target.value)}
          placeholder={`ลองพิมพ์แป้นเหย้า: ${target}`}
          className="min-w-0 flex-1 rounded-xl border border-slate-300 bg-white px-3 py-1.5 text-sm font-semibold text-slate-900 focus:border-indigo-500 focus:outline-none"
        />
        {matched && (
          <span className="inline-flex items-center gap-1 rounded-xl bg-emerald-100 px-3 py-1.5 text-xs font-bold text-emerald-800">
            <CheckCircle2 className="h-3.5 w-3.5" /> พิมพ์แป้นเหย้าถูกต้องครบ 8 ปุ่ม!
          </span>
        )}
      </div>
    </div>
  );
}

/* 3. Boolean Logic & If-Else Flowchart Simulator */
function LogicLab() {
  const [a, setA] = useState(true);
  const [b, setB] = useState(false);
  const [gate, setGate] = useState<'AND' | 'OR' | 'NOT'>('AND');
  const [score, setScore] = useState(65);

  const gateResult = gate === 'AND' ? a && b : gate === 'OR' ? a || b : !a;
  const passed = score >= 50;

  return (
    <div className="grid gap-3 md:grid-cols-2">
      <div className="rounded-xl border border-slate-200 bg-white p-3.5 space-y-2.5">
        <div className="text-xs font-bold text-slate-800">1) ทดลองเกตตรรกะ (Boolean Logic)</div>
        <div className="flex flex-wrap items-center gap-2">
          <button
            type="button"
            onClick={() => setA((v) => !v)}
            className={`rounded-lg px-2.5 py-1 text-xs font-bold ${
              a ? 'bg-emerald-600 text-white' : 'bg-slate-200 text-slate-700'
            }`}
          >
            A = {a ? 'จริง (1)' : 'เท็จ (0)'}
          </button>
          <select
            value={gate}
            onChange={(e) => setGate(e.target.value as 'AND' | 'OR' | 'NOT')}
            className="rounded-lg border border-slate-300 px-2 py-1 text-xs font-bold text-indigo-700"
          >
            <option value="AND">AND (และ)</option>
            <option value="OR">OR (หรือ)</option>
            <option value="NOT">NOT A (นิเสธ)</option>
          </select>
          {gate !== 'NOT' && (
            <button
              type="button"
              onClick={() => setB((v) => !v)}
              className={`rounded-lg px-2.5 py-1 text-xs font-bold ${
                b ? 'bg-emerald-600 text-white' : 'bg-slate-200 text-slate-700'
              }`}
            >
              B = {b ? 'จริง (1)' : 'เท็จ (0)'}
            </button>
          )}
        </div>
        <div
          className={`rounded-lg px-3 py-2 text-center text-xs font-extrabold ${
            gateResult ? 'bg-emerald-100 text-emerald-900' : 'bg-rose-100 text-rose-900'
          }`}
        >
          ผลลัพธ์ = {gateResult ? 'จริง (TRUE / 1)' : 'เท็จ (FALSE / 0)'}
        </div>
      </div>

      <div className="rounded-xl border border-slate-200 bg-white p-3.5 space-y-2">
        <div className="flex items-center justify-between text-xs font-bold text-slate-800">
          <span>2) ผังงานเงื่อนไข (If score ≥ 50)</span>
          <span className="rounded bg-indigo-100 px-2 py-0.5 text-indigo-800">คะแนน = {score}</span>
        </div>
        <input
          type="range"
          min={0}
          max={100}
          value={score}
          onChange={(e) => setScore(Number(e.target.value))}
          className="w-full accent-indigo-600"
        />
        <div className="flex items-center justify-between gap-2 text-xs">
          <span
            className={`flex-1 rounded-lg border px-2.5 py-1.5 text-center font-bold ${
              passed
                ? 'border-emerald-400 bg-emerald-100 text-emerald-900'
                : 'border-slate-200 bg-slate-50 text-slate-400'
            }`}
          >
            จริง → ผ่านเกณฑ์ ✅
          </span>
          <span
            className={`flex-1 rounded-lg border px-2.5 py-1.5 text-center font-bold ${
              !passed
                ? 'border-rose-400 bg-rose-100 text-rose-900'
                : 'border-slate-200 bg-slate-50 text-slate-400'
            }`}
          >
            เท็จ → ทบทวนใหม่ 🔁
          </span>
        </div>
      </div>
    </div>
  );
}

/* 4. Loop & Variable Counter Lab */
function LoopLab() {
  const [repeats, setRepeats] = useState(5);
  const [stepPts, setStepPts] = useState(10);
  const totalScore = repeats * stepPts;
  const savedPct = Math.max(0, Math.round(((repeats - 2) / Math.max(1, repeats)) * 100));

  return (
    <div className="space-y-3">
      <div className="grid gap-3 sm:grid-cols-2">
        <label className="rounded-xl border border-slate-200 bg-white p-3 text-xs font-bold text-slate-700">
          จำนวนรอบวนซ้ำ (repeat): <span className="text-indigo-700">{repeats} รอบ</span>
          <input
            type="range"
            min={1}
            max={10}
            value={repeats}
            onChange={(e) => setRepeats(Number(e.target.value))}
            className="mt-1.5 w-full accent-indigo-600"
          />
        </label>
        <label className="rounded-xl border border-slate-200 bg-white p-3 text-xs font-bold text-slate-700">
          ค่าเพิ่มตัวแปรต่อรอบ (score +=): <span className="text-emerald-700">+{stepPts}</span>
          <input
            type="range"
            min={5}
            max={25}
            step={5}
            value={stepPts}
            onChange={(e) => setStepPts(Number(e.target.value))}
            className="mt-1.5 w-full accent-emerald-600"
          />
        </label>
      </div>

      <div className="flex flex-wrap gap-1.5">
        {Array.from({ length: 10 }, (_, i) => {
          const active = i < repeats;
          return (
            <div
              key={i}
              className={`flex h-9 w-9 flex-col items-center justify-center rounded-lg border text-[10px] font-bold transition ${
                active
                  ? 'border-indigo-400 bg-indigo-600 text-white shadow-xs'
                  : 'border-slate-200 bg-slate-100 text-slate-400'
              }`}
            >
              <span>#{i + 1}</span>
              {active && <span>{(i + 1) * stepPts}</span>}
            </div>
          );
        })}
      </div>

      <div className="flex flex-wrap items-center justify-between gap-2 rounded-xl bg-slate-900 px-3.5 py-2.5 font-mono text-xs text-emerald-300">
        <span>
          repeat({repeats}) &#123; moveForward(); score += {stepPts}; &#125; → score = {totalScore}
        </span>
        <span className="rounded bg-emerald-500/20 px-2 py-0.5 text-[11px] text-emerald-200">
          ประหยัดบล็อกคำสั่ง {savedPct}%
        </span>
      </div>
    </div>
  );
}

/* 5. LED Polarity & IoT Sensor Lab */
function CircuitLab() {
  const [lux, setLux] = useState(250);
  const [moisture, setMoisture] = useState(35);
  const [correctPolarity, setCorrectPolarity] = useState(true);

  const ledOn = correctPolarity && lux < 400;
  const pumpOn = moisture < 50;

  return (
    <div className="grid gap-3 md:grid-cols-2">
      <div className="rounded-xl border border-slate-200 bg-white p-3.5 space-y-2.5">
        <div className="flex items-center justify-between text-xs font-bold text-slate-800">
          <span>เซนเซอร์แสง LDR ({lux} Lux)</span>
          <button
            type="button"
            onClick={() => setCorrectPolarity((p) => !p)}
            className={`rounded-lg px-2 py-0.5 text-[11px] font-bold ${
              correctPolarity ? 'bg-emerald-100 text-emerald-800' : 'bg-rose-100 text-rose-800'
            }`}
          >
            ขั้ว LED: {correctPolarity ? 'ต่อถูก (+ → ยาว)' : 'ต่อกลับขั้ว ❌'}
          </button>
        </div>
        <input
          type="range"
          min={0}
          max={1000}
          step={50}
          value={lux}
          onChange={(e) => setLux(Number(e.target.value))}
          className="w-full accent-amber-500"
        />
        <div
          className={`rounded-lg px-3 py-2 text-center text-xs font-bold ${
            ledOn
              ? 'bg-amber-100 text-amber-950 ring-2 ring-amber-400'
              : 'bg-slate-100 text-slate-500'
          }`}
        >
          {ledOn
            ? '💡 ไฟ LED สว่างอัตโนมัติ (แสงน้อยกว่า 400 Lux + ขั้วถูกต้อง)'
            : !correctPolarity
              ? '⚡ ไฟ LED ไม่ติด (ต่อขั้วกลับด้าน กระแสไหลผ่านไดโอดไม่ได้)'
              : '☀️ ไฟ LED ปิด (แสงสว่างเพียงพอ ≥ 400 Lux)'}
        </div>
      </div>

      <div className="rounded-xl border border-slate-200 bg-white p-3.5 space-y-2.5">
        <div className="flex items-center justify-between text-xs font-bold text-slate-800">
          <span>เซนเซอร์ความชื้นดิน ({moisture}%)</span>
          <span className="text-[11px] text-slate-500">เกณฑ์เปิดปั๊ม &lt; 50%</span>
        </div>
        <input
          type="range"
          min={0}
          max={100}
          value={moisture}
          onChange={(e) => setMoisture(Number(e.target.value))}
          className="w-full accent-sky-600"
        />
        <div
          className={`rounded-lg px-3 py-2 text-center text-xs font-bold ${
            pumpOn ? 'bg-sky-100 text-sky-950 ring-2 ring-sky-400' : 'bg-emerald-50 text-emerald-800'
          }`}
        >
          {pumpOn ? '🚿 ปั๊มน้ำทำงาน (ดินแห้ง < 50%)' : '🌱 ปั๊มน้ำหยุดพัก (ดินชุ่มชื้นเพียงพอ)'}
        </div>
      </div>
    </div>
  );
}

/* 6. Lever Balance & Mechanics Lab */
function MechanicsLab() {
  const [f1, setF1] = useState(20);
  const [d1, setD1] = useState(3);
  const [f2, setF2] = useState(30);
  const [d2, setD2] = useState(2);

  const mLeft = f1 * d1;
  const mRight = f2 * d2;
  const balanced = mLeft === mRight;
  const tilt = balanced ? 0 : mLeft > mRight ? -10 : 10;

  return (
    <div className="space-y-3">
      <div className="grid gap-2.5 sm:grid-cols-2">
        <div className="rounded-xl border border-sky-200 bg-sky-50/70 p-3 text-xs space-y-1.5">
          <div className="font-bold text-sky-900">ฝั่งซ้าย (โมเมนต์ทวนเข็ม = {mLeft} N·m)</div>
          <label className="block">
            แรง F₁ = {f1} N
            <input type="range" min={10} max={60} step={5} value={f1} onChange={(e) => setF1(Number(e.target.value))} className="w-full accent-sky-600" />
          </label>
          <label className="block">
            ระยะ d₁ = {d1} m
            <input type="range" min={1} max={5} value={d1} onChange={(e) => setD1(Number(e.target.value))} className="w-full accent-sky-600" />
          </label>
        </div>

        <div className="rounded-xl border border-amber-200 bg-amber-50/70 p-3 text-xs space-y-1.5">
          <div className="font-bold text-amber-900">ฝั่งขวา (โมเมนต์ตามเข็ม = {mRight} N·m)</div>
          <label className="block">
            น้ำหนัก F₂ = {f2} N
            <input type="range" min={10} max={60} step={5} value={f2} onChange={(e) => setF2(Number(e.target.value))} className="w-full accent-amber-600" />
          </label>
          <label className="block">
            ระยะ d₂ = {d2} m
            <input type="range" min={1} max={5} value={d2} onChange={(e) => setD2(Number(e.target.value))} className="w-full accent-amber-600" />
          </label>
        </div>
      </div>

      <div className="flex flex-col items-center rounded-xl border border-slate-200 bg-white p-3">
        <svg viewBox="0 0 320 80" className="h-20 w-full max-w-md">
          <g transform={`rotate(${tilt} 160 52)`}>
            <rect x="30" y="48" width="260" height="8" rx="4" fill={balanced ? '#10b981' : '#6366f1'} />
            <rect x={160 - d1 * 24 - 14} y="24" width="28" height="24" rx="4" fill="#0284c7" />
            <text x={160 - d1 * 24} y="40" textAnchor="middle" fill="#fff" fontSize="10" fontWeight="bold">
              {f1}N
            </text>
            <rect x={160 + d2 * 24 - 14} y="24" width="28" height="24" rx="4" fill="#d97706" />
            <text x={160 + d2 * 24} y="40" textAnchor="middle" fill="#fff" fontSize="10" fontWeight="bold">
              {f2}N
            </text>
          </g>
          <polygon points="160,54 146,76 174,76" fill="#334155" />
        </svg>
        <div
          className={`mt-1 rounded-full px-3 py-0.5 text-xs font-bold ${
            balanced ? 'bg-emerald-100 text-emerald-800' : 'bg-amber-100 text-amber-900'
          }`}
        >
          {balanced
            ? `✅ คานสมดุล! (F₁×d₁ = ${mLeft} เท่ากับ F₂×d₂ = ${mRight})`
            : mLeft > mRight
              ? '⬅️ คานเอียงซ้าย — ลองลดระยะหรือเพิ่มฝั่งขวา'
              : '➡️ คานเอียงขวา — ลองเพิ่มระยะหรือเพิ่มฝั่งซ้าย'}
        </div>
      </div>
    </div>
  );
}

/* 7. Cybersecurity Password & Creative Commons Lab */
function CyberLab() {
  const [pwd, setPwd] = useState('Mtwit@2569!');
  const [cc, setCc] = useState({ nc: true, sa: false, nd: false });

  const checks = {
    len: pwd.length >= 8,
    upper: /[A-Z]/.test(pwd),
    lower: /[a-z]/.test(pwd),
    num: /\d/.test(pwd),
    sym: /[^A-Za-z0-9]/.test(pwd),
  };
  const strength = Object.values(checks).filter(Boolean).length;
  const label = strength <= 2 ? 'อ่อนมาก (เสี่ยงถูกเดาได้ง่าย)' : strength <= 4 ? 'ปานกลาง (ควรเพิ่มสัญลักษณ์)' : 'แข็งแรงมาก (ปลอดภัยสูง)';
  const barColor = strength <= 2 ? 'bg-rose-500' : strength <= 4 ? 'bg-amber-500' : 'bg-emerald-500';

  const ccCode = `CC BY${cc.nc ? '-NC' : ''}${cc.nd ? '-ND' : cc.sa ? '-SA' : ''}`;

  return (
    <div className="grid gap-3 md:grid-cols-2">
      <div className="rounded-xl border border-slate-200 bg-white p-3.5 space-y-2">
        <div className="text-xs font-bold text-slate-800">1) ทดสอบความแข็งแรงรหัสผ่าน (จำลองในเครื่อง)</div>
        <input
          type="text"
          value={pwd}
          onChange={(e) => setPwd(e.target.value)}
          className="w-full rounded-lg border border-slate-300 px-3 py-1.5 font-mono text-sm"
          placeholder="พิมพ์รหัสผ่านทดสอบ..."
        />
        <div className="h-2 w-full overflow-hidden rounded-full bg-slate-200">
          <div className={`h-full transition-all ${barColor}`} style={{ width: `${(strength / 5) * 100}%` }} />
        </div>
        <div className="text-xs font-bold text-slate-700">{label}</div>
        <div className="flex flex-wrap gap-1.5 text-[11px]">
          {[
            ['≥8 ตัว', checks.len],
            ['A-Z', checks.upper],
            ['a-z', checks.lower],
            ['0-9', checks.num],
            ['!@#', checks.sym],
          ].map(([t, ok]) => (
            <span
              key={String(t)}
              className={`rounded-md px-2 py-0.5 font-semibold ${
                ok ? 'bg-emerald-100 text-emerald-800' : 'bg-slate-100 text-slate-400'
              }`}
            >
              {ok ? '✓' : '○'} {t}
            </span>
          ))}
        </div>
      </div>

      <div className="rounded-xl border border-slate-200 bg-white p-3.5 space-y-2">
        <div className="text-xs font-bold text-slate-800">2) ตัวต่อสัญญาอนุญาต Creative Commons</div>
        <div className="flex flex-wrap gap-1.5">
          <span className="rounded-lg bg-indigo-600 px-2.5 py-1 text-xs font-bold text-white">BY (ต้องอ้างอิงเสมอ)</span>
          <button
            type="button"
            onClick={() => setCc((c) => ({ ...c, nc: !c.nc }))}
            className={`rounded-lg px-2.5 py-1 text-xs font-bold ${
              cc.nc ? 'bg-amber-600 text-white' : 'bg-slate-100 text-slate-600'
            }`}
          >
            NC (ห้ามค้ากำไร)
          </button>
          <button
            type="button"
            onClick={() => setCc((c) => ({ ...c, sa: !c.sa, nd: false }))}
            className={`rounded-lg px-2.5 py-1 text-xs font-bold ${
              cc.sa ? 'bg-emerald-600 text-white' : 'bg-slate-100 text-slate-600'
            }`}
          >
            SA (แชร์สัญญาเดิม)
          </button>
          <button
            type="button"
            onClick={() => setCc((c) => ({ ...c, nd: !c.nd, sa: false }))}
            className={`rounded-lg px-2.5 py-1 text-xs font-bold ${
              cc.nd ? 'bg-rose-600 text-white' : 'bg-slate-100 text-slate-600'
            }`}
          >
            ND (ห้ามดัดแปลง)
          </button>
        </div>
        <div className="rounded-lg bg-indigo-50 px-3 py-2 text-xs text-indigo-950">
          รหัสสัญญา: <strong>{ccCode}</strong> — นำไปใช้ได้โดยต้องให้เครดิตผู้สร้าง
          {cc.nc ? ' • ห้ามใช้เชิงพาณิชย์' : ' • ใช้เชิงพาณิชย์ได้'}
          {cc.nd ? ' • ห้ามแก้ไขดัดแปลง' : cc.sa ? ' • ดัดแปลงได้แต่ต้องใช้สัญญาเดิม' : ' • ดัดแปลงได้เสรี'}
        </div>
      </div>
    </div>
  );
}

/* 8. Live Excel Formula & SVG Bar Chart Sandbox */
function ExcelLab() {
  const [rows, setRows] = useState([
    { name: 'กิตติ', score: 82 },
    { name: 'นภา', score: 94 },
    { name: 'ธนา', score: 46 },
    { name: 'พิมพ์', score: 75 },
  ]);
  const [formula, setFormula] = useState<'SUM' | 'AVERAGE' | 'MAX' | 'MIN' | 'COUNTIF'>('SUM');

  const vals = rows.map((r) => r.score);
  const result = useMemo(() => {
    if (formula === 'SUM') return vals.reduce((a, b) => a + b, 0);
    if (formula === 'AVERAGE') return (vals.reduce((a, b) => a + b, 0) / vals.length).toFixed(2);
    if (formula === 'MAX') return Math.max(...vals);
    if (formula === 'MIN') return Math.min(...vals);
    return vals.filter((v) => v >= 70).length;
  }, [formula, vals]);

  const formulaText =
    formula === 'COUNTIF' ? '=COUNTIF(B2:B5, ">=70")' : `=${formula}(B2:B5)`;

  return (
    <div className="grid gap-3 md:grid-cols-2">
      <div className="space-y-2">
        <div className="overflow-hidden rounded-xl border border-emerald-300 bg-white">
          <table className="w-full text-xs">
            <thead className="bg-emerald-700 text-white">
              <tr>
                <th className="px-2.5 py-1.5 text-left">เซลล์</th>
                <th className="px-2.5 py-1.5 text-left">A (ชื่อนักเรียน)</th>
                <th className="px-2.5 py-1.5 text-left">B (คะแนน)</th>
                <th className="px-2.5 py-1.5 text-left">C (=IF≥50)</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-200">
              {rows.map((r, i) => (
                <tr key={r.name}>
                  <td className="bg-slate-100 px-2.5 py-1 font-mono text-slate-500">{i + 2}</td>
                  <td className="px-2.5 py-1 font-semibold">{r.name}</td>
                  <td className="px-2.5 py-1">
                    <input
                      type="number"
                      min={0}
                      max={100}
                      value={r.score}
                      onChange={(e) => {
                        const v = Math.max(0, Math.min(100, Number(e.target.value) || 0));
                        setRows((prev) => prev.map((x, idx) => (idx === i ? { ...x, score: v } : x)));
                      }}
                      className="w-16 rounded border border-slate-300 px-1.5 py-0.5 font-mono text-xs"
                    />
                  </td>
                  <td className={`px-2.5 py-1 font-bold ${r.score >= 50 ? 'text-emerald-700' : 'text-rose-600'}`}>
                    {r.score >= 50 ? 'ผ่าน' : 'ไม่ผ่าน'}
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>

        <div className="flex flex-wrap gap-1.5">
          {(['SUM', 'AVERAGE', 'MAX', 'MIN', 'COUNTIF'] as const).map((f) => (
            <button
              key={f}
              type="button"
              onClick={() => setFormula(f)}
              className={`rounded-lg px-2.5 py-1 font-mono text-[11px] font-bold ${
                formula === f
                  ? 'bg-emerald-700 text-white'
                  : 'border border-slate-200 bg-white text-slate-700 hover:bg-emerald-50'
              }`}
            >
              ={f}
            </button>
          ))}
        </div>
        <div className="rounded-lg bg-emerald-950 px-3 py-2 font-mono text-xs text-emerald-200">
          สูตร: <strong className="text-white">{formulaText}</strong> → ผลลัพธ์ ={' '}
          <strong className="text-amber-300">{result}</strong>
        </div>
      </div>

      <div className="flex flex-col justify-between rounded-xl border border-slate-200 bg-white p-3.5">
        <div className="text-xs font-bold text-slate-700">กราฟแท่งอัปเดตอัตโนมัติ (Live Chart)</div>
        <svg viewBox="0 0 260 130" className="mt-2 h-32 w-full">
          <line x1="24" y1="108" x2="250" y2="108" stroke="#cbd5e1" strokeWidth="1.5" />
          <line x1="24" y1="58" x2="250" y2="58" stroke="#fca5a5" strokeDasharray="3 3" strokeWidth="1" />
          <text x="4" y="61" fontSize="8" fill="#ef4444">50</text>
          {rows.map((r, i) => {
            const h = Math.round((r.score / 100) * 90);
            const x = 40 + i * 52;
            const y = 108 - h;
            return (
              <g key={r.name}>
                <rect x={x} y={y} width="32" height={h} rx="4" fill={r.score >= 50 ? '#10b981' : '#f43f5e'} />
                <text x={x + 16} y={y - 4} textAnchor="middle" fontSize="9" fontWeight="bold" fill="#0f172a">
                  {r.score}
                </text>
                <text x={x + 16} y="122" textAnchor="middle" fontSize="9" fill="#475569">
                  {r.name}
                </text>
              </g>
            );
          })}
        </svg>
      </div>
    </div>
  );
}

/* 9. Word TH SarabunPSK Official Thai Document Live Previewer */
function WordLab() {
  const [font, setFont] = useState<'TH SarabunPSK' | 'Angsana New'>('TH SarabunPSK');
  const [size, setSize] = useState<14 | 16 | 18>(16);
  const [align, setAlign] = useState<'left' | 'center' | 'justify'>('justify');
  const compliant = font === 'TH SarabunPSK' && size === 16;

  return (
    <div className="space-y-3">
      <div className="flex flex-wrap items-center gap-2 text-xs">
        <button
          type="button"
          onClick={() => setFont('TH SarabunPSK')}
          className={`rounded-lg px-2.5 py-1 font-bold ${
            font === 'TH SarabunPSK' ? 'bg-blue-700 text-white' : 'border border-slate-200 bg-white text-slate-700'
          }`}
        >
          TH SarabunPSK
        </button>
        <button
          type="button"
          onClick={() => setFont('Angsana New')}
          className={`rounded-lg px-2.5 py-1 font-bold ${
            font === 'Angsana New' ? 'bg-blue-700 text-white' : 'border border-slate-200 bg-white text-slate-700'
          }`}
        >
          Angsana New
        </button>
        {([14, 16, 18] as const).map((s) => (
          <button
            key={s}
            type="button"
            onClick={() => setSize(s)}
            className={`rounded-lg px-2.5 py-1 font-bold ${
              size === s ? 'bg-indigo-700 text-white' : 'border border-slate-200 bg-white text-slate-700'
            }`}
          >
            {s} pt
          </button>
        ))}
        {(['left', 'center', 'justify'] as const).map((a) => (
          <button
            key={a}
            type="button"
            onClick={() => setAlign(a)}
            className={`rounded-lg px-2.5 py-1 font-bold ${
              align === a ? 'bg-slate-800 text-white' : 'border border-slate-200 bg-white text-slate-700'
            }`}
          >
            {a === 'left' ? 'ชิดซ้าย' : a === 'center' ? 'กึ่งกลาง' : 'กระจายเต็มแนว'}
          </button>
        ))}
      </div>

      <div
        className="rounded-xl border-2 border-slate-300 bg-white p-5 shadow-inner"
        style={{ fontFamily: `'${font}', serif`, fontSize: `${size + 2}px`, textAlign: align }}
      >
        <div className="text-center font-bold" style={{ fontSize: `${size + 8}px` }}>
          บันทึกข้อความ
        </div>
        <p className="mt-2 leading-relaxed text-slate-800">
          <strong>ส่วนราชการ</strong> โรงเรียนแม่ต๋ำตาดควันวิทยาคม อำเภอพญาเม็งราย จังหวัดเชียงราย
          <br />
          <strong>เรื่อง</strong> ขอส่งรายงานโครงงานคอมพิวเตอร์และการจัดรูปแบบเอกสารมาตรฐานราชการ
        </p>
      </div>

      <div
        className={`rounded-lg px-3 py-2 text-xs font-bold ${
          compliant ? 'bg-emerald-100 text-emerald-900' : 'bg-amber-100 text-amber-900'
        }`}
      >
        {compliant
          ? '✅ ถูกต้องตามระเบียบงานสารบรรณ! (ฟอนต์ TH SarabunPSK ขนาดเนื้อหา 16 pt)'
          : '💡 คำแนะนำ: เอกสารราชการไทยมาตรฐานควรใช้ฟอนต์ TH SarabunPSK และขนาดเนื้อหา 16 pt'}
      </div>
    </div>
  );
}

/* 10. PowerPoint 16:9 Contrast & Morph Studio */
const PPT_THEMES = [
  { name: 'เข้ม-สว่าง (ดีเยี่ยม)', bg: '#0f172a', fg: '#f8fafc', accent: '#38bdf8', ratio: '17.4 : 1 (AAA ✅)' },
  { name: 'ขาว-น้ำเงิน (มาตรฐาน)', bg: '#ffffff', fg: '#1e3a8a', accent: '#2563eb', ratio: '10.6 : 1 (AAA ✅)' },
  { name: 'เหลือง-ขาว (อ่านยาก!)', bg: '#fef08a', fg: '#ffffff', accent: '#eab308', ratio: '1.2 : 1 (ไม่ผ่าน ❌)' },
  { name: 'มรกต-ครีม (ทันสมัย)', bg: '#064e3b', fg: '#ecfdf5', accent: '#34d399', ratio: '10.1 : 1 (AAA ✅)' },
];

function PptLab() {
  const [themeIdx, setThemeIdx] = useState(0);
  const [morphed, setMorphed] = useState(false);
  const t = PPT_THEMES[themeIdx];

  return (
    <div className="space-y-3">
      <div className="flex flex-wrap items-center justify-between gap-2">
        <div className="flex flex-wrap gap-1.5">
          {PPT_THEMES.map((th, i) => (
            <button
              key={th.name}
              type="button"
              onClick={() => setThemeIdx(i)}
              className={`rounded-lg px-2.5 py-1 text-xs font-bold ${
                themeIdx === i ? 'bg-orange-600 text-white' : 'border border-slate-200 bg-white text-slate-700'
              }`}
            >
              {th.name}
            </button>
          ))}
        </div>
        <button
          type="button"
          onClick={() => setMorphed((m) => !m)}
          className="inline-flex items-center gap-1 rounded-lg bg-indigo-600 px-3 py-1 text-xs font-bold text-white hover:bg-indigo-700"
        >
          {morphed ? <RotateCcw className="h-3.5 w-3.5" /> : <Play className="h-3.5 w-3.5" />}
          {morphed ? 'รีเซ็ต Morph' : 'เล่น Morph Transition'}
        </button>
      </div>

      <div
        className="relative aspect-video w-full overflow-hidden rounded-xl border border-slate-300 p-5 transition-colors duration-500"
        style={{ backgroundColor: t.bg, color: t.fg }}
      >
        <div
          className="absolute rounded-2xl transition-all duration-700 ease-in-out"
          style={{
            backgroundColor: t.accent,
            width: morphed ? '42%' : '18%',
            height: morphed ? '72%' : '32%',
            right: morphed ? '6%' : '12%',
            top: morphed ? '14%' : '54%',
            opacity: 0.25,
          }}
        />
        <div className="relative z-10 flex h-full flex-col justify-between">
          <div className="text-[11px] font-bold uppercase tracking-wider opacity-80">
            สไลด์ตัวอย่าง 16:9 • Contrast {t.ratio}
          </div>
          <div className={`transition-all duration-700 ${morphed ? 'translate-x-2' : ''}`}>
            <div className="text-lg font-extrabold sm:text-xl">หัวข้อสไลด์สั้นกระชับ (กฎ 6×6)</div>
            <p className="mt-1 max-w-md text-xs opacity-90">
              ใช้ข้อความสั้น อ่านง่ายจากหลังห้องเรียน และให้วัตถุเคลื่อนไหวต่อเนื่องด้วย Morph
            </p>
          </div>
          <div className="text-[11px] font-semibold opacity-75">
            {morphed ? '✨ สไลด์ที่ 2 (หลัง Morph ขยายกรอบเด่น)' : '📌 สไลด์ที่ 1 (กดปุ่มเล่น Morph เพื่อดูการเปลี่ยนฉาก)'}
          </div>
        </div>
      </div>
    </div>
  );
}

const LAB_META: Record<LabKind, { title: string; subtitle: string; Icon: typeof FlaskConical }> = {
  ipo: {
    title: 'ห้องทดลองอินเทอร์แอกทีฟ: ระบบทางเทคโนโลยี (IPO + Feedback)',
    subtitle: 'คลิกเลือกอุปกรณ์และไล่ดู Input → Process → Output และข้อมูลย้อนกลับ',
    Icon: Cpu,
  },
  typing: {
    title: 'ห้องทดลองอินเทอร์แอกทีฟ: แป้นเหย้าภาษาไทย (ฟ ห ก ด ่ า ส ว)',
    subtitle: 'คลิกปุ่มเพื่อดูตำแหน่งนิ้วที่ถูกต้อง แล้วลองพิมพ์แป้นเหย้าด้านล่าง',
    Icon: Keyboard,
  },
  logic: {
    title: 'ห้องทดลองอินเทอร์แอกทีฟ: ตรรกะ (AND/OR/NOT) และผังงานเงื่อนไข',
    subtitle: 'สลับค่าจริง/เท็จ และเลื่อนคะแนนเพื่อดูเส้นทางการตัดสินใจแบบสด',
    Icon: Sliders,
  },
  loop: {
    title: 'ห้องทดลองอินเทอร์แอกทีฟ: การวนซ้ำ (Loop) และตัวแปรนับคะแนน',
    subtitle: 'ปรับจำนวนรอบวนซ้ำเพื่อเปรียบเทียบความประหยัดของโค้ดและค่าตัวแปร',
    Icon: Sparkles,
  },
  circuit: {
    title: 'ห้องทดลองอินเทอร์แอกทีฟ: วงจร LED และเซนเซอร์ IoT อัจฉริยะ',
    subtitle: 'เลื่อนค่าแสง/ความชื้นดิน และทดสอบการต่อขั้ว LED แบบเรียลไทม์',
    Icon: FlaskConical,
  },
  mechanics: {
    title: 'ห้องทดลองอินเทอร์แอกทีฟ: คานงัดและสมดุลโมเมนต์ (F₁×d₁ = F₂×d₂)',
    subtitle: 'ปรับแรงและระยะแขนคานทั้งสองฝั่งให้คานอยู่ในภาวะสมดุล',
    Icon: Sliders,
  },
  cyber: {
    title: 'ห้องทดลองอินเทอร์แอกทีฟ: วัดความปลอดภัยรหัสผ่าน & สัญญาอนุญาต CC',
    subtitle: 'ทดสอบตั้งรหัสผ่านให้แข็งแรงและประกอบเงื่อนไข Creative Commons',
    Icon: ShieldCheck,
  },
  excel: {
    title: 'ห้องทดลองอินเทอร์แอกทีฟ: สูตร Excel สด & กราฟแท่งอัตโนมัติ',
    subtitle: 'แก้คะแนนในตารางและสลับสูตร SUM/AVERAGE/MAX/MIN/COUNTIF เพื่อดูผลทันที',
    Icon: Table2,
  },
  word: {
    title: 'ห้องทดลองอินเทอร์แอกทีฟ: จัดรูปแบบเอกสาร Word มาตรฐานราชการ',
    subtitle: 'ทดลองเปลี่ยนฟอนต์ ขนาดอักษร และการจัดย่อหน้าให้ผ่านเกณฑ์ TH SarabunPSK 16 pt',
    Icon: Type,
  },
  ppt: {
    title: 'ห้องทดลองอินเทอร์แอกทีฟ: ตรวจคู่สี Contrast 16:9 & Morph Transition',
    subtitle: 'เปรียบเทียบความชัดเจนของสีพื้น-ตัวอักษร และกดทดลองแอนิเมชัน Morph',
    Icon: Layers,
  },
};

export function InteractiveTopicLab({ topicId }: { topicId: string; topicTitle?: string }) {
  const kind = resolveLabKind(topicId);
  const meta = LAB_META[kind];
  const Icon = meta.Icon;

  return (
    <section className="rounded-2xl border-2 border-indigo-200 bg-gradient-to-br from-indigo-50/70 via-white to-sky-50/70 p-4 shadow-xs">
      <div className="mb-3 flex items-start gap-2.5">
        <div className="rounded-xl bg-indigo-600 p-2 text-white shadow-xs">
          <Icon className="h-4 w-4" />
        </div>
        <div className="min-w-0 flex-1">
          <div className="flex flex-wrap items-center gap-2">
            <h3 className="text-sm font-extrabold text-indigo-950">{meta.title}</h3>
            <span className="rounded-full bg-indigo-100 px-2 py-0.5 text-[10px] font-bold text-indigo-700">
              Interactive Lab
            </span>
          </div>
          <p className="text-xs text-slate-600">{meta.subtitle}</p>
        </div>
      </div>

      {kind === 'ipo' && <IpoLab />}
      {kind === 'typing' && <TypingLab />}
      {kind === 'logic' && <LogicLab />}
      {kind === 'loop' && <LoopLab />}
      {kind === 'circuit' && <CircuitLab />}
      {kind === 'mechanics' && <MechanicsLab />}
      {kind === 'cyber' && <CyberLab />}
      {kind === 'excel' && <ExcelLab />}
      {kind === 'word' && <WordLab />}
      {kind === 'ppt' && <PptLab />}
    </section>
  );
}
