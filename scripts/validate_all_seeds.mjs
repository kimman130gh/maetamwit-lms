import fs from 'node:fs';
import path from 'node:path';
import assert from 'node:assert/strict';

const root = path.resolve(import.meta.dirname, '..');
const groups = [
  { code: 'm1', label: 'ม.1', manifestFile: 'm1_seed_manifest.json', expectedLessons: 10, expectedGrade: 'ม.1', checkDistribution: false, extraSql: [] },
  { code: 'm2', label: 'ม.2', manifestFile: 'm2_seed_manifest.json', expectedLessons: 10, expectedGrade: 'ม.2', checkDistribution: true, extraSql: [] },
  { code: 'm3', label: 'ม.3', manifestFile: 'm3_seed_manifest.json', expectedLessons: 10, expectedGrade: 'ม.3', checkDistribution: true, extraSql: [] },
  {
    code: 'office',
    label: 'WORD+EXCEL+PPT',
    manifestFile: 'office_seed_manifest.json',
    expectedLessons: 15,
    expectedGrade: 'ทุกระดับ',
    checkDistribution: true,
    extraSql: ['seed_office_exams.sql', 'seed_office_exam_keys.sql'],
  },
];

let totalLessons = 0;
let totalTopics = 0;
let totalQuestions = 0;
let totalBiased = 0;

for (const g of groups) {
  const manifestPath = path.join(root, 'scripts', g.manifestFile);
  assert.ok(fs.existsSync(manifestPath), `Missing manifest: ${manifestPath}`);
  const manifest = JSON.parse(fs.readFileSync(manifestPath, 'utf8'));
  assert.equal(manifest.length, g.expectedLessons, `${g.label} must have ${g.expectedLessons} lessons`);

  let gradeTopics = 0;
  let gradeQuestions = 0;
  const dist = [0, 0, 0, 0];

  for (const entry of manifest) {
    totalLessons++;
    const { lesson, topics, worksheet } = entry;
    assert.equal(lesson.grade, g.expectedGrade, `Lesson ${lesson.id} grade mismatch`);
    if (g.code === 'office') {
      assert.ok(['WORD', 'EXCEL', 'PPT'].includes(lesson.subject_code), `Lesson ${lesson.id} invalid subject_code`);
    }
    const svgPath = path.join(root, 'public', lesson.cover_image_url);
    assert.ok(fs.existsSync(svgPath), `Missing SVG illustration: ${svgPath}`);
    assert.ok(lesson.resources_json.length >= 1, `Lesson ${lesson.id} missing curated resources`);

    assert.equal(topics.length, 2, `Lesson ${lesson.id} must have 2 sub-topics`);
    for (const t of topics) {
      gradeTopics++;
      totalTopics++;
      assert.equal(t.questions.length, 5, `Topic ${t.id} must have 5 checkpoint questions`);
      for (const item of t.questions) {
        gradeQuestions++;
        totalQuestions++;
        const choices = item.q.choices;
        assert.equal(choices.length, 4, `${t.id}/${item.q.id} must have 4 choices`);
        assert.ok(
          item.k.correct_index >= 0 && item.k.correct_index <= 3,
          `${t.id}/${item.q.id} invalid correct_index`
        );
        dist[item.k.correct_index]++;
        const correctLen = choices[item.k.correct_index].length;
        const maxDistractorLen = Math.max(
          ...choices.filter((_, idx) => idx !== item.k.correct_index).map((c) => c.length)
        );
        if (correctLen > maxDistractorLen + 15) {
          totalBiased++;
          console.warn(
            `Length bias in ${t.id}/${item.q.id}: correct=${correctLen} vs maxDist=${maxDistractorLen}`
          );
        }
      }
    }

    assert.equal(
      worksheet.max_auto_score + worksheet.max_written_score,
      worksheet.max_total_score,
      `${worksheet.id}: auto + written must equal total`
    );
    assert.equal(worksheet.max_total_score, 10, `${worksheet.id}: total score must be 10`);

    const blockIds = new Set(worksheet.schema_json.map((b) => b.id));
    const autoSum = worksheet.schema_json
      .filter((b) => b.grading === 'auto' || b.grading === 'auto_exact')
      .reduce((s, b) => s + Number(b.points || 0), 0);
    const rubricSum = worksheet.rubric_json.reduce((s, r) => s + Number(r.max_score || 0), 0);

    assert.equal(autoSum, worksheet.max_auto_score, `${worksheet.id}: auto block sum mismatch`);
    assert.equal(rubricSum, worksheet.max_written_score, `${worksheet.id}: rubric sum mismatch`);

    for (const r of worksheet.rubric_json) {
      assert.ok(blockIds.has(r.block_id), `${worksheet.id}: rubric block_id ${r.block_id} missing from schema`);
    }
  }

  assert.equal(gradeTopics, g.expectedLessons * 2, `${g.label} must have ${g.expectedLessons * 2} sub-topics`);
  assert.equal(gradeQuestions, g.expectedLessons * 10, `${g.label} must have ${g.expectedLessons * 10} checkpoint questions`);

  if (g.checkDistribution) {
    for (let idx = 0; idx < 4; idx++) {
      assert.ok(dist[idx] >= 12, `${g.label} choice index ${idx} underrepresented: ${dist.join(',')}`);
    }
  }

  const sqlPublic = path.join(root, 'supabase', `seed_${g.code}_lms.sql`);
  const sqlKeys = path.join(root, 'supabase', `seed_${g.code}_keys.sql`);
  assert.ok(fs.existsSync(sqlPublic), `Missing ${sqlPublic}`);
  assert.ok(fs.existsSync(sqlKeys), `Missing ${sqlKeys}`);
  for (const extra of g.extraSql) {
    assert.ok(fs.existsSync(path.join(root, 'supabase', extra)), `Missing ${extra}`);
  }

  console.log(
    `[${g.label}] OK: ${g.expectedLessons} lessons, ${gradeTopics} topics, ${gradeQuestions} questions (answer index dist: [${dist.join(', ')}]), ${g.expectedLessons} worksheets, ${g.expectedLessons} SVGs`
  );
}

assert.equal(totalLessons, 45, 'Total must be 45 lessons');
assert.equal(totalTopics, 90, 'Total must be 90 sub-topics');
assert.equal(totalQuestions, 450, 'Total must be 450 checkpoint questions');
assert.equal(totalBiased, 0, `Found ${totalBiased} length-biased checkpoint questions`);

console.log(
  `ALL COURSES VALIDATED OK: ${totalLessons} lessons, ${totalTopics} topics, ${totalQuestions} balanced checkpoint questions, 45 paperless worksheets, 45 SVG illustrations.`
);
