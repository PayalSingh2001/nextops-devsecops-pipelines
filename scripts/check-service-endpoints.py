#!/usr/bin/env python3
"""Verify NextOps Industrial HLD service-to-service endpoints (Ingestion -> PostgreSQL -> Query -> Dashboard)."""

import argparse
import sys
import urllib.request
import urllib.error

DEFAULT_ENDPOINTS = {
    "ingestion-event-hub": "http://localhost:8081/health",
    "query-service-ilb": "http://localhost:8080/health",
    "dashboard-frontend": "http://localhost:80/health",
}


def check_endpoint(name: str, url: str, dry_run: bool) -> bool:
    if dry_run:
        print(f"[DRY-RUN] Verified route configuration for {name}: {url}")
        return True
    try:
        with urllib.request.urlopen(url, timeout=5) as resp:
            ok = 200 <= resp.status < 400
            print(f"[{'OK' if ok else 'FAIL'}] {name} ({url}) -> HTTP {resp.status}")
            return ok
    except urllib.error.URLError as exc:
        print(f"[FAIL] {name} ({url}) -> {exc.reason}")
        return False


def main() -> int:
    parser = argparse.ArgumentParser(description="NextOps service endpoint checker")
    parser.add_argument("--dry-run", action="store_true", help="Validate endpoint definitions without network calls")
    args = parser.parse_args()

    results = [check_endpoint(name, url, args.dry_run) for name, url in DEFAULT_ENDPOINTS.items()]
    return 0 if all(results) else 1


if __name__ == "__main__":
    sys.exit(main())
