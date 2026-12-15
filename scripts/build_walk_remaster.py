#!/usr/bin/env python3
"""ART-CHAR-002-02. Build walk layers from the approved provisional idle drawing model.
No external source. Pillow only. Source rows 4..11 match Motion.region without remapping.
"""
from pathlib import Path
from PIL import Image, ImageDraw, ImageChops, ImageFont
import argparse, json, math, hashlib
from build_idle_remaster import draw_idle, DIRS, LAYERS as BODY_LAYERS

ROOT=Path(__file__).resolve().parents[1]
LAYERS=BODY_LAYERS+['sword','bow']
# 3.2 world px per frame (16 px per tile, 5 frame slots per tile).
# Each support half cycle is 12.8 world px. Keep leg extension anatomical;
# source half-cycle travel 20 side / 12 longitudinal => residual 2.8/6.8 world px.
BOB_FRAME=[2,0,0,1,2,0,0,1]

def gait_for(direction,f):
    side=direction in ('left','right'); back=direction=='up'; mirror=direction=='left'
    i0=f//4; q=f%4
    # Foot planted at start; movement opposite actor in screen space until next contact.
    stance=[10,4,-2,-8] if side else [6,3,0,-3]
    swing=[-10,-6,2,7] if side else [-6,-3,0,4]
    lift=[0,3,5,3] if side else [0,2,3,2]
    legs=[]; feet=[]
    for i,cx in enumerate([33,39] if side else [31,41]):
        planted=i==i0 or q==0
        active=i==i0
        move=(stance if active else swing)[q]
        raised=0 if active else lift[q]
        if side:
            dx,dy,knee=move,-raised,0 if active else [0,2,3,2][q]
        else:
            dx,dy,knee=0,(-move if back else move)-raised,0
        legs.append((dx,dy,knee))
        xx=cx+dx; yy=54+dy
        feet.append({'point':[71-xx if mirror else xx,yy], 'planted':planted, 'primary_support':active,'lift_source_px':raised})
    # Controlled opposite arm swing. Near weapon arm moves less than free arm.
    swing_phase=[-1,-1,0,1,1,1,0,-1][f]
    if side: arms=[(-4*swing_phase,-abs(swing_phase)),(2*swing_phase,-abs(swing_phase))]
    else: arms=[(0,-3*swing_phase),(0,swing_phase)]
    return {'legs':legs,'arms':arms},feet

def weapons(direction,grip):
    side=direction in ('left','right'); back=direction=='up'; mirror=direction=='left'
    hx,hy=(71-grip[0] if mirror else grip[0]),grip[1]
    def pt(x,y): return (round(71-x if mirror else x),round(y))
    def line(draw,pts,c,w=1):draw.line([pt(*p) for p in pts],fill=c,width=w)
    def poly(draw,pts,c):draw.polygon([pt(*p) for p in pts],fill=c)
    sword=Image.new('RGBA',(72,72)); d=ImageDraw.Draw(sword)
    theta=-1.35 if side else -1.6
    dx,dy=math.cos(theta),math.sin(theta);nx,ny=-dy,dx
    root=(hx+dx*3,hy+dy*3);tip=(hx+dx*18,hy+dy*18)
    line(d,[(hx-dx*4,hy-dy*4),root],'#17191a',4)
    line(d,[(hx-dx*3,hy-dy*3),root],'#76573d',2)
    poly(d,[(root[0]+nx*2,root[1]+ny*2),tip,(root[0]-nx*2,root[1]-ny*2)],'#273239')
    line(d,[root,tip],'#a0b0b4',2)
    line(d,[(root[0]+nx,root[1]+ny),tip],'#d2d7cb')
    line(d,[(root[0]-nx*4,root[1]-ny*4),(root[0]+nx*4,root[1]+ny*4)],'#9e8051',2)
    d.point(pt(hx-dx*3,hy-dy*3),fill='#c7ad78')
    d.point(pt(hx,hy),fill='#76573d')
    effect=pt(hx+dx*13,hy+dy*13)
    # Same corrected grip transform used by QA-001 bow. Bow unstrung arrow is absent while walking.
    bow=Image.new('RGBA',(72,72)); b=ImageDraw.Draw(bow)
    rot=0 if side else (-math.pi/2 if back else math.pi/2)
    bx,by=hx-5*math.cos(rot),hy-5*math.sin(rot)
    def bp(x,y):return (bx+x*math.cos(rot)-y*math.sin(rot),by+x*math.sin(rot)+y*math.cos(rot))
    pts=[bp(x,y) for x,y in [(-3,-12),(3,-9),(6,-4),(6,4),(3,9),(-3,12)]]
    line(b,pts,'#17191a',3);line(b,pts,'#806746',2);line(b,pts,'#c1a06b',1)
    line(b,[pts[0],bp(-1,0),pts[-1]],'#c8c0a1');line(b,[bp(5,-2),bp(5,2)],'#64503b',3)
    b.point(pt(hx,hy),fill='#64503b')
    return sword,bow,{'grip':list(grip),'sword_tip':list(pt(*tip)),'effect_socket':list(effect),'bow_upper_tip':list(pt(*pts[0])),'bow_lower_tip':list(pt(*pts[-1]))}

