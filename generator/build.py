"""Writes the Vulcan project in ../retail-360 from sources.py and models.py.  python build.py"""
import shutil
from pathlib import Path
import yaml
from models import MODELS
from sources import SOURCES, ROWS

OUT = Path(__file__).resolve().parent.parent / "retail-360"
OWNER = "akshaychametmdcio"


class D(yaml.SafeDumper):
    def ignore_aliases(self, data):
        return True


def write(path, data):
    p = OUT / path
    p.parent.mkdir(parents=True, exist_ok=True)
    p.write_text(data if isinstance(data, str) else yaml.dump(data, Dumper=D, sort_keys=False, width=140, allow_unicode=True))


def q(s):
    return "'" + s.replace("'", "''") + "'"


def words(n):
    return n.replace("_", " ")


def terms_of(c):
    if c.name == "customer_id":
        return ["glossary.customer"]
    if c.kind == "money" and any(k in c.name for k in ("revenue", "amount", "margin", "gross")):
        return ["glossary.revenue"]
    return []


def sql_model(m):
    col_terms = {c.name: terms_of(c) for c in m.cols if terms_of(c)}
    lines = [f"  name {m.full}", "  kind FULL", f"  owner {q(OWNER)}", f"  grains [{', '.join(m.keys)}]",
             f"  description {q(m.desc + ' One row per ' + m.one + '.')}",
             f"  tags ({', '.join(q(t) for t in (m.layer, m.domain, 'retail360', 'synthetic'))})",
             f"  terms ({q('glossary.' + m.domain)})",
             "  columns (\n" + ",\n".join(f"    {c.name} {c.type}" for c in m.cols) + "\n  )",
             "  column_descriptions (\n" + ",\n".join(f"    {c.name} = {q(c.desc)}" for c in m.cols) + "\n  )"]
    if col_terms:
        lines.append("  column_terms (\n" + ",\n".join(f"    {n} = ({', '.join(q(t) for t in ts)})" for n, ts in col_terms.items()) + "\n  )")
    unique = f"unique_values(columns := ({m.keys[0]}))" if len(m.keys) == 1 else f"unique_combination_of_columns(columns := ({', '.join(m.keys)}))"
    lines.append(f"  assertions ({unique}, not_null(columns := ({', '.join(m.keys)})))")
    return "MODEL (\n" + ",\n".join(lines) + "\n);\n\n" + m.sql + "\n"


def measures(m):
    s, out = m.sem, []

    def add(name, type_, expr, desc, syn, tags):
        if m.has(name):
            return
        out.append({"name": name, "type": type_, "expression": expr, "description": desc,
                    "tags": tags, "ai_context": {"instructions": f"{desc}. Computed from {words(m.name)} ({m.one} grain).", "synonyms": syn}})

    add("record_count", "count", f"{{{s}.{m.keys[0]}}}", f"Number of {m.one} rows", [f"how many {words(m.name)}", f"count of {words(m.name)}"], ["count", m.domain])
    for c in m.cols:
        ref, w = f"{{{s}.{c.name}}}", words(c.name)
        if c.name in m.keys and len(m.keys) == 1:
            continue
        if c.kind == "money":
            add(f"total_{c.name}", "sum", ref, f"Total {w} in US dollars", [f"sum of {w}", w], ["money", m.domain])
            add(f"average_{c.name}", "avg", ref, f"Average {w} per {m.one} in US dollars", [f"mean {w}", f"typical {w}"], ["money", "average"])
        elif c.kind == "qty":
            add(f"total_{c.name}", "sum", ref, f"Total {w}", [f"sum of {w}", w], ["volume", m.domain])
        elif c.kind == "rate":
            add(f"average_{c.name}", "avg", ref, f"Average {w}", [f"mean {w}"], ["ratio", m.domain])
        elif c.kind == "bool":
            base = c.name[3:] if c.name.startswith("is_") else c.name
            add(f"{base}_count", "number", f"SUM(CASE WHEN {ref} THEN 1 ELSE 0 END)", f"Number of {m.one} rows where {w} is true", [f"how many {words(base)}"], ["count", m.domain])
            add(f"{base}_share", "number", f"AVG(CASE WHEN {ref} THEN 1.0 ELSE 0.0 END)", f"Share of {m.one} rows where {w} is true, from 0 to 1", [f"{words(base)} rate", f"percentage {words(base)}"], ["ratio", m.domain])
        elif c.kind == "fk":
            base = c.name[:-3] if c.name.endswith("_id") else c.name
            add(f"distinct_{base}s", "count_distinct", ref, f"Number of different {words(base)} values", [f"unique {words(base)}", f"number of {words(base)}s"], ["count", "distinct"])
    return out


