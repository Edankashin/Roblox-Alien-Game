#!/usr/bin/env python3
"""Round 11 economy study: World 3 cost scale (1.0x, 1.5x, 2.0x) under the 4 h at 50% offline cap, and the
free construction queue (what a player can do while a ship module assembles).

Analysis only. Builds on tools/offline_study.py (which wraps tools/balance.py; both left unchanged) and applies
every override to deep copies in memory. Nothing under src/shared/data is written.

    python3 -I tools/economy_r11.py --output docs/production/reviews/r11_data/economy_r11.json

Player behaviour while a module assembles (`mode`):
  legacy     the Round 10 sim: the player only catches; the next module's key materials are gathered after the
             current module finishes (balance.py's behaviour).
  pregather  what the server allowed before Round 11: key materials can be gathered at any time (Materials has no
             module gate), but Scrap and keys can only be put into the ACTIVE module (ModulePay: NotActive).
  queue      Config.ModuleQueueSlots = 1: the next module can be paid (Scrap and keys) while the current one
             assembles; it starts the moment the current one finishes, also while the player is away.

Differences from the server are the ones listed in offline_study.py; in addition the queue mode starts a queued
module at the exact finish time of the one before it (as the server does) and the player optimises seating at that
moment (the server reseats nobody while the player is away).
"""
from __future__ import annotations

import argparse
import json
import multiprocessing
import statistics
import sys
import time
from collections import Counter
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import balance as bal  # noqa: E402
import offline_study as study  # noqa: E402

DAY, HOUR = study.DAY, study.HOUR
STALL = 'assembly, blocked: next module affordable, nothing to spend on'
MODES = ('legacy', 'pregather', 'queue')
TYPES = study.TYPES + ['continuous']
RULE = '4h@50%'


