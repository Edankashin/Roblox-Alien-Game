#!/usr/bin/env python3
"""Round 16 economy study. SIMULATION ONLY: nothing here is an observation of real players, and no game value is read for writing or
changed. Built on tools/economy_r12.py (which parses the live data tables in src/shared/data through tools/balance.py), so the module
costs, species, tiers, spawns, jobs and Config numbers are the real ones; every override below is applied in memory.

    python3 -I tools/economy_r16.py [--runs 10] [--workers 8]

Baseline: NO active-play multiplier (data/ActiveBonus is ignored: no catch pay in crew seconds, no boost). Offline income is the
dev setting (cap 4 h at 50%) and, as a comparison, the live-style 1 h cap at 50%. World 3 uses the dev 2.0x scale, as Rounds 12 to 14.

Variant ("every third catch"): after every third successful wild catch the crew pays a burst of X seconds of its CURRENT income
(Scrap per second at that moment, so it scales with the crew and the world). The counter only counts catches: it never resets on a
miss, a flee, leaving or time away, and nothing is lost by stopping. Sizes: 20 s, 45 s and 90 s. The sim counts every successful
catch as a genuine active catch (the model has no idle catches).

Personas (all play with no Robux; the sim has no purchases at all, so every persona is a never-spends-Robux player):
  child       10 min once a day
  typical     25 min once a day
  engaged     60 min once a day
  returner    15 min once a day, every day (a daily check-in)
  first sit   one unbroken sitting (the first-session view for the Hull Frame to Thrusters cliff)
Horizon 42 days. "wait" share = active play time in which nothing was affordable (the bucket labels 'earning Scrap' and 'assembly,
earning Scrap'). "gap" = active play minutes between two consecutive module payments (a world's first gap starts when the world is
entered). Catching, key runs and fusing continue during a gap: the measure is about purchases.
"""
from __future__ import annotations

import argparse
import copy
import multiprocessing
import statistics
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import economy_r12 as r12  # noqa: E402

study = r12.study
_prev_plan = study.day_plan
EXTRA_KINDS = {'25 min/day': 25 * 60}


def _plan(kind, day):
    if kind in EXTRA_KINDS:
        return [(0, EXTRA_KINDS[kind])]
    return _prev_plan(kind, day)


study.day_plan = _plan

PERSONAS = {'child (10 min/day)': '10 min/day', 'typical (25 min/day)': '25 min/day', 'engaged (60 min/day)': '60 min/day',
            'returner (15 min/day)': '15 min/day'}
FIRST_SIT = 'continuous'
VARIANTS = {'A none': 0.0, 'B 20 s': 20.0, 'C 45 s': 45.0, 'D 90 s': 90.0}
RULES = {'4h@50%': '4 h cap', '1h@50% (live)': '1 h cap'}
WHATIF = {'thr1200': (2, 1200), 'thr1000': (2, 1000), 'thr600': (2, 600),  # key -> (World 1 module number, Scrap price); never applied to the game
          'life20000': (3, 20000), 'life15000': (3, 15000), 'life10000': (3, 10000)}
LIMIT_DAYS = 42
WORLDS = (1, 2, 3)
EVERY = 3


class R16Player(r12.R12Player):
    def __init__(self, model, seed, kind, rule, limit_days, burst_s):
        super().__init__(model, seed, kind, rule, limit_days, 'none')  # ActiveBonus off
        self.burst_s, self.catches_n, self.burst_scrap = burst_s, 0, 0.0
        self.done = []  # (world, module id, wall t, active) when a module finished

    def grant(self, species, perfect=False):
        super().grant(species, perfect)
        self.catches_n += 1
        if self.burst_s > 0 and self.catches_n % EVERY == 0:
            extra = self.burst_s * self.rates()[0]
            self.scrap += extra
            self.sources['catch'] += extra
            self.burst_scrap += extra

    def complete(self):
        self.done.append((self.world, self.module['id'], self.t, self.active))
        super().complete()


