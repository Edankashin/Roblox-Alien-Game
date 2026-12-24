#!/usr/bin/env python3
"""Round 17 economy study. SIMULATION ONLY: nothing here is an observation of real players, nothing is written to the game, and every
override (prices, assembly seconds, Crew Combo) is applied in memory. A compact human-pace model calibrated to ONE genuine fresh-save
run (section `calib`), reading the real tables in src/shared/data through tools/balance.py (Model) and tools/lint_data.py (TableReader).

    python3 -I tools/economy_r17.py calib   [--runs 200]
    python3 -I tools/economy_r17.py price   [--runs 40]     # Life Pod price study, one sitting + 10/25/60 min per day
    python3 -I tools/economy_r17.py combo   [--runs 40]     # Crew Combo x Life Pod price
    python3 -I tools/economy_r17.py audit   [--runs 30]     # wall audit, all parts of worlds 1-3, live tables
    python3 -I tools/economy_r17.py trial   [--runs 30]     # Trial A vs control, worlds 1-3, + charts
    python3 -I tools/economy_r17.py all

What differs from tools/economy_r12/r16 (the earlier sim was far too fast against the real run): every action costs human time (find an
alien and walk to it, the catch bar, reveal and toasts, crew management), player skill is a hit probability per sweep, key materials are
collected as walking trips with night / rain windows, node respawns and a per-trip cost, the Field Notes chain gates the Warden's Core, and
the tutorial is a scripted timeline whose dwell times are fitted to the observed run. ActiveBonus is ON only in `calib`; every other section
runs with it OFF.
"""
from __future__ import annotations

import argparse
import math
import multiprocessing
import random
import statistics
import sys
from collections import Counter
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import balance as bal  # noqa: E402
from lint_data import TableReader  # noqa: E402

ROOT = bal.ROOT

# ---------------------------------------------------------------- parameters (fitted in `calib`; every one is an assumption)
P = dict(
    # tutorial timeline (scripted; dwell times fitted to the observed run: first catch 1:10, Hull paid 2:54, tutorial end 6:10)
    first_catch_s=56, plate_s=27, tut_cycle_s=40, trainee_cycle_s=14, forest_walk_s=40, claim_s=12,
    # human pace after the tutorial
    find_s=17,       # mean seconds to spot, walk to and line up a wild alien
    ui_s=9,          # catch intro, reveal card, toasts, tapping through
    mgmt_every=6,    # a crew / fusion look every this many catches ...
    mgmt_s=14,       # ... costing this long
    move_p=0.30, travel_s=16,   # chance to change biome after a catch; seconds to walk between biomes
    node_s=24,       # seconds per key node (walk to it, tap Collect)
    pay_s=14,        # walk to the ship and pay a part
    launch_s=60,     # fly to the next world
    # skill: probability the marker is inside a zone per sweep, at the Common zone width; scales with sqrt(zone width)
    h0=0.80, p0=0.25, trainee_zone=1.6,
    # active-play bonus (calibration only)
    bonus_s=8, bonus_mult=1.25, bonus_secs=90,
    crew_eff=0.72,   # multiplier on every worker's speed: 1.0 = the tables as written; <1 stands in for idle / unseated / unfused workers
)
SCRAP_SCALE = {3: 2.0}          # Modules.luau DevScrapScale (the data readers see the unscaled rows)
CAP_ACTIVE_S = 60 * 3600        # a single run stops after this many active seconds
DAY = 86400
CREW_EFF_OBS = 0.72   # fitted so the median tutorial-end crew income matches the observed 156/min (one sample: see the report)

# Trial A (filled in by the design step; id -> overrides applied in memory only)
TRIAL_A: dict = {
    'LifePod': {'scrap': 7500, 'assemblySeconds': 900, 'keyCount': 6},
    'NavArray': {'scrap': 20000, 'assemblySeconds': 1500, 'keyCount': 6},
    'EngineCore': {'scrap': 70000, 'assemblySeconds': 1800},
    'HeatShield': {'scrap': 40000, 'assemblySeconds': 90},
    'IceDrill': {'scrap': 60000, 'assemblySeconds': 300},
    'CryoPod': {'scrap': 70000, 'assemblySeconds': 900, 'keyCount': 6},
    'BeaconArray': {'scrap': 75000, 'assemblySeconds': 1500, 'keyCount': 5},
    'FrostEngine': {'scrap': 85000, 'assemblySeconds': 2100},
    # World 3 values are EFFECTIVE Scrap (after Modules.luau DevScrapScale 2). With the scale kept at 2, write half of each into the data rows.
    'CircuitHull': {'scrap': 100000, 'assemblySeconds': 90},
    'PlasmaThrusters': {'scrap': 160000, 'assemblySeconds': 240},
    'HoloPod': {'scrap': 170000, 'assemblySeconds': 900},
    'LinkArray': {'scrap': 170000, 'assemblySeconds': 1200},
    'CityGrid': {'scrap': 110000, 'assemblySeconds': 300},
    'NexusEngine': {'scrap': 170000, 'assemblySeconds': 2100},
}
COMBO_CAPS = {1: 1500, 2: 2500, 3: 5000}   # Scrap cap on ONE Combo payout, per world (proposal: about 1.3x the p99 payout at 30 s, so it only guards outlier crews)


def load_model():
    m = bal.Model()
    reader = TableReader()
    m.quests = reader.read(ROOT / 'src/shared/data/Quests.luau')
    parts = {}
    for w in m.world_ids:
        rows = []
        for v in m.modules[w].values():
            d = dict(v)
            d['scrap'] = int(round(d['scrap'] * SCRAP_SCALE.get(w, 1.0)))
            rows.append(d)
        parts[w] = rows
    m.parts = parts
    return m


MODEL = None


def get_model():
    global MODEL
    if MODEL is None:
        MODEL = load_model()
    return MODEL


