import sys, os, json, configparser
out = {}
for p in sys.argv[1:]:
    entry = {"name": "", "icon": "", "type": "", "link": os.path.islink(p)}
    if p.lower().endswith(".desktop"):
        try:
            c = configparser.RawConfigParser(strict=False, interpolation=None)
            c.optionxform = str
            c.read(p, encoding="utf-8")
            d = c["Desktop Entry"]
            entry["name"] = d.get("Name", "")
            entry["icon"] = d.get("Icon", "")
            entry["type"] = d.get("Type", "")
        except Exception:
            pass
    out[p] = entry
print(json.dumps(out))
