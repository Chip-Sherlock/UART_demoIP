#!/usr/bin/env python3
"""Summarize the runs made by run_all.do: one row per mutant, compared with the baseline.

    python summarize_runs.py                 # reads runs_all/, writes runs_all/summary.csv and summary.md

For each run it reads sim.log (verdict) and dut.vcd (DUT outputs: tx, done_tx, tx_active,
rx_data_out) and reports:
  status    KILLED (a check failed or UVM error), SURVIVED (all checks passed),
            INCONCLUSIVE (did not finish: hang / timeout / crash)
  outputs   same / differ: DUT outputs compared with the baseline, same test and seed
  hint      what that combination suggests for the advisor
Standard library only.
"""
import csv
import re
import sys
from pathlib import Path

RUNS = Path(sys.argv[1]) if len(sys.argv) > 1 else Path("runs_all")
SIGNALS = ("tx", "done_tx", "tx_active", "rx_data_out")


def parse_log(path):
    text = path.read_text(encoding="utf-8", errors="replace")
    finish = re.search(r"\*\*\s*Note:\s*\$finish", text)
    body = text[:finish.start()] if finish else text  # errors after $finish (e.g. project .mpf) don't count
    count = lambda sev: max([int(n) for n in re.findall(rf"UVM_{sev}\s*:\s*(\d+)", text)] or [0])
    return {
        "finished": bool(finish),
        "tx_pass": len(re.findall(r"\[TRANSACTION\]::TX PASS", body)),
        "rx_pass": len(re.findall(r"\[TRANSACTION\]::RX PASS", body)),
        "rx_fail": len(re.findall(r"\[TRANSACTION\]::RX FAIL", body)),
        "uvm_error": count("ERROR"),
        "uvm_fatal": count("FATAL"),
        "sim_error": bool(re.search(r"^#\s*\*\*\s*(?:Error|Fatal)", body, re.M)),
        "crashed": bool(re.search(r"\*\*\s*Fatal:\s*\(SIGSEGV\)", text)),
        "end_time_ps": int(m.group(1)) if (m := re.search(r"Time:\s*(\d+)\s*ps", text[finish.start():] if finish else "")) else None,
    }


def parse_vcd(path):
    """Ordered list of (time, signal, value) for the DUT output signals."""
    ids, changes, now = {}, [], 0
    if not path.exists():
        return None
    for line in path.read_text(encoding="utf-8", errors="replace").splitlines():
        line = line.strip()
        if line.startswith("$var"):
            parts = line.split()
            if len(parts) >= 5 and parts[4] in SIGNALS:
                ids[parts[3]] = parts[4]
        elif line.startswith("#") and line[1:].isdigit():
            now = int(line[1:])
        elif line[:1] in "01xzXZ" and line[1:] in ids:
            changes.append((now, ids[line[1:]], line[0].lower()))
        elif line[:1] in "bB" and " " in line:
            value, ident = line[1:].split(None, 1)
            if ident in ids:
                changes.append((now, ids[ident], value.lower().lstrip("0") or "0"))
    return changes


def first_divergence(base, mut):
    """First time at which the two runs' output values differ. Changes at the same time are
    compared as a set, so the order the simulator happened to write them in doesn't count."""
    def by_time(changes):
        steps = {}
        for t, sig, val in changes:
            steps.setdefault(t, {})[sig] = val
        return steps
    a, b = by_time(base), by_time(mut)
    state_a, state_b = {}, {}
    for t in sorted(set(a) | set(b)):
        state_a.update(a.get(t, {}))
        state_b.update(b.get(t, {}))
        diff = [s for s in SIGNALS if state_a.get(s) != state_b.get(s)]
        if diff:
            return f"{t} ps: " + ", ".join(f"{s} baseline={state_a.get(s)} mutant={state_b.get(s)}" for s in diff)
    if not mut and base:
        return "mutant recorded no output changes"
    return None


