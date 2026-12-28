"""Reference implementation of the v1 results predictor (standard library only).

Energy-balance model after Hall et al., Lancet 2011, with the parameter values from
its web appendix, plus a separate capped muscle-gain term (a product assumption that
needs expert review). Run the file to print the acceptance checks and an example.
Units: kg, metres, kcal, days.
"""
from dataclasses import dataclass
from math import exp, log

RHO_F, RHO_L, RHO_G = 9440.727, 1816.444, 4206.501
GAMMA_F, GAMMA_L = 3.107075, 21.98853
ETA_F, ETA_L = 179.2543, 229.4455
B_TEF, B_AT, TAU_AT = 0.10, 0.14, 14.0
NA_CONC, XI_NA, XI_CI = 3220.0, 3000.0, 4000.0   # mg/L, mg/L/day, mg/day
G0, WATER = 0.5, 3.7                             # kg glycogen, weight per kg glycogen
C = 10.4 * RHO_L / RHO_F
KCAL_PER_MJ = 239.006
LB = 0.45359237


@dataclass
class Person:
    sex: str
    age: float
    height: float
    weight: float
    pal: float = 1.5            # activity level BEFORE the plan starts
    fat_pct: float | None = None


def rmr(p):
    return 9.99 * p.weight + 625 * p.height - 4.92 * p.age + (5 if p.sex == "m" else -161)


def fat0(p):
    if p.fat_pct is not None:
        return p.weight * p.fat_pct / 100
    a, b = (37.31, 103.94) if p.sex == "m" else (39.96, 102.01)
    return p.weight * (0.14 * p.age + a * log(p.weight / p.height ** 2) - b) / 100


def simulate(p, days, d_intake=0.0, d_activity=0.0, muscle0=0.0, tau_m=540.0,
             carb0=0.5, carb1=0.5, ee_offset=0.0):
    """Return a list of (weight, fat) per day.

    d_intake: planned intake minus maintenance, kcal/day.
    d_activity: extra exercise, kcal per kg of body weight per day.
    muscle0: starting rate of training muscle gain, kg/day, fading with tau_m.
    ee_offset: recalibration term, kcal/day added to expenditure.
    """
    r, f_init = rmr(p), fat0(p)
    l_init = p.weight - f_init
    ei0 = r * p.pal
    delta0 = r * ((1 - B_TEF) * p.pal - 1) / p.weight
    k = ei0 - GAMMA_F * f_init - GAMMA_L * l_init - delta0 * p.weight
    ei = ei0 + d_intake
    ci0, ci = carb0 * ei0, carb1 * ei
    kg = ci0 / G0 ** 2
    d_na = 4000.0 * d_intake / ei0 if ei0 else 0.0   # sodium scales with food eaten

    def deriv(t, s):
        f, l, g, e, at = s
        bw = f + l + WATER * (g - G0) + e
        dg = (ci - kg * g * g) / RHO_G
        de = (d_na - XI_NA * e - XI_CI * (1 - ci / ci0)) / NA_CONC
        dat = (B_AT * d_intake - at) / TAU_AT
        m = muscle0 * exp(-t / tau_m)
        part = C / (C + f)
        ee = (k + GAMMA_F * f + GAMMA_L * l + (delta0 + d_activity) * bw
              + B_TEF * d_intake + at + ee_offset)
        # tissue-building cost depends on the change itself, so solve for the balance
        bal = (ei - ee - RHO_G * dg - ETA_L * m + ETA_F * RHO_L * m / RHO_F) / (
            1 + ETA_F * (1 - part) / RHO_F + ETA_L * part / RHO_L)
        return (((1 - part) * bal - RHO_L * m) / RHO_F, part * bal / RHO_L + m, dg, de, dat)

    s, out = (f_init, l_init, G0, 0.0, 0.0), []
    for t in range(days + 1):
        out.append((s[0] + s[1] + WATER * (s[2] - G0) + s[3], s[0]))
        k1 = deriv(t, s)
        k2 = deriv(t + .5, tuple(a + .5 * b for a, b in zip(s, k1)))
        k3 = deriv(t + .5, tuple(a + .5 * b for a, b in zip(s, k2)))
        k4 = deriv(t + 1, tuple(a + b for a, b in zip(s, k3)))
        s = tuple(a + (b + 2 * c + 2 * d + e) / 6 for a, b, c, d, e in zip(s, k1, k2, k3, k4))
    return out


def recalibrate(p, logs, sd_noise=0.8, **plan):
    """Most likely ee_offset given logs [(day, kg)], prior sd = 5% of expenditure."""
    sd = 0.05 * rmr(p) * p.pal
    last = max(d for d, _ in logs)

    def cost(x):
        run = simulate(p, last, ee_offset=x, **plan)
        return (x / sd) ** 2 + sum(((run[d][0] - w) / sd_noise) ** 2 for d, w in logs)

    lo, hi = -4 * sd, 4 * sd
    for _ in range(40):
        a, b = lo + (hi - lo) * .382, lo + (hi - lo) * .618
        lo, hi = (lo, b) if cost(a) < cost(b) else (a, hi)
    return (lo + hi) / 2


# Writes cases.json, which the Dart tests compare with: python3 reference.py
if __name__ == "__main__":
    import json
    import pathlib

    people = [
        Person("m", 40, 1.78, 100),
        Person("m", 35, 1.78, 192 * LB, 1.6, 22),
        Person("f", 29, 1.63, 61, 1.45),
        Person("f", 62, 1.58, 84, 1.8, 41),
        Person("m", 22, 1.90, 68, 1.7),
    ]
    plans = [
        dict(),
        dict(d_intake=-400, muscle0=0.45 / 30.4 * 0.5),
        dict(d_intake=325, d_activity=1.1, muscle0=0.45 / 30.4, carb1=0.45),
        dict(d_intake=-250, d_activity=2.0, carb1=0.3, ee_offset=80),
        dict(d_activity=-0.8, ee_offset=-60, carb1=0.6),
    ]
    cases = []
    for p in people:
        for plan in plans:
            run = simulate(p, 1826, **plan)
            cases.append(dict(
                sex=p.sex, age=p.age, height=p.height, weight=p.weight, pal=p.pal, fat=p.fat_pct,
                plan=plan, days={d: [round(v, 5) for v in run[d]] for d in (1, 7, 28, 91, 365, 1826)}))
    p, plan = people[1], plans[1]
    truth = simulate(p, 56, ee_offset=120, **plan)
    logs = [(d, truth[d][0]) for d in range(7, 57, 7)]
    out = dict(cases=cases, recalibrate=dict(
        two_weeks=recalibrate(p, logs[:2], **plan), eight_weeks=recalibrate(p, logs, **plan),
        logs=[[d, w] for d, w in logs]))
    pathlib.Path(__file__).with_name("cases.json").write_text(json.dumps(out, indent=1) + "\n")
