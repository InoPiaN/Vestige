#!/usr/bin/env python3
"""ART-CHAR-002-02B. Four subposes per legacy walk slot; original visual distance phase.
Pillow only. Uses approved idle body drawing and prior walk weapon generator.
"""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
import argparse, json, math, hashlib
from build_idle_remaster import draw_idle, DIRS, LAYERS as BODY_LAYERS
from build_walk_remaster import weapons, compose
ROOT=Path(__file__).resolve().parents[1]
LAYERS=BODY_LAYERS+['sword','bow']
# Each group of columns is the same 8 legacy slots, at quarter-slot offsets.
# q=0..15 is a support half cycle; phase 16 switches feet.
def gait_for(d,phase):
    side=d in ('left','right'); back=d=='up'; mirror=d=='left'
    primary=phase//16; q=phase%16; t=q/16
    extent=12 if side else 8
    stance=round(extent*(1-2*t))
    # Smooth return, with small knee bend and no lift on contact frames.
    swing=round(extent*(-1+2*(t*t*(3-2*t))))
    lift=round((5 if side else 3)*math.sin(math.pi*t))
    # subtle lateral weight shift, hips rise over the planted foot, stable head
    weight=(1 if primary==1 else -1)*round(math.sin(math.pi*t))
    pelvis=(0 if side else weight, round(-math.sin(math.pi*t)))
    legs=[]; feet=[]; hips=[]
    centers=[33,39] if side else [31,41]
    for i,cx in enumerate(centers):
        active=i==primary; move=stance if active else swing; raised=0 if active else lift
        if side:
            dx,dy,knee=move,-raised,0 if active else round(3*math.sin(math.pi*t))
        else:
            dx,dy,knee=0,(-move if back else move)-raised, (1 if i==1 else -1)*round((0 if active else 2)*math.sin(math.pi*t))
        legs.append((dx,dy,knee)); hips.append(pelvis)
        xx=cx+dx; yy=54+dy
        feet.append({'point':[71-xx if mirror else xx,yy], 'planted':active or q==0,'primary_support':active,'lift_source_px':raised})
    # Counter-swing is continuous and restrained on the weapon arm.
    wave=math.cos(phase*math.tau/32)
    if side: arms=[(round(3*wave),-round(abs(wave))),(-round(2*wave),-round(abs(wave)))]
    else: arms=[(0,round(2*wave)),(0,-round(wave))]
    # In frontal views draw lower projected foot last. Side keeps near-leg occlusion.
    order=[0,1] if side else sorted(range(2),key=lambda i:feet[i]['point'][1])
    return {'legs':legs,'arms':arms,'pelvis':pelvis,'hip_offsets':hips,'leg_order':order},feet

