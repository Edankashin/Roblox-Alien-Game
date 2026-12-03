# Snailbyte (Gus) blueprint

Frame: integer cells of 0.0625 studs. x = the snail's right, y = up (foot on y=0), z = toward its back; it faces -z. Symmetric about x = -0.5 (cell x mirrors to -1-x). Total height 38 cells (Uncommon), to the tip of the beacon. Hero view (ref/hero.png): snail faces image-right, we see its right side and front: az about 118, el about 17.

Parts (cells; colours from spec.json palette):
- FOOT: ellipsoid centre (-0.5,2,2) radii 8, 3.2, 17.5 (y 0..5, z -15..19), tail tip ellipsoid (-0.5,2,16) r 4,2.5,5. Mint; sole rows y0 cream_shade, y1 cream in 3-cell scallops; side band mint_dark.
- BODY: ellipsoid (-0.5,8,-3) radii 7.2,7,9 (y 1..15, z -12..6), mint; teal 3x3 patches and lime 1x3 strips on the flanks (x +-7, z -2..6, y 5..9).
- HEAD: ellipsoid (-0.5,14,-11) radii 7,6.5,6.5 (y 8..20, z -17.5..-4.5), mint, mint_light top rows; teal patch cheek.
- BELLY/BIB: cream ellipsoid (-0.5,9,-13) radii 5.5,6,4.5 in rows of 2 cells cream / cream_shade, from the chin down to the foot.
- FACE: open mouth on the head front (z -17): ink box x -3..2, y 11..13, tongue blush x -2..1, y 11..12; cheeks blush 2x2 at x +-6, y 13.
- EYE STALKS: two mint stalks 2x2, x = -5 and 4, from head top y 19 to 25 at z -11; EYES: cream spheres radius 4.5 centred (-5/4, 29.5, -11) (y 25..34); pupil ink 4x5 on the front face with a lime 2x2 iris low and a white glint high.
- SHELL: a disc with its axis along x, centre (y 17.5, z 5.5), radius 13.5, thickness x -6..5. Face plate radius <= 9.2 at x 4..5 (teal with a lime spiral arm, pitch 3.2, lime core r<=1.8, teal_light ring r 8.4..9.2); steel ring r 9.2..11.5 (x 3..4) with three raised steel_light arc plates carrying lime strips; outer ring r 11.5..13.5 (x 0..3) steel_dark/steel in radial segments; rim band r 13.5..14.5 x -1..2 steel_light with lime dashes. Four bolts (3x3 steel_light with steel_dark pad) on the ring at r 10.3.
- BEACON: cap disc radius 5 at y 31..32 steel_light with teal ring row, upper disc radius 3.5 y 33, stalk 1x1 mint_dark y 34..35, lime_light cube 3x3x2 at y 36..37, centre (-0.5, ., 5.5).
