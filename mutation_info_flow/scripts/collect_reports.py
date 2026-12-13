#!/usr/bin/env python3
"""Gather ONE run's raw outputs into runs/<run_id>/ - no parsing at all.

Copies: UVM log, coverage report, UCDB (whatever you pass), the Config.txt snapshot,
plus the mutation-info JSON of every ACTIVE mutant, and writes manifest.json.
"""
import argparse, hashlib, json, os, shutil, sys, datetime
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from cfg import read_cfg, active
from mutation_info import load_catalog, check, export

def sha256(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()

def main(argv=None):
    ap = argparse.ArgumentParser()
    ap.add_argument("--catalog", required=True)
    ap.add_argument("--cfg", required=True)
    ap.add_argument("--run-id", required=True)
    ap.add_argument("--outdir", default="runs")
    ap.add_argument("--log"); ap.add_argument("--coverage"); ap.add_argument("--ucdb")
    ap.add_argument("--extra", action="append", default=[])
    ap.add_argument("--strict", action="store_true", help="fail if any report file is missing")
    ap.add_argument("--force", action="store_true", help="overwrite an existing run folder")
    a = ap.parse_args(argv)

    run_dir = os.path.join(a.outdir, a.run_id)
    if os.path.exists(run_dir) and not a.force:
        print("ERROR: %s already exists (use --force)" % run_dir); return 1

    cfg = read_cfg(a.cfg)
    ids = active(cfg)
    catalog = load_catalog(a.catalog)
    errors, missing_fields = check(catalog)
    if errors:
        print("\n".join("ERROR: " + e for e in errors)); return 1
    os.makedirs(run_dir, exist_ok=True)
    try:
        export(catalog, ids, os.path.join(run_dir, "mutants"))
    except KeyError as ex:
        print("ERROR:", ex.args[0]); return 1

    files, absent = [], []
    wanted = [("uvm_log", a.log), ("coverage_report", a.coverage), ("ucdb", a.ucdb), ("config", a.cfg)]
    wanted += [("extra", p) for p in a.extra]
    for role, src in wanted:
        if not src:
            continue
        if not os.path.isfile(src):
            absent.append({"role": role, "path": src}); continue
        dst = os.path.join(run_dir, os.path.basename(src))
        shutil.copy2(src, dst)
        files.append({"role": role, "stored_as": os.path.basename(src),
                      "size_bytes": os.path.getsize(dst), "sha256": sha256(dst)})

    manifest = {
        "run_id": a.run_id,
        "created_utc": datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "active_mutants": ids,
        "mutant_info_files": ["mutants/%s.json" % i for i in ids],
        "incomplete_mutant_info": {i: missing_fields[i] for i in ids if i in missing_fields},
        "files": files,
        "missing_files": absent,
    }
    with open(os.path.join(run_dir, "manifest.json"), "w") as f:
        json.dump(manifest, f, indent=2)
    print("run folder:", run_dir, "| active:", ids, "| files:", len(files), "| missing:", len(absent))
    for m in absent:
        print("WARNING: missing", m["role"], m["path"])
    return 1 if (a.strict and absent) else 0

if __name__ == "__main__":
    sys.exit(main())
