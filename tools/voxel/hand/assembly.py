"""A hand model split into one file per part, so several builders can work at once.
Layout: tools/voxel/hand/<alien>/__init__.py, shared.py, p_<part>.py ...
  shared.py   GRID = (nx, ny, nz); ORDER = ["body", "eye", ...] (build order, later parts write over earlier ones);
              LINE_EVERY (1 or 2); HERO_DIR; GLOW = (); plus the measured tables and helpers every part reads.
  p_<part>.py PAL = {"<part>_<name>": "#RRGGBB", ...}; def build(g): g.begin("<part>"); ...
  __init__.py import assembly; build, PAL, GLOW, HERO_DIR = assembly.make(__name__)
A part that raises is skipped with its traceback printed, so one broken file never blocks the other builders."""
import importlib, sys, traceback
import kit


def make(pkg):
    shared = importlib.import_module(pkg + ".shared")
    mods, pal = [], dict(getattr(shared, "PAL", {}))
    for name in shared.ORDER:
        try:
            m = importlib.import_module(f"{pkg}.p_{name}")
            pal.update(m.PAL)
            mods.append((name, m))
        except Exception:
            print(f"PART FAILED TO LOAD: {name}", file=sys.stderr)
            traceback.print_exc()

    def build():
        g = kit.Grid(*shared.GRID, pal)
        g.line_every = getattr(shared, "LINE_EVERY", 1)
        for name, m in mods:
            before_v, before_p = g.v.copy(), g.part.copy()
            try:
                m.build(g)
            except Exception:
                print(f"PART FAILED TO BUILD: {name}", file=sys.stderr)
                traceback.print_exc()
                g.v[:], g.part[:] = before_v, before_p
        return g

    return build, pal, getattr(shared, "GLOW", ()), getattr(shared, "HERO_DIR", (-0.62, -1, 0.42))
