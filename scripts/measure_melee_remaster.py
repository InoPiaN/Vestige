"""ART-CHAR-002-03. Audit lossless Godot frames before packaging review GIFs."""
import csv
import json
import math
from pathlib import Path
from statistics import mean

from PIL import Image, ImageChops

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "artifacts/qa/art-char-002-03"
RENDER = OUT / "rendered"
MOTION = RENDER / "motion"
ART = ROOT / "desktop/art/dark_pixel/animation/melee_remaster"
DIRS = ("down", "left", "up", "right")
ORDER = [2, 3, 4, 5, 6, 7, 7, 7]


def rgb(path):
    with Image.open(path) as image:
        return image.convert("RGB")


def cell(image, x, y):
    return image.crop((x-36, y-41, x+36, y+31))


def changed(a, b):
    return sum(n for n, c in ImageChops.difference(a, b).getcolors(5184) if c != (0, 0, 0))


def csv_file(name, rows):
    with (OUT / name).open("w", newline="") as stream:
        writer = csv.DictWriter(stream, fieldnames=rows[0].keys(), lineterminator="\n")
        writer.writeheader()
        writer.writerows(rows)


def gif(name, frames, fps):
    times = [round(100*i/fps)*10 for i in range(len(frames)+1)]
    frames[0].save(OUT / (name+".gif"), save_all=True, append_images=frames[1:],
                   duration=[b-a for a, b in zip(times, times[1:])], loop=0, optimize=False)


def transitions():
    # Also compare with archived pixels, independent of the live 02B fixture.
    archive = OUT.parent / "art-char-002-02b/rendered"
    for path in [*RENDER.glob("frames-*.png"), *RENDER.glob("equipment-*.png")]:
        if path.stem != "frames-melee":
            assert not ImageChops.difference(rgb(path), rgb(archive / path.name)).getbbox(), path
    comparison = rgb(RENDER / "melee-comparison.png")
    idle = rgb(RENDER / "reference-idle-0.png")
    walk = [rgb(RENDER / f"reference-walk-{s}.png") for s in range(4)]
    rows, summary = [], {}
    for d, name in enumerate(DIRS):
        for state, count in (("idle", 4), ("walk", 32)):
            group = []
            for phase in range(count):
                f, sub = divmod(phase, 4) if state == "walk" else (phase, 0)
                ref = cell(walk[sub] if state == "walk" else idle, 80+156*f, 140+200*d)
                row = dict(direction=name, state=state, phase=phase, frame=f, subframe=sub)
                for i, renderer in enumerate(("old", "new")):
                    for action, slot in (("enter", 2), ("return", 7)):
                        pose = cell(comparison, 80+156*slot, 96+116*(2*d+i))
                        row[renderer+"_"+action] = changed(ref, pose)
                if state == "idle" and phase == 0:
                    assert row["new_return"] == 0, row
                rows.append(row)
                group.append(row)
            summary[name+"_"+state] = {key: round(mean(r[key] for r in group), 2)
                                        for key in ("old_enter","new_enter","old_return","new_return")}
    csv_file("transitions.csv", rows)
    return summary


def check_equipment():
    slots = json.loads((ART / "audit.json").read_text())["slots"]
    assert len(slots) == 32
    layers = {p.stem: Image.open(p).convert("RGBA") for p in ART.glob("*.png")}
    report = []
    for d, name in enumerate(DIRS):
        gear = rgb(RENDER / f"gear-melee-{name}.png")
        variants = rgb(RENDER / f"variants-{name}.png")
        for f in range(8):
            s = slots[4*f+d]
            assert (s["direction"], s["frame"]) == (name, f)
            outfit = [cell(gear, 80+156*f, 96+116*r) for r in range(8)]
            variant = [cell(variants, 80+156*f, 96+116*r) for r in range(8)]
            empty, normal, enhanced = outfit[:3]
            assert not changed(normal, variant[0]) and not changed(enhanced, variant[3])
            assert len({im.tobytes() for im in variant[:4]}) == 4
            assert all(changed(normal, im) for im in variant[4:])
            cx, cy = (72*n for n in s["cell"])
            masks = {k: im.crop((cx, cy, cx+72, cy+72)) for k, im in layers.items()}
            for a, b, key in [(1, 3, "leather"), (1, 4, "iron"), (4, 7, "cloak"), (7, 5, "hood")]:
                diff = ImageChops.difference(outfit[a], outfit[b])
                assert diff.getbbox(), (name, f, key)
                diff.paste((0, 0, 0), mask=masks[key].getchannel("A"))
                assert not diff.getbbox(), (name, f, key, "outside layer")
            # The empty hand must not contain either the sword or its arc.
            expected = empty.copy()
            for key in ("sword", "effect"):
                layer = masks[key]
                expected.paste(layer.convert("RGB"), mask=layer.getchannel("A"))
            assert not changed(normal, expected), (name, f, "weapon composite")
            grip, tip = tuple(s["grip"]), tuple(s["sword_tip"])
            assert grip == tuple(s["right_hand"]) and masks["skin"].getpixel(grip)[3] == 255
            assert normal.getpixel(grip) == (118, 87, 61) != empty.getpixel(grip)
            assert normal.getpixel(tip) == masks["sword"].getpixel(tip)[:3] != empty.getpixel(tip)
            assert masks["sword"].getpixel(tip)[3] == 255
            assert bool(masks["effect"].getbbox()) == (2 <= f <= 4)
            # The sparkle follows a clock-dependent path, snapped in world pixels.
            sx, sy = s["effect_socket"]
            t = f//2
            u = 2*math.floor(sx/2 + t%3 - 1 + 0.5)
            v = 41 + 2*math.floor((sy-41)/2 - t%4 + 0.5)
            for i, im in enumerate(variant[:4] + [outfit[6]]):
                actual = {(x, y) for y in range(72) for x in range(72)
                          if im.getpixel((x, y)) == (180, 228, 235)}
                target = {(u+a, v+b) for a in range(2) for b in range(2)} if i >= 3 else set()
                assert actual == target, (name, f, i, actual, target)
            report.append(dict(direction=name, frame=f, preview=f<2, grip=grip, tip=tip,
                               socket=(sx,sy), sparkle=(u,v), grip_error_px=0, tip_error_px=0,
                               spark_error_px=0, spark_offset_px=round(math.dist((sx,sy),(u,v)),3)))
    csv_file("equipment.csv", report)
    return max(row["spark_offset_px"] for row in report)


