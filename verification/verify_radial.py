"""Verify the 11 scalar radial return maps. Run with Python 3.10+.
The bundled coefficients use only the standard library. To compare them
with the original MAT archive, pass --cycle PATH (requires h5py).
This checks analytical inequalities for the specified differential equations.
It does not run an ODE solver or bound any solver's rounding error.
"""
import argparse
import csv
from fractions import Fraction as F
from pathlib import Path
import re

HERE = Path(__file__).resolve().parent
Q = F(9, 20)
N = 256


def require(condition, message):
    if not condition:
        raise ValueError(message)


def from_project(root):
    import h5py
    archive = root / "data" / "legacy" / "rich"
    if not archive.is_dir():
        archive = root / "output" / "rich"  # Original repository layout.
    require(archive.is_dir(), "No original MAT archive. Omit --cycle to use the bundled coefficients.")
    text = (root / "src/systems/makeSystem.m").read_text(encoding="utf-8")
    cfg = (root / "src/config/defaultConfig.m").read_text(encoding="utf-8")
    clip = re.search(r"cfg\.vClip\s*=\s*([\d.]+);", cfg).group(1)
    block = (r"case '(unstable_[^']+)'\s+sys = makeUnstable(?:Hopf|Ellipse)"
             r"\(cfg, '([^']+)', '[^']+', \.\.\.\s+struct\(([^)]+)\), "
             r"([^,]+), ([^,]+), ([^)]+)\);")
    for name, tag, fields, scale, _, radius in re.findall(block, text):
        p = dict(re.findall(r"'([^']+)', ([-0-9.]+)", fields))
        require(name == tag and F(p["r0"]) == F(p["inputGain"]) == 1, name)
        a, b = p.get("a", "1"), p.get("b", "1")
        with h5py.File(archive / (name + "_result.mat"), "r") as f:
            def get(key):
                return float(f["result/" + key][()].item())
            row = dict(system=name, alpha=p["alpha"], rOuter=p["rOuter"],
                       omega=p["omega"], shear=p["shear"], a=a, b=b,
                       skew=p.get("skew", "0"), inputScale=scale,
                       testRadius=radius, vClip=clip)
            require(get("system/testRadius") == float(radius)
                    and get("system/inputScale") == float(scale)
                    and get("system/q") == get("selected/dict/N") == 1
                    and list(f["result/system/p"][()].ravel()) == [float(a), 0.0],
                    name + " has a different section or input")
            for key in ["K", "model/A", "model/B0", "model/Btilde"]:
                row[key.split("/")[-1]] = repr(get("selected/" + key))
            yield row


def verify(row, binary):
    # Stored gains and fitted coefficients are always exact binary64 inputs.
    # Check the ODE parameters both as written decimals and as binary64.
    def read(key):
        raw = row[key]
        return F(float(raw)) if binary or key in ("K","A","B0","Btilde") else F(raw)
    name = row["system"]
    alpha, h, w, shear = read("alpha"), read("rOuter")-1, read("omega"), abs(read("shear"))
    a, radius, K = read("a"), read("testRadius"), read("K")
    require(min(alpha, h, a, read("b"), radius, read("inputScale")) > 0, name)
    D = radius / a
    C = -a * read("inputScale") * K
    L = alpha * (h - abs(h-1)*D - D*D)
    U = alpha * (h + abs(h-1)*D)
    wlo, whi = w - shear*D, w + shear*D
    require(0 < D < 1 and 0 < L <= U < C and wlo > F(2,3)*w, name + " domain")
    require(abs(K)*radius < read("vClip"), name + " saturation")
    # Increasing integrands. Upper (right) sums and lower (left) sums.
    # Round each term out to multiples of 10^-12, using integer division.
    def integral(start, end, slope, upper):
        dx = (end-start)/N
        scale = 10**12
        total = 0
        for i in range(N):
            x = start + (i + int(upper))*dx
            term = (scale*dx)/(C-slope*x)
            total += -((-term)//1) if upper else term//1
        return F(total, scale)
    theta0_hi = whi * integral(F(0), F(1), U, True)
    theta_neg_lo = wlo * (integral(F(0), F(1), L, False)
                          + integral(-Q, F(0), U, False))
    require(theta0_hi < F("6.28318") and theta_neg_lo > F("6.28319"),
            name + " angular crossing")
    ak = read("A") + read("B0")*K
    bilinear = abs(read("Btilde")*K)*radius
    cbar = max(abs(ak), abs(-Q-ak)) + bilinear
    epsilon = cbar + bilinear
    require(abs(ak) + epsilon < 1, name + " scalar small-gain test")
    return (abs(K)*radius, theta0_hi, theta_neg_lo, cbar, epsilon, abs(ak)+epsilon)


def outward(x, down=False):
    scale = 10**8
    val = (x*scale)//1 if down else -((-x*scale)//1)
    return f"{val//scale}.{val%scale:08d}"


def save(path, rows):
    with path.open("w", newline="", encoding="utf-8") as f:
        writer = csv.DictWriter(f, fieldnames=list(rows[0].keys()))
        writer.writeheader()
        writer.writerows(rows)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--cycle", type=Path, help="check the original coefficients against local MAT files")
    args = parser.parse_args()
    with (HERE / "radial_inputs.csv").open(encoding="utf-8") as f:
        rows = list(csv.DictReader(f))
    require(len(rows) == len({r["system"] for r in rows}) == 11, "Expected 11 distinct cases")
    if args.cycle:
        require(rows == list(from_project(args.cycle)),
                "Source values differ from the reviewed archive. Check them before applying the proof.")
    out = []
    keys = ["maxAbsVUpper", "thetaZeroUpper", "thetaNegative045Lower",
            "cbarUpper", "epsilonUpper", "absAKplusEpsilonUpper"]
    for row in rows:
        a, b = verify(row, False), verify(row, True)
        result = {"system":row["system"], "testRadius":row["testRadius"]}
        for i,k in enumerate(keys):
            lower = (i == 2)
            result[k] = outward((min if lower else max)(a[i],b[i]), down=lower)
        out.append(result)
    save(HERE / "radial_bounds.csv", out)
    print(f"{len(out)} cases passed. Each ideal return satisfies |xi_next| <= 0.45 |xi|.")


if __name__ == "__main__":
    main()
