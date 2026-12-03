import unittest
from scripts.cyrus_grader_worker import (
    build_grading_prompt,
    parse_and_validate_ai_response,
)


class TestCyrusWorker(unittest.TestCase):
    def test_valid_json_parses_and_clamps_scores(self):
        rubric = [
            {
                "block_id": "b1",
                "title": "อธิบายระบบ IPO",
                "kpa_dim": "K",
                "max_score": 4,
                "grading_owner": "ai",
                "criteria_levels": {"excellent": "ครบ", "good": "ดี", "improve": "แก้"},
            },
            {
                "block_id": "b2",
                "title": "สะท้อนคิด AAR",
                "kpa_dim": "A",
                "max_score": 2,
                "grading_owner": "ai",
                "criteria_levels": {"excellent": "ชัด", "good": "ดี", "improve": "สั้น"},
            },
        ]
        raw = (
            '```json\n'
            '{"rubric":['
            '{"block_id":"b1","kpa_dim":"K","score":5,"max_score":4,"level":"ดีมาก","comment":"ดี"},'
            '{"block_id":"b2","kpa_dim":"A","score":-1,"max_score":2,"level":"ปรับปรุง","comment":"สั้นไป"}'
            '],"overall_feedback":"ทำได้ดีครับ"}\n'
            '```'
        )
        parsed = parse_and_validate_ai_response(raw, rubric, max_written_score=6)
        self.assertEqual(parsed["ai_score"], 4.0)  # b1 clamped 5->4, b2 clamped -1->0
        self.assertEqual(len(parsed["ai_rubric_json"]), 2)
        self.assertEqual(parsed["ai_rubric_json"][0]["score"], 4.0)
        self.assertEqual(parsed["ai_rubric_json"][1]["score"], 0.0)
        self.assertEqual(parsed["ai_feedback"], "ทำได้ดีครับ")

    def test_build_grading_prompt_includes_rubric_and_answers(self):
        prompt = build_grading_prompt(
            worksheet_title="ใบงานที่ 1",
            rubric=[{"block_id": "b1", "title": "อธิบาย IPO", "kpa_dim": "K", "max_score": 4, "grading_owner": "ai"}],
            model_answers={"b1_model": "แยก Input Process Output"},
            student_answers={"b1": "พัดลมใช้ไฟฟ้าหมุนใบพัดได้ลมเย็น"},
        )
        self.assertIn("ใบงานที่ 1", prompt)
        self.assertIn("พัดลมใช้ไฟฟ้าหมุนใบพัดได้ลมเย็น", prompt)
        self.assertIn("JSON", prompt)

    def test_malformed_json_raises_value_error(self):
        with self.assertRaises(ValueError):
            parse_and_validate_ai_response("not json at all", [], max_written_score=6)

    def test_missing_rubric_blocks_raise_value_error_instead_of_zero_score(self):
        rubric = [
            {"block_id": "b1", "title": "อธิบาย IPO", "kpa_dim": "K", "max_score": 4, "grading_owner": "ai"},
        ]
        with self.assertRaises(ValueError):
            parse_and_validate_ai_response('{"rubric":[],"overall_feedback":"ok"}', rubric, max_written_score=4)

    def test_rollback_guards_with_claim_token_and_ai_grading_status(self):
        from scripts.cyrus_grader_worker import rollback_claim

        recorded = []

        class FakeQuery:
            def update(self, payload):
                recorded.append(("update", payload))
                return self

            def eq(self, col, val):
                recorded.append(("eq", col, val))
                return self

            def execute(self):
                recorded.append(("execute",))
                return None

        class FakeClient:
            def table(self, name):
                recorded.append(("table", name))
                return FakeQuery()

        rollback_claim(FakeClient(), "sub-1", "tok-abc")
        self.assertIn(("eq", "id", "sub-1"), recorded)
        self.assertIn(("eq", "ai_claim_token", "tok-abc"), recorded)
        self.assertIn(("eq", "status", "ai_grading"), recorded)


if __name__ == "__main__":
    unittest.main()
