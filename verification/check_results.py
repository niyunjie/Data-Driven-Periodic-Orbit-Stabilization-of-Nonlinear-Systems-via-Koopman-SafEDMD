"""Check matched initial states and reconstruct counts from the saved rollouts.
Run with Python 3.10+. Pass output/comparison to check a new MATLAB run.
"""
import csv
import math
import re
import statistics
import sys
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
config = (ROOT/"src/config/defaultConfig.m").read_text(encoding="utf-8")
rich = config.split("case 'rich'", 1)[1].split("cfg.systemNames", 1)[1].split("};", 1)[0]
SYSTEMS = tuple(re.findall(r"'([a-z0-9_]+)'", rich))
METHODS = ("open", "joint_linear", "staged_linear", "bilinear",
           "projected", "quadratic", "tangent", "tangent_projected")
SEEDS = ("41", "137", "503", "701", "1009", "2027")


def read(path):
    with path.open(encoding="utf-8-sig", newline="") as f:
        return list(csv.DictReader(f))


def require(ok, context):
    if not ok:
        raise ValueError(f"Inconsistent trial data: {context}")


def check_screens(folder, targets):
    reference = ("unstable_hopf", "van_der_pol", "forced_duffing")
    screens = {}
    for budget, systems, probes in (("quick",reference,60),("full",reference,350),("rich",SYSTEMS,120)):
        rows = read(folder/f"{budget}.csv")
        screens[budget] = rows
        require(tuple(row["system"] for row in rows)==systems, budget)
        for row in rows:
            case = row["system"]
            require(row["category"]==targets[case]["category"], (budget,case))
            require(int(row["probeCount"])==probes, (budget,case,"probes"))
            for field in ("closedSuccess","openSuccess","closedEscape","openEscape","saturation"):
                require(0<=float(row[field])<=1, (budget,case,field))
            if budget=="rich":
                require(row["targetDefect"]==targets[case]["targetDefect"], (budget,case))
            if row["diagnosticStatus"]=="positive_sampled_margin":
                require(float(row["smallGainMargin"])>0 and int(row["invalidProbes"])==0 and
                        float(row["rhoAK"])<1 and float(row["maxInputBound"])<=1.25, (budget,case))
    candidates = read(folder/"dictionaries.csv")
    require(len(candidates)==6*len(SYSTEMS), "dictionary coverage")
    for row in screens["rich"]:
        case = row["system"]
        entries = [r for r in candidates if r["system"]==case]
        selected = [r for r in entries if r["selected"]=="1"]
        require(len({r["dictionary"] for r in entries})==6 and len(selected)==1, case)
        for field in ("dictionary","gainScale","N","rhoAK","valXiRmse"):
            require(selected[0][field]==row[field], (case,field))
    radial = read(folder/"radius.csv")
    expected = [(name,scale) for name in SYSTEMS for scale in (0.5,0.75,1,1.25,1.5)]
    require([(r["system"],float(r["radiusScale"])) for r in radial]==expected, "radius sweep")
    for r,(case,scale) in zip(radial,expected):
        require(math.isclose(float(r["radius"]),scale*float(targets[case]["testRadius"])),case)
        for strategy in ("open","closed"):
            success = float(r[strategy+"Success"])
            escaped = float(r[strategy+"Escape"])
            require(min(success,escaped)>=0 and success+escaped<=1+1e-12, (case,scale,strategy))
    print(f"Verified 28 cases, {len(candidates)} dictionary candidates, two budgets and {len(radial)} radius settings.")