class Sim:
    def __init__(self, seed, *, bonus=False, overrides=None, combo_s=0.0, combo_cap=None, persona=None, max_world=3,
                 stop_part=None, params=None, tutorial=True, stop_act=None):
        self.m = get_model()
        self.c = self.m.config
        self.p = dict(P)
        if params:
            self.p.update(params)
        self.rng = random.Random(seed)
        self.bonus = bonus
        self.combo_s = combo_s
        self.combo_cap = combo_cap or {1: 1e18, 2: 1e18, 3: 1e18}
        self.persona = persona          # None = one unbroken sitting; else active minutes per day
        self.max_world = max_world
        self.stop_part = stop_part
        self.stop_act = stop_act
        self.parts = {w: [dict(x) for x in rows] for w, rows in self.m.parts.items()}
        for key, ov in (overrides or {}).items():     # id -> dict(scrap=, assemblySeconds=, keyCount=)
            for rows in self.parts.values():
                for x in rows:
                    if x['id'] == key:
                        x.update(ov)
        self.t = self.act = 0.0
        self.scrap = 0.0
        self.src = Counter()
        self.aliens = []        # dict(species, level, tier, jobs, wspeed)
        self.stations = {j: [] for j in self.m.jobs}
        self.slots = self.c['StationStartSlots']
        self.passive = 0.0
        self.codex = set()
        self.inv = Counter()
        self.pity = 0.0
        self.days = 1
        self.boost_until = -1.0
        self.combo_n = 0
        self.combo_log = []
        self.catches = 0
        self.ev = {}
        self.timeline = []      # (active_s, scrap, total_earned)
        self.earned = 0.0
        self.core = 0.0     # crew + catch pay only (no codex, quests, offline)
        self.blocked_scrap = self.blocked_queue = 0.0
        self.world = 0
        self.session_end = None
        self.since_mgmt = 0
        self.tut = tutorial
        self.refresh()

    # ----------------------------------------------------------------- crew
    def speed(self, a):
        return a['wspeed'] * self.p['crew_eff'] * (1 + self.c['LevelSpeedStep'] * (a['level'] - 1))

    def jobs_for(self, a):
        out = []
        for row in sorted(a['jobs'], key=lambda r: -r['level']):
            jd = self.m.data['Jobs']['Jobs'][row['job']]
            if jd['unlockWorld'] <= max(self.world, 1) and not (jd.get('commonsOnly') and a['tier'] != 'Common'):
                out.append(row['job'])
        return out

    def refresh(self):
        self.speeds = {j: sum(self.speed(a) for a in crew) for j, crew in self.stations.items()}
        self.rate = sum(self.speeds.values()) * self.c['BaseScrapPerSecond'] * (1 + self.passive)

    def seat(self, a, replace=False):
        jobs = self.jobs_for(a)
        for j in jobs:
            if len(self.stations[j]) < self.slots:
                self.stations[j].append(a)
                return True
        if replace:
            cand = [(self.speed(x), j, x) for j in jobs for x in self.stations[j]]
            if cand:
                sp, j, slow = min(cand, key=lambda r: r[0])
                if sp < self.speed(a):
                    self.stations[j].remove(slow)
                    self.stations[j].append(a)
                    self.seat(slow)
                    return True
        return False

    def optimize(self):
        self.stations = {j: [] for j in self.m.jobs}
        for a in sorted(self.aliens, key=self.speed, reverse=True):
            self.seat(a)
        self.refresh()

    # ----------------------------------------------------------------- world clock
    def start_world(self, w):
        self.world = w
        self.wd = self.m.data['Worlds'][w]
        self.fixed_night = self.wd.get('fixedClock') == 0
        self.biomes = list(self.m.data['Spawns']['LiveBiomes'][w].values())
        self.biome = self.m.data['Layouts'][w]['BaseBiome']
        self.mods = self.parts[w]
        self.next_idx = 0
        self.paid = []          # [module dict, progress seconds]
        self.phase = self.rng.uniform(0, self.c['DaySeconds'] + self.c['NightSeconds'])
        self.weather = list(self.wd['weather']['normal'].values())[0]
        self.weather_until = self.t + self.rng.uniform(self.c['WeatherMinSeconds'], self.c['WeatherMaxSeconds'])
        self.nodes = {k: [self.t] * r['nodes'] for k, r in self.m.materials.items() if r['world'] == w and r['nodes']}
        self.warden_retry = self.t
        self.counts = Counter()
        self.fn_step = 0
        self.horn = False
        self.core_got = False
        self.ev[('world_start', w)] = self.act
        self.optimize()
        self.mark_next()

    def is_night(self):
        if self.fixed_night:
            return True
        return (self.t + self.phase) % (self.c['DaySeconds'] + self.c['NightSeconds']) >= self.c['DaySeconds']

    def conds(self):
        while self.t >= self.weather_until:
            sp = self.wd['weather']['special']
            if self.weather != sp['id'] and self.rng.random() < sp['chance']:
                self.weather = sp['id']
            else:
                normal = list(self.wd['weather']['normal'].values())
                self.weather = self.rng.choice([n for n in normal if n != self.weather] or normal)
            self.weather_until += self.rng.uniform(self.c['WeatherMinSeconds'], self.c['WeatherMaxSeconds'])
        return {'Any', 'Night' if self.is_night() else 'Day', self.weather}

    # ----------------------------------------------------------------- time
    def asm_speed(self):
        if not self.paid:
            return 0.0
        return self.c['AssemblyPlayerSpeed'] + self.speeds[self.paid[0][0]['job']] * (1 + self.passive)

    def advance(self, dt, online=True):
        while dt > 1e-9:
            step = dt
            sp = self.asm_speed()
            if self.paid and sp > 0:
                mod, prog = self.paid[0]
                step = min(step, max((mod['assemblySeconds'] - prog) / sp, 1e-6))
            mult = 1.0
            if online and self.bonus and self.boost_until > self.t:
                step = min(step, max(self.boost_until - self.t, 1e-6))
                mult = self.p['bonus_mult']
            step = min(step, dt)
            if online:
                g = self.rate * mult * step
                self.scrap += g
                self.earned += g
                self.src['crew'] += g
                self.core += g
                self.act += step
            if self.paid:
                self.paid[0][1] += sp * step
            self.t += step
            dt -= step
            if self.paid and self.paid[0][1] >= self.paid[0][0]['assemblySeconds'] - 1e-6:
                self.finish_module()

    def finish_module(self):
        mod, _ = self.paid.pop(0)
        e = self.ev.setdefault((self.world, mod['id']), {})
        e['done'] = self.act
        e['done_wall'] = self.t
        e['rate_min'] = self.rate * 60
        if mod.get('unlocksSlots'):
            self.slots = min(self.c['StationMaxSlots'], max(self.slots, mod['unlocksSlots']))
            self.optimize()
        if self.paid:
            n = self.ev.setdefault((self.world, self.paid[0][0]['id']), {})
            n['asm_start'] = self.act
            n['asm_start_wall'] = self.t
        self.refresh()

    def sample(self):
        self.timeline.append((self.act, self.scrap, self.earned, self.core))

    # ----------------------------------------------------------------- catching
    def tier_pick(self, biome):
        conds = self.conds()
        table = self.m.data['Spawns']['Biomes'][biome]
        avail = [sid for cond, ids in table.items() if cond in conds for sid in ids.values()]
        luck = self.pity + (self.c['LuckNightBonus'] if (self.is_night() and not self.fixed_night) else 0.0)
        w = {n: self.m.tiers[n]['share'] * (1 + luck) for n in self.m.order if n != 'Common'}
        w['Cosmic'] = 0.0
        w['Secret'] = 0.0
        w['Common'] = max(0.0, 100 - sum(w.values()))
        roll = self.rng.uniform(0, sum(w.values()))
        tier = 'Common'
        for n in self.m.order:
            roll -= w[n]
            if roll < 0:
                tier = n
                break
        for n in reversed(self.m.order[:self.m.order.index(tier) + 1]):
            cand = [s for s in avail if self.m.species[s]['tier'] == n]
            if cand:
                return self.rng.choice(cand)
        return self.rng.choice(avail)

    def encounter(self, species, zone=1.0):
        tier = self.m.tiers[self.m.species[species]['tier']]
        dur, all_perfect = 0.0, True
        shrink = 1.0
        for _ in range(tier['rounds']):
            won = False
            for _ in range(self.c['CaptureSweepsPerEncounter']):
                dur += self.c['CaptureSweepLeadSeconds'] + 0.5 / (2 * tier['tickerSpeed'])
                z = zone * shrink
                g = min(0.97, self.p['h0'] * math.sqrt(tier['goodZone'] * z / 0.30))
                pf = min(g, self.p['p0'] * math.sqrt(tier['perfectZone'] * z / 0.10))
                roll = self.rng.random()
                if roll < pf:
                    won = True
                    break
                all_perfect = False
                if roll < g and self.rng.random() < tier['catchChance']:
                    won = True
                    break
            if not won:
                return False, False, dur
            shrink *= self.c['WardenZoneShrinkPerRound']
        return True, all_perfect, dur + self.c['VfxCatchBurstSeconds']

    def credit(self, amount, src):
        self.scrap += amount
        self.earned += amount
        self.src[src] += amount
        if src in ('catch', 'combo'):
            self.core += amount

    def grant(self, species, perfect, night):
        row = self.m.species[species]
        tier = self.m.tiers[row['tier']]
        od = self.m.data['Overlays']
        overlay = 'None'
        roll = self.rng.uniform(0, 100)
        for name in od['Order'].values():
            roll -= od['Overlays'][name]['chance']
            if roll < 0:
                overlay = name
                break
        mult = 1.0
        roll = self.rng.uniform(0, 100)
        for band in self.m.data['Sizes']['Bands'].values():
            roll -= band['odds']
            if roll < 0:
                mult = band['scrapMultiplier']
                break
        self.credit(math.floor(tier['catchScrap'] * mult + 0.5) * (self.c['PerfectScrapMultiplier'] if perfect else 1), 'catch')
        if species not in self.codex:
            self.codex.add(species)
            self.credit(tier['codexScrap'], 'codex')
        if self.bonus:
            self.credit(self.p['bonus_s'] * self.rate, 'catch')
            self.boost_until = self.t + self.p['bonus_secs']
        self.catches += 1
        self.combo_n += 1
        if self.combo_s > 0 and self.combo_n % 3 == 0:
            self.combo_log.append((self.world, self.combo_s * self.rate))
            self.credit(min(self.combo_s * self.rate, self.combo_cap[self.world]), 'combo')
        a = dict(species=species, level=1, tier=row['tier'], jobs=list(row['jobs'].values()),
                 wspeed=tier['workSpeed'] * od['Overlays'][overlay]['multiplier'])
        self.aliens.append(a)
        self.passive += tier['passive']
        rare = self.m.order.index(row['tier']) >= self.m.order.index('Rare')
        self.pity = 0.0 if rare else self.pity + self.c['PityStepPerCatch']
        self.counts['catch'] += 1
        self.counts[('tier', row['tier'])] += 1
        if night:
            self.counts[('cond', 'Night')] += 1
            self.counts[('tiercond', row['tier'], 'Night')] += 1
        self.counts[('tiercond', row['tier'], self.weather)] += 1
        self.seat(a, replace=row['tier'] not in ('Common', 'Uncommon'))
        self.refresh()
        self.fuse(species)

    def fuse(self, species):
        fd = self.m.data['Fusion']
        copies = [a for a in self.aliens if a['species'] == species]
        need = fd['DuplicatesPerLevel'] + 1
        seated = [x for crew in self.stations.values() for x in crew]
        while len(copies) >= need:
            keep = max(copies, key=lambda a: (a['wspeed'], a['level']))
            if keep['level'] >= 1 + fd['MaxFusionLevels']:
                break
            others = sorted((a for a in copies if a is not keep), key=lambda a: (any(a is s for s in seated), a['wspeed']))
            for a in others[:fd['DuplicatesPerLevel']]:
                self.aliens.remove(a)
                copies.remove(a)
            keep['level'] += 1
            self.optimize()
            self.advance(self.p['mgmt_s'] * 0.5)

    def pick_biome(self, prefer=None):
        if prefer and prefer != self.biome and self.rng.random() < 0.7:
            self.biome = prefer
            self.advance(self.p['travel_s'])
        elif self.rng.random() < self.p['move_p']:
            self.biome = self.rng.choice(self.biomes)
            self.advance(self.p['travel_s'])

    def catch_action(self, prefer=None, tut=False, species=None, zone=1.0, cycle=None):
        if not tut:
            self.pick_biome(prefer)
        sp = species or self.tier_pick(self.biome)
        night = self.is_night()
        won, perfect, dur = self.encounter(sp, zone)
        if tut:
            cyc = cycle or self.p['tut_cycle_s']
            find = cyc * 0.6
            ui = max(cyc * 0.4 - dur, 2.0)
        else:
            find = self.rng.uniform(0.5, 1.5) * self.p['find_s']
            ui = self.p['ui_s']
        self.advance(find + dur + ui)
        if won:
            self.grant(sp, perfect, night)
        self.since_mgmt += 1
        if self.since_mgmt >= self.p['mgmt_every'] and not tut:
            self.since_mgmt = 0
            self.advance(self.p['mgmt_s'])
            self.optimize()
        return won

    # ----------------------------------------------------------------- keys, Field Notes, Warden
    def node_ready(self, mat):
        r = self.m.materials[mat]
        if r['nodes'] == 0:
            return False
        if r['condition'] != 'Any' and r['condition'] not in self.conds():
            return False
        return min(self.nodes[mat]) <= self.t

    def gather(self, mat):
        r = self.m.materials[mat]
        if self.biome != r['biome'] and r['biome'] in self.biomes:
            self.biome = r['biome']
            self.advance(self.p['travel_s'])
        self.advance(self.p['node_s'] * self.rng.uniform(0.7, 1.3))
        if not self.node_ready(mat):
            return
        i = self.nodes[mat].index(min(self.nodes[mat]))
        self.nodes[mat][i] = self.t + r['respawnSeconds']
        self.inv[mat] += r['dropCount']
        self.counts[('collect', mat)] += 1

    def steps(self):
        return list(self.m.quests['FieldNotes'][self.world].values())

    def obj_done(self, o):
        k = o['kind']
        if k == 'catchCount':
            return self.counts['catch'] >= o['count']
        if k == 'catchCondition':
            return self.counts[('cond', o['condition'])] >= o['count']
        if k == 'catchTier':
            return self.counts[('tier', o['tier'])] >= o['count']
        if k == 'catchTierCondition':
            return self.counts[('tiercond', o['tier'], o['condition'])] >= o['count']
        if k == 'collect':
            return self.counts[('collect', o['material'])] >= o['count']
        if k == 'craft':
            return self.counts['craft'] >= o['count']
        return False

    def fn_progress(self):
        """Claim Field Notes steps in order (the last, the horn, is the Warden). Pays each step's Scrap; step 4's horn arms the Warden."""
        steps = self.steps()
        while self.fn_step < len(steps) - 1:
            objs = list(steps[self.fn_step]['objectives'].values())
            if any(o['kind'] == 'craft' for o in objs) and self.counts['craft'] < 1 \
                    and all(self.obj_done(o) for o in objs if o['kind'] != 'craft'):
                self.advance(35)       # craft a lure
                self.counts['craft'] += 1
            if not all(self.obj_done(o) for o in objs):
                return
            self.advance(self.p['claim_s'])
            for r in steps[self.fn_step]['rewards'].values():
                if r['kind'] == 'scrap':
                    self.credit(r['amount'], 'quests')
            self.ev[('fn', self.world, self.fn_step)] = self.act
            self.fn_step += 1
        self.horn = True

    def seek_target(self):
        """The biome to hunt in while the current Field Notes step wants a weather Epic and that weather is on, else None."""
        steps = self.steps()
        if self.fn_step >= len(steps):
            return None
        for o in steps[self.fn_step]['objectives'].values():
            if o['kind'] == 'catchTierCondition' and o['condition'] in self.conds():
                for row in self.m.species.values():
                    if row['tier'] == o['tier'] and row['condition'] == o['condition'] and row['world'] == self.world:
                        return row['biome']
        return None

    def core_needed(self, mod):
        return self.m.materials[mod['keyMaterial']]['nodes'] == 0

    def warden_try(self):
        self.ev[('warden_tries', self.world)] = self.ev.get(('warden_tries', self.world), 0) + 1
        self.ev.setdefault(('warden_first', self.world), self.act)
        self.advance(self.p['travel_s'] * 2)
        species = self.wd['warden']
        won, perfect, dur = self.encounter(species)
        self.advance(dur + 8)
        if won:
            self.inv[self.mods[-1]['keyMaterial']] += 1       # the world's last part takes the Warden's Core
            self.core_got = True
            self.grant(species, perfect, self.is_night())
        else:
            self.warden_retry = self.t + (self.p.get('warden_retreat') or self.c['WardenRetreatSeconds'])

    # ----------------------------------------------------------------- purchases
    def can_pay(self):
        if self.next_idx >= len(self.mods) or len(self.paid) >= 1 + self.c['ModuleQueueSlots']:
            return False
        mod = self.mods[self.next_idx]
        return self.scrap >= mod['scrap'] and self.inv[mod['keyMaterial']] >= mod['keyCount']

    def pay(self):
        self.advance(self.p['pay_s'])
        if not self.can_pay():
            return
        mod = self.mods[self.next_idx]
        self.scrap -= mod['scrap']
        self.inv[mod['keyMaterial']] -= mod['keyCount']
        e = self.ev.setdefault((self.world, mod['id']), {})
        e['paid'] = self.act
        e['paid_wall'] = self.t
        e['left'] = self.scrap
        if not self.paid:
            e['asm_start'] = self.act
            e['asm_start_wall'] = self.t
        self.paid.append([mod, 0.0])
        self.next_idx += 1
        self.mark_next()

    def mark_next(self):
        if self.next_idx < len(self.mods):
            self.ev.setdefault((self.world, self.mods[self.next_idx]['id']), {}).setdefault('next', self.act)

    def track(self):
        """Stamp the moment the next part's Scrap and key gates first open."""
        if self.next_idx >= len(self.mods):
            return
        mod = self.mods[self.next_idx]
        e = self.ev.setdefault((self.world, mod['id']), {})
        if self.scrap >= mod['scrap']:
            e.setdefault('scrap_ok', self.act)
        if self.inv[mod['keyMaterial']] >= mod['keyCount']:
            e.setdefault('keys_ok', self.act)

    # ----------------------------------------------------------------- tutorial (scripted, fitted)
    def tutorial(self):
        p = self.p

        def jit(x, s=0.12):
            return x * self.rng.uniform(1 - s, 1 + s)
        self.start_world(1)
        self.advance(jit(p['first_catch_s']))
        self.catch_action(tut=True, species='Mossbop', zone=p['trainee_zone'], cycle=p['trainee_cycle_s'])
        self.ev['first_catch'] = self.act
        for _ in range(3):
            self.advance(jit(p['plate_s']))
            self.inv['WreckPlate'] += 1
            self.credit(20, 'quests')          # KeyMaterials tutorialScrap
        self.track()
        self.pay()
        self.ev['hull_paid'] = self.act
        while not self.catch_action(tut=True, species='Puffpuff', zone=p['trainee_zone'], cycle=p['trainee_cycle_s'] * 2):
            pass
        n = 0
        while n < 3:
            self.biome = self.rng.choice(self.biomes)
            if self.catch_action(tut=True):
                n += 1
        while self.paid:
            self.advance(2)
        self.advance(p['claim_s'])
        self.credit(300, 'quests')             # Welcome Week day 1, popped after T6
        self.biome = 'Forest'
        self.advance(jit(p['forest_walk_s']))
        self.ev['tut_end'] = self.act
        self.ev['tut_scrap'] = self.scrap
        self.ev['tut_rate_min'] = self.rate * 60

    # ----------------------------------------------------------------- main loop
    def start_session(self):
        n = self.persona
        self.session_end = self.act + n * 60
        if self.days >= 2:
            if self.days == 4:
                self.credit(1500, 'quests')      # Welcome Week day 4
            if n >= 10:
                self.credit(600 * min(1.0, n / 25), 'quests')   # daily quests, assumed to be done from the session's catches
            if self.days % 7 == 0 and n >= 25:
                self.credit(2500, 'quests')      # one weekly quest a week

    def go_away(self):
        away = DAY - self.persona * 60
        self.credit(math.floor(self.rate * self.c['OfflineRate'] * min(away, self.c['OfflineCapSeconds'])), 'offline')
        self.advance(away, online=False)     # assembly runs on the wall clock, queued parts start offline
        self.days += 1
        self.start_session()

    def step(self):
        if self.persona is not None and self.act >= self.session_end:
            self.go_away()
            return
        if not self.timeline or self.act - self.timeline[-1][0] >= 60:
            self.sample()
        self.track()
        self.fn_progress()
        t0 = self.act
        mods = self.mods
        kind = None
        if self.next_idx < len(mods):
            if len(self.paid) >= 1 + self.c['ModuleQueueSlots']:
                kind = 'queue'
            elif self.scrap < mods[self.next_idx]['scrap']:
                kind = 'scrap'
        nxt = mods[self.next_idx] if self.next_idx < len(mods) else None
        if self.can_pay():
            self.pay()
        elif nxt and self.inv[nxt['keyMaterial']] < nxt['keyCount'] and not self.core_needed(nxt) and self.node_ready(nxt['keyMaterial']):
            self.gather(nxt['keyMaterial'])
        elif self.horn and not self.core_got and self.is_night() and self.t >= self.warden_retry:
            self.warden_try()
        else:
            want = None
            if nxt and not self.core_needed(nxt) and self.inv[nxt['keyMaterial']] < nxt['keyCount']:
                want = self.m.materials[nxt['keyMaterial']]['biome']
            self.catch_action(prefer=self.seek_target() or want)
        dt = self.act - t0
        if kind == 'scrap':
            self.blocked_scrap += dt
        elif kind == 'queue':
            self.blocked_queue += dt

    def run(self):
        if self.tut:
            self.tutorial()
        else:
            self.start_world(1)
        if self.persona is not None:
            self.session_end = max(self.act, self.persona * 60)    # the tutorial is part of day 1's sitting
        w = 1
        while True:
            while self.next_idx < len(self.mods) or self.paid:
                if self.act > CAP_ACTIVE_S:
                    return self
                self.step()
                if self.stop_part and 'done' in self.ev.get((w, self.stop_part), {}):
                    return self
                if self.stop_act and self.act >= self.stop_act:
                    return self
            self.ev[('world_done', w)] = self.act
            if w >= self.max_world:
                return self
            w += 1
            self.advance(self.p['launch_s'])
            self.start_world(w)


