#!/usr/bin/env python3
"""Round 12 economy study (simulation only): World 3 at 2.0x with and without the "Light Up Neon Nexus" midpoint module, the 4 h
offline cap at 25% and 50% earnings, and three active-play reward changes. Built on tools/economy_r11.py (queue mode, the
free construction queue), tools/offline_study.py and tools/balance.py; all three are left unchanged and every override is applied to
deep copies in memory. Nothing under src/shared/data is written.

    python3 -I tools/economy_r12.py --runs 20 --output docs/production/reviews/r12_data/economy_r12.json

The live data holds the six World 3 rows unscaled (data/Modules applies DevScrapScale itself in Luau, which this reader never
runs), so the sim applies its own 2.0x and nothing is double counted. "No midpoint" removes CityGrid and puts the Nexus Engine back to
its 1,000,000 base Scrap, which is the old five-module ship.

Active-play reward options (`active`), applied in the sim only; no game value changes:
  none      today's rewards.
  catch15   each catch also pays 15 seconds of the crew's current income (Scrap per catch scaled to world income; a catch is worth
            more as the crew grows, instead of a flat tier price that is under 1% of income by World 3).
  boost     "active crew boost": while the player caught something in the last 90 s the crew earns x1.5 (Scrap only; assembly speed
            and offline income are not touched). A player who keeps catching keeps it up; stopping drops it after 90 s.
  combo     the two at half strength: 8 s of crew income per catch and x1.25 crew income for 90 s after a catch.
Player profiles: 10, 15, 30, 60 min/day (one session a day) and continuous play.
"""
from __future__ import annotations

import argparse
import copy
import json
import math
import multiprocessing
import statistics
import sys
import time
from collections import Counter
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import balance as bal  # noqa: E402
import economy_r11 as r11  # noqa: E402
import offline_study as study  # noqa: E402

DAY, HOUR = study.DAY, study.HOUR
study.RULES['4h@25%'] = [(4 * HOUR, 0.25)]
study.RULES['4h@50%'] = [(4 * HOUR, 0.5)]

PROFILES = ['10 min/day', '15 min/day', '30 min/day', '60 min/day', 'continuous']
_orig_plan = study.day_plan


def _plan(kind, day):
    if kind == '10 min/day':
        return [(0, 10 * 60)]
    return _orig_plan(kind, day)


study.day_plan = _plan

ACTIVE = {  # name -> (catch bonus seconds of crew income, boost multiplier, boost window seconds)
    'none': (0.0, 1.0, 0.0),
    'catch15': (15.0, 1.0, 0.0),
    'catch8': (8.0, 1.0, 0.0),  # added after the first pass: the catch bonus alone at the combo's strength
    'boost': (0.0, 1.5, 90.0),
    'combo': (8.0, 1.25, 90.0),
}
WAIT_LABELS = ('earning Scrap', 'assembly, earning Scrap')
LIMIT_DAYS = 28


class R12Player(r11.R11Player):
    def __init__(self, model, seed, kind, rule, limit_days, active='none'):
        super().__init__(model, seed, kind, rule, limit_days, 'queue')
        self.bonus_s, self.boost, self.window = ACTIVE[active]
        self.last_catch = -1e9
        self.events = []  # (world, kind, wall t, active seconds) of every payment and completion
        self.cur = None
        self.sessions = []  # dicts: world, length, events, first_event_active_s
        self.in_away = False
        self.away_events = 0
        self.away_log = []  # (world, Scrap gained, seconds away)
        self.boost_scrap = self.bonus_scrap = 0.0
        self.entry_act = {}

    # ---- active rewards ---------------------------------------------------
    def grant(self, species, perfect=False):
        super().grant(species, perfect)
        self.last_catch = self.t
        if self.bonus_s > 0:
            extra = self.bonus_s * self.rates()[0]
            self.scrap += extra
            self.sources['catch'] += extra
            self.bonus_scrap += extra

    def advance(self, seconds):  # balance.Player.advance with the active boost on the crew's Scrap
        remaining = seconds
        while remaining > 1e-9:
            dt = min(self.c['IncomeTickSeconds'], remaining)
            rate, speed = self.rates()
            mult = self.boost if self.boost > 1.0 and self.t - self.last_catch <= self.window else 1.0
            gain = rate * dt * mult
            self.scrap += gain
            self.sources['stations'] += gain
            self.boost_scrap += gain - rate * dt
            self.t += dt
            self.active += dt
            if self.started:
                self.progress += speed * dt / self.module['assemblySeconds']
                if self.progress >= 1:
                    self.complete()
            self.grow(dt)
            self.advance_weather()
            remaining -= dt

    # ---- events and sessions ----------------------------------------------
    def note(self, kind):
        self.events.append((self.world, kind, self.t, self.active))
        if self.in_away:
            self.away_events += 1
        elif self.cur is not None:
            self.cur['events'] += 1
            if self.cur['first'] is None:
                self.cur['first'] = self.active - self.cur['start']

    def paid(self):
        super().paid()
        self.note('pay')

    def optimize(self):
        self.entry_act.setdefault(self.world, self.entry_active)  # the first call in a world is its entry
        super().optimize()

    def complete(self):
        super().complete()
        self.note('done')

    def go_away(self, away):
        before = self.offline_scrap
        self.in_away = True
        super().go_away(away)
        self.in_away = False
        self.away_log.append((self.world, self.offline_scrap - before, away))

    def next_session(self):
        if self.cur is not None:
            self.sessions.append(self.cur)
            self.cur = None
        self.away_events = 0
        super().next_session()
        if self.left > 0:
            self.cur = dict(world=self.world, length=self.left, events=self.away_events,
                            first=0.0 if self.away_events else None, start=self.active)

    def run(self):
        out = super().run()
        if self.cur is not None:
            self.sessions.append(self.cur)
        return out


