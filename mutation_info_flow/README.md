# Mutation info flow

Scope: we write ONLY the mutant info (one fixed structure). Everything else (UVM log, coverage report, UCDB)
is handed over as raw files and parsed by the advisor side.

## Files
- mutation_catalog.yaml     one entry per mutant, always the same fields. null = still to fill.
- scripts/mutation_info.py  validate the catalog / export <ID>.json per active mutant
- scripts/collect_reports.py copy one run's raw files + mutant JSONs into runs/<RUN_ID>/ + manifest.json (no parsing)
- scripts/cfg.py            reads the existing Config.txt (m2=1 ...)
- Makefile.mut              targets: check_catalog, mutation_info, cov_report, collect, test_info

## Use (add to the main Makefile:  include mutation_info_flow/Makefile.mut)
    make check_catalog          # what is still missing in the catalog
    make mutation_info          # mutants/<ID>.json for the mutants enabled in Config.txt
    make cov_report             # vcover report from cov.ucdb        (needs QuestaSim)
    make collect RUN_ID=M2_001  # runs/M2_001/{sim.log, cov_report.txt, cov.ucdb, Config.txt, mutants/, manifest.json}

Variables you can override: CFG, CATALOG, LOG, UCDB, COV_REPORT, RUNS_DIR, RUN_ID.

## Fixed structure of a mutant (same as the "mutation" block in sample_mutation_metadata.json)
{"mutant_id": "M2", "mutation": {"source_file", "module", "line", "operator", "mutation_type",
                                  "original_code", "mutated_code", "description"}}
