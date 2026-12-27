# Example: a gift box in two groups (own colours + a part the game may colour). Run:
#   blender --background --factory-startup --python example_gift.py -- OUT.json PICTURE.jpg
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from meshkit import *
out, picture = sys.argv[sys.argv.index("--") + 1:][:2]
main, tint = Kit("Gift_Main"), Kit("Gift_Tint")
GOLD, DARK = rgb(255, 205, 70), rgb(214, 150, 30)
tint.box((4, 3.2, 4), T(0, 1.6, 0), rgb(255, 255, 255), bevel=0.25, seg=3)            # white: gets its colour in the game
tint.box((4.4, 0.9, 4.4), T(0, 3.5, 0), rgb(255, 255, 255), bevel=0.2, seg=3)
for turn in (0, 90):
    main.box((0.8, 3.3, 4.12), T(0, 1.62, 0) @ R(0, turn, 0), GOLD, bevel=0.06, seg=2)
    main.box((0.8, 0.98, 4.52), T(0, 3.5, 0) @ R(0, turn, 0), GOLD, bevel=0.06, seg=2)
for side in (-1, 1):                                                                    # the bow: two loops of a round tube
    loop = [(side * (0.15 + 1.25 * math.sin(a) ** 0.8), 4.05 + 0.75 * math.sin(2 * a) * 0.6 + 0.55 * math.sin(a), 0) for a in np.linspace(0.02, math.pi - 0.02, 16)]
    main.tube(loop, 0.2, I if "I" in globals() else Matrix.Identity(4), GOLD, n=10)
main.ball(0.8, T(0, 4.2, 0), DARK, u=16, v=10)
bake(rays=24, low=0.55)                       # soft shadows into the colours
print("INSIDE OUT", inside_out())             # must be empty: Roblox does not draw faces from behind
export(out)
scene(); render(picture, eye=(7, 7, -10), look=(0, 2.2, 0), fov=40, size=(900, 700), samples=24)