def gaps(events, world, entry_wall, entry_active):
    """Gaps between consecutive meaningful events inside one world (entry counts as the first event)."""
    ev = sorted((t, a) for w, _, t, a in events if w == world)
    prev_t, prev_a = entry_wall, entry_active
    ga, gw = [], []
    for t, a in ev:
        ga.append((a - prev_a) / 60)
        gw.append((t - prev_t) / DAY)
        prev_t, prev_a = t, a
    return ga, gw


def summarise(p):
    base = r11.summarise(p)
    out = {}
    for w in p.m.world_ids:
        d = base['worlds'][w]
        if not d['reached'] or d['wall_days'] is None:
            out[w] = dict(done=False, reached=d['reached'])
            continue
        entry_t = p.arrivals[w]
        entry_active = p.entry_act[w]
        ga, gw = gaps(p.events, w, entry_t, entry_active)
        buckets = d['buckets_min']
        waiting = sum(buckets.get(label, 0.0) for label in WAIT_LABELS)
        active_total = sum(buckets.values())
        away = [g for gw_, g, _ in p.away_log if gw_ == w]
        sess = [s for s in p.sessions if s['world'] == w]
        out[w] = dict(done=True, wall_days=d['wall_days'], active_min=d['active_min'], offline=d['offline'],
                      active_scrap=d['active_scrap'], gap_med=statistics.median(ga) if ga else None, gap_max=max(ga, default=None),
                      wall_gap_med=statistics.median(gw) if gw else None, wall_gap_max=max(gw, default=None),
                      events=len(ga), waiting_min=waiting, active_bucket_min=active_total, away_gain=statistics.mean(away) if away else None,
                      sessions=len(sess), sessions_with_event=sum(1 for s in sess if s['events'] > 0),
                      events_in_sessions=sum(s['events'] for s in sess),
                      first_event_min=[s['first'] / 60 for s in sess if s['first'] is not None])
    return dict(worlds=out, offline_total=p.offline_scrap, active_total=p.sources['stations'] + p.sources['catch'],
                boost_scrap=p.boost_scrap, bonus_scrap=p.bonus_scrap)


_MODELS = {}


def model_for(midpoint):
    key = midpoint
    if key not in _MODELS:
        if 'base' not in _MODELS:
            _MODELS['base'] = bal.Model()
        m = copy.deepcopy(_MODELS['base'])
        w3 = m.modules[3]
        if not midpoint:  # the old five-module ship: drop CityGrid, the Nexus Engine takes the whole 1,000,000
            for k in [k for k, v in w3.items() if v['id'] == 'CityGrid']:
                del w3[k]
            for v in w3.values():
                if v['id'] == 'NexusEngine':
                    v['scrap'] = 1000000
        _MODELS[key] = study.variant(m, scale={3: 2.0})
    return _MODELS[key]


def job(args):
    midpoint, offline, active, kind, seed = args
    rule = f'4h@{offline}%'
    return summarise(R12Player(model_for(midpoint), seed, kind, rule, LIMIT_DAYS, active).run())