def main():
    folder = Path(sys.argv[1]) if len(sys.argv)>1 else ROOT/"results"
    summary = read(folder/("summary.csv" if (folder/"summary.csv").exists() else "comparison.csv"))
    trials = read(folder/"trials.csv")
    catalog = read(folder/"catalog.csv")
    followup = read(folder/"followup.csv")
    require(len(set(SYSTEMS))==len(SYSTEMS)==28, "expected 28 distinct catalog cases")
    require(tuple(r["system"] for r in catalog)==SYSTEMS, "system catalog")
    require(tuple(r["system"] for r in followup)==SYSTEMS, "follow-up coverage")
    targets = {row["system"]:row for row in catalog}
    for row in catalog:
        for field in ("directedSpeed", "returnTime", "testRadius", "successTol"):
            require(0<float(row[field])<math.inf, (row["system"],field))
        require(0<=float(row["targetDefect"])<=1e-3*float(row["testRadius"]), row["system"])
    n = len(SYSTEMS)*len(SEEDS)*len(METHODS)
    require(len(summary)==n and len(trials)==40*n, "incomplete summary or trial data")
    by_arm = defaultdict(dict)
    starts = {}
    for r in trials:
        key = (r["system"],r["seed"],r["method"])
        t = int(r["trial"])
        require(1<=t<=40 and t not in by_arm[key], (key,t))
        by_arm[key][t] = r
        pair = key[:2] + (t,)
        point = (r["xi1"],r["xi2"],r["initialNorm"])
        require(starts.setdefault(pair,point)==point, pair)
        x,y = map(float,point[:2])
        require(key[0] in targets and math.isnan(y)==(targets[key[0]]["dimension"]=="1"), key)
        radius = abs(x) if math.isnan(y) else math.hypot(x,y)
        require(math.isclose(radius,float(point[2]),rel_tol=1e-11), pair)
    totals = defaultdict(int)
    fits = defaultdict(dict)
    checked = set()
    for row in summary:
        key = (row["system"],row["seed"],row["method"])
        case,seed,arm = key
        require(case in SYSTEMS and arm in METHODS and seed in SEEDS and key not in checked,key)
        for field in ("targetDefect","testRadius","successTol"):
            require(row[field]==targets[case][field], (key,field))
        checked.add(key)
        fits[case,seed][arm] = row
        split = "exploratory" if seed in SEEDS[:3] else "followup"
        require(row["split"]==split and len(by_arm[key])==int(row["nTrials"])==40,key)
        require(int(row["steps"])==12 and int(row["trainCount"])==240 and
                int(row["validationCount"])==120,key)
        require(int(row["trainAttempts"])>=240 and int(row["validationAttempts"])>=120,key)
        require(0 <= float(row["saturationRate"]) <= 1, key)
        require(all(math.isfinite(float(row[field])) for field in
                    ("plantRhoFD", "plantRhoFDhalf", "targetDefect")), key)
        if arm != "open":
            require(all(math.isfinite(float(row[field])) for field in
                        ("rhoAK", "rhoSectionFit", "tangentDefect", "valXiRmse")), key)
            if arm != "quadratic":
                require(math.isclose(float(row["rhoAK"]),float(row["rhoSectionFit"]),
                                     rel_tol=1e-10,abs_tol=1e-12), key)
            if arm in METHODS[1:5]:
                require(float(row["tangentDefect"])==0, key)
        success = reduced = escaped = 0
        energy = []
        for t,r in by_arm[key].items():
            require(r["split"]==split, (key,t))
            require(r["escaped"] in ("0","1"), (key,t))
            lost = int(r["escaped"])==1
            initial,final = float(r["initialNorm"]),float(r["finalNorm"])
            require(lost==math.isnan(final) and 0<=initial<=float(row["testRadius"]), (key,t))
            effort = float(r["sumV2"])
            if lost:
                require(math.isnan(effort), (key,t))
            else:
                require(math.isfinite(final) and final>=0 and 0<=effort<=12*1.25**2, (key,t))
            ok = not lost and final<float(row["successTol"])
            good = ok and final<0.1*initial
            require(int(r["reduced"])==good, (key,t))
            if good:
                energy.append(effort)
            success += ok
            reduced += good
            escaped += lost
        require([success,reduced,escaped]==[int(row[k]) for k in
                ("successCount","reducedCount","escapeCount")], key)
        med = float(row["medianSumV2Reduced"])
        require(math.isclose(med,statistics.median(energy),rel_tol=1e-10)
                if energy else math.isnan(med),key)
        totals[split,case,arm] += reduced
    for key, rows in fits.items():
        for field in ("trainAttempts", "validationAttempts", "targetDefect", "testRadius", "successTol"):
            require(len({row[field] for row in rows.values()})==1, (key,field))
        for group in (METHODS[3:5], METHODS[5:8]):
            require(len({rows[m]["valXiRmse"] for m in group})==1, (key,group))
        for a,b in (("bilinear","projected"), ("tangent","tangent_projected")):
            for field in ("rhoAK","rhoSectionFit","tangentDefect","plantRhoFD","plantRhoFDhalf"):
                require(rows[a][field]==rows[b][field], (key,a,b,field))
    for row in followup:
        case = row["system"]
        require(row["category"]==targets[case]["category"], case)
        for arm in METHODS:
            require(int(row[arm])==totals["followup",case,arm], (case,arm))
    if folder.resolve()==(ROOT/"results").resolve():
        check_screens(folder,targets)
    quadratic = [r for r in summary if r["split"]=="followup" and r["method"]=="quadratic"]
    schur = [r for r in quadratic if float(r["rhoAK"])<1]
    mismatch = [r for r in schur if float(r["rhoSectionFit"])>1 and float(r["plantRhoFD"])>1]
    print(f"{len(mismatch)} of {len(schur)} Schur quadratic designs expanded on both section checks.")
    print(f"Verified {len(trials)} rollouts from {len(starts)} matched starts.")
    print("Follow-up counts per 120 starts")
    print("system",*METHODS,sep=",")
    for case in SYSTEMS:
        print(case,*(totals["followup",case,name] for name in METHODS),sep=",")


if __name__ == "__main__":
    main()