class R11Player(study.StudyPlayer):
    def __init__(self, model, seed, kind, rule, limit_days, mode='legacy'):
        super().__init__(model, seed, kind, rule, limit_days)
        self.mode, self.queued = mode, False
        self.pays = []  # (world, wall t, active) of every module payment
        self.entries = {}  # world -> (wall t, active) on arrival
        self.session_world, self.session_stall, self.session_rows = None, 0.0, []  # (world, stall seconds) per session
        self.stall_run = self.max_stall_run = 0.0
        self.bench_idle = Counter()  # world -> seconds away with nothing assembling and the ship unfinished
        self.bench_ready_idle = Counter()  # the part of it where the next module's Scrap and keys were already in hand

    # ---- sessions ---------------------------------------------------------
    def next_session(self):
        if self.session_world is not None:
            self.session_rows.append((self.session_world, self.session_stall))
        self.session_world, self.session_stall, self.stall_run = None, 0.0, 0.0
        super().next_session()
        if self.left > 0:
            self.session_world = self.world

    def go_away(self, away):
        rate, _ = self.rates()
        gain, counted, used = 0.0, 0.0, 0.0
        for seconds, factor in self.tiers:
            part = max(0.0, min(away - used, seconds))
            gain += rate * factor * part
            counted += part
            used += seconds
        self.forfeit += max(0.0, rate * 0.5 * away - gain)
        gain = int(gain)
        held = self.scrap  # before this absence's income: what the player could have spent at the bench when leaving
        self.scrap += gain
        self.offline_scrap += gain
        self.t += away
        world, remaining, seen = self.world, away, []
        while self.started and remaining > 0:  # the queue chains: a queued module starts at the finish time of the one before
            speed = self.rates()[1]
            need = (1 - self.progress) * self.module['assemblySeconds'] / speed
            if need > remaining:
                self.progress += speed * remaining / self.module['assemblySeconds']
                remaining = 0
                break
            remaining -= need
            seen.append((self.world, self.module['id']))
            self.complete()
        if not self.started and self.module_index < len(self.module_defs):
            self.bench_idle[world] += remaining
            if held >= self.module['scrap'] and self.inventory[self.module['keyMaterial']] >= self.module['keyCount']:
                self.bench_ready_idle[world] += remaining  # needless: Scrap and keys were in hand, only the order was missing
        if self.m.data['Growth']['OfflineCountsWhileSeated']:
            self.grow(counted)
        for key in seen:  # a module that finished while away is seen at rejoin
            self.results[key] = self.snapshot()
        self.advance_weather()

    def complete(self):
        super().complete()
        if self.queued:
            self.queued = False
            if self.module_index < len(self.module_defs):
                self.started, self.progress = True, 0.0

    # ---- one action -------------------------------------------------------
    def next_def(self):
        nxt = self.module_index + 1
        return self.module_defs[nxt] if self.started and nxt < len(self.module_defs) else None

    def label(self):
        mat = self.module['keyMaterial']
        if self.started:
            nd = self.next_def()
            if nd is None:
                return 'assembly, last module (nothing left to buy)'
            if self.queued:
                return 'assembly, next module queued'
            scrap_ok = self.scrap >= nd['scrap']
            keys_ok = self.inventory[nd['keyMaterial']] >= nd['keyCount']
            if self.mode == 'legacy':
                return STALL if scrap_ok else 'assembly, earning Scrap'
            if not keys_ok:
                return 'assembly, gathering the next keys'
            return STALL if scrap_ok else 'assembly, earning Scrap'
        if self.inventory[mat] < self.module['keyCount']:
            return 'key run'
        return 'earning Scrap' if self.scrap < self.module['scrap'] else 'walk to base and start'

    def paid(self):
        self.pays.append((self.world, self.t, self.active))

    def assembly_step(self, nd):
        """A module is assembling and another follows: gather its keys, and (queue mode) pay it ahead."""
        mat = nd['keyMaterial']
        definition = self.m.materials[mat]
        need = not self.queued and self.inventory[mat] < nd['keyCount']
        if self.mode == 'queue' and not self.queued and not need and self.scrap >= nd['scrap']:
            if self.biome != self.base:
                self.travel(self.base)
                return
            self.scrap -= nd['scrap']
            self.inventory[mat] -= nd['keyCount']
            self.queued = True
            self.paid()
        if need:
            target = definition['biome']
            if self.biome != target:
                self.travel(target)
                return
            if definition['nodes'] == 0:
                if self.special_caught and 'Night' in self.conditions() and self.t >= self.warden_retry:
                    cur = self.module
                    before = self.inventory[cur['keyMaterial']]
                    self.catch(warden=True)  # balance.py credits the active module's material: move it to the next one's
                    if self.module is cur and cur['keyMaterial'] != mat:
                        delta = self.inventory[cur['keyMaterial']] - before
                        if delta > 0:
                            self.inventory[cur['keyMaterial']] -= delta
                            self.inventory[mat] += delta
                    return
            elif definition['condition'] in self.conditions():
                ready = self.nodes[mat]
                if min(ready) <= self.t:
                    index = ready.index(min(ready))
                    ready[index] = self.t + definition['respawnSeconds']
                    self.advance(self.layout['NodeMinSeparation'] / self.m.data['Gear']['BaseWalkSpeed'] + self.c['IncomeTickSeconds'])
                    self.inventory[mat] += definition['dropCount']
                    return
        self.catch()
        if not need:
            self.travel(self.biomes[(self.biomes.index(self.biome) + 1) % len(self.biomes)])

    def step(self):
        if self.left <= 0:
            self.next_session()
            return
        a0, world, index, was_started, label = self.active, self.world, self.module_index, self.started, self.label()
        nd = self.next_def()
        if nd is not None and self.mode != 'legacy':
            self.assembly_step(nd)
        else:
            bal.Player.step(self)
            if not was_started and (self.started or self.module_index != index):
                self.paid()
        dt = self.active - a0
        self.bucket[world, label] += dt
        self.left -= dt
        if label == STALL:
            self.session_stall += dt
            self.stall_run += dt
            self.max_stall_run = max(self.max_stall_run, self.stall_run)
        elif dt > 0:
            self.stall_run = 0.0

    def run(self):
        out = super().run()
        if self.session_world is not None:
            self.session_rows.append((self.session_world, self.session_stall))
        return out


