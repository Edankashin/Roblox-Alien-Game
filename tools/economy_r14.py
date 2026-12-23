#!/usr/bin/env python3
"""Round 14: the active-play bonus, three variants side by side. SIMULATION ONLY; no game value is read for writing or changed.

    python3 -I tools/economy_r14.py [--runs 30] [--workers 8]

Variants (everything else equal; 4 h offline cap at 50%, the "Light Up Neon Nexus" midpoint module on, free construction queue):
  A  no bonus
  B  current dev setting: a wild catch pays 8 s of crew income, and the crew earns x1.25 for 90 s after a catch
  C  proposed: a wild catch pays 4 s of crew income, and the crew earns x1.2 for 60 s after a catch
Patterns: continuous play; 30 min/day (one session); 3 x 10 min/day (sessions at hours 0, 8 and 16 of each day).
World 3 Scrap scale: 2.0x (today's development scale) for the main tables, and 3.5x as a sensitivity row (Round 13's table).
World 1 and 2 are the same game in both scale runs, so they are reported once, from the 2.0x runs.

It reuses economy_r12 (R12Player: the boost and the catch bonus are applied exactly as Round 12/13 did) and economy_r13.model_scaled.
Added here: per-world bookkeeping of bonus Scrap, boost Scrap and boost-on time, and the session-gap measure defined in GAP below.

GAP (a "session gap"): inside one play session, the stretch of active play time between two consecutive "things to buy or do" events.
Events are a ship-module payment (Scrap and keys put into the active or queued module) and a module finishing while the player is playing.
A session start, a session end, and a world change each close the current stretch. A stretch that ends because the session ended is
included (it is "nothing to buy or do until I left"). Stretches of 0 s (an event the instant the session starts, e.g. spending the offline
income on rejoin) are not counted. Catching, key runs, seating and fusing continue during a gap: the measure is about purchases, not
idleness. Buying station slots, upgrades or shop items is not simulated, so real gaps are shorter or equal.
"""
from __future__ import annotations

import argparse
import multiprocessing
import statistics
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import economy_r12 as r12  # noqa: E402
import economy_r13 as r13  # noqa: E402

r12.ACTIVE['quarter'] = (4.0, 1.2, 60.0)  # variant C
VARIANTS = {'A none': 'none', 'B current': 'combo', 'C proposed': 'quarter'}
PATTERNS = ['continuous', '30 min/day', '3 x 10 min/day']
SCALES = [2.0, 3.5]
WORLDS = (1, 2, 3)


class R14Player(r12.R12Player):
    def __init__(self, *a, **k):
        super().__init__(*a, **k)
        self.boost_time = 0.0
        self.cum = {}  # world -> cumulative (offline, bonus, boost, boost_time, active) at its completion
        self.segs = []  # (world, length seconds, ended by 'event' or 'end')
        self.gap_open, self.gap_start = False, 0.0

    def advance(self, seconds):  # r12's advance, plus the time the boost is on
        remaining = seconds
        while remaining > 1e-9:
            dt = min(self.c['IncomeTickSeconds'], remaining)
            if self.boost > 1.0 and self.t - self.last_catch <= self.window:
                self.boost_time += dt
            r12.R12Player.advance(self, dt)
            remaining -= dt

    def _close(self, kind):
        if self.gap_open:
            length = self.active - self.gap_start
            if length > 1.0:
                self.segs.append((self.world, length, kind))
        self.gap_open = False

    def note(self, kind):
        super().note(kind)
        if not self.in_away and self.cur is not None:
            self._close('event')
            self.gap_open, self.gap_start = True, self.active

    def next_session(self):
        self._close('end')
        super().next_session()
        if self.left > 0:
            self.gap_open, self.gap_start = True, self.active

    def complete(self):
        super().complete()
        if self.module_index >= len(self.module_defs) and self.world not in self.cum:
            self.cum[self.world] = (self.offline_scrap, self.bonus_scrap, self.boost_scrap, self.boost_time, self.active)