def job(a):
    model, kind, rule, burst, seed = a
    p = R16Player(MODELS[model], seed, kind, rule, LIMIT_DAYS, burst).run()
    out = dict(done={}, pay={}, waiting={}, active={}, gaps=[], offline=p.offline_scrap,
               active_scrap=p.sources['stations'] + p.sources['catch'], burst=p.burst_scrap, catches=p.catches_n)
    for w, mid, t, act in p.done:
        out['done'][(w, mid)] = (act / 60, t / 86400)
    nth = {}
    last = {}
    for w, t, act in p.pays:
        i = nth[w] = nth.get(w, 0) + 1
        out['pay'][(w, i)] = (act / 60, t / 86400)
        prev = last.get(w, p.entry_act.get(w, act))
        out['gaps'].append((w, i, (act - prev) / 60))
        last[w] = act
    for (w, label), s in p.bucket.items():
        out['active'][w] = out['active'].get(w, 0.0) + s / 60
        if label in r12.WAIT_LABELS:
            out['waiting'][w] = out['waiting'].get(w, 0.0) + s / 60
    out['entry'] = {w: v for w, v in p.entry_act.items()}
    return out


MODELS = {}


def med(vals):
    vals = [v for v in vals if v is not None]
    return statistics.median(vals) if vals else None


def pct(vals, q):
    v = sorted(vals)
    if not v:
        return None
    pos = (len(v) - 1) * q
    lo = int(pos)
    hi = min(lo + 1, len(v) - 1)
    return v[lo] + (v[hi] - v[lo]) * (pos - lo)


def f(v, d=1):
    return '-' if v is None else f'{v:.{d}f}'


