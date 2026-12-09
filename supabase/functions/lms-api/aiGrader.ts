export interface RubricEntry {
  block_id: string;
  kpa_dim?: string;
  max_score: number;
  criteria?: string;
  grading_owner?: string;
}

export interface ValidatedRubricItem {
  block_id: string;
  kpa_dim: string;
  score: number;
  max_score: number;
  level: 'ดีมาก' | 'ดี' | 'ปรับปรุง';
  comment: string;
}

export interface AiGradeResult {
  ai_score: number;
  ai_rubric_json: ValidatedRubricItem[];
  ai_feedback: string;
  ai_graded_by: string;
}

export interface SchemaBlockLite {
  id: string;
  type: string;
  label?: string;
  points?: number;
  grading?: string;
}

function round2(v: number): number {
  return Math.round(v * 100) / 100;
}

export function resolveAiRubric(
  rubricJson: unknown,
  schemaJson: SchemaBlockLite[]
): RubricEntry[] {
  const fromRubric = Array.isArray(rubricJson)
    ? (rubricJson as RubricEntry[]).filter(
        (r) =>
          r &&
          typeof r === 'object' &&
          Boolean(r.block_id) &&
          (r.grading_owner ?? 'ai') === 'ai' &&
          Number(r.max_score ?? 0) > 0
      )
    : [];
  if (fromRubric.length > 0) return fromRubric;

  // Fallback: derive rubric entries from non-auto scored blocks in schema_json
  return (schemaJson || [])
    .filter(
      (b) =>
        Number(b.points ?? 0) > 0 &&
        b.grading !== 'auto' &&
        b.grading !== 'auto_exact' &&
        b.type !== 'section_header'
    )
    .map((b) => ({
      block_id: b.id,
      kpa_dim: b.type === 'image_upload' || b.type === 'artifact_link' ? 'P' : 'K',
      max_score: Number(b.points ?? 0),
      criteria: b.label || b.id,
      grading_owner: 'ai',
    }));
}

export function buildGeminiGradingPrompt(input: {
  worksheetTitle: string;
  rubric: RubricEntry[];
  modelAnswers: Record<string, unknown>;
  studentAnswers: Record<string, unknown>;
}): string {
  const rubricText = JSON.stringify(input.rubric, null, 2);
  const modelText = JSON.stringify(input.modelAnswers || {}, null, 2);
  const studentText = JSON.stringify(input.studentAnswers || {}, null, 2);

  return [
    'คุณคือครูผู้ช่วยตรวจใบงานวิชาการออกแบบและเทคโนโลยี, วิทยาการคำนวณ และคอมพิวเตอร์สำนักงาน (ระดับมัธยมศึกษา)',
    `ชื่อใบงาน: ${input.worksheetTitle}`,
    '',
    'เกณฑ์รูบริก KPA สำหรับข้ออัตนัย/ปฏิบัติที่ต้องตรวจ (ห้ามให้คะแนนเกิน max_score ของแต่ละข้อ และหากนักเรียนตอบว่างหรือตอบไม่ตรงประเด็นให้คะแนนตามจริง):',
    rubricText,
    '',
    'แนวคำตอบอ้างอิงจากแผนการสอน:',
    modelText,
    '',
    'คำตอบที่นักเรียนส่งมา:',
    studentText,
    '',
    'คำสั่ง: ประเมินคำตอบนักเรียนอย่างยุติธรรม สร้างสรรค์ ให้กำลังใจ และตอบกลับเป็น JSON Object เท่านั้นตามรูปแบบนี้:',
    '{',
    '  "rubric": [',
    '    {"block_id": "รหัสบล็อก", "kpa_dim": "K|P|A", "score": 0, "max_score": 0, "level": "ดีมาก|ดี|ปรับปรุง", "comment": "คำแนะนำสั้นๆ ภาษาไทย 1 ประโยค"}',
    '  ],',
    '  "overall_feedback": "สรุปคำชื่นชมและข้อเสนอแนะภาพรวม 1-2 ประโยคภาษาไทย"',
    '}',
  ].join('\n');
}

export function extractJsonObject(rawText: string): Record<string, unknown> {
  if (typeof rawText !== 'string' || !rawText.trim()) {
    throw new Error('Empty AI response');
  }
  const fenced = rawText.match(/```(?:json)?\s*(\{[\s\S]*?\})\s*```/i);
  let candidate = fenced ? fenced[1].trim() : rawText.trim();
  if (!candidate.startsWith('{')) {
    const start = candidate.indexOf('{');
    const end = candidate.lastIndexOf('}');
    if (start === -1 || end === -1 || end <= start) {
      throw new Error('No JSON object found in AI response');
    }
    candidate = candidate.slice(start, end + 1);
  }
  const parsed = JSON.parse(candidate);
  if (!parsed || typeof parsed !== 'object' || Array.isArray(parsed)) {
    throw new Error('AI response root must be a JSON object');
  }
  return parsed as Record<string, unknown>;
}

