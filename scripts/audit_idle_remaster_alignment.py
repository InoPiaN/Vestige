"""Pixel-level grip and alpha audit for ART-CHAR-002-01 (Pillow required)."""
from pathlib import Path
from PIL import Image
import hashlib
import json
import math

root=Path(__file__).resolve().parents[1]
art=root/'desktop/art/dark_pixel/animation'
candidate=art/'idle_remaster'
out=root/'artifacts/qa/art-char-002-01'
out.mkdir(parents=True,exist_ok=True)
audit=json.loads((candidate/'audit.json').read_text())
rows=[]
for slot in audit['slots']:
    col=['down','left','up','right'].index(slot['direction'])
    frame=slot['frame']
    rect=(col*72,frame*72,col*72+72,frame*72+72)
    skin=Image.open(candidate/'skin.png').convert('RGBA').crop(rect)
    grip=slot['weapon_grip']
    def closest(image,predicate):
        return min(math.hypot(x-grip[0],y-grip[1]) for y in range(72) for x in range(72)
                   if predicate(image.getpixel((x,y))))
    skin_distance=closest(skin,lambda p:p[3]>0)
    for weapon,color in [('sword',(118,87,61,255)),('bow',(100,80,59,255))]:
        image=Image.open(art/(weapon+'.png')).convert('RGBA').crop(rect)
        distance=closest(image,lambda p:p==color)
        rows.append({'direction':slot['direction'],'frame':frame,'weapon':weapon,
                     'grip_source':grip,'hand_alpha_distance':skin_distance,
                     'handle_pixel_distance':round(distance,4),
                     'status':'PASS' if skin_distance<=1 and distance<=1 else 'FAIL'})
layers=[]
for path in sorted(candidate.glob('*.png')):
    image=Image.open(path).convert('RGBA');alpha=image.getchannel('A')
    cells=[]
    for y in range(4):
        for x in range(4):
            box=alpha.crop((x*72,y*72,x*72+72,y*72+72)).getbbox()
            cells.append(bool(box and min(box[0],box[1],72-box[2],72-box[3])>=2))
    layers.append({'file':path.name,'size':image.size,'binary_alpha':all(n==0 or i in [0,255] for i,n in enumerate(alpha.histogram())),
                   'sixteen_nonempty_padded_cells':all(cells),'sha256':hashlib.sha256(path.read_bytes()).hexdigest()})
result={'grips':rows,'layers':layers,'note':'Source pixel alignment, independent of rendering; actual composition captured by Godot.'}
(out/'alignment-audit.json').write_text(json.dumps(result,indent=2))
print('Grip checks:',len(rows),'FAIL:',sum(x['status']=='FAIL' for x in rows))
print('Layer checks:',len(layers))
raise SystemExit(any(x['status']=='FAIL' for x in rows) or any(not x['binary_alpha'] or not x['sixteen_nonempty_padded_cells'] or x['size']!=(288,288) for x in layers))