# ----------------------------------------------------------------------------------------- helpers
def med(v):
    v = [x for x in v if x is not None]
    return statistics.median(v) if v else None


def pct(v, q):
    v = sorted(x for x in v if x is not None)
    if not v:
        return None
    pos = (len(v) - 1) * q
    lo = int(pos)
    hi = min(lo + 1, len(v) - 1)
    return v[lo] + (v[hi] - v[lo]) * (pos - lo)


def fm(v, d=1):
    return '-' if v is None else f'{v:.{d}f}'


def mmss(s):
    return '-' if s is None else f'{int(s // 60)}:{int(s % 60):02d}'


def run_job(args):
    seed, kw = args
    s = Sim(seed, **kw).run()
    return dict(ev=s.ev, src=dict(s.src), earned=s.earned, act=s.act, t=s.t, catches=s.catches, blocked_scrap=s.blocked_scrap,
                blocked_queue=s.blocked_queue, timeline=s.timeline, days=s.days, rate=s.rate * 60, combo_log=s.combo_log)


def many(kw, runs, workers, base_seed=1000):
    jobs = [(base_seed + i, kw) for i in range(runs)]
    with multiprocessing.get_context('fork').Pool(workers) as pool:
        return pool.map(run_job, jobs, chunksize=1)


def cellmed(rs, w, pid, field='paid', days=False):
    key = field + ('_wall' if days else '')
    got = [r['ev'].get((w, pid), {}).get(key) for r in rs]
    got = [v for v in got if v is not None]
    if not got:
        return None, 0
    return med(got) / (DAY if days else 60), len(got)