export function parseAndValidateGeminiResponse(
  rawText: string,
  rubric: RubricEntry[],
  maxWrittenScore: number,
  modelName = 'gemini-2.5-flash'
): AiGradeResult {
  const parsed = extractJsonObject(rawText);
  const rawItems = Array.isArray(parsed.rubric) ? parsed.rubric : [];
  const rawById = new Map<string, Record<string, unknown>>();
  for (const item of rawItems) {
    if (item && typeof item === 'object' && 'block_id' in item) {
      rawById.set(String((item as Record<string, unknown>).block_id), item as Record<string, unknown>);
    }
  }

  const validated: ValidatedRubricItem[] = [];
  let total = 0;

  for (const rdef of rubric) {
    const maxPts = Math.max(0, Number(rdef.max_score ?? 0));
    const dim = String(rdef.kpa_dim || 'P');
    const item = rawById.get(String(rdef.block_id)) || {};
    const numScore = Number(item.score ?? 0);
    const clamped = round2(Math.min(maxPts, Math.max(0, Number.isFinite(numScore) ? numScore : 0)));
    const rawLevel = String(item.level || '').trim();
    const ratio = maxPts > 0 ? clamped / maxPts : 1;
    const level: 'ดีมาก' | 'ดี' | 'ปรับปรุง' =
      rawLevel === 'ดีมาก' || rawLevel === 'ดี' || rawLevel === 'ปรับปรุง'
        ? rawLevel
        : ratio >= 0.8
          ? 'ดีมาก'
          : ratio >= 0.6
            ? 'ดี'
            : 'ปรับปรุง';
    const comment = String(item.comment || '').trim() || 'ตรวจประเมินตามเกณฑ์รูบริกแล้ว';

    validated.push({
      block_id: String(rdef.block_id),
      kpa_dim: dim,
      score: clamped,
      max_score: maxPts,
      level,
      comment,
    });
    total += clamped;
  }

  const safeTotal = round2(Math.min(Math.max(0, Number(maxWrittenScore || 0)), total));
  const overallFeedback =
    String(parsed.overall_feedback || '').trim() ||
    'ส่งใบงานเรียบร้อยแล้ว ระบบ AI ตรวจประเมินเบื้องต้นให้ครูตรวจสอบยืนยันแล้วครับ';

  return {
    ai_score: safeTotal,
    ai_rubric_json: validated,
    ai_feedback: overallFeedback,
    ai_graded_by: modelName,
  };
}

export async function gradeWrittenWithGemini(input: {
  apiKey: string;
  worksheetTitle: string;
  rubricJson: unknown;
  schemaJson: SchemaBlockLite[];
  modelAnswers: Record<string, unknown>;
  studentAnswers: Record<string, unknown>;
  maxWrittenScore: number;
  modelName?: string;
}): Promise<AiGradeResult | null> {
  const cleanKey = (input.apiKey || '').trim();
  if (!cleanKey || Number(input.maxWrittenScore || 0) <= 0) return null;

  const rubric = resolveAiRubric(input.rubricJson, input.schemaJson);
  if (rubric.length === 0) return null;

  const modelName = input.modelName || 'gemini-2.5-flash';
  const prompt = buildGeminiGradingPrompt({
    worksheetTitle: input.worksheetTitle,
    rubric,
    modelAnswers: input.modelAnswers,
    studentAnswers: input.studentAnswers,
  });

  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), 20000);
  try {
    const endpoint = `https://generativelanguage.googleapis.com/v1beta/models/${encodeURIComponent(
      modelName
    )}:generateContent`;
    const res = await fetch(endpoint, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'x-goog-api-key': cleanKey,
      },
      signal: controller.signal,
      body: JSON.stringify({
        contents: [{ role: 'user', parts: [{ text: prompt }] }],
        generationConfig: {
          temperature: 0.2,
          responseMimeType: 'application/json',
        },
      }),
    });
    if (!res.ok) {
      const errBody = await res.text().catch(() => '');
      throw new Error(`Gemini HTTP ${res.status}: ${errBody.slice(0, 300)}`);
    }
    const payload = (await res.json()) as {
      candidates?: Array<{ content?: { parts?: Array<{ text?: string }> } }>;
    };
    const rawText = payload?.candidates?.[0]?.content?.parts?.[0]?.text || '';
    return parseAndValidateGeminiResponse(rawText, rubric, input.maxWrittenScore, modelName);
  } finally {
    clearTimeout(timer);
  }
}