def job(a):
    scale, variant, kind, seed = a
    p = R14Player(r13.model_scaled(scale), seed, kind, '4h@50%', r12.LIMIT_DAYS, VARIANTS[variant]).run()
    base = r12.summarise(p)['worlds']
    out, prev = {}, (0, 0, 0, 0, 0)
    for w in WORLDS:
        d = base[w]
        if not d.get('done') or w not in p.cum:
            out[w] = dict(done=False)
            prev = p.cum.get(w, prev)
            continue
        cur = p.cum[w]
        off, bonus, boost, btime, act = (c - q for c, q in zip(cur, prev))
        prev = cur
        segs = [s for sw, s, _ in p.segs if sw == w]
        out[w] = dict(done=True, hours=d['active_min'] / 60, days=d['wall_days'], offline=d['offline'], active=d['active_scrap'],
                      bonus=bonus, boost=boost, boost_frac=btime / act if act else 0.0, segs=[s / 60 for s in segs])
    return out


def pct(vals, q):
    v = sorted(vals)
    if not v:
        return None
    pos = (len(v) - 1) * q
    lo = int(pos)
    hi = min(lo + 1, len(v) - 1)
    return v[lo] + (v[hi] - v[lo]) * (pos - lo)


def cell(rows, w):
    ws = [r[w] for r in rows]
    done = [x for x in ws if x['done']]
    if not done:
        return None
    tot = sum(x['offline'] + x['active'] for x in done)
    allsegs = [s for x in done for s in x['segs']]
    longest = [max(x['segs']) for x in done if x['segs']]
    return dict(n=len(done), of=len(ws),
                h=(pct([x['hours'] for x in done], .5), pct([x['hours'] for x in done], .1), pct([x['hours'] for x in done], .9)),
                d=(pct([x['days'] for x in done], .5), pct([x['days'] for x in done], .1), pct([x['days'] for x in done], .9)),
                off=sum(x['offline'] for x in done) / tot, bonus=sum(x['bonus'] for x in done) / tot,
                boost=sum(x['boost'] for x in done) / tot, bfrac=statistics.mean(x['boost_frac'] for x in done),
                gap_med=pct(allsegs, .5) if allsegs else None, gap_runmax_med=pct(longest, .5) if longest else None,
                gap_max=max(allsegs) if allsegs else None)


def f(v, d=1):
    return '-' if v is None else f'{v:.{d}f}'


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--runs', type=int, default=30)
    ap.add_argument('--workers', type=int, default=8)
    args = ap.parse_args()
    r12.model_for(True)
    for s in SCALES:
        r13.model_scaled(s)  # build before forking
    jobs = [(s, v, k, i) for s in SCALES for v in VARIANTS for k in PATTERNS for i in range(args.runs)]
    with multiprocessing.get_context('fork').Pool(args.workers) as pool:
        res = pool.map(job, jobs, chunksize=2)
    grouped = {}
    for (s, v, k, _), r in zip(jobs, res):
        grouped.setdefault((s, v, k), []).append(r)
    print(f'runs per cell: {args.runs}; offline cap 4 h at 50%; midpoint module on; W3 scale for W1/W2 tables: 2.0x (W1/W2 do not depend on it)')
    for s in SCALES:
        for w in WORLDS:
            if s != SCALES[0] and w != 3:
                continue
            print(f'\n### World {w}' + (f' at World 3 scale {s:g}x' if w == 3 else ''))
            print('| pattern | var | done | play h med (p10-p90) | calendar d med (p10-p90) | offline % | catch bonus % | boost % | boost on % of play | gap med min | gap longest/run (med) min | gap worst min |')
            print('|---|---|---|---|---|---|---|---|---|---|---|---|')
            for k in PATTERNS:
                for v in VARIANTS:
                    c = cell(grouped[(s, v, k)], w)
                    if c is None:
                        print(f'| {k} | {v} | 0/{args.runs} | not finished | | | | | | | | |')
                        continue
                    print(f"| {k} | {v} | {c['n']}/{c['of']} | {f(c['h'][0])} ({f(c['h'][1])}-{f(c['h'][2])}) | "
                          f"{f(c['d'][0], 2)} ({f(c['d'][1], 2)}-{f(c['d'][2], 2)}) | {c['off'] * 100:.1f} | {c['bonus'] * 100:.1f} | "
                          f"{c['boost'] * 100:.1f} | {c['bfrac'] * 100:.0f} | {f(c['gap_med'])} | {f(c['gap_runmax_med'])} | {f(c['gap_max'])} |")
    return 0


if __name__ == '__main__':
    sys.exit(main())
