#!/usr/bin/env python3
"""
Local Cyrus AI Grader Pull-Worker for Maetamwit LMS.

Safe offline-tolerant design:
- When the teacher's PC is powered off, student written worksheets stay safely queued
  in Supabase with status = 'pending_ai_grade'.
- As soon as this worker starts (manually via start_cyrus_worker.bat or Windows Startup),
  it atomically claims queued rows via RPC `claim_pending_lms_submission('cyrus', ...)`,
  evaluates written/table/reflection blocks against KPA rubrics using `openjarvis.Cyrus`,
  validates/clamps JSON scores, and writes results back with status = 'ai_graded'.
- On any failure or malformed LLM output, the claim is rolled back cleanly to
  'pending_ai_grade' so zero student work is ever lost.
"""

from __future__ import annotations

import argparse
import json
import os
import re
import subprocess
import sys
import time
from datetime import datetime, timezone
from pathlib import Path
from typing import Any


def build_grading_prompt(
    worksheet_title: str,
    rubric: list[dict[str, Any]],
    model_answers: dict[str, Any],
    student_answers: dict[str, Any],
) -> str:
    ai_rubric = [r for r in rubric if r.get("grading_owner", "ai") == "ai"]
    rubric_json = json.dumps(ai_rubric, ensure_ascii=False, indent=2)
    model_json = json.dumps(model_answers, ensure_ascii=False, indent=2)
    answers_json = json.dumps(student_answers, ensure_ascii=False, indent=2)

    return (
        "คุณคือครูผู้ช่วยตรวจใบงานวิชาการออกแบบและเทคโนโลยี & วิทยาการคำนวณ (ระดับชั้นมัธยมศึกษา)\n"
        f"ชื่อใบงาน: {worksheet_title}\n\n"
        "เกณฑ์รูบริก KPA สำหรับข้อที่ต้องตรวจ (ห้ามให้คะแนนเกิน max_score ของแต่ละข้อ):\n"
        f"{rubric_json}\n\n"
        "แนวคำตอบอ้างอิงจากแผนการสอน:\n"
        f"{model_json}\n\n"
        "คำตอบที่นักเรียนส่งมา:\n"
        f"{answers_json}\n\n"
        "คำสั่ง: ประเมินคำตอบนักเรียนอย่างยุติธรรม ให้กำลังใจ และตอบกลับเป็น JSON เท่านั้นตามรูปแบบนี้:\n"
        '{\n'
        '  "rubric": [\n'
        '    {"block_id": "รหัสบล็อก", "kpa_dim": "K|P|A", "score": 0, "max_score": 0, "level": "ดีมาก|ดี|ปรับปรุง", "comment": "คำแนะนำสั้นๆ ภาษาไทย"}\n'
        '  ],\n'
        '  "overall_feedback": "สรุปคำชื่นชมและข้อเสนอแนะภาพรวม 1-2 ประโยคภาษาไทย"\n'
        '}\n'
    )


def _extract_json_object(raw_text: str) -> dict[str, Any]:
    if not isinstance(raw_text, str) or not raw_text.strip():
        raise ValueError("Empty AI response")

    fenced = re.search(r"```(?:json)?\s*(\{.*?\})\s*```", raw_text, flags=re.DOTALL)
    candidate = fenced.group(1) if fenced else raw_text.strip()

    if not candidate.startswith("{"):
        start = candidate.find("{")
        end = candidate.rfind("}")
        if start == -1 or end == -1 or end <= start:
            raise ValueError("No JSON object found in AI response")
        candidate = candidate[start : end + 1]

    try:
        parsed = json.loads(candidate)
    except json.JSONDecodeError as exc:
        raise ValueError(f"Invalid JSON from AI: {exc}") from exc

    if not isinstance(parsed, dict):
        raise ValueError("AI response root must be a JSON object")
    return parsed