def summarise(p):
    """Plain numbers for one finished run (picklable)."""
    worlds = {}
    for w in p.m.world_ids:
        last = list(p.m.modules[w].values())[-1]['id']
        row = p.results.get((w, last))
        entry = (p.arrivals.get(w), None)
        d = dict(reached=w in p.arrivals, wall_days=None, active_min=None, offline=None, active_scrap=None)
        if row is not None:
            prev = p.world_stats.get(w - 1, {})
            d.update(wall_days=row['wall'] / DAY, active_min=row['active'] / 60,
                     offline=p.world_stats[w]['cum_off'] - prev.get('cum_off', 0.0),
                     active_scrap=p.world_stats[w]['cum_act'] - prev.get('cum_act', 0.0))
        sessions = [s for sw, s in p.session_rows if sw == w]
        d['sessions'] = len(sessions)
        d['stall_min'] = p.bucket.get((w, STALL), 0.0) / 60
        d['stall_session_max_min'] = max(sessions, default=0.0) / 60
        d['sessions_with_stall'] = sum(s >= 60 for s in sessions)
        d['bench_idle_away_h'] = p.bench_idle.get(w, 0.0) / HOUR
        d['bench_ready_idle_away_h'] = p.bench_ready_idle.get(w, 0.0) / HOUR
        d['buckets_min'] = {label: s / 60 for (bw, label), s in p.bucket.items() if bw == w}
        # the longest stretch between two module payments (from arrival to the first one included)
        pays = [(t, a) for pw, t, a in p.pays if pw == w]
        gap_active = gap_wall = 0.0
        if entry[0] is not None and row is not None:
            prev_t = entry[0]
            prev_a = None
            for t, a in pays:
                if prev_a is not None:
                    gap_active = max(gap_active, a - prev_a)
                gap_wall = max(gap_wall, t - prev_t)
                prev_t, prev_a = t, a
        d['max_pay_gap_active_min'] = gap_active / 60 if row is not None else None
        d['max_pay_gap_wall_days'] = gap_wall / DAY if row is not None else None
        d['pays'] = len(pays)
        worlds[w] = d
    return dict(worlds=worlds, max_stall_run_min=p.max_stall_run / 60, offline_total=p.offline_scrap,
                active_total=p.sources['stations'] + p.sources['catch'], forfeit=p.forfeit,
                active_total_min=sum(p.bucket.values()) / 60)


_MODELS = {}


def _model(scales):
    key = tuple(sorted(scales.items()))
    if key not in _MODELS:
        if 'base' not in _MODELS:
            _MODELS['base'] = bal.Model()
        _MODELS[key] = study.variant(_MODELS['base'], scale=dict(scales))
    return _MODELS[key]


def _job(job):
    scales, kind, mode, seed, limit_days, rule = job
    return summarise(R11Player(_model(dict(scales)), seed, kind, rule, limit_days, mode).run())


def stat(vals, digits=1):
    done = [v for v in vals if v is not None]
    if not done:
        return dict(mean=None, min=None, max=None, n=0, of=len(vals), text='not reached')
    text = f'{statistics.mean(done):.{digits}f} ({min(done):.{digits}f}-{max(done):.{digits}f})'
    if len(done) != len(vals):
        text += f' [{len(done)}/{len(vals)}]'
    return dict(mean=statistics.mean(done), min=min(done), max=max(done), n=len(done), of=len(vals), text=text)


