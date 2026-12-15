"""Measure lossless Godot captures, then encode GIFs for review (Pillow)."""
import csv
import json
import math
from pathlib import Path

from PIL import Image, ImageChops

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "artifacts/qa/art-char-002-02b"
RENDER = OUT / "rendered"
MOTION = RENDER / "motion"
PREVIOUS = OUT.parent / "art-char-002-02/rendered/motion"
DIRS = ("down", "left", "up", "right")
AUDIT = ROOT / "desktop/art/dark_pixel/animation/walk_refinement/audit.json"
SLOTS = {(s["direction"], s["frame"], s["subframe"]): s for s in json.loads(AUDIT.read_text())["subslots"]}


def rgb(path):
    with Image.open(path) as image:
        return image.convert("RGB")


def cell(image, x, y):
    return image.crop((x-36, y-41, x+36, y+31))


def changed(a, b):
    diff = ImageChops.difference(a, b)
    return sum(n for n, color in diff.getcolors(5184) if color != (0, 0, 0))


def transitions():
    frames = [rgb(MOTION / f"transition-{i:02}.png") for i in range(60)]
    measurements = {}
    for d, name in enumerate(DIRS):
        x = 170 + d*290
        before = [cell(frames[i], x, 280) for i in (19, 20, 39, 40)]
        after = [cell(frames[i], x, 500) for i in (19, 20, 39, 40)]
        assert not changed(before[0], after[0]) and not changed(before[3], after[3])
        baseline = changed(*before[:2])
        assert baseline == (366, 510, 371, 510)[d], (name, baseline)
        assert changed(*before[2:]) == (304,468,332,472)[d]
        measurements[name] = dict(previous=baseline, candidate=changed(*after[:2]),
                                  stop_previous=changed(*before[2:]), stop_candidate=changed(*after[2:]))
    gif("idle-walk-idle", [im.crop((50, 174, 1160, 560)) for im in frames], 20)
    return measurements


def gif(name, frames, fps):
    times = [round(100*i/fps)*10 for i in range(len(frames)+1)]
    frames[0].save(OUT / (name+".gif"), save_all=True, append_images=frames[1:],
                   duration=[b-a for a, b in zip(times, times[1:])], loop=0, optimize=False)


def equipment():
    bare = {}
    comparison = rgb(RENDER / "walk-comparison.png")
    for d, name in enumerate(DIRS):
        for subframe in range(4):
            sheet = rgb(RENDER / f"gear-walk-{name}-{subframe}.png")
            for f in range(8):
                x = 80 + 156*f
                rows = [cell(sheet, x, 96+116*i) for i in range(8)]
                bare[name, f, subframe] = rows[0]
                slot = SLOTS[name, f, subframe]
                grip = tuple(slot["grip"])
                assert rows[1].getpixel(grip) == (118, 87, 61), (name, f, "sword")
                assert rows[2].getpixel(grip) == (100, 80, 59), (name, f, "bow")
                if subframe==0: assert changed(rows[1], cell(comparison, x, 96+116*(2*d+1))) == 0
                assert all(changed(rows[i], rows[j]) for i, j in [(0,1),(0,2),(1,4),(4,5),(5,7),(6,7)])
                sx, sy = slot["effect_socket"]
                t = f//2
                # Godot snaps the sparkle top left to the nearest whole world pixel.
                u = 2*((sx+1)//2 + t%3-1)
                v = 2*((sy-41+1)//2 - t%4) + 41
                assert all(rows[3].getpixel((u+i,v+j)) == (180,228,235)
                           for i in range(2) for j in range(2)), (name, f, "spark", u, v)
            assert len({bare[name, f, subframe].tobytes() for f in range(8)}) == 8
    return bare


def locate(screen, template, point, actor):
    # Search actual village RGB for the sole pattern. The audit identifies which
    # foot to inspect on the isolated sheet, never supplies a screen coordinate.
    x, y = point
    strip = template.crop((x-3, y-2, x+4, y+1))
    ax, ay = actor
    hits = []
    pixels = screen.load()
    first = strip.getpixel((0, 0))
    for j in range(ay-2, ay+24):
        for i in range(ax-24, ax+24):
            if pixels[i, j] == first and screen.crop((i, j, i+7, j+3)).tobytes() == strip.tobytes():
                hits.append((i+3, j+2))
    assert len(hits) == 1, (actor, point, hits)
    return hits[0]


def contacts(bare):
    trace = json.loads((RENDER / "ground.json").read_text())
    assert len(trace) == 260
    samples = {(r["direction"], r["tick"]): r for r in trace}
    results = {}
    with (OUT / "contacts.csv").open("w", newline="") as stream:
        writer = csv.writer(stream, lineterminator="\n")
        writer.writerow(["direction","stride","foot","tick","frame","subframe","actor_x_world","actor_y_world",
                         "sole_x_screen","sole_y_screen","net_world","step_world","path_world"])
        for name in DIRS:
            totals = []
            # One fixed viewport crop per half stride, no tracking camera.
            # Columns are 4 ticks apart. The same background exposes slipping.
            sheet = Image.new("RGB", (5*112, 4*112))
            for stride in range(4):
                foot = stride % 2
                path = 0
                for offset in range(17):
                    tick = stride*16 + offset
                    r = samples[name, tick]
                    f = r["frame"]
                    assert f == tick//4 % 8
                    subframe = r["subframe"]
                    assert subframe == tick%4
                    slot = SLOTS[name, f, subframe]
                    assert slot["feet"][foot]["planted"]
                    actor = (round(r["x"]*32), round(r["y"]*32))
                    screen = rgb(MOTION / f"ground-{name}-{tick:03}.png")
                    assert screen.size == (960, 640)
                    pos = locate(screen, bare[name, f, subframe], slot["feet"][foot]["point"], actor)
                    if not offset:
                        start = prev = pos
                        cx, cy = actor
                        box = (cx-56, cy-64, cx+56, cy+48)
                    if offset % 4 == 0:
                        sheet.paste(screen.crop(box), (offset//4*112, stride*112))
                    step = math.dist(pos, prev)/2
                    net = math.dist(pos, start)/2
                    path += step
                    writer.writerow([name,stride,foot,tick,f,subframe,round(r["x"]*16,4),round(r["y"]*16,4),
                                     *pos,net,step,path])
                    prev = pos
                totals.append(dict(net=net, path=path))
            results[name] = totals
            sheet.save(OUT / f"support-{name}.png")
    return results


if __name__ == "__main__":
    stats = {"idle2_walk0": transitions(), "support": contacts(equipment())}
    (OUT / "measurements.json").write_text(json.dumps(stats, indent=2)+"\n")
    print(stats)
    gif("walk-comparison", [rgb(MOTION / f"transition-{i:02}.png").crop((50,174,1160,560))
                            for i in range(20, 40)], 20)
    gif("village", [rgb(MOTION / f"world-walk-{i:02}.png") for i in range(20)], 20)
    gif("turn", [rgb(MOTION / f"turn-{i:02}.png").crop((325,225,575,445)) for i in range(80)], 32)
