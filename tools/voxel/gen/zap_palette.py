"""Zapfinch palette (extracted from the masked reference with checks.py palette, cleaned of mixed edge pixels) and Lab helpers."""
import numpy as np
PALETTE = {
    "cyan_light": "5BE3E6", "cyan": "43CFE6", "cyan_deep": "2EB2D6", "teal": "44B8C0", "teal_deep": "2D95A8", "mint": "87D5BE",
    "yellow": "F6DF42", "yellow_shade": "ECBF35", "white": "F0EEED", "white_shade": "CDDAE1", "iris": "4CC446", "dark": "17261A",
}
def hexs(): return list(PALETTE.values())
def rgb_arr(): return np.array([[int(h[i:i + 2], 16) for i in (0, 2, 4)] for h in PALETTE.values()], float)
def to_lab(rgb):
    c = np.asarray(rgb, float) / 255.0
    c = np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)
    m = np.array([[0.4124, 0.3576, 0.1805], [0.2126, 0.7152, 0.0722], [0.0193, 0.1192, 0.9505]])
    xyz = c @ m.T / np.array([0.95047, 1.0, 1.08883])
    f = np.where(xyz > 0.008856, np.cbrt(xyz), 7.787 * xyz + 16 / 116)
    return np.stack([116 * f[..., 1] - 16, 500 * (f[..., 0] - f[..., 1]), 200 * (f[..., 1] - f[..., 2])], -1)
def snap(rgb, pal=None):
    pal = rgb_arr() if pal is None else pal
    L = to_lab(rgb.reshape(-1, 3)); PL = to_lab(pal)
    d = ((L[:, None, :] - PL[None]) ** 2).sum(-1)
    return d.argmin(1), np.sqrt(d.min(1))

# albedo palette (what the cubes carry; the lit render turns it into the reference's colours): the reference palette de-shaded by the render's face shading
ALBEDO = ["5FF0EF", "4ADCED", "37C4DE", "2AADD2", "52ACA5", "9AE0D0", "FBE93F", "FED93C", "F3C133", "F4F3F4", "E1E7EE", "6FCB5A", "8FD67C", "1B1C1B"]
def albedo_rgb(): return np.array([[int(h[i:i + 2], 16) for i in (0, 2, 4)] for h in ALBEDO], float)