export async function gradeWrittenWithOpenAiCompat(input: {
  endpoint: string;
  apiKey: string;
  modelName: string;
  providerLabel: string;
  extraHeaders?: Record<string, string>;
  worksheetTitle: string;
  rubricJson: unknown;
  schemaJson: SchemaBlockLite[];
  modelAnswers: Record<string, unknown>;
  studentAnswers: Record<string, unknown>;
  maxWrittenScore: number;
}): Promise<AiGradeResult | null> {
  const cleanKey = (input.apiKey || '').trim();
  if (!cleanKey || Number(input.maxWrittenScore || 0) <= 0) return null;

  const rubric = resolveAiRubric(input.rubricJson, input.schemaJson);
  if (rubric.length === 0) return null;

  const prompt = buildGeminiGradingPrompt({
    worksheetTitle: input.worksheetTitle,
    rubric,
    modelAnswers: input.modelAnswers,
    studentAnswers: input.studentAnswers,
  });

  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), 25000);
  try {
    const res = await fetch(input.endpoint, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        Authorization: `Bearer ${cleanKey}`,
        ...(input.extraHeaders || {}),
      },
      signal: controller.signal,
      body: JSON.stringify({
        model: input.modelName,
        temperature: 0.2,
        messages: [
          {
            role: 'system',
            content: 'คุณคือครูผู้ช่วยตรวจใบงานภาษาไทย ตอบกลับเป็น JSON Object ที่ถูกต้องเท่านั้น',
          },
          { role: 'user', content: prompt },
        ],
      }),
    });
    if (!res.ok) {
      const errBody = await res.text().catch(() => '');
      throw new Error(`${input.providerLabel} HTTP ${res.status}: ${errBody.slice(0, 300)}`);
    }
    const payload = (await res.json()) as {
      choices?: Array<{ message?: { content?: string } }>;
    };
    const rawText = payload?.choices?.[0]?.message?.content || '';
    return parseAndValidateGeminiResponse(rawText, rubric, input.maxWrittenScore, input.providerLabel);
  } finally {
    clearTimeout(timer);
  }
}

export async function gradeWrittenWithAvailableAi(input: {
  githubToken?: string;
  openrouterKey?: string;
  geminiKey?: string;
  worksheetTitle: string;
  rubricJson: unknown;
  schemaJson: SchemaBlockLite[];
  modelAnswers: Record<string, unknown>;
  studentAnswers: Record<string, unknown>;
  maxWrittenScore: number;
}): Promise<AiGradeResult | null> {
  const errors: string[] = [];

  if ((input.githubToken || '').trim()) {
    try {
      const r = await gradeWrittenWithOpenAiCompat({
        endpoint: 'https://models.github.ai/inference/chat/completions',
        apiKey: input.githubToken!,
        modelName: 'openai/gpt-4o-mini',
        providerLabel: 'github-gpt-4o-mini',
        extraHeaders: { Accept: 'application/vnd.github+json' },
        worksheetTitle: input.worksheetTitle,
        rubricJson: input.rubricJson,
        schemaJson: input.schemaJson,
        modelAnswers: input.modelAnswers,
        studentAnswers: input.studentAnswers,
        maxWrittenScore: input.maxWrittenScore,
      });
      if (r) return r;
    } catch (e) {
      errors.push(e instanceof Error ? e.message : String(e));
    }
  }

  if ((input.openrouterKey || '').trim()) {
    try {
      const r = await gradeWrittenWithOpenAiCompat({
        endpoint: 'https://openrouter.ai/api/v1/chat/completions',
        apiKey: input.openrouterKey!,
        modelName: 'openrouter/free',
        providerLabel: 'openrouter-free',
        extraHeaders: { 'HTTP-Referer': 'https://kimman130gh.github.io/maetamwit-lms/', 'X-Title': 'Maetamwit LMS' },
        worksheetTitle: input.worksheetTitle,
        rubricJson: input.rubricJson,
        schemaJson: input.schemaJson,
        modelAnswers: input.modelAnswers,
        studentAnswers: input.studentAnswers,
        maxWrittenScore: input.maxWrittenScore,
      });
      if (r) return r;
    } catch (e) {
      errors.push(e instanceof Error ? e.message : String(e));
    }
  }

  if ((input.geminiKey || '').trim()) {
    try {
      const r = await gradeWrittenWithGemini({
        apiKey: input.geminiKey!,
        worksheetTitle: input.worksheetTitle,
        rubricJson: input.rubricJson,
        schemaJson: input.schemaJson,
        modelAnswers: input.modelAnswers,
        studentAnswers: input.studentAnswers,
        maxWrittenScore: input.maxWrittenScore,
      });
      if (r) return r;
    } catch (e) {
      errors.push(e instanceof Error ? e.message : String(e));
    }
  }

  if (errors.length > 0) {
    throw new Error(errors.join(' | '));
  }
  return null;
}
