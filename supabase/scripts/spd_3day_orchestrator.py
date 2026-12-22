#!/usr/bin/env python3
"""Ranked scrape orchestrator — claim + N parallel workers, loop until empty.

Single-instance lock prevents two Macs / Cursor restarts from racing the queue.
Defaults tuned for one MacBook: WORKERS=12 CONCURRENCY=2 JOB_POSTINGS=1.
"""
from __future__ import annotations

import fcntl
import os
import subprocess
import sys
import time
from pathlib import Path

HERE = Path(__file__).resolve().parent
OUT = HERE.parent / "chrome_agent_out"
SLICES = OUT / "slices"
LOCK_PATH = OUT / "spd_sprint.lock"


def env_int(name: str, default: int) -> int:
    try:
        return int(os.environ.get(name) or default)
    except ValueError:
        return default


def acquire_lock():
    OUT.mkdir(parents=True, exist_ok=True)
    fh = open(LOCK_PATH, "w")
    try:
        fcntl.flock(fh, fcntl.LOCK_EX | fcntl.LOCK_NB)
    except BlockingIOError:
        fh.close()
        sys.exit(
            f"another SPD sprint holds {LOCK_PATH} — stop it before starting a second one "
            "(screen -S spd_sprint -X quit; do not run two Macs at once)"
        )
    fh.write(str(os.getpid()) + "\n")
    fh.flush()
    return fh


def main() -> None:
    lock_fh = acquire_lock()
    total = env_int("TOTAL", 240)
    workers = env_int("WORKERS", 12)
    concurrency = env_int("CONCURRENCY", 2)
    delay = float(os.environ.get("DELAY") or "1.0")
    job_postings = os.environ.get("JOB_POSTINGS", "1") == "1"
    rediscover = os.environ.get("SPD_REDISCOVER", "1") == "1"
    include_null = os.environ.get("INCLUDE_NULL_HEADCOUNT", "0") == "1"
    max_waves = env_int("MAX_WAVES", 0)

    SLICES.mkdir(parents=True, exist_ok=True)
    master = OUT / "spd_ranked_master.jsonl"
    master.touch(exist_ok=True)
    (OUT / "spd_3day_orchestrator.pid").write_text(str(os.getpid()))

    env = os.environ.copy()
    env.setdefault("SPD_SEARCH_LIMIT", "4")

    wave = 0
    try:
        while True:
            wave += 1
            if max_waves and wave > max_waves:
                print(f"hit MAX_WAVES={max_waves}", flush=True)
                break

            print(
                f"\n======== wave {wave}: claim {total} / {workers} workers "
                f"(rediscover={rediscover} job_postings={job_postings} "
                f"include_null_headcount={include_null}) ========",
                flush=True,
            )
            claim_cmd = [
                sys.executable,
                str(HERE / "claim_ranked_batch.py"),
                "--total",
                str(total),
                "--workers",
                str(workers),
                "--out-dir",
                str(SLICES),
            ]
            if include_null:
                claim_cmd.append("--include-null-headcount")
            claim = subprocess.run(
                claim_cmd,
                cwd=str(HERE),
                env=env,
                capture_output=True,
                text=True,
            )
            if claim.stderr:
                sys.stderr.write(claim.stderr)
            if claim.returncode != 0:
                print(f"claim failed rc={claim.returncode}; sleep 60", flush=True)
                time.sleep(60)
                continue
            claimed_s = (claim.stdout or "").strip().splitlines()
            claimed = int(claimed_s[-1]) if claimed_s else 0
            if claimed <= 0:
                print("queue empty — done", flush=True)
                break
            print(f"claimed {claimed} employers", flush=True)

            procs: list[subprocess.Popen] = []
            for i in range(workers):
                slice_path = SLICES / f"slice_{i}.jsonl"
                if not slice_path.exists() or slice_path.stat().st_size == 0:
                    continue
                worker_out = OUT / f"spd_ranked_w{i}.jsonl"
                worker_log = OUT / f"spd_ranked_w{i}.log"
                worker_out.write_text("")
                if os.environ.get("SPD_TURBO_FAST", "0") == "1":
                    cmd = [
                        sys.executable,
                        str(HERE / "turbo_slice.py"),
                        "--input",
                        str(slice_path),
                        "--out",
                        str(worker_out),
                    ]
                else:
                    cmd = [
                        sys.executable,
                        str(HERE / "spd_master_scraper.py"),
                        "--input",
                        str(slice_path),
                        "--concurrency",
                        str(concurrency),
                        "--per-domain-delay",
                        str(delay),
                        "--out",
                        str(worker_out),
                        "--archive-dir",
                        str(OUT / "spd_archive"),
                        "--resume",
                    ]
                    if rediscover:
                        cmd.append("--rediscover")
                    if job_postings:
                        cmd.append("--job-postings")
                    if os.environ.get("SPD_TURBO_FAST", "0") == "1":
                        cmd.append("--turbo-fast")
                log_fh = open(worker_log, "w", encoding="utf-8")
                p = subprocess.Popen(
                    cmd, cwd=str(HERE), env=env, stdout=log_fh, stderr=subprocess.STDOUT
                )
                procs.append(p)
                print(f"  worker {i} pid={p.pid} → {worker_out.name}", flush=True)

            print(f"waiting on {len(procs)} workers…", flush=True)
            fail = 0
            for p in procs:
                rc = p.wait()
                if rc != 0:
                    fail += 1

            with master.open("a", encoding="utf-8") as mfh:
                for i in range(workers):
                    w = OUT / f"spd_ranked_w{i}.jsonl"
                    if not w.exists() or w.stat().st_size == 0:
                        continue
                    text = w.read_text(encoding="utf-8")
                    mfh.write(text if text.endswith("\n") or not text else text + "\n")
                    w.rename(OUT / f"spd_ranked_w{i}_wave{wave}.jsonl")

            lines = sum(1 for _ in master.open())
            print(
                f"wave {wave} done fail={fail} master_lines={lines} "
                f"{time.strftime('%Y-%m-%d %H:%M:%S')}",
                flush=True,
            )
    finally:
        try:
            fcntl.flock(lock_fh, fcntl.LOCK_UN)
            lock_fh.close()
        except Exception:
            pass


if __name__ == "__main__":
    env_path = HERE.parent.parent / ".env.local"
    if env_path.exists():
        for line in env_path.read_text().splitlines():
            line = line.strip()
            if not line or line.startswith("#") or "=" not in line:
                continue
            k, v = line.split("=", 1)
            os.environ.setdefault(k.strip(), v.strip().strip('"').strip("'"))
    if not os.environ.get("SB_TOKEN") and os.environ.get("SUPABASE_MGMT_TOKEN"):
        os.environ["SB_TOKEN"] = os.environ["SUPABASE_MGMT_TOKEN"]
    main()