def dimension(m, c):
    d = {"name": c.name, "description": c.desc, "tags": [m.domain, c.kind]}
    behavior = {"pk": "identifier", "fk": "identifier", "cat": "categorical", "text": "categorical", "bool": "categorical"}.get(c.kind)
    if behavior:
        d["behavior"] = {"type": behavior}
    if c.kind == "date":
        d["granularities"] = [{"name": g, "interval": f"1 {g}"} for g in ("day", "month", "year")]
    if c.kind == "money":
        d["format"] = "currency"
    if terms_of(c):
        d["terms"] = terms_of(c)
    d["ai_context"] = {"synonyms": [words(c.name)] + ([words(c.name[:-3]) + " key"] if c.name.endswith("_id") else [])}
    return d


def segments(m):
    s, out = m.sem, []
    for c in m.cols:
        if c.kind == "bool" and len(out) < 3:
            base = c.name[3:] if c.name.startswith("is_") else c.name
            out.append({"name": f"{base}_only", "expression": f"{{{s}.{c.name}}} = TRUE", "description": f"Only rows where {words(c.name)} is true",
                        "ai_context": {"synonyms": [f"only {words(base)}"]}})
    for c in m.cols:
        if c.kind == "cat" and "One of:" in c.desc and len(out) < 3:
            v = c.desc.split("One of: ")[1].split(",")[0].split(" (")[0].strip().rstrip(".")
            out.append({"name": f"{c.name}_is_{v.replace('-', '_')}", "expression": f"{{{s}.{c.name}}} = '{v}'", "description": f"Only rows where {words(c.name)} is {v}",
                        "ai_context": {"synonyms": [f"{v} {words(m.name)}"]}})
    return out


DIMS = {f"{n}_id": f"dim_{n}" for n in ("customer", "product", "category", "brand", "supplier", "warehouse", "store", "employee", "campaign")}
STG = {s.cols[0].name: f"stg_{s.name}" for s in SOURCES}


def joins(m):
    target = DIMS if m.layer in ("gold", "mart") and not m.sem.startswith("dim_") else STG if m.layer == "silver" and m.name in [s.name for s in SOURCES] else {}
    return [{"name": target[c.name], "type": "many_to_one", "on": c.name, "ai_context": {"instructions": f"Join to {target[c.name]} for attributes of the {words(c.name[:-3])}."}}
            for c in m.cols if c.name in target and target[c.name] != m.sem and c.name != m.keys[0]]


def semantic(m, ms):
    cats = [c.name for c in m.cols if c.kind == "cat"]
    examples = [{"description": f"how many {words(m.name)} rows are there", "format": "sql", "query": f"SELECT MEASURE({m.sem}.record_count)\nFROM {m.sem};\n"}]
    pick = next((x for x in ms if x["type"] == "sum"), None)
    if pick and cats:
        examples.append({"description": f"{words(pick['name'])} by {words(cats[0])}", "format": "sql",
                         "query": f"SELECT\n  {m.sem}.{cats[0]},\n  MEASURE({m.sem}.{pick['name']})\nFROM {m.sem}\nGROUP BY 1;\n"})
        examples.append({"description": f"{words(pick['name'])} by {words(cats[0])} (REST API)", "format": "rest",
                         "query": f'{{"measures": ["{m.sem}.{pick["name"]}"], "dimensions": ["{m.sem}.{cats[0]}"]}}\n'})
    layer = {"bronze": "raw source data", "silver": "cleaned, joinable data", "gold": "the conformed dimensions and facts to report from", "mart": "pre-summarised figures"}[m.layer]
    d = {"kind": "semantic", "name": m.sem, "depends_on": m.full, "owner": OWNER, "description": f"{m.desc} One row per {m.one}.",
         "tags": [m.layer, m.domain], "terms": ["glossary." + m.domain],
         "ai_context": {"instructions": f"{m.desc} This is {layer} in the {words(m.domain)} domain; grain: {', '.join(m.keys)}. Refer to members as {m.sem}.<member>. "
                                        + ("Prefer the gold and mart models for business questions." if m.layer in ("bronze", "silver") else "Use this for business questions."),
                        "synonyms": [words(m.name), m.one],
                        "caveats": ["All data is synthetic.", "Money is in US dollars."] + (["Already aggregated: add the measures, do not average the averages."] if m.layer == "mart" else []),
                        "examples": examples},
         "dimensions": [dimension(m, c) for c in m.cols], "measures": ms}
    seg, j = segments(m), joins(m)
    if seg:
        d["segments"] = seg
    if j:
        d["joins"] = j
    return d


