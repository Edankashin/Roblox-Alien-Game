"""Shellberg recipe for hullpaint.py. Boxes are (row0, row1, col0, col1) in board cells of that view, inclusive. 36 rows.
A turtle made of parts: head, belly, four legs, a stepped shell, and separate crystal shards on top."""
BLOCKS_TALL = 36
COLOURS = 160  # 72 merged small accents (moss went yellow, highlights vanished)
TWO_SCALE = 55
LINE_EVERY = 2
TONE = (1.06, 1.15)
FINE = 4
TRIM = [("front", 0, 35, 0, 33), ("right", 0, 35, 0, 51)]
VOLUMES = [
    {"view": "right", "box": (14, 30, 0, 13), "span": (7, 26), "inflate": 0},          # head
    {"view": "right", "box": (24, 30, 10, 50), "span": (8, 25), "inflate": 0.5},           # belly
    {"view": "right", "box": (19, 25, 11, 51), "span": (0, 33), "inflate": 0},         # shell skirt
    {"view": "right", "box": (15, 18, 11, 51), "span": (2, 31), "inflate": 0},         # shell middle step
    {"view": "right", "box": (11, 14, 12, 49), "span": (5, 28), "inflate": 0},         # shell top step
    {"view": "right", "box": (26, 35, 20, 31), "span": (0, 11), "inflate": 0},         # front legs
    {"view": "right", "box": (26, 35, 20, 31), "span": (22, 33), "inflate": 0},
    {"view": "right", "box": (26, 35, 36, 48), "span": (0, 11), "inflate": 0},         # back legs
    {"view": "right", "box": (26, 35, 36, 48), "span": (22, 33), "inflate": 0},
    {"view": "right", "box": (4, 12, 19, 26), "span": (5, 13), "outside": True},         # near shard (left lump)
    {"view": "right", "box": (0, 12, 26, 29), "span": (14, 19), "outside": True},        # tall central shard
    {"view": "right", "box": (4, 12, 30, 33), "span": (16, 22), "outside": True},        # second shard, set back
    {"view": "right", "box": (3, 12, 34, 37), "span": (11, 16), "outside": True},        # third shard, set forward
    {"view": "right", "box": (4, 13, 36, 46), "span": (22, 29), "outside": True},        # diagonal shard
    {"view": "right", "box": (10, 16, 43, 50), "span": (25, 31), "outside": True},       # rear shard
]
SPIKES = [
    {"a": (11, 23, 12), "b": (9, 22, 1), "r": 2.4, "r_tip": 0.8, "square": True, "colour": "#3fc4ff", "colour_to": "#b8ecff"},
    {"a": (22, 30, 12), "b": (23, 31, 0), "r": 2.4, "r_tip": 0.8, "square": True, "colour": "#3fc4ff", "colour_to": "#c8f0ff"},
    {"a": (9, 36, 12), "b": (7, 35, 2), "r": 2.4, "r_tip": 0.8, "square": True, "colour": "#4fc8ff", "colour_to": "#b8ecff"},
    {"a": (21, 41, 12), "b": (24, 42, 3), "r": 2.4, "r_tip": 0.8, "square": True, "colour": "#4fc8ff", "colour_to": "#d0f2ff"},
    {"a": (13, 46, 13), "b": (12, 48, 5), "r": 2.2, "r_tip": 0.8, "square": True, "colour": "#5fd0ff", "colour_to": "#d8f4ff"},
]
CRUMBS = 8
# moving parts, in 36-row cells: front columns, right columns (0 = the face side), rows
PARTS = [
    {"name": "footR", "front": (0, 11), "right": (0, 52), "rows": (31, 36), "pivot": "top"},    # the alien's right is the viewer's left
    {"name": "footL", "front": (24, 34), "right": (0, 52), "rows": (31, 36), "pivot": "top"},
]
