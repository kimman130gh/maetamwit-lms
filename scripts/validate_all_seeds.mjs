import fs from 'node:fs';
import path from 'node:path';
import assert from 'node:assert/strict';

const root = path.resolve(import.meta.dirname, '..');
const grades = [
  { code: 'm1', label: 'ม.1', manifestFile: 'm1_seed_manifest.json', checkDistribution: false },
  { code: 'm2', label: 'ม.2', manifestFile: 'm2_seed_manifest.json', checkDistribution: true },
  { code: 'm3', label: 'ม.3', manifestFile: 'm3_seed_manifest.json', checkDistribution: true },
];

let totalLessons = 0;
let totalTopics = 0;
let totalQuestions = 0;
let totalBiased = 0;

for (const g of grades) {
  const manifestPath = path.join(root, 'scripts', g.manifestFile);
  assert.ok(fs.existsSync(manifestPath), `Missing manifest: ${manifestPath}`);
  const manifest = JSON.parse(fs.readFileSync(manifestPath, 'utf8'));
  assert.equal(manifest.length, 10, `${g.label} must have 10 lessons`);

  let gradeTopics = 0;
  let gradeQuestions = 0;
  const dist = [0, 0, 0, 0];

  for (const entry of manifest) {
    totalLessons++;
    const { lesson, topics, worksheet } = entry;
    assert.equal(lesson.grade, g.label, `Lesson ${lesson.id} grade mismatch`);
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

  assert.equal(gradeTopics, 20, `${g.label} must have 20 sub-topics`);
  assert.equal(gradeQuestions, 100, `${g.label} must have 100 checkpoint questions`);

  if (g.checkDistribution) {
    for (let idx = 0; idx < 4; idx++) {
      assert.ok(dist[idx] >= 12, `${g.label} choice index ${idx} underrepresented: ${dist.join(',')}`);
    }
  }

  const sqlPublic = path.join(root, 'supabase', `seed_${g.code}_lms.sql`);
  const sqlKeys = path.join(root, 'supabase', `seed_${g.code}_keys.sql`);
  assert.ok(fs.existsSync(sqlPublic), `Missing ${sqlPublic}`);
  assert.ok(fs.existsSync(sqlKeys), `Missing ${sqlKeys}`);

  console.log(
    `[${g.label}] OK: 10 lessons, 20 topics, 100 questions (answer index dist: [${dist.join(', ')}]), 10 worksheets, 10 SVGs`
  );
}

assert.equal(totalLessons, 30, 'Total must be 30 lessons');
assert.equal(totalTopics, 60, 'Total must be 60 sub-topics');
assert.equal(totalQuestions, 300, 'Total must be 300 checkpoint questions');
assert.equal(totalBiased, 0, `Found ${totalBiased} length-biased checkpoint questions`);

console.log(
  `ALL GRADES VALIDATED OK: ${totalLessons} lessons, ${totalTopics} topics, ${totalQuestions} balanced checkpoint questions, 30 paperless worksheets, 30 SVG illustrations.`
);
