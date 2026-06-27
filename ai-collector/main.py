#!/usr/bin/env python3
"""
AI Data Collector — It's in Hà Nội
Chạy: python main.py [--once]
  --once: chạy 1 lần rồi thoát (dùng cho test)
  (không có flag): chạy liên tục theo lịch
"""
import sys
from dotenv import load_dotenv

load_dotenv()


def main():
    once = "--once" in sys.argv
    if once:
        from scheduler.cron import run_collection_job

        run_collection_job()
    else:
        from scheduler.cron import start

        start()


if __name__ == "__main__":
    main()