def parse_and_validate_ai_response(
    raw_text: str,
    rubric: list[dict[str, Any]],
    max_written_score: float,
) -> dict[str, Any]:
    parsed = _extract_json_object(raw_text)
    raw_items = parsed.get("rubric")
    if not isinstance(raw_items, list):
        raise ValueError("Missing 'rubric' list in AI response")

    rubric_by_id = {
        str(r["block_id"]): r
        for r in rubric
        if isinstance(r, dict) and r.get("grading_owner", "ai") == "ai" and "block_id" in r
    }
    raw_by_id = {
        str(item.get("block_id")): item
        for item in raw_items
        if isinstance(item, dict) and item.get("block_id")
    }

    validated_items: list[dict[str, Any]] = []
    total_score = 0.0

    missing_ids = [bid for bid in rubric_by_id if bid not in raw_by_id]
    if rubric_by_id and missing_ids:
        raise ValueError(f"AI response missing rubric block_id(s): {', '.join(missing_ids)}")

    for block_id, rdef in rubric_by_id.items():
        max_pts = max(0.0, float(rdef.get("max_score", 0)))
        dim = str(rdef.get("kpa_dim", "P"))
        item = raw_by_id.get(block_id, {})

        try:
            raw_score = float(item.get("score", 0))
        except (TypeError, ValueError):
            raw_score = 0.0

        clamped = round(min(max_pts, max(0.0, raw_score)), 2)
        level = str(item.get("level", "")).strip()
        if level not in {"ดีมาก", "ดี", "ปรับปรุง"}:
            ratio = (clamped / max_pts) if max_pts > 0 else 1.0
            level = "ดีมาก" if ratio >= 0.8 else ("ดี" if ratio >= 0.6 else "ปรับปรุง")

        comment = str(item.get("comment", "")).strip() or "ตรวจประเมินตามเกณฑ์รูบริกแล้ว"
        validated_items.append(
            {
                "block_id": block_id,
                "kpa_dim": dim,
                "score": clamped,
                "max_score": max_pts,
                "level": level,
                "comment": comment,
            }
        )
        total_score += clamped

    safe_total = round(min(max(0.0, float(max_written_score)), total_score), 2)
    overall_feedback = (
        str(parsed.get("overall_feedback", "")).strip()
        or "ส่งใบงานเรียบร้อยแล้ว ระบบตรวจประเมินเบื้องต้นให้ครูตรวจสอบยืนยันแล้วครับ"
    )

    return {
        "ai_score": safe_total,
        "ai_rubric_json": validated_items,
        "ai_feedback": overall_feedback,
    }


def ask_cyrus(prompt: str) -> str:
    """Invoke local OpenCyrus via Python SDK (`openjarvis.Cyrus`) with CLI fallback."""
    try:
        from openjarvis import Cyrus  # type: ignore

        with Cyrus() as cyrus:
            return str(cyrus.ask(prompt))
    except ImportError:
        proc = subprocess.run(
            ["cyrus", "ask", prompt],
            capture_output=True,
            text=True,
            encoding="utf-8",
            check=True,
            timeout=180,
        )
        return proc.stdout.strip()


def load_env_file(env_path: Path) -> None:
    if not env_path.exists():
        return
    for line in env_path.read_text(encoding="utf-8").splitlines():
        clean = line.strip()
        if not clean or clean.startswith("#") or "=" not in clean:
            continue
        k, v = clean.split("=", 1)
        os.environ.setdefault(k.strip(), v.strip().strip('"').strip("'"))


def rollback_claim(client: Any, sub_id: str, claim_token: str | None) -> None:
    """Safely revert a failed claim only if this worker still owns the active ai_grading lock."""
    query = (
        client.table("lms_submissions")
        .update(
            {
                "status": "pending_ai_grade",
                "ai_claim_token": None,
                "ai_claimed_at": None,
                "updated_at": datetime.now(timezone.utc).isoformat(),
            }
        )
        .eq("id", sub_id)
        .eq("status", "ai_grading")
    )
    if claim_token:
        query = query.eq("ai_claim_token", claim_token)
    query.execute()


