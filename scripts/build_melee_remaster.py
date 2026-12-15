#!/usr/bin/env python3
"""ART-CHAR-002-03: game-specific raster sword animation. Pillow only.
Rows 20..27 use existing source region. Runtime starts at logical contact 2.
The preceding two poses are explicit art previews; not played on attack input.
"""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
import argparse, math, json, hashlib
from build_idle_remaster import draw_idle, DIRS, LAYERS as BODY_LAYERS
from build_walk_remaster import compose
ROOT=Path(__file__).resolve().parents[1]
LAYERS=BODY_LAYERS+['sword','effect']
# Projected near/far joints, authored in right-facing coordinates, then mirrored.
# Contact is slot 2; 7 exactly restores idle0 (including the preserved sword texture).
LABELS=['preview windup','preview approach','contact','follow-through','decelerate','recover','settle','idle match']
SIDE_HAND=[(36,18),(43,22),(45,32),(45,39),(40,43),(35,39),(39,34),(41,37)]
SIDE_ELBOW=[(38,23),(42,26),(43,28),(45,31),(42,32),(37,33),(40,30),(42,30)]
FRONT_HAND=[(47,22),(49,29),(43,40),(35,42),(28,37),(34,31),(43,32),(46,37)]
FRONT_ELBOW=[(48,24),(49,26),(45,32),(43,32),(37,30),(39,27),(44,27),(45,30)]
BACK_HAND=[(47,30),(49,24),(43,22),(35,20),(29,26),(34,31),(43,32),(46,37)]
BACK_ELBOW=[(48,29),(49,27),(45,25),(43,23),(37,27),(39,29),(44,29),(45,30)]
ANGLES={'side':[-125,-70,0,45,95,120,-100,-80], 'down':[12,48,90,138,178,225,255,270], 'up':[0,-42,-90,-137,-178,-205,-100,-90]}
LEG_SIDE=[(-5,5),(-6,7),(-7,8),(-7,8),(-6,6),(-4,4),(-2,2),(0,0)]
LEG_VERT=[(-4,4),(-5,5),(-5,7),(-5,7),(-4,5),(-3,3),(-1,1),(0,0)]
LEAN=[-2,1,4,5,3,1,0,0]; DIP=[0,1,2,2,1,1,0,0]; PELVIS=[-1,0,2,2,1,1,0,0]; SCALES=[.88,.94,.82,.78,.85,.93,.97,1]
IDLE_SOCKETS=[(45.933,26.0),(26.933,26.0),(45.933,26.0),(44.0,26.5)]

def pose(d,f):
    side=d in ('left','right');back=d=='up';mirror=d=='left'
    centers=[33,39] if side else [31,41]
    if f==7:
        ims,hands=draw_idle(d,0)
        return ims,hands,[{'point':[71-x if mirror else x,54],'planted':True} for x in centers],(0,0),[0,1,0]
    px=PELVIS[f];py=DIP[f]//2
    if side:
        legs=[(LEG_SIDE[f][0],0,-1 if f in (2,3) else 0),(LEG_SIDE[f][1],0,2 if f in (2,3) else 1)]
        upper=(LEAN[f],1,DIP[f]); joints=[((29,29),(28+(2 if f in (2,3) else 0),35)),(SIDE_ELBOW[f],SIDE_HAND[f])]
    else:
        sign=-1 if back else 1
        legs=[(-2,LEG_VERT[f][0]*sign,-1),(2,LEG_VERT[f][1]*sign,1)]
        upper=(round(LEAN[f]*.5)*(1 if back else -1),SCALES[f],DIP[f]); joints=[((26,29),(25+(2 if f in (2,3) else 0),34)),((BACK_ELBOW if back else FRONT_ELBOW)[f],(BACK_HAND if back else FRONT_HAND)[f])]
    feet=[{'point':[71-(cx+dx) if mirror else cx+dx,54+dy],'planted':True} for cx,(dx,dy,k) in zip(centers,legs)]
    # Rear/near ordering is a projected depth cue, not physics.
    order=[0,1] if side else sorted(range(2),key=lambda i:feet[i]['point'][1])
    gait={'legs':legs,'arms':[(0,0),(0,0)],'pelvis':(px,py),'hip_offsets':[(px,py),(px,py)],'leg_order':order,'upper':upper,'joints':joints}
    ims,hands=draw_idle(d,0,gait)
    return ims,hands,feet,(px,py),list(upper)

