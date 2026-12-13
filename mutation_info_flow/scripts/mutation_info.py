#!/usr/bin/env python3
"""Mutation info = the ONLY structured thing we write.  One catalog, one fixed structure.

  mutation_info.py validate --catalog mutation_catalog.yaml [--strict]
  mutation_info.py export   --catalog mutation_catalog.yaml --cfg Config.txt --out mutants/ [--all] [--strict]

Output per mutant (same structure as sample_mutation_metadata.json, minus execution/coverage):
  {"mutant_id": "M2", "mutation": {source_file, module, line, operator,
                                   mutation_type, original_code, mutated_code, description}}
"""
import argparse, json, os, re, sys
from collections import OrderedDict
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from cfg import read_cfg, active

MUTATION_KEYS = ["source_file", "module", "line", "operator",
                 "mutation_type", "original_code", "mutated_code", "description"]
OPERATORS = {"condition_change", "statement_deletion", "expression_change",
             "constant_change", "assignment_change", "reset_change", "timing_change"}
ID_RE = re.compile(r"^M\d+$")
TYPE_RE = re.compile(r"^[A-Z][A-Z0-9_]*$")

def load_catalog(path):
    try:
        import yaml
        with open(path, encoding="utf-8") as f:
            return yaml.safe_load(f) or {}
    except ImportError:
        res = {}
        curr_mid = None
        curr_dict = None
        with open(path, encoding="utf-8") as f:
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

def check(catalog):
    """Returns (errors, missing). errors = structure is wrong; missing = fields still null."""
    errors, missing = [], {}
    for mid, rec in catalog.items():
        if not ID_RE.match(str(mid)):
            errors.append("%s: id must look like M<number>" % mid)
        if not isinstance(rec, dict) or set(rec) != {"mutation"}:
            errors.append("%s: entry must contain exactly one key: 'mutation'" % mid)
            continue
        mut = rec["mutation"]
        if not isinstance(mut, dict):
            errors.append("%s: 'mutation' must be a mapping" % mid)
            continue
        for k in sorted(set(mut) - set(MUTATION_KEYS)):
            errors.append("%s: unknown field %r" % (mid, k))
        for k in MUTATION_KEYS:
            if mut.get(k) in (None, ""):
                missing.setdefault(mid, []).append(k)
        ln = mut.get("line")
        if ln is not None and (isinstance(ln, bool) or not isinstance(ln, int) or ln < 1):
            errors.append("%s: line must be a positive integer" % mid)
        op = mut.get("operator")
        if op is not None and op not in OPERATORS:
            errors.append("%s: operator %r not in %s" % (mid, op, sorted(OPERATORS)))
        mt = mut.get("mutation_type")
        if mt is not None and not TYPE_RE.match(str(mt)):
            errors.append("%s: mutation_type must be UPPER_SNAKE_CASE" % mid)
    return errors, missing

def to_record(mid, rec):
    mut = rec["mutation"]
    return OrderedDict([("mutant_id", mid),
                        ("mutation", OrderedDict((k, mut.get(k)) for k in MUTATION_KEYS))])

def export(catalog, ids, outdir):
    unknown = [i for i in ids if i not in catalog]
    if unknown:
        raise KeyError("not in catalog: %s" % ", ".join(unknown))
    os.makedirs(outdir, exist_ok=True)
    paths = []
    for mid in ids:
        p = os.path.join(outdir, mid + ".json")
        with open(p, "w") as f:
            json.dump(to_record(mid, catalog[mid]), f, indent=2)
        paths.append(p)
    return paths

def main(argv=None):
    ap = argparse.ArgumentParser()
    sub = ap.add_subparsers(dest="cmd", required=True)
    v = sub.add_parser("validate"); v.add_argument("--catalog", required=True); v.add_argument("--strict", action="store_true")
    e = sub.add_parser("export");   e.add_argument("--catalog", required=True); e.add_argument("--cfg")
    e.add_argument("--out", required=True); e.add_argument("--all", action="store_true"); e.add_argument("--strict", action="store_true")
    a = ap.parse_args(argv)

    catalog = load_catalog(a.catalog)
    errors, missing = check(catalog)
    for m in errors:
        print("ERROR:", m)
    if errors:
        return 1

    if a.cmd == "validate":
        for mid, ks in missing.items():
            print("incomplete %s: %s" % (mid, ", ".join(ks)))
        print("%d mutants, %d incomplete" % (len(catalog), len(missing)))
        return 1 if (a.strict and missing) else 0

    if a.all:
        ids = list(catalog)
    elif a.cfg:
        ids = active(read_cfg(a.cfg))
    else:
        print("ERROR: give --cfg or --all"); return 1
    try:
        paths = export(catalog, ids, a.out)
    except KeyError as ex:
        print("ERROR:", ex.args[0]); return 1
    inc = {i: missing[i] for i in ids if i in missing}
    for mid, ks in inc.items():
        print("WARNING %s is incomplete: %s" % (mid, ", ".join(ks)))
    print("exported %d mutant file(s) to %s" % (len(paths), a.out))
    return 1 if (a.strict and inc) else 0

if __name__ == "__main__":
    sys.exit(main())