def describe(mutdef, k):
    m = re.search(rf"^\s*parameter\s+(?:bit\s+)?m{k}\s*=\s*\d+\s*;\s*//\s*(.*)$", mutdef, re.M)
    return m.group(1).strip() if m else ""


def main():
    if not (RUNS / "baseline").is_dir():
        print(f"No {RUNS}/baseline folder: run 'do run_all.do' in Questa first.")
        return 1
    mutdef = Path("mutdef.txt").read_text(encoding="utf-8", errors="replace") if Path("mutdef.txt").exists() else ""
    base_log = parse_log(RUNS / "baseline" / "sim.log")
    base_vcd = parse_vcd(RUNS / "baseline" / "dut.vcd")
    base_ok = base_log["finished"] and base_log["rx_fail"] == 0 and not base_log["uvm_error"] and base_log["rx_pass"] > 0
    rows = []
    names = sorted((d.name for d in RUNS.iterdir() if d.is_dir() and d.name != "baseline"),
                   key=lambda n: int(re.sub(r"\D", "", n) or -1))
    for name in ["baseline"] + names:
        log_path = RUNS / name / "sim.log"
        if not log_path.exists():
            continue
        log = parse_log(log_path)
        if not log["finished"]:
            status = "INCONCLUSIVE"
        elif log["rx_fail"] or log["uvm_error"] or log["uvm_fatal"] or log["sim_error"]:
            status = "KILLED" if base_ok else "FLAGGED"
        else:
            status = "SURVIVED" if name != "baseline" else "CLEAN"
        vcd = parse_vcd(RUNS / name / "dut.vcd")
        div = first_divergence(base_vcd, vcd) if (base_vcd is not None and vcd is not None) else "no vcd"
        outputs = "-" if name == "baseline" else ("differ" if div and div != "no vcd" else ("same" if div is None else "?"))
        if name == "baseline":
            hint = "reference run" if base_ok else "BASELINE NOT CLEAN: results below cannot be attributed"
        elif status == "INCONCLUSIVE" and log["crashed"]:
            hint = "simulator crashed (SIGSEGV): rerun this mutant"
        elif status == "INCONCLUSIVE":
            hint = "did not finish in the time limit (hang?)"
        elif status == "KILLED":
            hint = "detected by the testbench"
        elif outputs == "differ":
            hint = "propagated_not_detected: outputs changed, every check passed"
        elif outputs == "same":
            hint = "no visible effect: not activated / not propagated / equivalent"
        else:
            hint = "survived; no output comparison available"
        rows.append({"run": name, "description": "" if name == "baseline" else describe(mutdef, re.sub(r"\D", "", name)),
                     "status": status, "rx_pass": log["rx_pass"], "rx_fail": log["rx_fail"],
                     "uvm_error": log["uvm_error"], "end_time_ps": log["end_time_ps"] or "",
                     "outputs_vs_baseline": outputs, "first_divergence": "" if outputs != "differ" else div, "hint": hint})

    with open(RUNS / "summary.csv", "w", newline="", encoding="utf-8") as f:
        writer = csv.DictWriter(f, fieldnames=list(rows[0]))
        writer.writeheader()
        writer.writerows(rows)
    lines = ["| run | description | status | RX pass/fail | outputs vs baseline | hint |", "|---|---|---|---|---|---|"]
    lines += [f"| {r['run']} | {r['description']} | {r['status']} | {r['rx_pass']}/{r['rx_fail']} | "
              f"{r['outputs_vs_baseline']} | {r['hint']} |" for r in rows]
    (RUNS / "summary.md").write_text("\n".join(lines) + "\n", encoding="utf-8")
    print("\n".join(lines))
    counts = {s: sum(r["status"] == s for r in rows[1:]) for s in ("KILLED", "SURVIVED", "INCONCLUSIVE")}
    total = len(rows) - 1
    print(f"\n{total} mutants: {counts}. Mutation score (killed / mutants): {counts['KILLED']}/{total}")
    print(f"Written: {RUNS / 'summary.csv'} and {RUNS / 'summary.md'}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
