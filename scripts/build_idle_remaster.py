#!/usr/bin/env python3
"""ART-CHAR-002 stage 1: original hand-authored pixel clusters, idle-only layers.
Requires Pillow. No external source art. Existing weapon atlas is not modified.
"""
from PIL import Image, ImageDraw, ImageChops
from pathlib import Path
import argparse, hashlib, json, math, random

CELL=72; DIRS=['down','left','up','right']
LAYERS=['base','cloth','skin','hair0','hair1','hair2','cloak','hood','leather','iron']
ROOT=Path(__file__).resolve().parents[1]
# Neutral gray masks preserve existing tint options. Stable grain sits inside material areas only.
def gray(n): return (n,n,n,255)
def texture(im, seed, amplitude=6):
    p=im.load(); rng=random.Random(seed)
    for y in range(72):
        for x in range(72):
            r,g,b,a=p[x,y]
            if a and max(r,g,b)>52 and rng.randrange(7)==0:
                delta=rng.choice([-amplitude,-amplitude//2,amplitude//2,amplitude])
                p[x,y]=(max(0,min(255,r+delta)),max(0,min(255,g+delta)),max(0,min(255,b+delta)),255)

def draw_idle(direction,frame,gait=None):
    side=direction in ('left','right'); back=direction=='up'; mirror=direction=='left'; bob=(0,-1,-1,0)[frame]
    images={k:Image.new('RGBA',(72,72)) for k in LAYERS}; d={k:ImageDraw.Draw(v) for k,v in images.items()}
    # Coordinate authored right-facing, then mirrored on the existing x'=71-x contract.
    leg_warp=None
    def pt(x,y):
        if leg_warp is not None:
            dx,dy,knee=leg_warp[:3]
            t=max(0.0,min(1.0,(y-36)/13))
            if len(leg_warp)==5:
                hipx,hipy=leg_warp[3:]
                x+=round(dx*t+hipx*(1-t)+knee*max(0.0,1.0-abs(y-44)/5))
                y+=round(dy*t+hipy*(1-t))
            else:
                x+=round(dx*t+knee*max(0.0,1.0-abs(y-44)/5))
                y+=round(dy*t)
        elif gait is not None and 'pelvis' in gait:
            # Keep head position; blend pelvis motion through torso, hands and wearables.
            px,py=gait['pelvis']; t=max(0.0,min(1.0,(y-20)/15))
            x+=round(px*t);y+=round(py*t)
            if 'upper' in gait:
                # Projected shoulder turn and forward lean, shared by every overlay.
                lean, scale, dip = gait['upper']
                weight=max(0.0,min(1.0,(36-y)/16))
                x+=round(lean*weight+(x-36)*(scale-1)*weight)
                y+=round(dip*weight)
        return (71-x if mirror else x,y)
    def poly(k,pts,c):d[k].polygon([pt(x,y) for x,y in pts],fill=c)
    def line(k,pts,c,w=1):d[k].line([pt(x,y) for x,y in pts],fill=c,width=w)
    def dot(k,x,y,c):d[k].point(pt(x,y),fill=c)
    def rect(k,x0,y0,x1,y1,c): poly(k,[(x0,y0),(x1,y0),(x1,y1),(x0,y1)],c)
    def gpoly(k,pts,n):poly(k,pts,gray(n))
    def gl(k,pts,n,w=1):line(k,pts,gray(n),w)
    def gd(k,x,y,n):dot(k,x,y,gray(n))
    def gr(k,x0,y0,x1,y1,n):rect(k,x0,y0,x1,y1,gray(n))
    y=lambda v:v+bob
    # Pants and boots, two tapered legs; feet stay planted on y54.
    centers=[33,39] if side else [31,41]
    for i in (gait.get('leg_order',[0,1]) if gait is not None else [0,1]):
        cx=centers[i]
        near=(i==1) if side else (i==0)
        if gait is not None:
            leg_warp=gait['legs'][i]
            if 'hip_offsets' in gait: leg_warp=(*leg_warp,*gait['hip_offsets'][i])
        poly('base',[(cx-4,36),(cx+4,36),(cx+3,44),(cx+3,49),(cx+4,52),(cx+5 if side else cx+3,54),(cx-4,54),(cx-4,50),(cx-3,45)],'#191b1d')
        poly('base',[(cx-3,37),(cx+3,37),(cx+2,43),(cx+2,47),(cx-2,48),(cx-3,44)],'#484843' if near else '#363a38')
        poly('base',[(cx-2,38),(cx,38),(cx+1,41),(cx-1,45),(cx-2,45)],'#626159' if near else '#50524b')
        line('base',[(cx+2,39),(cx+1,42),(cx+2,45)],'#2b302e')
        line('base',[(cx-2,43),(cx,43),(cx+1,44)],'#747067' if near else '#565a51')
        poly('base',[(cx-3,47),(cx+2,47),(cx+3,51),(cx+4 if side else cx+2,53),(cx-3,53)],'#4b3b31' if near else '#39322c')
        line('base',[(cx-2,47),(cx+1,47)],'#8d7457');line('base',[(cx-2,49),(cx,50)],'#705943')
        line('base',[(cx-3,53),(cx+3,53)],'#736451');dot('base',cx-1,52,'#a28b67')
    leg_warp=None
    # Torso, tuned to a compact adult head (9–10px) over a 49–50px silhouette.
    w=6 if side else 9; hx=37 if side else 36
    sh=y(18); waist=y(34); hem=y(40)
    # Coat extends over hips, slit hem and neckline. Low value outline, directional planes.
    outline=[(36-w,sh+1),(32,sh-1),(40,sh-1),(36+w,sh+2),(36+w+1,sh+7),(36+w-2,waist),(36+w,hem),(38,hem+1),(36,hem-1),(34,hem+1),(36-w,hem),(36-w+2,waist),(36-w-1,sh+6)]
    gpoly('cloth',outline,30)
    gpoly('cloth',[(36-w+1,sh+2),(32,sh),(39,sh),(36+w-1,sh+2),(36+w,sh+7),(36+w-3,waist),(36+w-1,hem-1),(38,hem),(36,hem-2),(34,hem),(36-w+1,hem-1),(36-w+3,waist),(36-w,sh+6)],147)
    gpoly('cloth',[(36-w+2,sh+3),(34,sh+1),(35,sh+6),(32,waist-2),(33,hem-1),(36-w+2,hem-2),(36-w+3,waist),(36-w+1,sh+7)],205)
    gpoly('cloth',[(38,sh+1),(36+w-1,sh+3),(36+w-1,sh+7),(36+w-3,waist),(36+w-1,hem-2),(39,hem-1),(37,waist+1),(38,sh+8)],98)
    gl('cloth',[(36-w+3,sh+4),(36-w+4,sh+6),(36-w+3,sh+10),(36-w+4,waist-2)],170)
    gl('cloth',[(36+w-3,sh+5),(36+w-4,sh+9),(36+w-3,waist-2)],65)
    gl('cloth',[(32,waist+2),(31,hem-2)],111);gl('cloth',[(40,waist+1),(41,hem-2)],76)
    gl('cloth',[(36-w+2,hem-2),(34,hem-1)],186)
    if back:
        gl('cloth',[(36,sh+3),(36,waist-1),(35,hem-3)],82)
        gl('cloth',[(35,sh+3),(35,sh+10)],196)
    elif side:
        gl('cloth',[(39,sh+4),(39,waist-1)],83)
        gl('cloth',[(37,sh+3),(38,sh+5)],228)
    else:
        gpoly('cloth',[(32,sh),(36,sh+4),(40,sh),(38,sh+5),(36,sh+7),(34,sh+5)],64)
        gl('cloth',[(32,sh+1),(35,sh+5)],225);gl('cloth',[(37,sh+5),(40,sh+1)],176)
        gl('cloth',[(36,sh+7),(36,waist-1)],82)
        for i in (0,1,2):gd('cloth',35,sh+9+i*3,223)
    # Belt on cloth layer (base drawn underneath) intentionally tinted, buckle on skin? use neutral cloth highlights.
    gpoly('cloth',[(36-w+2,waist-1),(36+w-2,waist-1),(36+w-2,waist+2),(36-w+2,waist+2)],45)
    gl('cloth',[(36-w+2,waist-1),(36+w-2,waist-1)],112)
    if not back:
        bx=38 if side else 36;gr('cloth',bx-1,waist-1,bx+1,waist+1,208);gd('cloth',bx,waist,60)
    # Arms taper toward wrists. Keep exact old weapon grip center at (46,37+bob) / (41,37+bob), mirrored for left.
    hands=[]
    for sign in (-1,1):
        sx=36+(5 if side else 8)*sign; sy=y(24)
        handx=sx+(0 if side else 2*sign); handy=y(37)
        elbowx=sx+(1 if side else sign); elbowy=y(30)
        if gait is not None:
            dx,dy=gait['arms'][0 if sign<0 else 1]
            handx+=dx; handy+=dy
            elbowx+=round(dx*.45); elbowy+=round(dy*.45)
        if gait is not None and 'joints' in gait:
            # Combat-specific articulated elbow and wrist; previous paths unchanged.
            (elbowx,elbowy),(handx,handy)=gait['joints'][0 if sign<0 else 1]
            # Draw each sleeve segment along its own axis, ending at the wrist.
            vx,vy=handx-elbowx,handy-elbowy
            length=max(1.0,math.hypot(vx,vy))
            wx,wy=round(handx-vx/length*2),round(handy-vy/length*2)
            def sleeve(a,b,r0,r1,shade):
                dx,dy=b[0]-a[0],b[1]-a[1]; norm=max(1.0,math.hypot(dx,dy)); nx,ny=-dy/norm,dx/norm
                def corners(r,s):
                    return [(round(a[0]+nx*r),round(a[1]+ny*r)),(round(b[0]+nx*s),round(b[1]+ny*s)),(round(b[0]-nx*s),round(b[1]-ny*s)),(round(a[0]-nx*r),round(a[1]-ny*r))]
                gpoly('cloth',corners(r0,r1),30);gpoly('cloth',corners(max(1,r0-1),max(1,r1-1)),shade)
                gl('cloth',[(round(a[0]+nx),round(a[1]+ny)),(round(b[0]+nx),round(b[1]+ny))],198)
            sleeve((sx,sy),(elbowx,elbowy),3,3,118 if side and sign<0 else 165)
            sleeve((elbowx,elbowy),(wx,wy),3,2,128 if side and sign<0 else 175)
            gpoly('skin',[(handx-2,handy-1),(handx+1,handy-1),(handx+2,handy+1),(handx+1,handy+2),(handx-1,handy+2),(handx-2,handy+1)],70)
            gr('skin',handx-1,handy-1,handx,handy+1,195);gd('skin',handx-1,handy,238);gd('skin',handx+1,handy,134)
            hands.append(pt(handx,handy))
            continue
        # Side far arm is partially occluded; retain grip for near arm.
        pts=[(sx-3,sy-2),(sx+2,sy-3),(elbowx+3,elbowy),(handx+2,handy-2),(handx-2,handy-2),(elbowx-3,elbowy+1)]
        gpoly('cloth',pts,30)
        gpoly('cloth',[(sx-2,sy-1),(sx+1,sy-2),(elbowx+2,elbowy),(handx+1,handy-3),(handx-1,handy-3),(elbowx-2,elbowy)],120 if side and sign<0 else 168)
        gl('cloth',[(sx-1,sy),(elbowx-1,elbowy-1),(handx-1,handy-3)],206 if sign<0 else 187)
        gl('cloth',[(elbowx+2,elbowy),(handx+1,handy-3)],77)
        gl('cloth',[(handx-2,handy-3),(handx+2,handy-3)],73)
        gl('cloth',[(handx-1,handy-2),(handx+1,handy-2)],150)
        gpoly('skin',[(handx-2,handy-1),(handx+1,handy-1),(handx+2,handy+1),(handx+1,handy+2),(handx-1,handy+2),(handx-2,handy+1)],70)
        gr('skin',handx-1,handy-1,handx,handy+1,195);gd('skin',handx-1,handy,238);gd('skin',handx+1,handy,134)
        hands.append(pt(handx,handy))
    # Head: compact human profile, irregular cheek, brow, nose, jaw, ear. 9-10 px facial height.
    h=y(7)
    gr('skin',hx-2,y(15),hx+2,y(18),113)
    gl('skin',[(hx-1,y(15)),(hx-1,y(17))],183)
    if side:
        gpoly('skin',[(hx-4,h),(hx+2,h),(hx+4,h+2),(hx+4,h+4),(hx+5,h+5),(hx+3,h+6),(hx+3,h+8),(hx+1,h+9),(hx-3,h+8),(hx-4,h+5)],42)
        gpoly('skin',[(hx-3,h+1),(hx+2,h+1),(hx+3,h+3),(hx+3,h+5),(hx+4,h+5),(hx+2,h+6),(hx+2,h+8),(hx-1,h+8),(hx-3,h+6)],178)
        gl('skin',[(hx,h+2),(hx+2,h+2),(hx+2,h+3)],227)
        gd('skin',hx+2,h+4,43);gd('skin',hx+4,h+5,241);gd('skin',hx+2,h+7,93)
        gd('skin',hx-2,h+4,218);gd('skin',hx-1,h+5,118);gd('skin',hx,h+8,137)
    else:
        gpoly('skin',[(hx-3,h),(hx+3,h),(hx+5,h+3),(hx+5,h+5),(hx+3,h+8),(hx+1,h+10),(hx-2,h+9),(hx-4,h+7),(hx-5,h+3)],39)
        gpoly('skin',[(hx-3,h+1),(hx+3,h+1),(hx+4,h+3),(hx+4,h+5),(hx+2,h+8),(hx,h+9),(hx-2,h+8),(hx-4,h+5)],175)
        if not back:
            gpoly('skin',[(hx-3,h+2),(hx+2,h+2),(hx+3,h+4),(hx,h+5),(hx-1,h+7),(hx-3,h+6)],218)
            gl('skin',[(hx-3,h+3),(hx-1,h+3)],114);gl('skin',[(hx+1,h+3),(hx+3,h+3)],91)
            gd('skin',hx-2,h+4,35 if frame!=2 else 98);gd('skin',hx+2,h+4,35 if frame!=2 else 98)
            gd('skin',hx,h+5,247);gd('skin',hx+1,h+6,125);gl('skin',[(hx-1,h+7),(hx+1,h+7)],98);gd('skin',hx-1,h+8,206)
        else: gl('skin',[(hx-3,h+5),(hx-2,h+8)],197)
    # Hair variants; separate masks, directional tuft clusters instead of uniform helmet shape.
    for i in range(3):
        k='hair'+str(i);top=h-2-(i==2)
        gpoly(k,[(hx-5,h+3),(hx-5,h),(hx-3,top),(hx+1,top),(hx+4,top+1),(hx+5,h+1),(hx+4,h+4),(hx+2,h+2),(hx,h+1),(hx-2,h+3)],35)
        gpoly(k,[(hx-4,h),(hx-2,top+1),(hx+1,top+1),(hx+3,h),(hx+4,h+2),(hx+1,h+1),(hx-1,h+2),(hx-3,h+2)],145)
        gl(k,[(hx-3,h),(hx-1,top+1),(hx+1,top+1)],213);gl(k,[(hx-2,h+1),(hx,h),(hx+2,h)],180);gd(k,hx+3,h+1,103)
        if back:
            gpoly(k,[(hx-4,h+1),(hx+4,h+1),(hx+4,h+6),(hx+2,h+8),(hx-2,h+8),(hx-4,h+6)],112)
            gl(k,[(hx-3,h+2),(hx-2,h+5),(hx-1,h+7)],184);gl(k,[(hx,h+2),(hx,h+5),(hx+1,h+7)],149);gl(k,[(hx+3,h+2),(hx+2,h+6)],72)
        elif side:
            gpoly(k,[(hx-4,h+1),(hx-1,h+1),(hx-1,h+3),(hx-2,h+5),(hx-3,h+7),(hx-4,h+5)],100)
            gl(k,[(hx-3,h+1),(hx-2,h+3),(hx-3,h+5)],174)
        else:
            gl(k,[(hx-4,h+2),(hx-4,h+5)],105);gd(k,hx+4,h+4,90)
        if i==1:
            gpoly(k,[(hx-4,h+3),(hx-3,h+4),(hx-3,h+8),(hx-4,h+11),(hx-6,h+11),(hx-5,h+6)],91)
            gl(k,[(hx-4,h+5),(hx-4,h+8),(hx-5,h+10)],154)
            gpoly(k,[(hx+3,h+3),(hx+5,h+3),(hx+5,h+9),(hx+4,h+11),(hx+3,h+8)],77)
        if i==2:
            gpoly(k,[(hx-2,top+1),(hx,top-1),(hx+2,top),(hx+4,top+2),(hx+1,top+2)],156);gd(k,hx,top,221)
    # All wearable overlays authored against the same shoulder/hip/head positions.
    poly('cloak',[(36-w-1,sh),(32,sh-2),(40,sh-2),(36+w+1,sh),(36+w+3,y(29)),(36+w+5,y(44)),(40,y(45)),(36,y(43)),(32,y(46)),(36-w-5,y(44)),(36-w-3,y(29))],'#1b2323')
    poly('cloak',[(36-w,sh+1),(32,sh-1),(40,sh-1),(36+w,sh+1),(36+w+4,y(43)),(40,y(44)),(36,y(42)),(32,y(45)),(36-w-4,y(43))],'#414945')
    for a,b,c in [(36-w+2,36-w-2,'#65685b'),(33,31,'#535a50'),(37,36,'#333d3a'),(40,42,'#293635')]:
        poly('cloak',[(a,sh+2),(a+2,sh+3),(b+2,y(42)),(b,y(44))],c)
    line('cloak',[(32,sh),(36,sh+2),(40,sh)],'#838274');line('cloak',[(36-w-3,y(42)),(32,y(44))],'#717365')
    # Hood with true face aperture, smaller than previous cartoon hood.
    poly('hood',[(hx-7,h+5),(hx-6,h),(hx-3,h-4),(hx+2,h-4),(hx+6,h-1),(hx+7,h+4),(hx+6,h+11),(hx+3,h+13),(hx+3,h+3),(hx+2,h),(hx-2,h),(hx-4,h+3),(hx-4,h+11),(hx-7,h+10)],'#1d2629')
    line('hood',[(hx-5,h+4),(hx-4,h-1),(hx-2,h-3),(hx+2,h-3),(hx+5,h)],'#71817b',2)
    line('hood',[(hx-5,h+6),(hx-5,h+9),(hx-4,h+11)],'#505f5c');line('hood',[(hx+5,h+3),(hx+5,h+9)],'#384947',2)
    if back:
        poly('hood',[(hx-4,h),(hx+4,h),(hx+5,h+8),(hx+3,h+11),(hx,h+12),(hx-4,h+10),(hx-5,h+5)],'#394a49')
        line('hood',[(hx-3,h+1),(hx-2,h+5),(hx-2,h+10)],'#788279');line('hood',[(hx+2,h+1),(hx+3,h+9)],'#293938')
    # Armors: shaped shoulder caps, plates/stitched leather, rivets, directional light.
    for k in ('leather','iron'):
        metal=k=='iron'; mid='#62696a' if metal else '#624a35'; light='#9ca5a1' if metal else '#a08259'; shade='#343e42' if metal else '#3a3028'; dark='#22292c' if metal else '#231f1e'; bright='#c4c6b7' if metal else '#c3a276'
        poly(k,[(36-w,sh),(32,sh-1),(40,sh-1),(36+w,sh),(36+w+2,sh+4),(36+w,sh+8),(36+w-2,waist-1),(36-w+2,waist-1),(36-w,sh+8),(36-w-2,sh+4)],dark)
        poly(k,[(36-w+1,sh+1),(32,sh),(40,sh),(36+w-1,sh+1),(36+w+1,sh+4),(36+w-1,sh+8),(36+w-3,waist-2),(36-w+3,waist-2),(36-w+1,sh+8),(36-w-1,sh+4)],mid)
        poly(k,[(36-w+2,sh+2),(34,sh+1),(35,sh+6),(33,waist-3),(36-w+4,waist-3),(36-w+2,sh+7)],light)
        poly(k,[(37,sh+1),(36+w-2,sh+2),(36+w,sh+4),(36+w-2,sh+8),(36+w-3,waist-3),(38,waist-3),(37,sh+7)],shade)
        line(k,[(36-w,sh+2),(36-w+2,sh+4),(36-w+3,sh+7)],bright)
        line(k,[(36+w-1,sh+2),(36+w-2,sh+5),(36+w-2,sh+8)],light)
        for yy in (sh+7,sh+11,waist-3):
            line(k,[(36-w+3,yy),(36,yy+1),(36+w-3,yy)],shade)
            if metal:line(k,[(36-w+3,yy+1),(35,yy+2)],light)
            else:
                for xx in range(36-w+3,36+w-2,3):dot(k,xx,yy+1,light)
        if not back:
            line(k,[(32,sh+1),(36,sh+4),(40,sh+1)],bright);dot(k,36,sh+5,shade)
        else:line(k,[(36,sh+1),(36,waist-3)],shade)
        for xx in (36-w+2,36+w-2):dot(k,xx,sh+4,bright)
    # Controlled, temporally stable interior grain; no silhouette or alpha mutation.
    for k,im in images.items(): texture(im,1000+DIRS.index(direction)*37+LAYERS.index(k)*11,7 if k in ('cloth','cloak','leather','iron','base') else 4)
    return images, hands

def main():
    parser=argparse.ArgumentParser();parser.add_argument('--output',type=Path,default=ROOT/'desktop/art/dark_pixel/animation/idle_remaster');args=parser.parse_args()
    OUT=args.output; OUT.mkdir(parents=True,exist_ok=True)
    atlases={k:Image.new('RGBA',(288,288)) for k in LAYERS}; meta=[]
    for f in range(4):
        for j,d in enumerate(DIRS):
            ims,hands=draw_idle(d,f)
            for k,im in ims.items():
                b=im.getchannel('A').getbbox(); assert b and b[0]>=2 and b[1]>=2 and b[2]<=70 and b[3]<=70,(k,d,f,b)
                atlases[k].paste(im,(j*72,f*72))
            b=Image.new('RGBA',(72,72))
            for k in ('base','cloth','skin','hair0'):b.alpha_composite(ims[k])
            box=b.getchannel('A').getbbox(); height=box[3]-box[1];assert 48<=height<=52,(d,f,box)
            meta.append({'direction':d,'frame':f,'cell':[j,f],'body_bbox':list(box),'height_px':height,'world_anchor':[36,41],'left_hand':list(hands[0]),'right_hand':list(hands[1]),'weapon_grip':list(hands[1]),'feet_y':54,'note':'Legacy sword/bow idle grip preserved; left/right labels describe authored slots, not anatomical handedness.'})
    for k,im in atlases.items():
        p=OUT/(k+'.png');im.save(p,optimize=True);q=Image.open(p).convert('RGBA');assert q.tobytes()==im.tobytes();assert set(q.getchannel('A').getdata())=={0,255}
    report={'stage':'ART-CHAR-002/idle','cell':[72,72],'atlas':[288,288],'source_slots':16,'layers':LAYERS,'slots':meta,'checks':{'all_layer_cells_nonempty':True,'binary_alpha':True,'min_cell_margin':2,'body_height_48_52':True,'legacy_grip_coordinates_preserved':True,'godot':'NOT_RUN'},'sha256':{k:hashlib.sha256((OUT/(k+'.png')).read_bytes()).hexdigest() for k in LAYERS}}
    (OUT/'audit.json').write_text(json.dumps(report,indent=2)+'\n')
    print('PASS',len(meta),'cells',len(LAYERS),'layers', min(m['height_px'] for m in meta),max(m['height_px'] for m in meta))

if __name__ == "__main__":
    main()