def compose(ims,d,gear='none',weapon='sword'):
    out=Image.new('RGBA',(72,72));tints={'cloth':(163,108,82),'skin':(224,183,138),'hair0':(146,115,72)}
    order=['base','cloth','skin','hair0']+([gear] if gear!='none' else [])+([weapon] if weapon!='none' else [])
    for k in order:
        im=ims[k]
        if k in tints:
            a=im.getchannel('A');im=ImageChops.multiply(im.convert('RGB'),Image.new('RGB',im.size,tints[k])).convert('RGBA');im.putalpha(a)
        out.alpha_composite(im)
    return out

def main():
    p=argparse.ArgumentParser();p.add_argument('--output',type=Path,default=ROOT/'desktop/art/dark_pixel/animation/walk_remaster');p.add_argument('--idle',type=Path,default=ROOT/'desktop/art/dark_pixel/animation/idle_remaster');args=p.parse_args();out=args.output;out.mkdir(parents=True,exist_ok=True)
    atlas={k:Image.new('RGBA',(288,864)) for k in LAYERS};meta=[];cells={};diff={};hashes={d:set() for d in DIRS}
    for f in range(8):
        for col,d in enumerate(DIRS):
            gait,feet=gait_for(d,f);ims,hands=draw_idle(d,BOB_FRAME[f],gait)
            ims['sword'],ims['bow'],sockets=weapons(d,hands[1])
            for k,im in ims.items():
                b=im.getchannel('A').getbbox();assert b and min(b[0],b[1],72-b[2],72-b[3])>=2,(d,f,k,b)
                atlas[k].paste(im,(col*72,(4+f)*72))
            assert all(ims['base'].getpixel(tuple(foot['point']))[3]==255 for foot in feet),(d,f,feet)
            grip=tuple(sockets['grip']);assert ims['skin'].getpixel(grip)[3]==255
            assert ims['sword'].getpixel(grip)==(118,87,61,255) and ims['bow'].getpixel(grip)==(100,80,59,255)
            assert ims['sword'].getpixel(tuple(sockets['effect_socket']))[3]==255
            body=compose(ims,d,weapon='none');cells[d,f]=ims;hashes[d].add(hashlib.sha256(body.tobytes()).hexdigest())
            meta.append({'direction':d,'frame':f,'cell':[col,4+f],'world_anchor':[36,41],'feet':feet,'left_hand':list(hands[0]),'right_hand':list(hands[1]),**sockets,'body_bbox':list(body.getbbox())})
    # Same pixels, not regenerated approximation: compare with approved idle assets.
    for col,d in enumerate(DIRS):
        old={k:Image.open(args.idle/(k+'.png')).convert('RGBA').crop((col*72,2*72,(col+1)*72,3*72)) for k in BODY_LAYERS}
        new=cells[d,0];a=compose(old,d,weapon='none');b=compose(new,d,weapon='none')
        diff[d]=sum(x!=y for x,y in zip(a.getdata(),b.getdata()))
        assert old['hair0'].tobytes()==new['hair0'].tobytes() and old['hair1'].tobytes()==new['hair1'].tobytes() and old['hair2'].tobytes()==new['hair2'].tobytes(),d
    for k,im in atlas.items():
        path=out/(k+'.png');im.save(path,optimize=True);read=Image.open(path).convert('RGBA');assert read.tobytes()==im.tobytes();assert set(read.getchannel('A').getdata())=={0,255};assert read.crop((0,0,288,288)).getbbox() is None
    assert all(len(v)>=6 for v in hashes.values())
    report={'stage':'ART-CHAR-002-02','cell':[72,72],'atlas':[288,864],'slots':meta,'layers':LAYERS,'distinct_body_frames':{d:len(hashes[d]) for d in DIRS},'idle2_to_walk0_changed_RGBA_pixels_no_weapon':diff,'grip_checks':64,'max_grip_error_source_px':0,'support_alpha_checks':64,'min_cell_margin':2,'support_model':{'phase_distance_world_px':3.2,'half_cycle_world_px':12.8,'side_support_travel_source_px':20,'vertical_support_travel_source_px':12,'estimated_residual_world_px':{'side':2.8,'vertical':6.8},'note':'Analytic authored support point travel, not measured Godot foot slip. Sample at next contact, primary support swaps. No speed/phase change.'},'godot':'NOT_RUN','sha256':{k:hashlib.sha256((out/(k+'.png')).read_bytes()).hexdigest() for k in LAYERS}}
    (out/'audit.json').write_text(json.dumps(report,indent=2)+'\n')
    # Source-cell metadata is explicit; runtime socket lookup for walk only.
    (out/'walk_sockets.gd').write_text('extends RefCounted\n## Explicit ART-CHAR-002-02 walk sockets, row-major frame/direction.\nconst SWORD := [\n'+''.join('\tVector2(%s,%s),\n'%tuple(m['effect_socket']) for m in meta)+']\n')
    # Actual source layer composites; nearest scaled, labels for each authored pose.
    preview=Image.new('RGB',(1160,640),'#171c20');dr=ImageDraw.Draw(preview);font=ImageFont.load_default(size=15)
    dr.text((18,10),'ART-CHAR-002-02 / WALK / actual PNG composites',font=font,fill='#d8c6a9')
    for i,d in enumerate(DIRS):
        dr.text((15,47+i*146),d.upper(),font=font,fill='#d8c6a9')
        for f in range(8):
            im=compose(cells[d,f],d,weapon='sword').resize((144,144),Image.Resampling.NEAREST);preview.paste(im,(75+f*134,24+i*146),im)
            if i==0:dr.text((135+f*134,151),str(f),font=font,fill='#c9b99c')
    preview.save(out/'preview.png')
    gif=[]
    for f in range(8):
        image=Image.new('RGB',(576,170),'#171c20');dr=ImageDraw.Draw(image)
        for i,d in enumerate(DIRS):
            im=compose(cells[d,f],d,weapon='sword').resize((144,144),Image.Resampling.NEAREST);image.paste(im,(i*144,0),im);dr.text((i*144+48,148),d,fill='#d8c6a9')
        gif.append(image)
    gif[0].save(out/'walk-preview.gif',save_all=True,append_images=gif[1:],duration=[62,63]*4,loop=0,disposal=2)
    print('PASS',len(meta),'slots',len(LAYERS),'layers; grips 64; feet 64; distinct',report['distinct_body_frames'],'transition',diff)
if __name__=='__main__':main()