def main():
    p=argparse.ArgumentParser();p.add_argument('--output',type=Path,default=ROOT/'desktop/art/dark_pixel/animation/walk_refinement');p.add_argument('--idle',type=Path,default=ROOT/'desktop/art/dark_pixel/animation/idle_remaster');args=p.parse_args();out=args.output;out.mkdir(parents=True,exist_ok=True)
    atlas={k:Image.new('RGBA',(1152,864)) for k in LAYERS};meta=[];cells={};hashes={d:set() for d in DIRS}; keys=[];diff={}
    for phase in range(32):
        f,sub=divmod(phase,4)
        for col,d in enumerate(DIRS):
            gait,feet=gait_for(d,phase);bob=2 if phase%16 in (0,1,2,14,15) else 0
            ims,hands=draw_idle(d,bob,gait);ims['sword'],ims['bow'],sockets=weapons(d,hands[1])
            x=(sub*4+col)*72;y=(4+f)*72
            for k,im in ims.items():
                b=im.getchannel('A').getbbox();assert b and min(b[0],b[1],72-b[2],72-b[3])>=2,(d,phase,k,b)
                atlas[k].paste(im,(x,y))
            assert all(ims['base'].getpixel(tuple(foot['point']))[3]==255 for foot in feet),(d,phase,feet)
            grip=tuple(sockets['grip']);assert ims['skin'].getpixel(grip)[3]==255
            assert ims['sword'].getpixel(grip)==(118,87,61,255) and ims['bow'].getpixel(grip)==(100,80,59,255)
            assert ims['sword'].getpixel(tuple(sockets['effect_socket']))[3]==255
            body=compose(ims,d,weapon='none');cells[d,phase]=compose(ims,d);hashes[d].add(hashlib.sha256(body.tobytes()).hexdigest())
            slot={'direction':d,'frame':f,'subframe':sub,'phase':phase,'cell':[sub*4+col,4+f],'world_anchor':[36,41],'feet':feet,'pelvis':list(gait['pelvis']),'left_hand':list(hands[0]),'right_hand':list(hands[1]),**sockets,'body_bbox':list(body.getbbox())}
            meta.append(slot)
            if sub==0:keys.append(slot)
            if phase==0:
                old={k:Image.open(args.idle/(k+'.png')).convert('RGBA').crop((col*72,2*72,(col+1)*72,3*72)) for k in BODY_LAYERS}
                diff[d]=sum(a!=b for a,b in zip(compose(old,d,weapon='none').getdata(),body.getdata()))
                assert all(old[k].tobytes()==ims[k].tobytes() for k in ('hair0','hair1','hair2'))
    for k,im in atlas.items():
        path=out/(k+'.png');im.save(path,optimize=True);read=Image.open(path).convert('RGBA');assert read.tobytes()==im.tobytes();assert set(read.getchannel('A').getdata())=={0,255};assert read.crop((0,0,1152,288)).getbbox() is None
    # Model the QA-002-02 half-tick sampling: 0.8 world px per subphase;
    # integer world root, half-source-pixel foot resolution. This is not a render measurement.
    pred={}
    for d in DIRS:
        axis=0 if d in ('left','right') else 1; sign=-1 if d in ('left','up') else 1
        results=[]
        for stride in range(4):
            points=[]
            for i in range(17):
                tick=stride*16+i;phase=tick%32;foot=stride%2
                slot=next(s for s in meta if s['direction']==d and s['phase']==phase)
                assert slot['feet'][foot]['planted']
                local=slot['feet'][foot]['point'][axis]*.5
                pos=math.floor(sign*(tick+.5)*.8+.5)+local
                points.append(pos)
            results.append({'net':abs(points[-1]-points[0]),'path':sum(abs(b-a) for a,b in zip(points,points[1:]))})
        pred[d]=results
    report={'stage':'ART-CHAR-002-02B','cell':[72,72],'atlas':[1152,864],'slots':keys,'subslots':meta,'layers':LAYERS,'distinct_body_frames':{d:len(hashes[d]) for d in DIRS},'idle2_to_walk0_changed_RGBA_pixels_no_weapon':diff,'grip_checks':256,'max_grip_error_source_px':0,'support_alpha_checks':256,'min_cell_margin':2,'support_model':{'phase_distance_world_px':.8,'half_cycle_world_px':12.8,'side_support_travel_source_px':24,'vertical_support_travel_source_px':16,'estimated_residual_world_px':{'side':.8,'vertical':4.8},'rounded_root_sample_model':pred,'note':'Source-coordinate model only; Godot rendered sole measurement pending. No game speed or legacy phase change.'},'godot':'NOT_RUN','sha256':{k:hashlib.sha256((out/(k+'.png')).read_bytes()).hexdigest() for k in LAYERS}}
    (out/'audit.json').write_text(json.dumps(report,indent=2)+'\n')
    (out/'walk_sockets.gd').write_text('extends RefCounted\n## ART-CHAR-002-02B phase-major / direction-minor sockets.\nconst SWORD := [\n'+''.join('\tVector2(%s,%s),\n'%tuple(m['effect_socket']) for m in meta)+']\n')
    preview=Image.new('RGB',(1160,640),'#171c20');dr=ImageDraw.Draw(preview);font=ImageFont.load_default(size=15)
    dr.text((18,10),'ART-CHAR-002-02B / eight key poses per direction',font=font,fill='#d8c6a9')
    for i,d in enumerate(DIRS):
        dr.text((15,47+i*146),d.upper(),font=font,fill='#d8c6a9')
        for f in range(8):
            im=cells[d,f*4].resize((144,144),Image.Resampling.NEAREST);preview.paste(im,(75+f*134,24+i*146),im)
            if i==0:dr.text((135+f*134,151),str(f),font=font,fill='#c9b99c')
    preview.save(out/'preview.png')
    gif=[]
    for phase in range(32):
        image=Image.new('RGB',(576,170),'#171c20');dr=ImageDraw.Draw(image)
        for i,d in enumerate(DIRS):
            im=cells[d,phase].resize((144,144),Image.Resampling.NEAREST);image.paste(im,(i*144,0),im);dr.text((i*144+48,148),d,fill='#d8c6a9')
        gif.append(image)
    # GIF 10ms resolution: 500ms cycle approximated by 10/20ms samples.
    durations=[round((i+1)*50/32)*10-round(i*50/32)*10 for i in range(32)]
    gif[0].save(out/'walk-preview.gif',save_all=True,append_images=gif[1:],duration=durations,loop=0,disposal=2)
    print('PASS',len(meta),'subslots',len(LAYERS),'layers',report['distinct_body_frames'],'model',pred,'transition',diff)
if __name__=='__main__':main()
