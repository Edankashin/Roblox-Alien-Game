#!/usr/bin/env python3
"""Offline-progression study: cap rules x player types, plus a World 3 diagnosis.

Analysis only. Reads the live data tables through tools/balance.py (unchanged) and applies every override in
memory on deep copies of the Model. Nothing under src/shared/data is touched.

    python3 -I tools/offline_study.py --runs 3 --limit-days 21 --output <file.json-or-md>

Differences from the server (also written into the review): the sim pays offline Scrap at the rate held at
departure (the server uses the rate at rejoin, which is the same unless a module completed in between); resting
in game (Afk, uncapped 0.5x) is not modelled, so "active" means a player doing catches and key runs; the Field
Notes chain is not simulated (balance.py note), so every time here is an economy floor.
"""
from __future__ import annotations

import argparse
import copy
import json
import math
import statistics
import sys
import time
from collections import Counter
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import balance as bal  # noqa: E402

HOUR = 3600
DAY = 86400

# Cap rules: list of (seconds, rate multiplier) tiers, applied in order to the time away.
RULES = {
    '1h@50% (live)': [(1 * HOUR, 0.5)],
    '4h@50%': [(4 * HOUR, 0.5)],
    '6h@50%': [(6 * HOUR, 0.5)],
    '8h@50%': [(8 * HOUR, 0.5)],
    '4h@100%+4h@50%': [(4 * HOUR, 1.0), (4 * HOUR, 0.5)],
}


def day_plan(kind, day):
    """Sessions for one day as (start offset seconds in the day, length seconds)."""
    if kind == '15 min/day':
        return [(0, 15 * 60)]
    if kind == '30 min/day':
        return [(0, 30 * 60)]
    if kind == '60 min/day':
        return [(0, 60 * 60)]
    if kind == '2 h/day':
        return [(0, 2 * HOUR)]
    if kind == '3 x 10 min/day':
        return [(0, 600), (8 * HOUR, 600), (16 * HOUR, 600)]
    if kind == 'returner':  # 30 min/day, but days 5, 6 and 7 of every week are skipped (a 4-day absence)
        return [] if day % 7 in (4, 5, 6) else [(0, 30 * 60)]
    if kind == 'continuous':
        return [(0, math.inf)]
    raise ValueError(kind)


TYPES = ['15 min/day', '30 min/day', '60 min/day', '2 h/day', '3 x 10 min/day', 'returner']


