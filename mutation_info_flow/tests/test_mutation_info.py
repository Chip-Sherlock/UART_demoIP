import json, os, sys, tempfile, unittest, copy
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "scripts"))
from cfg import read_cfg, active
import mutation_info as mi
import collect_reports as cr

CATALOG = os.path.join(HERE, "..", "mutation_catalog.yaml")
CFG = os.path.join(HERE, "Config.sample.txt")   # real Config.txt from the UART repo (m1,m2,m17,m18)
MUT_KEYS = ["source_file", "module", "line", "operator", "mutation_type",
            "original_code", "mutated_code", "description"]   # = "mutation" block of the sample JSON

def good():
    return {"M1": {"mutation": {k: None for k in MUT_KEYS}}}

class Cfg(unittest.TestCase):
    def test_real_config(self):
        self.assertEqual(active(read_cfg(CFG)), ["M1", "M2", "M17", "M18"])
    def test_formats(self):
        with tempfile.NamedTemporaryFile("w", suffix=".txt", delete=False) as f:
            f.write("// c\nm1 = ON ;\nM2=off\n# x\n\nm3=1\n")
        c = read_cfg(f.name)
        self.assertEqual(dict(c), {"M1": True, "M2": False, "M3": True})
    def test_bad_line(self):
        with tempfile.NamedTemporaryFile("w", suffix=".txt", delete=False) as f:
            f.write("m1==2\n")
        with self.assertRaises(ValueError):
            read_cfg(f.name)

class Catalog(unittest.TestCase):
    def test_real_catalog_has_no_structure_errors(self):
        errors, missing = mi.check(mi.load_catalog(CATALOG))
        self.assertEqual(errors, [])
        self.assertEqual(missing, {})            # all 19 mutants are filled

    def test_bad_id(self):
        c = {"X1": good()["M1"]}
        self.assertTrue(any("id" in e for e in mi.check(c)[0]))
    def test_unknown_field(self):
        c = good(); c["M1"]["mutation"]["extra"] = 1
        self.assertTrue(any("unknown field" in e for e in mi.check(c)[0]))
    def test_extra_top_level_key(self):
        c = good(); c["M1"]["execution"] = {}
        self.assertTrue(mi.check(c)[0])
    def test_bad_line_and_operator_and_type(self):
        c = good(); m = c["M1"]["mutation"]
        m.update(line=0, operator="nope", mutation_type="lower_case")
        errs = mi.check(c)[0]
        self.assertEqual(len(errs), 3)
    def test_missing_fields_reported(self):
        c = good(); c["M1"]["mutation"].update(module="m", description="d")
        self.assertNotIn("module", mi.check(c)[1]["M1"])
        self.assertIn("original_code", mi.check(c)[1]["M1"])

class Export(unittest.TestCase):
    def test_structure_matches_sample(self):
        cat = mi.load_catalog(CATALOG)
        with tempfile.TemporaryDirectory() as d:
            paths = mi.export(cat, active(read_cfg(CFG)), d)
            self.assertEqual([os.path.basename(p) for p in paths], ["M1.json", "M2.json", "M17.json", "M18.json"])
            rec = json.load(open(paths[0]))
            self.assertEqual(list(rec), ["mutant_id", "mutation"])
            self.assertEqual(list(rec["mutation"]), MUT_KEYS)
            self.assertEqual(rec["mutant_id"], "M1")
            self.assertEqual(rec["mutation"]["module"], "uart_tx")
    def test_unknown_active_mutant(self):
        with self.assertRaises(KeyError):
            mi.export(mi.load_catalog(CATALOG), ["M99"], tempfile.mkdtemp())
    def test_cli_strict_succeeds_when_complete(self):
        out = tempfile.mkdtemp()
        self.assertEqual(mi.main(["export", "--catalog", CATALOG, "--cfg", CFG, "--out", out]), 0)
        self.assertEqual(mi.main(["export", "--catalog", CATALOG, "--cfg", CFG, "--out", out, "--strict"]), 0)

class Collect(unittest.TestCase):
    def setUp(self):
        self.d = tempfile.mkdtemp()
        for n, txt in [("sim.log", "log"), ("cov_report.txt", "cov"), ("cov.ucdb", "bin")]:
            open(os.path.join(self.d, n), "w").write(txt)
    def run_collect(self, extra=()):
        return cr.main(["--catalog", CATALOG, "--cfg", CFG, "--run-id", "R1", "--outdir", os.path.join(self.d, "runs"),
                        "--log", os.path.join(self.d, "sim.log"),
                        "--coverage", os.path.join(self.d, "cov_report.txt"),
                        "--ucdb", os.path.join(self.d, "cov.ucdb"), *extra])
    def test_collects_raw_files_untouched(self):
        self.assertEqual(self.run_collect(), 0)
        run = os.path.join(self.d, "runs", "R1")
        self.assertEqual(open(os.path.join(run, "sim.log")).read(), "log")      # not parsed, not modified
        man = json.load(open(os.path.join(run, "manifest.json")))
        self.assertEqual(man["active_mutants"], ["M1", "M2", "M17", "M18"])
        self.assertEqual({f["role"] for f in man["files"]}, {"uvm_log", "coverage_report", "ucdb", "config"})
        self.assertTrue(os.path.isfile(os.path.join(run, "mutants", "M18.json")))
        self.assertEqual(man["missing_files"], [])
    def test_refuses_to_overwrite(self):
        self.run_collect()
        self.assertEqual(self.run_collect(), 1)
        self.assertEqual(self.run_collect(["--force"]), 0)
    def test_missing_file_is_reported_not_invented(self):
        os.remove(os.path.join(self.d, "cov.ucdb"))
        self.assertEqual(self.run_collect(), 0)
        man = json.load(open(os.path.join(self.d, "runs", "R1", "manifest.json")))
        self.assertEqual([m["role"] for m in man["missing_files"]], ["ucdb"])
        self.assertEqual(self.run_collect(["--strict", "--force"]), 1)

if __name__ == "__main__":
    unittest.main()