def weapon(d,f,grip,skin,legacy):
    if f==7:
        col=DIRS.index(d); im=legacy.crop((col*72,0,(col+1)*72,72)); socket=IDLE_SOCKETS[col]
        # Old neutral blade tip recorded from opaque bounding region; socket retained exactly.
        ys=im.getbbox()[1]; tip=min(((x,ys) for x in range(72) if im.getpixel((x,ys))[3]),key=lambda p:abs(p[0]-grip[0]))
        return im,Image.new('RGBA',(72,72)),list(socket),list(tip)
    side=d in ('left','right'); mirror=d=='left'; theta=math.radians(ANGLES['side' if side else d][f]); dx,dy=math.cos(theta),math.sin(theta)
    if mirror:dx=-dx
    hx,hy=grip; nx,ny=-dy,dx
    def P(t,n=0):return (round(hx+dx*t+nx*n),round(hy+dy*t+ny*n))
    length=18
    while length>12 and not all(3<=v<=68 for v in P(length)):length-=1
    im=Image.new('RGBA',(72,72));draw=ImageDraw.Draw(im)
    draw.line([P(-4),P(4)],fill='#17191a',width=4);draw.line([P(-3),P(3)],fill='#76573d',width=2)
    draw.polygon([P(4,-2),P(length-3,-2),P(length),P(length-3,2),P(4,2)],fill='#29373b')
    draw.polygon([P(5,-1),P(length-3,-1),P(length),P(5,1)],fill='#a0b0b4')
    draw.line([P(4,-1),P(length-3,-1),P(length)],fill='#d2d7cb',width=1)
    draw.line([P(3,-4),P(3,4)],fill='#9e8051',width=2);draw.point(P(-4),fill='#c7ad78')
    # Let the underlying skin show through on either side of the handle, retaining its exact center.
    for x,y in {P(0,-1),P(0,1),P(-1,-1),P(-1,1)}:
        if (x,y)!=grip and skin.getpixel((x,y))[3]:im.putpixel((x,y),(0,0,0,0))
    draw.point(grip,fill='#76573d'); socket=P(length-5); tip=P(length)
    assert im.getpixel(socket)[3],(d,f,socket)
    effect=Image.new('RGBA',(72,72));e=ImageDraw.Draw(effect)
    if f in (2,3,4):
        # A short, tapered crescent, mostly beyond the hand, not a second damage event.
        sign= -1 if d=='up' else 1
        if mirror:sign*=-1
        angle=math.atan2(dy,dx)
        sweep=math.radians([0,0,58,42,26][f])*sign
        def arc(r,a):return (max(2,min(69,round(hx+math.cos(a)*r))),max(2,min(69,round(hy+math.sin(a)*r))))
        points=[arc(length+2,angle-sweep+i*sweep/8) for i in range(9)]
        inner=[arc(length-2+(i/8)*2,angle-i*sweep/8) for i in range(9)]
        e.polygon(points+inner,fill=['','','#6c7776','#505b5a','#394545'][f]);e.line(points,fill=['','','#c4c6b5','#87958e','#657471'][f],width=1)
        # Preserve blade and hand visibility where arc overlaps.
        for yy in range(72):
            for xx in range(72):
                if im.getpixel((xx,yy))[3] or skin.getpixel((xx,yy))[3]:effect.putpixel((xx,yy),(0,0,0,0))
    return im,effect,list(socket),list(tip)

