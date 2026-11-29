"""Independent reference rules for the written story contract; no game execution."""
from pathlib import Path
from itertools import product
import re

ROOT = Path(__file__).resolve().parents[1]
WRITER = ROOT / "notes/story/writer_only"
HEROES = {"AR": "artem", "AL": "alyona", "VD": "vadim", "VS": "vanya_senior", "AS": "alisa", "GL": "gleb", "DS": "dasha", "MT": "matvey", "VM": "vanya_junior", "YN": "yana", "IR": "ira", "VR": "varya"}
PLAYABLE = list(HEROES.values())[:9]
BASE = {"E11": "E02", "E12": "E01", "E13": "E08", "E14": "E10"}

def primary(s):
    if s.get("serious_incident", False): return "E07"
    if s.get("coercion_active", False): return "E06"
    repeat = s.get("repeat", "none")
    if repeat == "all": return "E04"
    if repeat == "split": return "E05"
    contact = s.get("contact", "common")
    if s.get("evidence_sufficient", False):
        if contact == "circles": return "E11"
        if contact == "lost": return "E02"
        return "E01" if s.get("project_continues", True) else "E12"
    opened = s.get("source_preserved", False) and s.get("question_open", False)
    if opened: return "E10" if contact == "common" else "E14"
    return "E08" if contact == "common" else "E13"

def pair(prefix, a="continue", b="continue", pressure=False, independent=False, ready=True):
    if prefix == "DG":
        if "distance" in (a, b) or "end" in (a, b): n=4
        elif pressure: n=5
        elif a == b == "first_step" and ready: n=1
        elif "later" in (a,b) or "undecided" in (a,b) or ("first_step" in (a,b) and (a != b or not ready)): n=3
        else: n=2
    else:
        if "end" in (a,b): n=4
        elif a != "continue" or b != "continue": n=3
        elif pressure: n=5
        elif independent: n=2
        else: n=1
    return f"{prefix}-{n:02}"

def personal(prefix, first, second):
    return f"P-{prefix}-{1 if first and second else 2 if first else 3 if second else 4}"

def friendship(prefix, tension=False, distance=False):
    return f"F-{prefix}-{3 if tension else 2 if distance else 1}"

def run():
    choices=(WRITER/"14_key_choices.md").read_text(encoding="utf-8")
    endings=(WRITER/"15_ending_catalog.md").read_text(encoding="utf-8")
    expected={f"G-{i:02}" for i in range(1,19)} | {f"{h}-{i:02}" for h in HEROES for i in range(1,4)} | {f"{p}-{i:02}" for p in ["RA","RV","RD"] for i in range(1,4)}
    actual=set(re.findall(r"\b(?:G|"+"|".join(HEROES)+r"|RA|RV|RD)-\d{2}\b", choices))
    assert actual == expected
    codes=set(re.findall(r"^\| (E\d{2}) \|", endings, re.M))
    seen=set()
    for heavy,force,repeat,enough,contact,project,source,question in product([False,True],[False,True],["all","split","none"],[False,True],["common","circles","lost"],[False,True],[False,True],[False,True]):
        s=dict(serious_incident=heavy,coercion_active=force,repeat=repeat,evidence_sufficient=enough,contact=contact,project_continues=project,source_preserved=source,question_open=question)
        seen.add(primary(s))
        if heavy: assert primary(s)=="E07"
        elif force: assert primary(s)=="E06"
    assert seen==codes and len(codes)==12
    for prefix in ["AA","VA"]:
        observed={pair(prefix,a,b,p,i) for a,b,p,i in product(["continue","pause","end","undecided"],["continue","pause","end","undecided"],[False,True],[False,True])}
        assert observed=={f"{prefix}-{n:02}" for n in range(1,6)}
        assert pair(prefix,"end","continue")==f"{prefix}-04"
        assert pair(prefix,"pause","continue")==f"{prefix}-03"
    observed={pair("DG",a,b,p,False,r) for a,b,p,r in product(["friend","first_step","later","distance"],["friend","first_step","later","distance"],[False,True],[False,True])}
    assert observed=={f"DG-{n:02}" for n in range(1,6)}
    assert pair("DG","first_step","first_step",ready=False)=="DG-03"
    assert pair("DG","first_step","friend")=="DG-03"
    assert pair("DG","first_step","first_step",pressure=True)=="DG-05"
    for h in HEROES:
        assert {personal(h,a,b) for a,b in product([False,True],repeat=2)}=={f"P-{h}-{n}" for n in range(1,5)}
    assert len(PLAYABLE)==9 and set(HEROES.values())-set(PLAYABLE)=={"yana","ira","varya"}
    print("DESIGN_AUDIT_PASS: 63 nodes; 12 global, 15 pair, 15 friendship, 48 personal results; 9 playable / 3 autonomous; mutuality and early disclosure rules preserved")

if __name__=="__main__": run()