def split(rs):
    tot = Counter()
    for r in rs:
        for k, v in r['src'].items():
            tot[k] += v
    s = sum(tot.values()) or 1
    return {k: 100 * v / s for k, v in tot.items()}


# ---------------------------------------------------------------------------------------- sections
def sec_calib(runs, workers, params=None, tag=''):
    print(f'## Calibration {tag}(ActiveBonus ON: every catch pays 8 s of crew income, crew 1.25x for 90 s after a catch)\n')
    rs = many(dict(bonus=True, max_world=1, stop_act=26 * 60, params=params), runs, workers, 5000)

    def evs(key):
        return [r['ev'].get(key) for r in rs]

    def thr(field):
        return [r['ev'].get((1, 'Thrusters'), {}).get(field) for r in rs]
    rows = [
        ('first catch', 70, evs('first_catch'), 's', 'scripted dwell (fitted)'),
        ('Hull Frame paid', 174, evs('hull_paid'), 's', 'scripted dwell (fitted)'),
        ('Hull Frame done', 200, [r['ev'].get((1, 'HullFrame'), {}).get('done') for r in rs], 's', 'fitted dwell + 30 s assembly at 1x'),
        ('tutorial end', 370, evs('tut_end'), 's', 'fitted (5 catches and the Forest walk)'),
        ('Scrap held at tutorial end', 1880, evs('tut_scrap'), 'n', 'predicted: codex, plates, gift, crew, bonus'),
        ('crew income at tutorial end (Scrap/min)', 156, evs('tut_rate_min'), 'n', 'predicted: which species were caught'),
        ('Thrusters paid', 501, thr('paid'), 's', 'predicted'),
        ('Thrusters done', 710, thr('done'), 's', 'predicted (420 s at the crew speed)'),
        ('crew income when Thrusters done (Scrap/min)', 156, thr('rate_min'), 'n', 'predicted: observed "156/min idle" after Thrusters'),
    ]
    print(f'Runs: {runs}. Observed = the one genuine run; model = median over runs (p10 .. p90). fit = model median / observed - 1.\n')
    print('| quantity | observed | model median | p10 .. p90 | fit | basis |')
    print('|---|---|---|---|---|---|')
    for name, o, vals, unit, basis in rows:
        m_, lo, hi = med(vals), pct(vals, .1), pct(vals, .9)
        fit = '-' if m_ is None else f'{100 * (m_ / o - 1):+.0f}%'
        if unit == 'n':
            print(f'| {name} | {o:,.0f} | {fm(m_, 0)} | {fm(lo, 0)} .. {fm(hi, 0)} | {fit} | {basis} |')
        else:
            print(f'| {name} | {mmss(o)} | {mmss(m_)} | {mmss(lo)} .. {mmss(hi)} | {fit} | {basis} |')
    ts = [x for x in evs('tut_scrap') if x is not None]
    tr = [x for x in evs('tut_rate_min') if x is not None]
    print(f'\nShare of runs holding at least 1,880 Scrap at tutorial end: {100 * sum(x >= 1880 for x in ts) / len(ts):.0f}%; '
          f'share with crew income >= 140/min: {100 * sum(x >= 140 for x in tr) / len(tr):.0f}%.')
    def window(lo, hi):
        out = []
        for r in rs:
            a_ = [x for x in r['timeline'] if lo * 60 <= x[0] <= hi * 60]
            if len(a_) >= 2:
                out.append((a_[-1][3] - a_[0][3]) / ((a_[-1][0] - a_[0][0]) / 60))
        return out
    for lo, hi, note in ((7, 11.5, 'after the tutorial, slots still 1 per station: the stretch the observed ~280/min most plausibly describes'),
                         (12, 22, 'after Thrusters complete (2 slots per station), crew growing')):
        v = window(lo, hi)
        print(f'Earn rate while actively catching, active minutes {lo}-{hi} ({note}); crew income + catch pay, no codex/quests, bonus ON, Scrap per minute: '
              f'median {fm(med(v), 0)}, p10 .. p90 {fm(pct(v, .1), 0)} .. {fm(pct(v, .9), 0)} (observed ~280 in one short stretch).')
    print(f'Catches per active minute over the first 26 active minutes: {fm(med([r["catches"] / max(1e-9, r["act"] / 60) for r in rs]), 2)}.')
    return rs


