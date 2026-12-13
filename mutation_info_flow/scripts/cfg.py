"""Parse the team's Config.txt (lines like 'm2=1'; '//' and '#' comments) -> {ID: bool}."""
import re
from collections import OrderedDict

_LINE = re.compile(r"^([A-Za-z_]\w*)\s*=\s*(\w+)\s*;?$")

def read_cfg(path):
    cfg = OrderedDict()
    with open(path, encoding="utf-8-sig", errors="replace") as f:
        for n, raw in enumerate(f, 1):
            line = raw.split("//", 1)[0].split("#", 1)[0].strip()
            if not line:
                continue
            m = _LINE.match(line)
            if not m:
                raise ValueError("%s:%d: bad line: %r" % (path, n, raw.strip()))
            name, val = m.group(1).upper(), m.group(2).upper()
            if val not in ("ON", "OFF", "1", "0"):
                raise ValueError("%s:%d: value must be 1/0/ON/OFF, got %r" % (path, n, m.group(2)))
            cfg[name] = val in ("ON", "1")
    return cfg

def active(cfg):
    return [k for k, v in cfg.items() if v]
