#!/usr/bin/env python3
"""Round 13: the World 3 Scrap multiplier that, with the combo active-play bonus on, holds continuous play at 6-7 h and the
30 min/day player near 4 days (4 h at 50% offline, midpoint on). Reuses economy_r12 unchanged; SIMULATION ONLY."""
import copy
import multiprocessing
import statistics
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import economy_r12 as r12  # noqa: E402

study = r12.study
SCALES = [2.0, 2.5, 3.0, 3.5, 4.0]


def model_scaled(scale):
    base = r12.model_for(True)
    key = ('s', scale)
    if key not in r12._MODELS:
        m = copy.deepcopy(r12._MODELS['base'])
        r12._MODELS[key] = study.variant(m, scale={3: scale})
    return r12._MODELS[key]


def job(a):
    scale, kind, seed = a
    s = r12.summarise(r12.R12Player(model_scaled(scale), seed, kind, '4h@50%', r12.LIMIT_DAYS, 'combo').run())
    return s['worlds'][3]


if __name__ == '__main__':
    runs = 12
    r12.model_for(True)
    jobs = [(s, k, i) for s in SCALES for k in ('30 min/day', 'continuous') for i in range(runs)]
    with multiprocessing.get_context('fork').Pool(8) as pool:
        res = pool.map(job, jobs, chunksize=2)
    for s in SCALES:
        for k in ('30 min/day', 'continuous'):
            ds = [r['wall_days'] for (js, jk, _), r in zip(jobs, res) if js == s and jk == k and r.get('done')]
            if ds:
                m = statistics.mean(ds)
                print(f'W3 x{s:g} combo {k}: {m:.2f} d ({m * 24:.1f} h) n={len(ds)}/{runs}')
