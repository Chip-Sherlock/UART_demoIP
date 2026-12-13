#!/usr/bin/env python3
"""
Script to check whether mutations are ON or OFF in Config.txt
and output the corresponding mutant JSON.

Usage:
  python check_mutant.py M1                    # Check a single mutant and print its JSON
  python check_mutant.py --all                 # Check all mutants and export JSONs with status
  python check_mutant.py --active-only         # Output JSON only for mutants that are ON
"""

import argparse
import json
import os
import re
import sys
from collections import OrderedDict

MUTATION_KEYS = [
    "source_file", "module", "line", "operator",
    "mutation_type", "original_code", "mutated_code", "description"
]

def load_catalog(catalog_path):
    """Load mutation_catalog.yaml using PyYAML if available, or fallback parser."""
    try:
        import yaml
        with open(catalog_path, encoding="utf-8") as f:
            return yaml.safe_load(f) or {}
    except ImportError:
        res = {}
        curr_mid = None
        curr_dict = None
        with open(catalog_path, encoding="utf-8") as f:
            for raw_line in f:
                line_no_comment = raw_line.split("#", 1)[0].rstrip()
                if not line_no_comment.strip():
                    continue
                if not raw_line.startswith(" ") and line_no_comment.endswith(":"):
                    curr_mid = line_no_comment[:-1].strip()
                    res[curr_mid] = {}
                elif line_no_comment.strip() == "mutation:":
                    curr_dict = {}
                    res[curr_mid]["mutation"] = curr_dict
                elif ":" in line_no_comment and curr_dict is not None:
                    k, v = line_no_comment.strip().split(":", 1)
                    k, v = k.strip(), v.strip()
                    if v == "null" or v == "":
                        val = None
                    elif v.isdigit():
                        val = int(v)
                    else:
                        val = v
                    curr_dict[k] = val
        return res

def parse_config(cfg_path):
    """Parse Config.txt and return a dictionary of {MUTANT_ID: True/False}."""
    cfg = {}
    line_re = re.compile(r"^([A-Za-z_]\w*)\s*=\s*(\w+)\s*;?$")
    if not os.path.exists(cfg_path):
        return cfg
    with open(cfg_path, encoding="utf-8-sig", errors="replace") as f:
        for raw in f:
            clean = raw.split("//", 1)[0].split("#", 1)[0].strip()
            if not clean:
                continue
            m = line_re.match(clean)
            if m:
                name = m.group(1).upper()
                val = m.group(2).upper()
                cfg[name] = val in ("1", "ON", "TRUE")
    return cfg

def is_mutant_on(mutant_id, cfg):
    """Return True if mutant is explicitly enabled (ON/1) in Config.txt."""
    mid = mutant_id.upper()
    return cfg.get(mid, False)

def build_mutant_json(mid, mut_data, is_on, include_status_field=True):
    """Construct consistent JSON structure."""
    record = OrderedDict()
    record["mutant_id"] = mid
    if include_status_field:
        record["status"] = "ON" if is_on else "OFF"
        record["enabled"] = is_on
    record["mutation"] = OrderedDict((k, mut_data.get(k)) for k in MUTATION_KEYS)
    return record

def main():
    parser = argparse.ArgumentParser(description="Check if a mutation is ON/OFF and export JSON.")
    parser.add_argument("mutant_id", nargs="?", help="Specific mutant ID to check (e.g. M1, M0, M17)")
    parser.add_argument("--cfg", default=r"Config.txt", help="Path to Config.txt")
    parser.add_argument("--catalog", default=r"mutation_info_flow/mutation_catalog.yaml", help="Path to mutation_catalog.yaml")
    parser.add_argument("--all", action="store_true", help="Process all mutants in the catalog as JSON")
    parser.add_argument("--active-only", action="store_true", help="Export/display only mutations that are ON")
    parser.add_argument("--table", action="store_true", help="Display results as a summary table instead of JSON")
    parser.add_argument("--out", help="Directory or file path to save output JSON(s)")
    args = parser.parse_args()

    # Resolve relative paths if run from scratch or repo dir
    base_dir = os.path.dirname(os.path.abspath(__file__))
    cfg_path = args.cfg if os.path.isabs(args.cfg) else os.path.join(base_dir, args.cfg)
    cat_path = args.catalog if os.path.isabs(args.catalog) else os.path.join(base_dir, args.catalog)

    catalog = load_catalog(cat_path)
    cfg = parse_config(cfg_path)

    if not catalog:
        print(f"Error: Could not load catalog from {cat_path}", file=sys.stderr)
        return 1

    # 1. Single mutant check
    if args.mutant_id:
        mid = args.mutant_id.upper()
        if mid not in catalog:
            print(f"Error: Mutant '{mid}' not found in catalog.", file=sys.stderr)
            return 1
        is_on = is_mutant_on(mid, cfg)
        data = catalog[mid]["mutation"]
        rec = build_mutant_json(mid, data, is_on, include_status_field=True)
        formatted_json = json.dumps(rec, indent=2)
        print(formatted_json)
        if args.out:
            out_file = args.out if args.out.endswith(".json") else os.path.join(args.out, f"{mid}.json")
            os.makedirs(os.path.dirname(os.path.abspath(out_file)), exist_ok=True)
            with open(out_file, "w", encoding="utf-8") as f:
                f.write(formatted_json)
            print(f"Saved to: {out_file}", file=sys.stderr)
        return 0

    # 2. Check all or active-only (Outputs JSON by default)
    results = []
    for mid, content in catalog.items():
        is_on = is_mutant_on(mid, cfg)
        if args.active_only and not is_on:
            continue
        rec = build_mutant_json(mid, content["mutation"], is_on, include_status_field=True)
        results.append(rec)

    if args.table:
        print(f"{'Mutant ID':<10} | {'Status':<6} | {'Module':<8} | {'Line':<6} | {'Description'}")
        print("-" * 80)
        for r in results:
            m = r["mutation"]
            print(f"{r['mutant_id']:<10} | {r['status']:<6} | {m.get('module',''):<8} | {str(m.get('line','')):<6} | {m.get('description','')}")
    else:
        formatted_json = json.dumps(results, indent=2)
        print(formatted_json)

    if args.out:
        if args.out.endswith(".json"):
            os.makedirs(os.path.dirname(os.path.abspath(args.out)), exist_ok=True)
            with open(args.out, "w", encoding="utf-8") as f:
                json.dump(results, f, indent=2)
            print(f"Exported {len(results)} mutants to {args.out}", file=sys.stderr)
        else:
            os.makedirs(args.out, exist_ok=True)
            for r in results:
                p = os.path.join(args.out, f"{r['mutant_id']}.json")
                with open(p, "w", encoding="utf-8") as f:
                    json.dump(r, f, indent=2)
            print(f"Exported {len(results)} JSON files into {args.out}", file=sys.stderr)

    return 0

if __name__ == "__main__":
    sys.exit(main())
