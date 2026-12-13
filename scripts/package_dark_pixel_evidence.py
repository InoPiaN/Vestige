"""Package Godot-rendered PNG sequences as GIFs; never synthesizes character art."""
from pathlib import Path
import hashlib
import json
import argparse
from PIL import Image

root = Path(__file__).resolve().parents[1]
parser = argparse.ArgumentParser()
parser.add_argument('--output', type=Path)
args = parser.parse_args()
out = args.output.resolve() if args.output else root / 'artifacts/qa/dark-pixel-character'
rendered = out / 'rendered'
for name in ['walk', 'melee', 'ranged', 'dodge', 'death', 'world-walk',
             'world-dodge', 'world-iron_sword', 'world-shortbow']:
    paths = sorted((rendered / 'motion').glob(name + '-*.png'))
    assert paths, name
    frames = [Image.open(p).convert('RGB') for p in paths]
    if not name.startswith('world-'):
        frames = [im.crop((0, 200, 1280, 380)) for im in frames]
    frames[0].save(rendered / (name + '.gif'), save_all=True,
                   append_images=frames[1:], duration=50, loop=0, disposal=2)
    print(name, len(frames), 'Godot frames at 20 fps')

audit = []
for path in sorted((root / 'desktop/art/dark_pixel/animation').glob('*.png')):
    image = Image.open(path).convert('RGBA')
    alpha = image.getchannel('A')
    width, height = (32, 52) if path.name == 'npc_walk.png' else (72, 72)
    edge = []
    for y in range(0, image.height, height):
        for x in range(0, image.width, width):
            box = alpha.crop((x, y, x+width, y+height)).getbbox()
            if box and (box[0] == 0 or box[1] == 0 or box[2] == width or box[3] == height):
                edge.append([x//width, y//height])
    audit.append({'file': path.name, 'size': image.size,
                  'alpha_values': [i for i, n in enumerate(alpha.histogram()) if n],
                  'cell_edge_contacts': edge,
                  'sha256': hashlib.sha256(path.read_bytes()).hexdigest()})
(out / 'png-audit.json').write_text(json.dumps(audit, indent=2))
provenance = []
for path in sorted(rendered.glob('*')):
    if path.is_file():
        provenance.append({'file': str(path.relative_to(out)),
                           'sha256': hashlib.sha256(path.read_bytes()).hexdigest()})
(out / 'rendered-sha256.json').write_text(json.dumps(provenance, indent=2))