def main():
    p=argparse.ArgumentParser();p.add_argument('--output',type=Path,default=ROOT/'desktop/art/dark_pixel/animation/melee_remaster');p.add_argument('--legacy-sword',type=Path,default=ROOT/'desktop/art/dark_pixel/animation/sword.png');p.add_argument('--idle',type=Path,default=ROOT/'desktop/art/dark_pixel/animation/idle_remaster');args=p.parse_args();out=args.output;out.mkdir(parents=True,exist_ok=True)
    legacy=Image.open(args.legacy_sword).convert('RGBA');assert legacy.size==(288,4032)
    atlas={k:Image.new('RGBA',(288,2016)) for k in LAYERS};meta=[];cells={};unique={d:set() for d in DIRS};idle={k:Image.open(args.idle/(k+'.png')).convert('RGBA') for k in BODY_LAYERS}
    for f in range(8):
        for col,d in enumerate(DIRS):
            ims,hands,feet,pelvis,upper=pose(d,f)
            grip=tuple(hands[1]);ims['sword'],ims['effect'],socket,tip=weapon(d,f,grip,ims['skin'],legacy)
            for k,im in ims.items():
                box=im.getbbox();assert (box is None and k=='effect' and f not in (2,3,4)) or (box and min(box[0],box[1],72-box[2],72-box[3])>=2),(d,f,k,box)
                atlas[k].paste(im,(col*72,(20+f)*72))
            assert all(ims['base'].getpixel(tuple(t['point']))[3]==255 for t in feet),(d,f,feet)
            assert ims['skin'].getpixel(grip)[3]==255 and ims['sword'].getpixel(grip)==(118,87,61,255),(d,f,grip)
            assert ims['sword'].getpixel(tuple(round(v) for v in socket))[3],(d,f,socket)
            if f==7:
                assert all(ims[k].tobytes()==idle[k].crop((col*72,0,(col+1)*72,72)).tobytes() for k in BODY_LAYERS),(d,'idle')
            body=compose(ims,d,weapon='none'); composite=compose(ims,d);composite.alpha_composite(ims['effect']);cells[d,f]=composite;unique[d].add(hashlib.sha256(body.tobytes()).hexdigest())
            meta.append({'direction':d,'frame':f,'cell':[col,20+f],'label':LABELS[f],'preview_only':f<2,'world_anchor':[36,41],'feet':feet,'pelvis':list(pelvis),'projected_upper':upper,'left_hand':list(hands[0]),'right_hand':list(hands[1]),'grip':list(grip),'effect_socket':socket,'sword_tip':tip,'contact_effect':f==2,'effect_pixels':sum(v>0 for v in ims['effect'].getchannel('A').getdata()),'body_bbox':list(body.getbbox())})
    assert all(len(s)==8 for s in unique.values())
    for k,im in atlas.items():
        path=out/(k+'.png');im.save(path,optimize=True);read=Image.open(path).convert('RGBA');assert im.tobytes()==read.tobytes();assert set(read.getchannel('A').getdata())=={0,255};assert read.crop((0,0,288,1440)).getbbox() is None
    report={'stage':'ART-CHAR-002-03','slots':meta,'atlas':[288,2016],'cell':[72,72],'layers':LAYERS,'distinct_body_frames':{d:len(v) for d,v in unique.items()},'runtime_schedule':[2,3,4,5,6,7,7,7],'preview_only_slots':[0,1],'grip_checks':32,'foot_checks':64,'socket_checks':32,'idle0_exact_body_and_sword_return':True,'engine':'NOT_RUN','sha256':{k:hashlib.sha256((out/(k+'.png')).read_bytes()).hexdigest() for k in LAYERS}}
    (out/'audit.json').write_text(json.dumps(report,indent=2)+'\n');(out/'melee_sockets.gd').write_text('extends RefCounted\n## ART-CHAR-002-03 frame-major, direction-minor. Source cell positions.\nconst SWORD := [\n'+''.join('\tVector2(%s,%s),\n'%tuple(m['effect_socket']) for m in meta)+']\n')
    preview=Image.new('RGB',(1260,690),'#171c20');dr=ImageDraw.Draw(preview);font=ImageFont.load_default(size=15);dr.text((16,12),'VESTIGE / ART-CHAR-002-03 / actual PNG composites',font=font,fill='#d8c6a9')
    for i,d in enumerate(DIRS):
        dr.text((12,60+i*155),d.upper(),font=font,fill='#d8c6a9')
        for f in range(8):
            im=cells[d,f].resize((144,144),Image.Resampling.NEAREST);preview.paste(im,(75+f*145,30+i*155),im)
            if i==0:dr.text((84+f*145,158),str(f)+' '+LABELS[f],font=font,fill='#c9b99c')
    preview.save(out/'preview.png')
    frames=[]
    for f in report['runtime_schedule']:
        im=Image.new('RGB',(576,170),'#171c20');dr=ImageDraw.Draw(im)
        for i,d in enumerate(DIRS):
            a=cells[d,f].resize((144,144),Image.Resampling.NEAREST);im.paste(a,(i*144,0),a);dr.text((i*144+48,148),d,fill='#d8c6a9')
        frames.append(im)
    frames[0].save(out/'melee-preview.gif',save_all=True,append_images=frames[1:],duration=[60,70]*4,loop=0,disposal=2)
    print('PASS',len(meta),'slots',len(LAYERS),'layers',report['distinct_body_frames'])
if __name__=='__main__':main()