def process_one_submission(client: Any, grade: str | None = None, stale_minutes: int = 10) -> str:
    """Returns 'graded', 'empty', or 'error'."""
    rpc_res = client.rpc(
        "claim_pending_lms_submission",
        {"p_worker_name": "cyrus", "p_grade": grade, "p_stale_minutes": stale_minutes},
    ).execute()
    rows = rpc_res.data or []
    if not rows:
        return "empty"

    sub = rows[0]
    sub_id = sub["id"]
    claim_token = sub.get("ai_claim_token")
    ws_id = sub["worksheet_id"]
    print(f"[Cyrus Worker] Claimed submission {sub_id} ({sub.get('student_name')} / {ws_id})")

    try:
        ws = (
            client.table("lms_worksheets")
            .select("id, title, max_written_score, rubric_json")
            .eq("id", ws_id)
            .single()
            .execute()
            .data
        )
        key_res = (
            client.table("lms_worksheet_keys")
            .select("answer_key_json")
            .eq("worksheet_id", ws_id)
            .maybe_single()
            .execute()
        )
        model_answers = (key_res.data or {}).get("answer_key_json") or {}

        prompt = build_grading_prompt(
            worksheet_title=ws["title"],
            rubric=ws.get("rubric_json") or [],
            model_answers=model_answers,
            student_answers=sub.get("answers_json") or {},
        )
        raw_reply = ask_cyrus(prompt)
        validated = parse_and_validate_ai_response(
            raw_reply,
            ws.get("rubric_json") or [],
            float(ws.get("max_written_score") or 0),
        )

        now_iso = datetime.now(timezone.utc).isoformat()
        client.table("lms_submissions").update(
            {
                "ai_score": validated["ai_score"],
                "ai_rubric_json": validated["ai_rubric_json"],
                "ai_feedback": validated["ai_feedback"],
                "ai_graded_by": "cyrus",
                "ai_graded_at": now_iso,
                "ai_claim_token": None,
                "ai_claimed_at": None,
                "status": "ai_graded",
                "updated_at": now_iso,
            }
        ).eq("id", sub_id).eq("ai_claim_token", claim_token).eq("status", "ai_grading").execute()

        print(f"[Cyrus Worker] Graded {sub_id} -> ai_score={validated['ai_score']} (status=ai_graded)")
        return "graded"
    except Exception as exc:  # noqa: BLE001 — rollback claim cleanly on any worker error
        print(
            f"[Cyrus Worker] Error grading {sub_id}: {exc} -> rolling back to pending_ai_grade",
            file=sys.stderr,
        )
        rollback_claim(client, sub_id, claim_token)
        return "error"


def main() -> int:
    parser = argparse.ArgumentParser(description="Local Cyrus AI Grader Pull-Worker for Maetamwit LMS")
    parser.add_argument("--once", action="store_true", help="Sweep all pending submissions once and exit")
    parser.add_argument("--watch", action="store_true", help="Keep polling Supabase for pending submissions")
    parser.add_argument("--interval", type=int, default=15, help="Polling interval in seconds (default: 15)")
    parser.add_argument("--grade", type=str, default=None, help="Optional grade filter (e.g. ม.1)")
    args = parser.parse_args()

    load_env_file(Path(__file__).resolve().parent / ".env.worker")
    url = os.environ.get("SUPABASE_URL", "").strip()
    service_key = os.environ.get("SUPABASE_SERVICE_ROLE_KEY", "").strip()
    if not url or not service_key:
        print("Missing SUPABASE_URL or SUPABASE_SERVICE_ROLE_KEY in scripts/.env.worker", file=sys.stderr)
        return 1

    from supabase import create_client  # type: ignore

    client = create_client(url, service_key)

    if args.watch and not args.once:
        print(f"[Cyrus Worker] Watching Supabase queue every {args.interval}s (grade={args.grade or 'ALL'})...")
        while True:
            try:
                outcome = process_one_submission(client, grade=args.grade)
                if outcome != "graded":
                    time.sleep(max(3, args.interval))
            except Exception as loop_exc:  # noqa: BLE001
                print(f"[Cyrus Worker] Poll error: {loop_exc}", file=sys.stderr)
                time.sleep(max(5, args.interval))
    else:
        count = 0
        consecutive_errors = 0
        while consecutive_errors < 3:
            outcome = process_one_submission(client, grade=args.grade)
            if outcome == "graded":
                count += 1
                consecutive_errors = 0
            elif outcome == "empty":
                break
            else:
                consecutive_errors += 1
        print(f"[Cyrus Worker] Sweep complete: graded {count} pending submission(s).")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