def parts(model):
    return [(w, v['id']) for w in WORLDS for v in model.modules[w].values()]


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--runs', type=int, default=10)
    ap.add_argument('--workers', type=int, default=8)
    args = ap.parse_args()
    base = r12.model_for(True)
    MODELS['live'] = base
    # What-if tables for the first-sitting cliff (never applied to the game): World 1 module 2 (Thrusters) at other prices.
    for key, (idx, price) in WHATIF.items():
        m = copy.deepcopy(base)
        m.modules[1][idx]['scrap'] = price
        MODELS[key] = m
    P = parts(base)
    print('SIMULATION, not observation. Baseline = no active-play multiplier. Real tables from src/shared/data. '
          f'Runs per cell: {args.runs}; horizon {LIMIT_DAYS} days; World 3 at 2.0x (dev).\n')

    print('## Ship parts (real tables)')
    print('| world | part | Scrap | keys | assembly s | price vs previous part |')
    print('|---|---|---|---|---|---|')
    for w in WORLDS:
        prev = None
        for v in base.modules[w].values():
            print(f"| {w} | {v['id']} | {v['scrap']:,} | {v['keyCount']} x {v['keyMaterial']} | {v['assemblySeconds']} | "
                  f"{'-' if prev is None else f'{v['scrap'] / prev:.1f}x'} |")
            prev = v['scrap']

    jobs = []
    for pname, kind in list(PERSONAS.items()) + [('first sit', FIRST_SIT)]:
        for rule in RULES:
            if kind == FIRST_SIT and rule != '4h@50%':
                continue
            for vn, burst in VARIANTS.items():
                for s in range(args.runs):
                    jobs.append((pname, kind, rule, vn, burst, s))
    for key in WHATIF:
        for s in range(args.runs):
            jobs.append((f'first sit {key}', FIRST_SIT, '4h@50%', 'A none', 0.0, s))
    keyjobs = [('live' if j[0] in PERSONAS or j[0] == 'first sit' else j[0].split()[-1], j[1], j[2], j[4], j[5]) for j in jobs]
    with multiprocessing.get_context('fork').Pool(args.workers) as pool:
        res = pool.map(job, keyjobs, chunksize=2)
    grouped = {}
    for j, r in zip(jobs, res):
        grouped.setdefault((j[0], j[2], j[3]), []).append(r)

    def cell(key, part):
        rs = grouped[key]
        got = [r['done'][part] for r in rs if part in r['done']]
        if not got:
            return None
        return len(got), len(rs), med([g[0] for g in got]), med([g[1] for g in got])

    names = [p for p in P]
    labels = {'HullFrame': 'Hull', 'Thrusters': 'Thrust', 'LifePod': 'LifePod', 'NavArray': 'Nav', 'EngineCore': 'W1 ship',
              'FrostEngine': 'W2 ship', 'NexusEngine': 'W3 ship'}
    show = [p for p in names if p[1] in labels]
    for rule, rname in RULES.items():
        print(f'\n## Time to finish each part: median "active play minutes / calendar days" ({rname}, 50% offline); n done of runs in brackets if not all')
        print('| persona | variant | ' + ' | '.join(labels[p[1]] for p in show) + ' |')
        print('|---|---|' + '---|' * len(show))
        for pname in PERSONAS:
            for vn in VARIANTS:
                row = []
                for p in show:
                    c = cell((pname, rule, vn), p)
                    row.append('not by d42' if c is None else f'{c[2]:.0f} m / {c[3]:.1f} d' + ('' if c[0] == c[1] else f' [{c[0]}/{c[1]}]'))
                print(f'| {pname} | {vn} | ' + ' | '.join(row) + ' |')

    print('\n## Waiting with nothing affordable, longest purchase gap, offline vs active income (4 h cap and 1 h cap)')
    print('| persona | variant | cap | wait % of play W1 | wait % W2 | longest gap W1 min (med/worst) | gap med W1 min | offline % of Scrap | burst % of Scrap |')
    print('|---|---|---|---|---|---|---|---|---|')
    for pname in PERSONAS:
        for rule, rname in RULES.items():
            for vn in VARIANTS:
                rs = grouped[(pname, rule, vn)]

                def wait(w):
                    a = sum(r['active'].get(w, 0) for r in rs)
                    return None if a == 0 else 100 * sum(r['waiting'].get(w, 0) for r in rs) / a
                g1 = [[g for w, i, g in r['gaps'] if w == 1 and g > 0.01] for r in rs]
                longest = [max(x) for x in g1 if x]
                allg = [g for x in g1 for g in x]
                off = sum(r['offline'] for r in rs)
                act = sum(r['active_scrap'] for r in rs)
                bur = sum(r['burst'] for r in rs)
                print(f"| {pname} | {vn} | {rname} | {f(wait(1))} | {f(wait(2))} | {f(med(longest))} / {f(max(longest, default=None))} | "
                      f"{f(med(allg))} | {100 * off / (off + act):.0f} | {100 * bur / (off + act):.1f} |")

    print('\n## Hull Frame (60 Scrap) to Thrusters (2,000) to LifePod (45,000): World 1 first-sitting cliffs (one unbroken sitting; active minutes)')
    print('| price change (what-if, not applied) | variant | Hull paid | Thrusters paid p10 / med / p90 | gap Hull to Thrusters | LifePod paid med | gap Thrusters to LifePod |')
    print('|---|---|---|---|---|---|---|')
    rows = [('live: Thrusters 2,000, LifePod 45,000', 'first sit', list(VARIANTS))]
    rows += [(f'Thrusters {WHATIF[k][1]:,}' if k.startswith('thr') else f'LifePod {WHATIF[k][1]:,}', f'first sit {k}', ['A none']) for k in WHATIF]
    for label, key, vns in rows:
        for vn in vns:
            rs = grouped[(key, '4h@50%', vn)]
            hull = [r['pay'][(1, 1)][0] for r in rs if (1, 1) in r['pay']]
            th = [r['pay'][(1, 2)][0] for r in rs if (1, 2) in r['pay']]
            lp = [r['pay'][(1, 3)][0] for r in rs if (1, 3) in r['pay']]
            g1 = [r['pay'][(1, 2)][0] - r['pay'][(1, 1)][0] for r in rs if (1, 2) in r['pay']]
            g2 = [r['pay'][(1, 3)][0] - r['pay'][(1, 2)][0] for r in rs if (1, 3) in r['pay']]
            print(f"| {label} | {vn} | {f(med(hull))} m | {f(pct(th, .1))} / {f(med(th))} / {f(pct(th, .9))} m | {f(med(g1))} m | {f(med(lp))} m | {f(med(g2))} m |")

    print('\n## Gap between consecutive payments, first sitting, no bonus (active minutes, median over runs)')
    print('| from -> to | median gap min | p90 |')
    print('|---|---|---|')
    rs = grouped[('first sit', '4h@50%', 'A none')]
    seq = [p for p in P]
    prev_label = 'enter World 1'
    for idx, part in enumerate(seq):
        w, mid = part
        i = [v['id'] for v in base.modules[w].values()].index(mid) + 1
        gs = [g for r in rs for ww, ii, g in r['gaps'] if ww == w and ii == i]
        if gs:
            print(f'| {prev_label} -> pay {mid} | {f(med(gs))} | {f(pct(gs, .9))} |')
        prev_label = f'pay {mid}'

    print('\n## Catch rate used by the model (first sitting, no bonus): catches per active minute, World 1')
    rs = grouped[('first sit', '4h@50%', 'A none')]
    a = med([r['active'].get(1, 0) for r in rs])
    print(f"World 1 active minutes (median): {f(a)}; total catches over the whole run (median): {f(med([r['catches'] for r in rs]), 0)}")
    return 0


if __name__ == '__main__':
    sys.exit(main())
