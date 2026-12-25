import pathlib
import sys
import tempfile
import unittest

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1] / "art"))
from PIL import Image  # noqa: E402

import png_to_luau as packer  # noqa: E402


class PackerTests(unittest.TestCase):
    def sample(self):
        im = Image.new("RGBA", (4, 3), (0, 0, 0, 0))
        for x in range(4):
            im.putpixel((x, 1), (255, 0, 0, 255))
        im.putpixel((0, 2), (0, 0, 255, 128))
        im.putpixel((3, 2), (0, 255, 0, 255))
        return im

    def test_round_trip_exact_for_few_colours(self):
        im = self.sample()
        w, h, pal, data = packer.pack(im)
        self.assertEqual((w, h), (4, 3))
        self.assertEqual(packer.unpack(w, h, pal, data), im.tobytes())

    def test_matches_the_spec_fixture(self):
        w, h, pal, data = packer.pack(self.sample())
        self.assertEqual(pal, "00000000FF0000FF0000FF8000FF00FF")
        self.assertEqual(data, "###&#$#&#%#####$#&##")

    def test_alphabet_has_no_escape_characters(self):
        for ch in '"\\\n':
            self.assertNotIn(ch, packer.ALPHABET)
        self.assertEqual(len(packer.ALPHABET), 91)

    def test_any_rgba_png_is_framed_square(self):
        im = Image.new("RGBA", (40, 20), (10, 200, 90, 255))
        w, h, pal, data = packer.pack(im, 32)
        self.assertEqual((w, h), (32, 32))
        self.assertEqual(len(packer.unpack(w, h, pal, data)), 32 * 32 * 4)

    def test_module_text_is_strict_and_small(self):
        im = Image.effect_noise((128, 128), 60).convert("RGBA")
        w, h, pal, data = packer.pack(im, 128)
        text = packer.module_text("Noise", w, h, pal, data)
        self.assertTrue(text.startswith("--!strict"))
        self.assertLess(len(text), packer.MAX_CHARS)

    def test_cli_writes_module(self):
        with tempfile.TemporaryDirectory() as tmp:
            src = pathlib.Path(tmp) / "in.png"
            self.sample().save(src)
            self.assertEqual(packer.main([str(src), "Probe", "--size", "8", "--out", tmp]), 0)
            self.assertIn("palette", (pathlib.Path(tmp) / "Probe.luau").read_text())


if __name__ == "__main__":
    unittest.main()