def metric(m, measure, ts, suffix):
    cats = [c.name for c in m.cols if c.kind == "cat" and not c.name.endswith("weekday")][:3]
    name = f"{m.sem}_{suffix}_by_month"
    return name, {"kind": "metric", "name": name, "measure": f"{m.sem}.{measure['name']}", "ts": f"{m.sem}.{ts}", "granularity": "month",
                  "description": f"{measure['description']}, month by month, for {words(m.name)}.", "owner": OWNER,
                  "dimensions": [{"name": c, "ref": f"{m.sem}.{c}"} for c in cats], "tags": [m.domain, "trend"], "terms": ["glossary." + m.domain],
                  "ai_context": {"instructions": f"Monthly trend of {words(measure['name'])} from {m.sem}.", "synonyms": [f"monthly {words(measure['name'])}", f"{words(measure['name'])} trend"],
                                 "caveats": ["All data is synthetic."]}}


def dq(m):
    ex = [{"expectation": "expect_table_row_count_to_be_between", "min_value": 1, "max_value": 5_000_000,
           "meta": {"name": f"{m.sem}_has_rows", "dimension": "completeness", "description": f"{m.full} is not empty"}}]
    for k in m.keys:
        ex.append({"expectation": "expect_column_values_to_not_be_null", "column": k,
                   "meta": {"name": f"{m.sem}_{k}_not_null", "dimension": "completeness", "description": f"{k} is always set"}})
    if len(m.keys) == 1:
        ex.append({"expectation": "expect_column_values_to_be_unique", "column": m.keys[0],
                   "meta": {"name": f"{m.sem}_{m.keys[0]}_unique", "dimension": "uniqueness", "description": f"{m.keys[0]} is the grain"}})
    return {"kind": "dq", "name": f"{m.sem}_dq", "depends_on": m.full, "expectations": ex, "profiles": [c.name for c in m.cols if c.kind in ("cat", "qty", "money")][:3] or [m.keys[0]]}


def seed_sql():
    out = ["CREATE SCHEMA IF NOT EXISTS retail_src;"]
    for s in SOURCES:
        out.append(f"CREATE TABLE IF NOT EXISTS retail_src.{s.name} (\n  " + ",\n  ".join(f"{c.name} {c.type}{' PRIMARY KEY' if c.kind == 'pk' else ''}" for c in s.cols) + "\n);")
    for s in SOURCES:
        out.append(f"INSERT INTO retail_src.{s.name} ({', '.join(c.name for c in s.cols)})\nSELECT\n  " + ",\n  ".join(c.sql for c in s.cols)
                   + f"\nFROM generate_series(1, {ROWS[s.name]}) AS g(n)\nWHERE NOT EXISTS (SELECT 1 FROM retail_src.{s.name});")
    return out


TERMS = sorted({m.domain for m in MODELS.values()})


