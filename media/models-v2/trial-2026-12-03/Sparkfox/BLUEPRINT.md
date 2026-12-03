# Sparkfox (Vixa) blueprint, Rare, 52 cells tall (ears), glow to 53

Frame: integer cells of 0.0625 studs. x = creature's right, y up (feet y=0), z toward its back; faces -z. Symmetric parts build x>=0 then mirror_x (x and -1-x). Hero (bench) shows it facing image-left, camera on its left.

- BODY (shell 2): ellipsoid centre (-0.5,23,-1) radii (6,7,12), orange; top rows orange_light, chest z<-8 cream, belly cream; back stripe rows orange_dark.
- NECK: ellipsoid (-0.5,31,-11) r (4.5,6,4.5) orange.
- HEAD (solid): ellipsoid (-0.5,37,-14) r (7,5.5,6); muzzle cream box x -3..2 y 33..36 z -22..-18; nose ink x -1..0 y 35..36 z -22; smirk ink line y 33.
- EYES: cyan almond x 2..4 y 36..37 z -20..-19 (+mirror), ink lid row y 38 slanting up outward, ink pupil, lash flick out to x 6.
- EARS: tall triangles base x 2..8 y 40, tip y 52 x 7; orange body z -15..-12; front layer z -16: yellow rim, cyan inner, cream fluff base.
- CHEEK TUFTS: cream spikes x 7..10 y 30..35 z -16..-9; yellow spikes by eyes.
- FOREHEAD GEM: yellow diamond r3 with cyan centre at (-0.5,41,-19).
- CHEST RUFF: cream ellipsoid (-0.5,27,-14) r (6,4,4) with yellow collar V; cyan gem diamond on chest (-0.5,26,-18).
- SHOULDER PLATES: swept yellow plate with cyan inset on each side x 5..7, z -8..4, y 26..35.
- HIP GEMS: cream/white diamond with cyan centre x 7, y 20, z 6.
- LEGS (4): front x 2..4 z -10..-8 y 2..18; hind thigh ellipsoid (4,17,7) r (3,6,5), shin to z 8; paws white y 0..2, toes forward 3 cells; yellow cuffs y 5..7 with cyan gem; white fluff above.
- TAIL: orange tube thick 3 from (-1,24,10) to (-1,35,20); gold ferrule cylinder (0,36,19) r 3.6 h 4 with cyan band; cream brush ellipsoid (0,45,19) r (6.5,7,6.5), white tip rows, scalloped cream_shade fringe; cyan glow swirl y 50..53 curling to the front.
