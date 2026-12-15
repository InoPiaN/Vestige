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
    archived = [rgb(PREVIOUS / f"transition-{i:02}.png") for i in (19, 20, 39, 40)]
    measurements = {}
    for d, name in enumerate(DIRS):
        x = 170 + d*290
        before = [cell(frames[i], x, 280) for i in (19, 20, 39, 40)]
        after = [cell(frames[i], x, 500) for i in (19, 20, 39, 40)]
        for i, image in enumerate(archived):
            assert changed(before[i], cell(image, x, 500)) == 0, (name, i, "002-02 reference drift")
        assert not changed(before[0], after[0]) and not changed(before[3], after[3])
        baseline = changed(*before[:2])
        assert baseline == (366, 510, 371, 510)[d], (name, baseline)
        assert changed(*before[2:]) == (304,468,332,472)[d]
        measurements[name] = dict(previous=baseline, candidate=changed(*after[:2]),
                                  stop_previous=changed(*before[2:]), stop_candidate=changed(*after[2:]))
        for label, pair in (("stop_bands_previous", before[2:]), ("stop_bands_candidate", after[2:])):
            measurements[name][label] = [
                changed(*(im.crop((0, y0, 72, y1)) for im in pair))
                for y0, y1 in ((0, 17), (17, 41), (41, 72))
            ]
    gif("idle-walk-idle", [im.crop((50, 174, 1160, 560)) for im in frames], 20)
    return measurements


def gif(name, frames, fps):
    times = [round(100*i/fps)*10 for i in range(len(frames)+1)]
    frames[0].save(OUT / (name+".gif"), save_all=True, append_images=frames[1:],
                   duration=[b-a for a, b in zip(times, times[1:])], loop=0, optimize=False)


def equipment():
    bare = {}
    comparison = rgb(RENDER / "walk-comparison.png")
    overlays = [(0, 1, "sword"), (0, 2, "bow"), (1, 4, "leather"),
                (1, 5, "iron"), (5, 7, "cloak"), (7, 6, "hood")]
    masks = {}
    for _, _, key in overlays:
        with Image.open(AUDIT.parent / (key + ".png")) as layer:
            masks[key] = layer.getchannel("A")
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
                assert changed(rows[4], rows[5]), (name, f, subframe, "armor")
                # An equipment toggle must be visible and stay inside its own
                # source silhouette, even when other gear occludes part of it.
                cx, cy = (72*n for n in slot["cell"])
                for a, b, key in overlays:
                    diff = ImageChops.difference(rows[a], rows[b])
                    assert diff.getbbox(), (name, f, subframe, key, "invisible")
                    diff.paste((0, 0, 0), mask=masks[key].crop((cx, cy, cx+72, cy+72)))
                    assert diff.getbbox() is None, (name, f, subframe, key, "outside mask")
                sx, sy = slot["effect_socket"]
                t = f//2
                # Godot snaps the sparkle top left to the nearest whole world pixel.
                u = 2*((sx+1)//2 + t%3-1)
                v = 2*((sy-41+1)//2 - t%4) + 41
                assert all(rows[3].getpixel((u+i,v+j)) == (180,228,235)
                           for i in range(2) for j in range(2)), (name, f, "spark", u, v)
            assert len({bare[name, f, subframe].tobytes() for f in range(8)}) == 8
        assert len({bare[name, i//4, i%4].tobytes() for i in range(32)}) == 32, name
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
    reference = json.loads((PREVIOUS.parent / "ground.json").read_text())
    assert len(trace) == len(reference) == 260
    for actual, old in zip(trace, reference):
        assert all(actual[k] == old[k] for k in old), (actual, old)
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
                    try:
                        pos = locate(screen, bare[name, f, subframe], slot["feet"][foot]["point"], actor)
                    except AssertionError as error:
                        raise AssertionError((name, tick, f, subframe, foot, error.args)) from error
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


def preserved_sheets():
    states = ("idle", "run", "melee", "ranged", "guard", "dodge", "hit", "death")
    for state in states:
        filename = f"frames-{state}.png"
        old, new = rgb(PREVIOUS.parent / filename), rgb(RENDER / filename)
        assert old.size == new.size and ImageChops.difference(old, new).getbbox() is None, state
    return states


def slow_cycle():
    # All 32 successive 1/64 s poses. Keep the village background stationary.
    samples = json.loads((RENDER / "ground.json").read_text())
    frames = []
    for tick in range(32):
        frame = Image.new("RGB", (288, 288))
        for index, name in enumerate(DIRS):
            mid = samples[index*65 + 16]
            assert mid["direction"] == name and mid["tick"] == 16
            x, y = round(mid["x"]*32), round(mid["y"]*32)-8
            screen = rgb(MOTION / f"ground-{name}-{tick:03}.png")
            frame.paste(screen.crop((x-72, y-72, x+72, y+72)), (index%2*144, index//2*144))
        frames.append(frame.resize((864, 864), Image.Resampling.NEAREST))
    gif("ground-cycle-4x-slow", frames, 16)


if __name__ == "__main__":
    stats = {"idle2_walk0": transitions(), "support": contacts(equipment()),
             "unchanged_rgb": preserved_sheets()}
    stats["targets"] = {}
    for name, intervals in stats["support"].items():
        net, path = (3, 10) if name in ("left", "right") else (5, 8)
        stats["targets"][name] = all(s["net"] <= net and s["path"] <= path for s in intervals)
    (OUT / "measurements.json").write_text(json.dumps(stats, indent=2)+"\n")
    print(stats)
    gif("walk-comparison", [rgb(MOTION / f"transition-{i:02}.png").crop((50,174,1160,560))
                            for i in range(20, 40)], 20)
    gif("village", [rgb(MOTION / f"world-walk-{i:02}.png") for i in range(20)], 20)
    gif("turn", [rgb(MOTION / f"turn-{i:02}.png").crop((325,225,575,445)) for i in range(80)], 32)
    slow_cycle()
    if not all(stats["targets"].values()):
        raise SystemExit("Support motion exceeds the 002-02B limits")
