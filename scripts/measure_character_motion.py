"""Measure existing pixel sockets/support bounds; requires Pillow, generates no artwork."""
import argparse
import hashlib
import json
from pathlib import Path
from PIL import Image

parser = argparse.ArgumentParser()
parser.add_argument('--write-sockets', action='store_true')
args = parser.parse_args()
root = Path(__file__).resolve().parents[1]
art = root / 'desktop/art/dark_pixel/animation'
image = Image.open(art / 'sword.png').convert('RGBA')
points = []
for row in range(56):
    for col in range(4):
        tile = image.crop((col*72,row*72,col*72+72,row*72+72))
        pixels = [(x,y) for y in range(72) for x in range(72)
                  if tile.getpixel((x,y)) == (210,215,203,255)]
        assert pixels, (row,col)
        points.append([round(sum(p[i] for p in pixels)/len(pixels),3) for i in range(2)])
if args.write_sockets:
    (art / 'weapon_sockets.gd').write_text('extends RefCounted\n# Derived from the existing sword highlight pixels, row-major 56 x 4.\n# Rebuild/review with replacement art; source-cell coordinates, not world positions.\nconst SWORD: Array = '+json.dumps(points)+'\n')
base = Image.open(art / 'base.png').convert('RGBA')
feet = {}
for col, direction in enumerate(['down','left','up','right']):
    samples = []
    for row in range(20):
        alpha = base.crop((col*72,row*72,col*72+72,row*72+72)).getchannel('A')
        box = alpha.getbbox()
        bottom = box[3]-1
        support = [x for x in range(72) if alpha.getpixel((x,bottom))]
        samples.append({'row':row,'lowest_base_pixel_y':bottom,
                        'support_x_interval':[min(support),max(support)],
                        'world_y_relative_to_anchor':(bottom-41)/2})
    feet[direction] = samples
out = root / 'artifacts/qa/character-qa-002'
out.mkdir(parents=True,exist_ok=True)
(out / 'measurements.json').write_text(json.dumps({
    'source_sword_sha256':hashlib.sha256((art/'sword.png').read_bytes()).hexdigest(),
    'sockets':len(points),'support_note':'Lowest base pixel silhouette, not a planted-foot contact label.',
    'support_pixels':feet,
    'switch_at_055s':{'distance':1.76,'steps':4.4,'old_walk_frame':0,'old_run_frame':3,
                     'new_walk_frame':0,'new_optional_run_frame':0},
    'walk':{'speed_world_units_s':3.2,'speed_world_pixels_s':51.2,'cycle_hz':2,
            'travel_per_half_cycle_pixels':12.8,'side_foot_excursion_pixels_approx':4,
            'remaining_slide_per_half_cycle_pixels_approx':8.8,
            'pixel_lock_alternative_cycle_hz':6.4},
    'timing_ms':{'old_melee_effect':125,'new_melee_effect':0,
                 'old_bow_arrow_removed':437.5,'new_bow_arrow_removed':0,
                 'authoritative_projectile_duration':200},
},indent=2))
print('224 sockets; 80 support silhouettes measured; analytic timing/stride estimates written')