def main():
    shutil.rmtree(OUT, ignore_errors=True)
    totals = dict(sql=0, semantic=0, dimensions=0, measures=0, joins=0, segments=0, metrics=0, checks=0)
    trend = []
    for m in MODELS.values():
        write(f"models/{m.layer}/{m.name}.sql", sql_model(m))
        ms = measures(m)
        d = semantic(m, ms)
        write(f"models/semantics/{m.sem}.yml", d)
        check = dq(m)
        write(f"dq/{m.sem}.yml", check)
        totals["sql"] += 1
        totals["semantic"] += 1
        totals["dimensions"] += len(d["dimensions"])
        totals["measures"] += len(ms)
        totals["joins"] += len(d.get("joins", []))
        totals["segments"] += len(d.get("segments", []))
        totals["checks"] += len(check["expectations"])
        ts = next((c.name for c in m.cols if c.kind == "date" and c.name.endswith("_month")), None) or next((c.name for c in m.cols if c.kind == "date"), None)
        sums = [x for x in ms if x["type"] == "sum"]
        if ts and m.layer in ("gold", "mart") and not m.sem.startswith("dim_"):
            trend.append((m, ts, sums))
    chosen = [(m, sums[0] if sums else measures(m)[0], ts, "total") for m, ts, sums in trend if m.layer == "gold"]
    chosen += [(m, measures(m)[0], ts, "volume") for m, ts, _ in trend if m.layer == "gold"]
    chosen += [(m, sums[0], ts, "total") for m, ts, sums in trend if m.layer == "mart" and sums]
    for m, measure, ts, suffix in chosen[:50]:
        name, d = metric(m, measure, ts, suffix)
        write(f"models/metrics/{name}.yml", d)
        totals["metrics"] += 1

    summary = (f"{totals['sql']} models, {totals['semantic']} semantic models, {totals['dimensions']} dimensions, {totals['measures']} measures, "
               f"{totals['joins']} joins, {totals['segments']} segments, {totals['metrics']} metrics and {totals['checks']} quality checks")
    desc = ("Retail 360: a synthetic omnichannel retailer covering sales, merchandising, customers, supply chain, stores, marketing, finance, "
            f"customer service and people. Four layers (raw, staging, core dimensions and facts, marts): {summary}. All money is in US dollars.")
    write("config.yaml", {
        "name": "retail-360", "display_name": "Retail 360", "description": desc, "version": "1.0.0", "discoverable": True, "alignment": "source_aligned",
        "domain": "retail", "tags": ["retail", "sales", "supply-chain", "customer", "marketing", "finance", "synthetic"],
        "terms": ["glossary.customer", "glossary.revenue"] + ["glossary." + t for t in TERMS if t != "customer"], "status": "Active", "usage_path": "./usage.yaml",
        "ignore_patterns": ["*-deploy.yaml"], "model_defaults": {"dialect": "postgres", "start": "2025-01-01", "cron": "@daily"},
        "gateways": {"default": {"connection": {"type": "depot", "address": "dataos://analyticspg"},
                                 "state_connection": {"type": "depot", "address": "dataos://analyticspg"}, "state_schema": "retail_state"},
                     "local": {"connection": {"type": "postgres", "host": "127.0.0.1", "port": "{{ env_var(\"RETAIL_PG_PORT\", \"55433\") }}", "user": "postgres",
                                              "password": "{{ env_var(\"RETAIL_PG_PASSWORD\", \"postgres\") }}", "database": "retail_dev"}}},
        "users": [{"username": OWNER, "email": OWNER, "type": "OWNER"}],
        "notification_targets": [{"type": "console", "notify_on": ["apply_end", "apply_failure"]}],
        "physical_schema_mapping": {"^retail_.*$": "retail_physical"},
        "before_all": seed_sql(),
        "deployment": {"engine": "postgres", "repo": {"url": "https://github.com/Akshayram11/retail-360-dp", "base_dir": "retail-360-dp/retail-360"},
                       "compute": "ai-compute", "run_as_user": OWNER},
    })
    write("usage.yaml", {
        "good_for": ["Sales, margin and basket questions by channel, region, store, product, category and brand", "Stock, purchasing, shipping and returns performance",
                     "Customer value, loyalty, web traffic, campaign and support questions"],
        "not_for": ["Any real business decision: the data is synthetic", "Official finance reporting"],
        "caveats": [{"title": "Synthetic data", "details": "All rows are generated deterministically by before_all in config.yaml; dates run from 2025-01-01 to late 2026.", "severity": "medium"},
                    {"title": "Amounts are not reconciled", "details": "Order, payment and line amounts are generated independently, so they do not add up to each other.", "severity": "medium"},
                    {"title": "Currency", "details": "All money is in US dollars.", "severity": "low"}]})
    write("README.md", f"# Retail 360\n\n{desc}\n\nGenerated by `../generator/build.py`; change the generator, not these files.\n")
    (OUT / "tests").mkdir(exist_ok=True)
    print(summary)


if __name__ == "__main__":
    main()