class StudyPlayer(bal.Player):
    def __init__(self, model, seed, kind, rule, limit_days, reset_on_enter=(), no_carry_scrap=False):
        super().__init__(model, seed, 30, False, limit_days)  # daily=False: balance.Player.step never sleeps itself
        self.kind, self.tiers = kind, RULES[rule]
        self.reset_on_enter, self.no_carry_scrap = set(reset_on_enter), no_carry_scrap
        self.sess_day, self.left, self.logins = -1, 0.0, set()
        self.queue = []
        self.bucket = Counter()  # (world, bucket) -> active seconds
        self.world_stats = {}
        self.gap_log = []
        self.cum_off = self.cum_act = 0.0
        self.forfeit = 0.0  # Scrap an uncapped 0.5x absence would have paid beyond what the rule paid

    # ---- schedule -------------------------------------------------------
    def next_session(self):
        while not self.queue:
            self.sess_day += 1
            if self.sess_day * DAY >= self.limit:
                self.t = self.limit  # horizon reached
                return
            self.queue = [(self.sess_day * DAY + s, ln) for s, ln in day_plan(self.kind, self.sess_day)]
        start, length = self.queue.pop(0)
        gap = start - self.t
        if gap > 1:
            self.go_away(gap)
        day = int(max(start, self.t) // DAY)
        if day not in self.logins:
            self.logins.add(day)
            self.days_played = len(self.logins)
            self.claim_gifts()
        self.left = length

    def go_away(self, away):
        rate, speed = self.rates()
        gain, counted, used = 0.0, 0.0, 0.0
        for seconds, factor in self.tiers:
            part = max(0.0, min(away - used, seconds))
            gain += rate * factor * part
            counted += part
            used += seconds
        self.forfeit += max(0.0, rate * 0.5 * away - gain)
        gain = math.floor(gain)
        self.scrap += gain
        self.offline_scrap += gain
        self.t += away
        key = None
        if self.started:
            key = (self.world, self.module['id'])
            self.progress += speed * away / self.module['assemblySeconds']
            if self.progress >= 1:
                self.complete()
        if self.m.data['Growth']['OfflineCountsWhileSeated']:
            self.grow(counted)
        if key is not None and key in self.results:
            self.results[key] = self.snapshot()
        self.advance_weather()

    # ---- instrumented step ---------------------------------------------
    def step(self):
        if self.left <= 0:
            self.next_session()
            return
        t0, a0 = self.t, self.active
        mat = self.module['keyMaterial']
        need_keys = not self.started and self.inventory[mat] < self.module['keyCount']
        if self.started:
            nxt = self.module_index + 1
            ready = nxt < len(self.module_defs) and self.scrap >= self.module_defs[nxt]['scrap']
            label = 'assembly, next Scrap already in hand' if ready else 'assembly, earning Scrap'
        elif need_keys:
            label = 'key run'
        elif self.scrap < self.module['scrap']:
            label = 'earning Scrap'
        else:
            label = 'walk to base and start'
        super().step()
        self.bucket[self.world, label] += self.active - a0
        self.left -= self.active - a0

    def complete(self):
        super().complete()
        if self.module_index >= len(self.module_defs):
            self.world_stats[self.world] = dict(cum_off=self.offline_scrap, cum_act=self.sources['stations'] + self.sources['catch'])

    def run(self):  # balance.Player.run with an in-memory hook at world entry
        for world in self.m.world_ids:
            self.world = world
            self.world_data = self.m.data['Worlds'][world]
            self.layout = self.m.data['Layouts'][world]
            self.biomes = list(self.m.data['Spawns']['LiveBiomes'][world].values())
            self.base = self.biome = self.layout['BaseBiome']
            self.module_defs = list(self.m.modules[world].values())
            self.module_index, self.module = 0, self.module_defs[0]
            self.started, self.progress = False, 0.0
            if world in self.reset_on_enter:  # study override: arrive with a fresh crew, no passives, no carried Scrap
                self.aliens, self.passive = [], 0.0
                self.stations = {job: [] for job in self.m.jobs}
                self.slots = self.c['StationStartSlots']
                if self.no_carry_scrap:
                    self.scrap = 0.0
            self.entry_t, self.entry_active = self.t, self.active
            self.arrivals[world] = self.t
            self.weather = self.world_data['weather']['normal'][1]
            self.weather_until = self.t + self.rng.uniform(self.c['WeatherMinSeconds'], self.c['WeatherMaxSeconds'])
            self.phase = self.rng.uniform(0, self.c['DaySeconds'] + self.c['NightSeconds'])
            self.shower_phase = self.rng.uniform(0, self.c['ShowerIntervalSeconds'])
            self.spawn_ready = [self.t] * self.c['SpawnDensityTarget']
            self.nodes = {name: [self.t] * row['nodes'] for name, row in self.m.materials.items() if row['world'] == world and row['nodes']}
            self.special_caught = self.world_data['weather']['special']['speciesId'] not in self.m.species
            self.warden_retry = self.t
            self.entry_scrap[world] = self.scrap
            self.entry_rates[world] = self.rates()[0] * 60
            self.optimize()
            while self.module_index < len(self.module_defs) and self.t < self.limit:
                self.step()
            if self.module_index < len(self.module_defs):
                break
        return self


# ---- model variants (deep copies; the live files are never written) -----------------------------------------
def variant(model, scale=None, assembly=None, species_keep=None):
    m = copy.deepcopy(model)
    for world, factor in (scale or {}).items():
        for row in m.modules[world].values():
            row['scrap'] = round(row['scrap'] * factor)
    for world, factor in (assembly or {}).items():
        for row in m.modules[world].values():
            row['assemblySeconds'] = round(row['assemblySeconds'] * factor)
    if species_keep is not None:  # restrict a world's spawn tables to a few species (roster-size test)
        world, keep = species_keep
        for biome in m.data['Spawns']['LiveBiomes'][world].values():
            for cond, ids in m.data['Spawns']['Biomes'][biome].items():
                kept = {k: v for k, v in ids.items() if m.species[v]['world'] != world or v in keep or m.species[v]['tier'] == 'Common'}
                m.data['Spawns']['Biomes'][biome][cond] = kept or dict(list(ids.items())[:1])  # never leave a condition empty
    return m


def simulate(model, kind, rule, runs, limit_days, **kw):
    return [StudyPlayer(model, seed, kind, rule, limit_days, **kw).run() for seed in range(runs)]


def finish(p, world, field):
    row = p.results.get((world, list(p.m.modules[world].values())[-1]['id']))
    return None if row is None else row[field]


def cell(players, world, field, scale, digits=1):
    vals = [finish(p, world, field) for p in players]
    done = [v / scale for v in vals if v is not None]
    if not done:
        return 'not reached'
    text = f'{statistics.mean(done):.{digits}f} ({min(done):.{digits}f}-{max(done):.{digits}f})'
    return text if len(done) == len(vals) else f'{text} [{len(done)}/{len(vals)}]'


def mean_stat(players, fn):
    vals = [fn(p) for p in players]
    vals = [v for v in vals if v is not None]
    return statistics.mean(vals) if vals else None


def totals(players, world):
    def per(p, key):
        if world not in p.world_stats:
            return None
        prev = p.world_stats.get(world - 1, {}).get(key, 0.0)
        return p.world_stats[world][key] - prev
    return mean_stat(players, lambda p: per(p, 'cum_off')), mean_stat(players, lambda p: per(p, 'cum_act'))


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--runs', type=int, default=3)
    ap.add_argument('--limit-days', type=float, default=21)
    ap.add_argument('--output', type=Path, required=True, help='JSON results file (the review is written by hand from it)')
    args = ap.parse_args()
    started = time.time()
    model = bal.Model()
    out = {'runs': args.runs, 'limit_days': args.limit_days, 'matrix': {}, 'world_costs': {}, 'diagnosis': {}}
    for w in model.world_ids:
        rows = list(model.modules[w].values())
        out['world_costs'][w] = dict(scrap=sum(r['scrap'] for r in rows), assembly_h=sum(r['assemblySeconds'] for r in rows) / HOUR,
                                     modules=[(r['id'], r['scrap'], r['assemblySeconds']) for r in rows])

    def pack(players):
        d = {}
        for w in model.world_ids:
            off, act = totals(players, w)
            d[w] = dict(days=cell(players, w, 'wall', DAY), active_min=cell(players, w, 'active', 60, 0),
                        offline_scrap=off, active_scrap=act,
                        carried_scrap=statistics.mean(p.entry_scrap.get(w, 0) for p in players),
                        entry_rate=statistics.mean(p.entry_rates.get(w, 0) for p in players))
            for p in players:
                pass
            b = Counter()
            for p in players:
                for (world, label), s in p.bucket.items():
                    if world == w:
                        b[label] += s / len(players)
            d[w]['buckets_min'] = {k: v / 60 for k, v in b.items()}
            d[w]['finished'] = sum(finish(p, w, 'wall') is not None for p in players)
        return d

    for rule in RULES:
        for kind in TYPES:
            out['matrix'][f'{rule}|{kind}'] = pack(simulate(model, kind, rule, args.runs, args.limit_days))
        print('rule done', rule, f'{time.time()-started:.0f}s', file=sys.stderr)
    out['matrix']['continuous|continuous'] = pack(simulate(model, 'continuous', '1h@50% (live)', args.runs, args.limit_days))

    # ---- candidate stage: World 3 cost scale x cap rule, 5 seeds, every player type --------------------------
    cand_runs = max(args.runs, 5)
    out['candidates'] = {}
    for scale in (1.0, 1.75, 2.0, 2.25):
        mdl = variant(model, scale={3: scale})
        for rule in ('1h@50% (live)', '4h@50%', '6h@50%', '4h@100%+4h@50%'):
            for kind in TYPES + ['continuous']:
                ps = simulate(mdl, kind, rule, cand_runs, args.limit_days)
                d = pack(ps)
                d['forfeit'] = statistics.mean(p.forfeit for p in ps)
                d['offline_total'] = statistics.mean(p.offline_scrap for p in ps)
                d['stall_min'] = statistics.mean(sum(s for (w, l), s in p.bucket.items() if l == 'assembly, next Scrap already in hand') for p in ps) / 60
                d['active_total_min'] = statistics.mean(sum(p.bucket.values()) for p in ps) / 60
                out['candidates'][f'W3x{scale}|{rule}|{kind}'] = d
        print('candidates scale', scale, f'{time.time()-started:.0f}s', file=sys.stderr)

    # ---- World 3 diagnosis: continuous play, live rule, 5 seeds, every override in memory ------------------
    diag_runs = max(args.runs, 5)
    live = '1h@50% (live)'
    cases = {
        'baseline': (model, {}),
        'W3 costs x2': (variant(model, scale={3: 2}), {}),
        'W3 costs x4': (variant(model, scale={3: 4}), {}),
        'W3 costs x8': (variant(model, scale={3: 8}), {}),
        'W3 assembly x2': (variant(model, assembly={3: 2}), {}),
        'W3 assembly x3': (variant(model, assembly={3: 3}), {}),
        'W3 assembly x4': (variant(model, assembly={3: 4}), {}),
        'W3 costs x2 and assembly x2': (variant(model, scale={3: 2}, assembly={3: 2}), {}),
        'income reset at W3 arrival (crew, passives, Scrap)': (model, dict(reset_on_enter=(3,), no_carry_scrap=True)),
        'income reset at W3 arrival and costs x2': (variant(model, scale={3: 2}), dict(reset_on_enter=(3,), no_carry_scrap=True)),
        'W3 roster cut (all Commons kept, above Common only Mags, Kevin, Atlas)': (variant(model, species_keep=(3, {'Dot', 'Mags', 'Kevin', 'Atlas'})), {}),
    }
    # World 2 and World 3 module rows, to compare Scrap and assembly ratios
    for name, (mdl, kw) in cases.items():
        players = simulate(mdl, 'continuous', live, diag_runs, args.limit_days, **kw)
        d = pack(players)
        d['modules3'] = {r['id']: statistics.mean(p.results[3, r['id']]['active'] / 60 for p in players if (3, r['id']) in p.results)
                         if any((3, r['id']) in p.results for p in players) else None
                         for r in mdl.modules[3].values()}
        d['catch_rate_w3'] = statistics.mean(60 * p.catch_counts[3] / max(1, finish(p, 3, 'active') or 1) for p in players if finish(p, 3, 'active'))
        d['station_income_share_w3'] = None
        out['diagnosis'][name] = d
    print('diagnosis done', f'{time.time()-started:.0f}s', file=sys.stderr)

    # ---- the candidate configurations from the diagnosis (filled by --candidates in the review script) --------
    out['elapsed_s'] = time.time() - started
    args.output.write_text(json.dumps(out, indent=1, default=str))
    return 0


if __name__ == '__main__':
    sys.exit(main())
