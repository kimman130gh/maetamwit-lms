import fs from 'node:fs';
import path from 'node:path';
import assert from 'node:assert/strict';

const root = path.resolve(import.meta.dirname, '..');
const manifest = JSON.parse(
  fs.readFileSync(path.join(root, 'scripts', 'm1_seed_manifest.json'), 'utf8')
);

assert.equal(manifest.length, 10, 'Must have 10 M.1 lessons');

let topicCount = 0;
let questionCount = 0;
let biasedCount = 0;

for (const entry of manifest) {
  const { lesson, topics, worksheet } = entry;
  const svgPath = path.join(root, 'public', lesson.cover_image_url);
  assert.ok(fs.existsSync(svgPath), `Missing SVG illustration: ${svgPath}`);
  assert.ok(lesson.resources_json.length >= 1, `Lesson ${lesson.id} missing curated resources`);

  assert.equal(topics.length, 2, `Lesson ${lesson.id} must have 2 sub-topics`);
  for (const t of topics) {
    topicCount++;
    assert.equal(t.questions.length, 5, `Topic ${t.id} must have 5 checkpoint questions`);
    for (const item of t.questions) {
      questionCount++;
      const choices = item.q.choices;
      assert.equal(choices.length, 4, `${t.id}/${item.q.id} must have 4 choices`);
      const correctLen = choices[item.k.correct_index].length;
      const maxDistractorLen = Math.max(
        ...choices.filter((_, idx) => idx !== item.k.correct_index).map((c) => c.length)
      );
      if (correctLen > maxDistractorLen + 15) {
        biasedCount++;
        console.warn(`Length bias warning in ${t.id}/${item.q.id}: correct=${correctLen} vs maxDist=${maxDistractorLen}`);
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

assert.equal(topicCount, 20, 'Must have 20 sub-topics');
assert.equal(questionCount, 100, 'Must have 100 checkpoint questions');
assert.equal(biasedCount, 0, `Found ${biasedCount} length-biased checkpoint questions`);

console.log(
  `VALIDATED OK: ${manifest.length} lessons, ${topicCount} topics, ${questionCount} balanced checkpoint questions, 10 paperless worksheets, 10 SVG illustrations.`
);
