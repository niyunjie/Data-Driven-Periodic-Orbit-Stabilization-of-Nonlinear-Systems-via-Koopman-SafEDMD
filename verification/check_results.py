"""Check matched initial states and reconstruct counts from the saved rollouts.
Run with Python 3.10+. Pass output/comparison to check a new MATLAB run.
"""
import csv
import math
import statistics
import sys
from collections import defaultdict
from pathlib import Path

SYSTEMS = ("unstable_hopf", "unstable_ellipse_skew_shear", "rossler_upo",
           "halvorsen_upo", "forced_vdp")
METHODS = ("open", "joint_linear", "staged_linear", "bilinear",
           "projected", "quadratic", "tangent", "tangent_projected")
SEEDS = ("41", "137", "503", "701", "1009", "2027")


def read(path):
    with path.open(encoding="utf-8-sig", newline="") as f:
        return list(csv.DictReader(f))


def require(ok, context):
    if not ok:
        raise ValueError(f"Inconsistent trial data: {context}")


def main():
    folder = Path(sys.argv[1]) if len(sys.argv)>1 else Path(__file__).resolve().parents[1]/"results"
    summary = read(folder/("summary.csv" if len(sys.argv)>1 else "comparison.csv"))
    trials = read(folder/"trials.csv")
    require(len(summary)==240 and len(trials)==9600, "expected 240 fits/arms and 9600 trials")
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
        radius = abs(x) if math.isnan(y) else math.hypot(x,y)
        require(math.isclose(radius,float(point[2]),rel_tol=1e-11), pair)
    totals = defaultdict(int)
    fits = defaultdict(dict)
    checked = set()
    for row in summary:
        key = (row["system"],row["seed"],row["method"])
        case,seed,arm = key
        require(case in SYSTEMS and arm in METHODS and seed in SEEDS and key not in checked,key)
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
    print(f"Verified {len(trials)} rollouts from {len(starts)} matched starts.")
    print("Follow-up counts per 120 starts")
    print("system",*METHODS,sep=",")
    for case in SYSTEMS:
        print(case,*(totals["followup",case,name] for name in METHODS),sep=",")


if __name__ == "__main__":
    main()
