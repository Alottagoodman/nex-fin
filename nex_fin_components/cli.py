from __future__ import annotations

import argparse
import json
from .feed_ingress import discover_available_providers

def main() -> None:
    parser = argparse.ArgumentParser(prog="nex-fin", description="Trinity Financial Ingress & Convention Armor CLI")
    sub = parser.add_subparsers(dest="cmd", required=True)
    sub.add_parser("providers", help="List financial feed providers and env-key readiness (zero secret leakage).")
    args = parser.parse_args()
    if args.cmd == "providers":
        payload = [p.model_dump() for p in discover_available_providers()]
        print(json.dumps(payload, indent=2))