def village_contacts():
    trace = json.loads((RENDER / "contacts.json").read_text())
    by_key = {(r["weapon"],r["direction"],r["sample"]):r for r in trace}
    assert len(trace) == len(by_key) == 108
    rows = []
    arc_colors = {(196,198,181), (108,119,118)}
    effect = Image.open(ART / "effect.png").convert("RGBA")
    timelines = {w: Image.new("RGB", (1600, 640)) for w in ("iron_sword", "none", "shortbow")}
    for d, name in enumerate(DIRS):
        gear = rgb(RENDER / f"gear-melee-{name}.png")
        for weapon in ("iron_sword", "none", "shortbow"):
            seq = [by_key[weapon,name,i] for i in range(9)]
            first = seq[0]
            assert first["elapsed_ms"] == 0 and first["hp_before"] > first["hp"]
            assert all(r["hp"] == first["hp"] for r in seq)
            if weapon == "shortbow":
                assert first["frame"] == 5 and first["shot_time"] == 0.2
            else:
                assert [r["frame"] for r in seq[:8]] == ORDER and seq[-1]["state"] == "idle"
            x,y = (round(n*32) for n in first["origin"])
            # Fixed camera. Preserve every sample losslessly, including pre-command.
            crop = (720, 232, 880, 392)
            pre = rgb(MOTION / f"{weapon}-{name}-before.png")
            timelines[weapon].paste(pre.crop(crop), (0, d*160))
            for i, r in enumerate(seq):
                screen = rgb(RENDER / r["image"])
                timelines[weapon].paste(screen.crop(crop), ((i+1)*160, d*160))
                actual = cell(screen, x, y)
                if weapon == "shortbow":
                    visible = any(c == (223,201,153) for n,c in actual.getcolors(5184))
                    assert visible == (r["shot_time"] > 0), (name, i, "projectile")
                elif i < 8:
                    ref = cell(gear, 80+156*ORDER[i], 212 if weapon=="iron_sword" else 96)
                    bg = ref.getpixel((0,0))
                    assert all(actual.getpixel((u,v)) == ref.getpixel((u,v))
                               for u in range(72) for v in range(72) if ref.getpixel((u,v)) != bg), (name, weapon, i)
            frame = cell(rgb(RENDER / first["image"]), x, y)
            arc = sum(n for n,c in frame.getcolors(5184) if c in arc_colors)
            projectile = sum(n for n,c in frame.getcolors(5184) if c == (223,201,153))
            if weapon == "iron_sword":
                mask = effect.crop((72*d, 22*72, 72*d+72, 23*72))
                assert arc > 0 and arc == mask.getchannel("A").histogram()[255]
                for j in range(72):
                    for i in range(72):
                        pixel = mask.getpixel((i,j))
                        if pixel[3]:
                            assert frame.getpixel((i,j)) == pixel[:3]
            else:
                assert arc == 0
            assert (projectile > 0) == (weapon == "shortbow")
            if weapon == "none":
                assert (118,87,61) not in {c for n,c in frame.getcolors(5184)}
            rows.append(dict(direction=name, weapon=weapon, before=first["hp_before"], after=first["hp"],
                             first_frame=first["frame"], arc_pixels=arc, projectile_pixels=projectile,
                             simulation_delay_ms=first["elapsed_ms"], image=first["image"]))
    csv_file("contact-summary.csv", rows)
    for weapon, sheet in timelines.items():
        sheet.save(OUT / f"timeline-{weapon}.png")
    return len(rows)


def movies():
    for mode in ("idle", "walk", "resume"):
        frames = [rgb(MOTION / f"{mode}-melee-{i:02}.png").crop((50,174,1160,560)) for i in range(30)]
        gif(mode+"-melee", frames, 40)
        if mode == "idle":
            gif("attack-only", frames[5:25], 40)
    for weapon in ("iron_sword","none","shortbow"):
        frames = []
        for i in range(8):
            tile = Image.new("RGB", (320,320))
            for d, name in enumerate(DIRS):
                screen = rgb(MOTION / f"{weapon}-{name}-{i:02}.png")
                tile.paste(screen.crop((720,232,880,392)), (160*(d%2),160*(d//2)))
            frames.append(tile.resize((960,960),Image.Resampling.NEAREST))
        gif("village-"+weapon, frames, 16)


if __name__ == "__main__":
    summary = dict(mean_changed_pixels=transitions(), max_spark_offset_px=check_equipment(),
                   village_attacks=village_contacts())
    movies()
    (OUT / "measurements.json").write_text(json.dumps(summary, indent=2)+"\n")
    print(json.dumps(summary))