def fmt(vals, digits=1):
    vals = [v for v in vals if v is not None]
    return None if not vals else statistics.median(vals)


def aggregate(rows):
    out = {}
    for w in (1, 2, 3):
        ws = [r['worlds'][w] for r in rows]
        done = [x for x in ws if x['done']]
        d = dict(reached_runs=len(done), of=len(ws))
        if done:
            off = sum(x['offline'] for x in done)
            act = sum(x['active_scrap'] for x in done)
            sess = sum(x['sessions'] for x in done)
            firsts = [v for x in done for v in x['first_event_min']]
            d.update(
                wall_days=statistics.mean(x['wall_days'] for x in done),
                wall_days_range=(min(x['wall_days'] for x in done), max(x['wall_days'] for x in done)),
                active_min=statistics.mean(x['active_min'] for x in done),
                offline_share=off / (off + act) if off + act else None,
                active_scrap_per_min=act / sum(x['active_min'] for x in done),
                gap_median_active_min=statistics.median(x['gap_med'] for x in done if x['gap_med'] is not None),
                gap_longest_active_min=max(x['gap_max'] for x in done if x['gap_max'] is not None),
                gap_longest_active_min_mean=statistics.mean(x['gap_max'] for x in done if x['gap_max'] is not None),
                wall_gap_longest_days=statistics.mean(x['wall_gap_max'] for x in done if x['wall_gap_max'] is not None),
                events=statistics.mean(x['events'] for x in done),
                waiting_min=statistics.mean(x['waiting_min'] for x in done),
                waiting_share=(sum(x['waiting_min'] for x in done) / sum(x['active_bucket_min'] for x in done)
                               if sum(x['active_bucket_min'] for x in done) else None),
                sessions=statistics.mean(x['sessions'] for x in done),
                session_with_event=(sum(x['sessions_with_event'] for x in done) / sess if sess else None),
                events_per_session=(sum(x['events_in_sessions'] for x in done) / sess if sess else None),
                first_event_median_min=statistics.median(firsts) if firsts else None,
                away_gain_mean=(statistics.mean(x['away_gain'] for x in done if x['away_gain'] is not None)
                                if any(x['away_gain'] is not None for x in done) else None),
            )
            if d['away_gain_mean'] is not None and d['active_scrap_per_min']:
                d['return_in_active_min'] = d['away_gain_mean'] / d['active_scrap_per_min']
        out[w] = d
    off = sum(r['offline_total'] for r in rows)
    act = sum(r['active_total'] for r in rows)
    out['offline_share_all'] = off / (off + act) if off + act else None
    out['boost_scrap_mean'] = statistics.mean(r['boost_scrap'] for r in rows)
    out['bonus_scrap_mean'] = statistics.mean(r['bonus_scrap'] for r in rows)
    return out


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--runs', type=int, default=20)
    ap.add_argument('--workers', type=int, default=8)
    ap.add_argument('--active', nargs='*', default=None, help='only these active-reward options (default all)')
    ap.add_argument('--midpoint-only', action='store_true')
    ap.add_argument('--output', type=Path, required=True)
    args = ap.parse_args()
    started = time.time()
    names, jobs = [], []
    for midpoint in ((True,) if args.midpoint_only else (False, True)):
        for offline in (25, 50):
            for active in (args.active or [a for a in ACTIVE if a != 'catch8']):
                for kind in PROFILES:
                    name = f"{'mid' if midpoint else 'nomid'}|{offline}|{active}|{kind}"
                    for seed in range(args.runs):
                        names.append(name)
                        jobs.append((midpoint, offline, active, kind, seed))
    with multiprocessing.get_context('fork').Pool(args.workers) as pool:
        results = pool.map(job, jobs, chunksize=4)
    grouped = {}
    for n, r in zip(names, results):
        grouped.setdefault(n, []).append(r)
    out = dict(runs=args.runs, limit_days=LIMIT_DAYS, w3_scale=2.0, profiles=PROFILES, active=ACTIVE,
               cells={n: aggregate(rows) for n, rows in grouped.items()}, elapsed_s=time.time() - started,
               note='SIMULATION ONLY (tools/economy_r12.py). No game value was changed for any option other than the approved World 3 2x scale.')
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(out, indent=1, default=str))
    print(f'economy_r12: {len(jobs)} runs in {time.time() - started:.0f}s -> {args.output}', file=sys.stderr)
    return 0


if __name__ == '__main__':
    sys.exit(main())