def aggregate(rows, world_ids):
    out = {'worlds': {}}
    for w in world_ids:
        ws = [r['worlds'][w] for r in rows]
        off = [x['offline'] for x in ws if x['offline'] is not None]
        act = [x['active_scrap'] for x in ws if x['active_scrap'] is not None]
        sessions = sum(x['sessions'] for x in ws)
        buckets = Counter()
        for x in ws:
            for label, minutes in x['buckets_min'].items():
                buckets[label] += minutes / len(ws)
        out['worlds'][w] = dict(
            wall_days=stat([x['wall_days'] for x in ws]), active_min=stat([x['active_min'] for x in ws], 0),
            offline_share=(sum(off) / (sum(off) + sum(act)) if off and sum(off) + sum(act) > 0 else None),
            stall_min=statistics.mean(x['stall_min'] for x in ws),
            stall_min_per_session=(sum(x['stall_min'] for x in ws) / sessions if sessions else 0.0),
            stall_session_max_min=max(x['stall_session_max_min'] for x in ws),
            sessions=sessions / len(ws), sessions_with_stall=sum(x['sessions_with_stall'] for x in ws) / len(ws),
            bench_idle_away_h=statistics.mean(x['bench_idle_away_h'] for x in ws),
            bench_ready_idle_away_h=statistics.mean(x['bench_ready_idle_away_h'] for x in ws),
            max_pay_gap_active_min=stat([x['max_pay_gap_active_min'] for x in ws], 0),
            max_pay_gap_wall_days=stat([x['max_pay_gap_wall_days'] for x in ws]),
            buckets_min=dict(buckets))
    total_off = sum(r['offline_total'] for r in rows)
    total_act = sum(r['active_total'] for r in rows)
    out['offline_share_all'] = total_off / (total_off + total_act) if total_off + total_act else None
    out['max_stall_run_min'] = max(r['max_stall_run_min'] for r in rows)
    out['stall_min_all'] = statistics.mean(sum(r['worlds'][w]['stall_min'] for w in world_ids) for r in rows)
    out['active_total_min'] = statistics.mean(r['active_total_min'] for r in rows)
    return out


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--runs', type=int, default=5)
    ap.add_argument('--limit-days', type=float, default=21)
    ap.add_argument('--workers', type=int, default=8)
    ap.add_argument('--output', type=Path, required=True)
    args = ap.parse_args()
    started = time.time()
    world_ids = bal.Model().world_ids
    cells = {}
    # Task B and C: World 3 cost scale x player x behaviour, 4 h at 50%.
    for scale in (1.0, 1.5, 2.0):
        for mode in MODES:
            for kind in TYPES:
                cells[f'W3x{scale:g}|{mode}|{kind}'] = (((3, scale),), kind, mode, RULE)
    # World 2 check: would World 2 need a cost change for 3 to 4 days at 30 min a day? (World 3 at 2.0x.)
    for w2 in (1.25, 1.5):
        for mode in ('legacy', 'queue'):
            for kind in TYPES:
                cells[f'W2x{w2:g},W3x2|{mode}|{kind}'] = (((2, w2), (3, 2.0)), kind, mode, RULE)
    # Reference: the old 1 h cap, legacy behaviour, live costs (the revert state).
    for kind in TYPES:
        cells[f'ref 1h cap|legacy|{kind}'] = ((), kind, 'legacy', '1h@50% (live)')
    jobs, index = [], []
    for name, (scales, kind, mode, rule) in cells.items():
        for seed in range(args.runs):
            jobs.append((scales, kind, mode, seed, args.limit_days, rule))
            index.append(name)
    with multiprocessing.get_context('fork').Pool(args.workers) as pool:
        results = pool.map(_job, jobs, chunksize=1)
    grouped = {}
    for name, row in zip(index, results):
        grouped.setdefault(name, []).append(row)
    model = bal.Model()
    out = dict(runs=args.runs, limit_days=args.limit_days, rule=RULE, modes=list(MODES), types=TYPES,
               offline_cap_seconds_in_config=model.config['OfflineCapSeconds'], fingerprint=model.digest,
               world_costs={w: [(r['id'], r['scrap'], r['assemblySeconds']) for r in model.modules[w].values()] for w in world_ids},
               cells={name: aggregate(rows, world_ids) for name, rows in grouped.items()},
               elapsed_s=time.time() - started)
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(out, indent=1, default=str))
    print(f'economy_r11: {len(jobs)} runs in {time.time() - started:.0f}s -> {args.output}', file=sys.stderr)
    return 0


if __name__ == '__main__':
    sys.exit(main())