PRICES = [7500, 10000, 12500, 15000, 20000, 45000]
MILES = [('LifePod', 'paid', 'Life Pod paid'), ('LifePod', 'done', 'Life Pod done'), ('NavArray', 'paid', 'Nav Array paid'),
         ('EngineCore', 'paid', 'Engine Core paid'), ('EngineCore', 'done', 'W1 ship done')]


def price_kw(price, combo=0.0, persona=None):
    return dict(overrides={'LifePod': dict(scrap=price)}, combo_s=combo, combo_cap=COMBO_CAPS, persona=persona, max_world=1,
                stop_part='EngineCore')


def sec_price(runs, workers):
    print('## Life Pod price study (ActiveBonus OFF, Crew Combo OFF). Non-paying player. Active minutes; persona rows add the calendar day\n')
    for label, persona in [('one unbroken sitting', None), ('10 min/day', 10), ('25 min/day', 25), ('60 min/day', 60)]:
        print(f'### {label}\n')
        print('| Life Pod price | ' + ' | '.join(m[2] for m in MILES) + ' | Scrap left after LifePod / Nav / Engine paid | income split % crew / catch / codex / quests / offline | blocked on Scrap % of active | blocked on assembly % |')
        print('|---|' + '---|' * (len(MILES) + 4))
        for price in PRICES:
            rs = many(price_kw(price, persona=persona), runs if persona is None else max(10, runs // 2), workers, 7000)
            cells = []
            for pid, field, _ in MILES:
                v, _n = cellmed(rs, 1, pid, field)
                if persona is not None:
                    d, _ = cellmed(rs, 1, pid, field, days=True)
                    cells.append('-' if v is None else f'{v:.0f} m / d{d:.1f}')
                else:
                    cells.append('-' if v is None else f'{v:.0f}')
            left = [fm(med([r['ev'].get((1, p), {}).get('left') for r in rs]), 0) for p in ('LifePod', 'NavArray', 'EngineCore')]
            sp = split(rs)
            bs = 100 * med([r['blocked_scrap'] / max(1, r['act']) for r in rs])
            bq = 100 * med([r['blocked_queue'] / max(1, r['act']) for r in rs])
            print(f'| {price:,}{" (control)" if price == 45000 else ""} | ' + ' | '.join(cells) + f' | {" / ".join(left)} | '
                  f'{sp.get("crew", 0):.0f} / {sp.get("catch", 0):.0f} / {sp.get("codex", 0):.0f} / {sp.get("quests", 0):.0f} / {sp.get("offline", 0):.0f} | {bs:.0f} | {bq:.0f} |')
        print()


COMBOS = [0, 15, 30, 60]


def sec_combo(runs, workers):
    print(f'## Crew Combo (every 3rd genuine successful catch pays X s of the crew baseline income; cap on ONE payout per world {COMBO_CAPS}). ActiveBonus OFF\n')
    print('One unbroken sitting, active minutes. combo % = Scrap the combo paid as a share of all Scrap earned up to the World 1 ship; inflation = combo Scrap as a share of the Scrap the player would have earned without it.\n')
    print('| Life Pod price | combo s | Life Pod paid | Life Pod done | Nav Array paid | Engine Core paid | W1 ship done | combo % of Scrap | Scrap inflation (combo Scrap / other Scrap) | W1 ship time vs combo 0 | active income % (catch+codex+combo+quests) | offline % |')
    print('|---|---|---|---|---|---|---|---|---|---|---|---|')
    for price in (10000, 45000):
        base_rate = None
        for cs in COMBOS:
            rs = many(price_kw(price, combo=cs), runs, workers, 9000)
            c = [cellmed(rs, 1, pid, f)[0] for pid, f, _ in MILES]
            sp = split(rs)
            share = sp.get('combo', 0)
            infl = 100 * share / (100 - share)
            if cs == 0:
                base_w1 = c[-1]
            cut = 100 * (c[-1] / base_w1 - 1)
            act_inc = sum(sp.get(k, 0) for k in ('catch', 'codex', 'combo', 'quests'))
            print(f'| {price:,} | {cs} | ' + ' | '.join(fm(x, 0) for x in c) + f' | {sp.get("combo", 0):.1f} | {infl:+.0f}% | {cut:+.0f}% | {act_inc:.0f} | {sp.get("offline", 0):.0f} |')
    print('\nPersona 25 min/day, Life Pod 10,000: combo against none.\n')
    print('| combo s | Life Pod done (m / day) | W1 ship done (m / day) | combo % of Scrap | offline % |')
    print('|---|---|---|---|---|')
    for cs in (0, 30):
        rs = many(price_kw(10000, combo=cs, persona=25), max(10, runs // 2), workers, 9500)
        a, ad = cellmed(rs, 1, 'LifePod', 'done')[0], cellmed(rs, 1, 'LifePod', 'done', days=True)[0]
        b, bd = cellmed(rs, 1, 'EngineCore', 'done')[0], cellmed(rs, 1, 'EngineCore', 'done', days=True)[0]
        sp = split(rs)
        print(f'| {cs} | {fm(a, 0)} / d{fm(ad)} | {fm(b, 0)} / d{fm(bd)} | {sp.get("combo", 0):.1f} | {sp.get("offline", 0):.0f} |')


def audit_table(rs, model, parts):
    print('| part | Scrap | keys | asm s | next-to-pay (m) | Scrap gate open (m) | key gate open (m) | key collect time (m) | paid (m) | gap from previous payment (m) | key wait after Scrap (m) | assembly real (m) | wall flag |')
    print('|---|---|---|---|---|---|---|---|---|---|---|---|---|')
    flags = []
    for w in (1, 2, 3):
        prev = None
        for x in parts[w]:
            ev = [r['ev'].get((w, x['id']), {}) for r in rs]
            gaps, kw, asm, kc = [], [], [], []
            for r, e in zip(rs, ev):
                if e.get('paid') is None:
                    continue
                ref = r['ev'].get((w, prev), {}).get('paid') if prev else r['ev'].get(('world_start', w))
                if ref is not None:
                    gaps.append((e['paid'] - ref) / 60)
                if e.get('keys_ok') is not None and e.get('next') is not None:
                    kc.append((e['keys_ok'] - e['next']) / 60)
                if e.get('keys_ok') is not None and e.get('scrap_ok') is not None:
                    kw.append(max(0.0, e['keys_ok'] - e['scrap_ok']) / 60)
                if e.get('done') is not None and e.get('asm_start') is not None:
                    asm.append((e['done'] - e['asm_start']) / 60)

            def mm(f):
                v = med([e.get(f) for e in ev])
                return None if v is None else v / 60
            g, a, k = med(gaps), med(asm), med(kw)
            flag = []
            if g is not None and g > 15:
                flag.append('GAP>15')
            if a is not None and a > 10:
                flag.append('ASM>10')
            if k is not None and k > 5:
                flag.append('KEYWAIT>5')
            print(f"| {w}:{x['id']} | {x['scrap']:,} | {x['keyCount']} x {x['keyMaterial']} | {x['assemblySeconds']} | {fm(mm('next'))} | {fm(mm('scrap_ok'))} | "
                  f"{fm(mm('keys_ok'))} | {fm(med(kc))} | {fm(mm('paid'))} | {fm(g)} | {fm(k)} | {fm(a)} | {' '.join(flag)} |")
            if flag:
                flags.append((w, x['id'], g, a, k, flag))
            prev = x['id']
    return flags


def world_done_line(rs):
    out = []
    for w in (1, 2, 3):
        v = [r['ev'].get(('world_done', w)) for r in rs]
        got = [x / 3600 for x in v if x is not None]
        out.append(f'W{w} {fm(med(got), 2)} h [{fm(pct(got, .1), 2)} .. {fm(pct(got, .9), 2)}] (n={len(got)}/{len(rs)})' if got else f'W{w} not done')
    return '; '.join(out)


def sec_audit(runs, workers, model):
    print('## Wall audit, live tables (Life Pod 45,000), one unbroken sitting, ActiveBonus OFF, Combo OFF, World 3 at the 2x dev scale\n')
    rs = many(dict(max_world=3), runs, workers, 11000)
    flags = audit_table(rs, model, model.parts)
    print('\nFlagged (gap from the previous payment > 15 active minutes, real assembly > 10 minutes, key wait > 5 minutes after the Scrap was there):\n')
    for w, pid, g, a, k, fl in flags:
        print(f'- {w}:{pid}: gap {fm(g)} m, assembly {fm(a)} m, key wait {fm(k)} m  [{" ".join(fl)}]')
    print('\nShip complete, active hours (median [p10 .. p90]): ' + world_done_line(rs))
    return rs


def sec_trial(runs, workers, model, charts=True):
    if not TRIAL_A:
        print('(Trial A table is empty in this build)')
        return
    print('## Trial A vs control, worlds 1-3, one unbroken sitting, ActiveBonus OFF\n')
    ctrl = many(dict(max_world=3), runs, workers, 13000)
    ta = many(dict(max_world=3, overrides=TRIAL_A, combo_s=30, combo_cap=COMBO_CAPS), runs, workers, 13000)
    tb = many(dict(max_world=3, overrides=TRIAL_A), runs, workers, 13000)
    print('Milestones: active minutes, median [p10 .. p90].\n')
    print('| part | control paid | control done | Trial A + Combo 30 s paid | Trial A + Combo 30 s done | Trial A, no Combo, paid |')
    print('|---|---|---|---|---|---|')

    def c(rs, w, pid, f):
        got = [r['ev'].get((w, pid), {}).get(f) for r in rs]
        got = [v / 60 for v in got if v is not None]
        return '-' if not got else f'{med(got):.0f} [{pct(got, .1):.0f} .. {pct(got, .9):.0f}]'
    for w in (1, 2, 3):
        for x in model.parts[w]:
            print(f"| {w}:{x['id']} | {c(ctrl, w, x['id'], 'paid')} | {c(ctrl, w, x['id'], 'done')} | {c(ta, w, x['id'], 'paid')} | {c(ta, w, x['id'], 'done')} | {c(tb, w, x['id'], 'paid')} |")
    print('\nShip complete (active hours, median [p10 .. p90]):\n')
    print('- control: ' + world_done_line(ctrl))
    print('- Trial A + Combo 30 s: ' + world_done_line(ta))
    print('- Trial A, no Combo: ' + world_done_line(tb))
    print('\nTrial A + Combo 30 s wall audit:\n')
    parts = {w: [dict(x, **TRIAL_A.get(x['id'], {})) for x in model.parts[w]] for w in (1, 2, 3)}
    flags = audit_table(ta, model, parts)
    print('\nFlagged:')
    for w, pid, g, a, k, fl in flags:
        print(f'- {w}:{pid}: gap {fm(g)} m, assembly {fm(a)} m, key wait {fm(k)} m [{" ".join(fl)}]')
    print('\nIncome split % (Trial A + Combo 30 s): ' + ', '.join(f'{k} {v:.1f}' for k, v in sorted(split(ta).items(), key=lambda kv: -kv[1])))
    print('Income split % (control): ' + ', '.join(f'{k} {v:.1f}' for k, v in sorted(split(ctrl).items(), key=lambda kv: -kv[1])))
    print(f'Blocked on Scrap, % of active time: control {100 * med([r["blocked_scrap"] / max(1, r["act"]) for r in ctrl]):.0f}, '
          f'Trial A + Combo {100 * med([r["blocked_scrap"] / max(1, r["act"]) for r in ta]):.0f}')
    if charts:
        make_charts(ctrl, ta, model)


def sec_sens(runs, workers, model):
    """Trial A and control under other crew strengths / catch paces, and with Life Pod at the owner's 10,000 start."""
    print('## Sensitivity (Trial A + Combo 30 s unless noted; one unbroken sitting; active minutes, median [p10 .. p90])\n')
    print('| variant | Thrusters done | Life Pod paid | Life Pod done | Nav Array paid | W1 ship done | W2 ship done (cum. h) | W3 ship done (cum. h) |')
    print('|---|---|---|---|---|---|---|---|')

    def row(name, **kw):
        rs = many(dict(max_world=3, **kw), runs, workers, 41000)

        def c(w, pid, f):
            got = [r['ev'].get((w, pid), {}).get(f) for r in rs]
            got = [v / 60 for v in got if v is not None]
            return '-' if not got else f'{med(got):.0f} [{pct(got, .1):.0f} .. {pct(got, .9):.0f}]'

        def wd(w):
            got = [r['ev'].get(('world_done', w)) for r in rs]
            got = [v / 3600 for v in got if v is not None]
            return '-' if not got else f'{med(got):.1f} [{pct(got, .1):.1f} .. {pct(got, .9):.1f}]'
        print(f"| {name} | {c(1, 'Thrusters', 'done')} | {c(1, 'LifePod', 'paid')} | {c(1, 'LifePod', 'done')} | {c(1, 'NavArray', 'paid')} | "
              f"{c(1, 'EngineCore', 'done')} | {wd(2)} | {wd(3)} |")
    t = dict(overrides=TRIAL_A, combo_s=30, combo_cap=COMBO_CAPS)
    row('Trial A, calibrated model (crew_eff 0.72)', **t)
    row('Trial A, Life Pod 10,000 instead of 7,500', **dict(t, overrides=dict(TRIAL_A, LifePod=dict(TRIAL_A['LifePod'], scrap=10000))))
    row('Trial A, crew_eff 1.0 (tables as written)', **dict(t, params=dict(crew_eff=1.0)))
    row('Trial A, crew_eff 0.5 (pessimistic)', **dict(t, params=dict(crew_eff=0.5)))
    row('Trial A, slower player (find 26 s, UI 14 s)', **dict(t, params=dict(find_s=26, ui_s=14)))
    row('Trial A, faster player (find 11 s, UI 6 s)', **dict(t, params=dict(find_s=11, ui_s=6)))
    row('Trial A, Combo 0 s', **dict(t, combo_s=0))
    row('Trial A, Combo 15 s', **dict(t, combo_s=15))
    row('Trial A, Combo 60 s', **dict(t, combo_s=60))
    w3x = {k: (dict(v, scrap=int(round(v['scrap'] * 1.4 / 5000) * 5000)) if k in ('CircuitHull', 'PlasmaThrusters', 'HoloPod', 'LinkArray', 'CityGrid', 'NexusEngine') else v)
           for k, v in TRIAL_A.items()}
    row('Trial A with World 3 Scrap x1.4 (the 3-4 h reading)', **dict(t, overrides=w3x))
    row('control (live tables)', )
    row('control, crew_eff 1.0', params=dict(crew_eff=1.0))
    print('\nCombo payout sizes (uncapped, Scrap) at Combo 30 s in Trial A, and the cap proposal:\n')
    rs = many(dict(max_world=3, overrides=TRIAL_A, combo_s=30, combo_cap={1: 1e18, 2: 1e18, 3: 1e18}), runs, workers, 41500)
    print('| world | payouts per run (median) | median payout | p90 | p99 | max | proposed cap (about 2.5x the p90, rounded) | share of payouts the cap would clip |')
    print('|---|---|---|---|---|---|---|---|')
    for w in (1, 2, 3):
        v = [x for r in rs for ww, x in r['combo_log'] if ww == w]
        if not v:
            continue
        cap = nice(2.5 * pct(v, .9))
        clip = 100 * sum(x > cap for x in v) / len(v)
        print(f"| W{w} | {med([sum(1 for ww, _ in r['combo_log'] if ww == w) for r in rs]):.0f} | {med(v):,.0f} | {pct(v, .9):,.0f} | {pct(v, .99):,.0f} | {max(v):,.0f} | {cap:,} | {clip:.1f}% |")
    print('\nPersonas, Trial A + Combo 30 s vs Trial A no Combo vs control, World 1 only (wall days to the ship):\n')
    print('| persona | variant | Life Pod done (m / day) | Nav Array paid (m / day) | W1 ship done (m / day) | combo % | offline % |')
    print('|---|---|---|---|---|---|---|')
    for n in (10, 25, 60):
        for name, kw in (('control', {}), ('Trial A', dict(overrides=TRIAL_A)), ('Trial A + Combo 30', dict(overrides=TRIAL_A, combo_s=30, combo_cap=COMBO_CAPS))):
            rs = many(dict(max_world=1, stop_part='EngineCore', persona=n, **kw), max(10, runs // 2), workers, 43000)
            a, ad = cellmed(rs, 1, 'LifePod', 'done'), cellmed(rs, 1, 'LifePod', 'done', days=True)
            b, bd = cellmed(rs, 1, 'NavArray', 'paid'), cellmed(rs, 1, 'NavArray', 'paid', days=True)
            c_, cd = cellmed(rs, 1, 'EngineCore', 'done'), cellmed(rs, 1, 'EngineCore', 'done', days=True)
            sp = split(rs)
            print(f"| {n} min/day | {name} | {fm(a[0], 0)} / d{fm(ad[0])} | {fm(b[0], 0)} / d{fm(bd[0])} | {fm(c_[0], 0)} / d{fm(cd[0])} | {sp.get('combo', 0):.1f} | {sp.get('offline', 0):.0f} |")


def make_charts(ctrl, ta, model):
    try:
        import matplotlib
        matplotlib.use('Agg')
        import matplotlib.pyplot as plt
    except Exception as exc:  # noqa: BLE001
        print(f'\n(charts skipped: matplotlib unavailable: {exc})')
        return
    import bisect
    outdir = Path(__file__).resolve().parent.parent / 'docs/production/reviews/r17_media/econ'
    outdir.mkdir(parents=True, exist_ok=True)

    def curve(rs):
        grid = list(range(0, 60 * 3600, 300))
        xs_all = [[a for a, _, _, _ in r['timeline']] for r in rs]
        gx, gy = [], []
        for g in grid:
            vals = []
            for r, xs in zip(rs, xs_all):
                if xs and xs[-1] >= g:
                    i = bisect.bisect_right(xs, g) - 1
                    vals.append(r['timeline'][i][2] if i >= 0 else 1.0)
            if len(vals) < len(rs) / 2:
                break
            gx.append(g / 3600)
            gy.append(max(1.0, statistics.median(vals)))
        return gx, gy
    fig, ax = plt.subplots(figsize=(9, 5))
    gx, cy = curve(ctrl)
    tx, ty = curve(ta)
    ax.plot(gx, cy, color='#4d4d4d', label='control (live tables)')
    ax.plot(tx, ty, color='#d95f02', label='Trial A + Crew Combo 30 s')
    ax.set_yscale('log')
    ax.set_xlabel('active hours')
    ax.set_ylabel('cumulative Scrap earned (median, log)')
    ax.set_title('SIMULATION ONLY: cumulative Scrap, control vs Trial A')
    ax.legend()
    ax.grid(alpha=.3)
    fig.tight_layout()
    fig.savefig(outdir / 'cumulative_scrap.png', dpi=130)
    plt.close(fig)
    labels = [(w, x['id']) for w in (1, 2, 3) for x in model.parts[w]]
    fig, ax = plt.subplots(figsize=(9, 7))
    for rs, col, name in ((ctrl, '#4d4d4d', 'control, part paid'), (ta, '#d95f02', 'Trial A + Combo 30 s, part paid')):
        xs, ys = [], []
        for i, k in enumerate(labels):
            got = [r['ev'].get(k, {}).get('paid') for r in rs]
            got = [a / 3600 for a in got if a is not None]
            if got:
                xs.append(med(got))
                ys.append(i)
        ax.plot(xs, ys, marker='o', color=col, label=name)
    ax.set_yticks(range(len(labels)))
    ax.set_yticklabels([f'W{w} {pid}' for w, pid in labels], fontsize=8)
    ax.invert_yaxis()
    ax.set_xlabel('active hours (median)')
    ax.set_title('SIMULATION ONLY: when each part is paid')
    ax.legend()
    ax.grid(alpha=.3)
    fig.tight_layout()
    fig.savefig(outdir / 'milestones.png', dpi=130)
    plt.close(fig)
    print(f'\nCharts: {outdir}/cumulative_scrap.png and {outdir}/milestones.png')


# ---------------------------------------------------------------------------------------- Trial A design helper
# Target moments (active minutes). World 1 absolute; worlds 2 and 3 as offsets from arriving in the world.
DESIGN_T = {'LifePod': 22, 'NavArray': 46, 'EngineCore': 88,
            'HeatShield': 8, 'IceDrill': 30, 'CryoPod': 56, 'BeaconArray': 82, 'FrostEngine': 108,
            'CircuitHull': 8, 'PlasmaThrusters': 36, 'HoloPod': 64, 'LinkArray': 92, 'CityGrid': 120, 'NexusEngine': 150}
DESIGN_ASM = {'LifePod': 900, 'NavArray': 1500, 'EngineCore': 1800, 'HeatShield': 90, 'IceDrill': 300, 'CryoPod': 900,
              'BeaconArray': 1500, 'FrostEngine': 2100, 'CircuitHull': 90, 'PlasmaThrusters': 240, 'HoloPod': 900,
              'LinkArray': 1200, 'CityGrid': 300, 'NexusEngine': 2100}
DESIGN_KEYS = {'LifePod': 6, 'NavArray': 6, 'CryoPod': 6, 'BeaconArray': 5}


def nice(x):
    mag = 10 ** max(0, int(math.log10(max(x, 1))) - 1)
    return int(round(x / mag / 5.0) * 5 * mag) if x >= 1000 else int(round(x / 50) * 50)


def design(runs, workers, iters=9, combo=30):
    model = get_model()
    table = {}
    for w in (1, 2, 3):
        for x in model.parts[w]:
            if x['id'] in DESIGN_T:
                table[x['id']] = dict(scrap=max(500, nice(x['scrap'] * 0.2)), assemblySeconds=DESIGN_ASM[x['id']])
                if x['id'] in DESIGN_KEYS:
                    table[x['id']]['keyCount'] = DESIGN_KEYS[x['id']]
    for it in range(iters):
        rs = many(dict(max_world=3, overrides=table, combo_s=combo, combo_cap=COMBO_CAPS), runs, workers, 21000 + it)
        import bisect

        def earned_at(tmin):
            vals = []
            for r in rs:
                tl = r['timeline']
                if not tl:
                    continue
                xs = [a for a, _, _, _ in tl]
                i = bisect.bisect_right(xs, tmin * 60) - 1
                if i >= 0 and (tl[-1][0] >= tmin * 60 - 1):
                    vals.append(tl[i][2])
            return med(vals)
        entry = {w: med([r['ev'].get(('world_start', w)) for r in rs]) for w in (1, 2, 3)}
        spent = 2060.0     # Hull Frame and Thrusters are kept at the live 60 and 2,000
        new = dict(table)
        for w in (1, 2, 3):
            for x in model.parts[w]:
                pid = x['id']
                if pid not in DESIGN_T:
                    continue
                base = 0 if w == 1 else (entry[w] or 0) / 60
                T = base + DESIGN_T[pid]
                e = earned_at(T)
                if e is None:
                    spent += table[pid]['scrap']
                    continue
                target = max(500.0, e - spent)
                price = max(500, nice(math.exp(0.4 * math.log(table[pid]['scrap']) + 0.6 * math.log(target))))
                new[pid] = dict(table[pid], scrap=price)
                spent += price
        table = new
        done = ', '.join(f"W{w} {fm(med([r['ev'].get(('world_done', w)) for r in rs]) / 3600 if med([r['ev'].get(('world_done', w)) for r in rs]) else None, 2)}h" for w in (1, 2, 3))
        print(f'iteration {it}: {done}')
    print('TRIAL_A = {')
    for k, v in table.items():
        print(f"    '{k}': {v},")
    print('}')
    return table


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('section', choices=['calib', 'price', 'combo', 'audit', 'trial', 'sens', 'design', 'all'])
    ap.add_argument('--runs', type=int, default=40)
    ap.add_argument('--workers', type=int, default=8)
    ap.add_argument('--no-charts', action='store_true')
    args = ap.parse_args()
    model = get_model()
    print('SIMULATION ONLY, not observation. Real tables from src/shared/data; World 3 at the 2x dev scale.\n')
    if args.section in ('calib', 'all'):
        sec_calib(max(args.runs, 100), args.workers, params=dict(crew_eff=1.0), tag='variant crew_eff=1.0 (tables as written) ')
        print()
        sec_calib(max(args.runs, 100), args.workers, tag=f'USED: crew_eff={CREW_EFF_OBS} ')
    if args.section in ('price', 'all'):
        sec_price(args.runs, args.workers)
    if args.section in ('combo', 'all'):
        sec_combo(args.runs, args.workers)
    if args.section in ('audit', 'all'):
        sec_audit(args.runs, args.workers, model)
    if args.section in ('sens', 'all'):
        sec_sens(args.runs, args.workers, model)
    if args.section == 'design':
        design(args.runs, args.workers)
    if args.section in ('trial', 'all'):
        sec_trial(args.runs, args.workers, model, charts=not args.no_charts)
    return 0


if __name__ == '__main__':
    sys.exit(main())
