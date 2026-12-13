from PIL import Image, ImageDraw
from pathlib import Path
import math, json, hashlib, base64, textwrap, zipfile
import argparse
REPO=Path(__file__).resolve().parents[1]
parser=argparse.ArgumentParser(description='Build VESTIGE D-style provisional character animation atlases (Pillow + NumPy).')
parser.add_argument('--output',type=Path,default=REPO/'desktop/art/dark_pixel/animation')
parser.add_argument('--npc-source',type=Path,default=REPO/'desktop/art/dark_pixel/npc_directions.png')
args=parser.parse_args()
ROOT=args.output; ROOT.mkdir(parents=True,exist_ok=True)
CELL=72; DIRS=['down','left','up','right']
STATES=[('idle',4),('walk',8),('run',8),('melee',8),('ranged',8),('guard',4),('dodge',6),('hit',4),('death',6)]
LAYERS=['base','cloth','skin','hair0','hair1','hair2','cloak','hood','leather','iron','sword','bow','effect']
ROWS=sum(n for _,n in STATES)
atlases={k:Image.new('RGBA',(CELL*4,CELL*ROWS)) for k in LAYERS}
outline='#17191a'; leather='#46382e'; gold='#a18b64'; iron='#606b72'; dark='#292c2e'
def fnum(a): return int(round(a))
def art(state,f,n,direction):
    side=direction in ('left','right'); back=direction=='up'; mirror=direction=='left'
    t=f/max(1,n-1); phase=math.tau*f/n
    bob=0; crouch=0; lean=0; stride=0; reach=0
    if state=='idle': bob=[0,-1,-1,0][f]
    if state in ('walk','run'):
        stride=math.sin(phase)*(4 if state=='walk' else 7); bob=-round(abs(math.sin(phase))*(1 if state=='walk' else 2)); lean=(0 if state=='walk' else 6)
    if state=='melee': lean=[-8,-10,8,15,12,7,3,0][f]; reach=[-4,-6,9,13,11,7,3,0][f]; crouch=[0,1,1,2,2,1,0,0][f]
    if state=='ranged': lean=[-3,-4,-5,-5,-2,3,2,0][f]; reach=[1,3,5,7,8,6,3,0][f]
    if state=='guard': crouch=[1,2,2,1][f]; lean=-4
    if state=='dodge': crouch=[1,5,9,9,5,1][f]; lean=[5,14,24,28,15,5][f]; stride=[2,4,6,6,4,2][f]
    if state=='hit': lean=[-13,-17,-8,-2][f]; crouch=[1,3,2,0][f]
    if state=='death': crouch=[1,3,6,9,11,12][f]; lean=[-6,-16,-35,-52,-68,-83][f]
    # Coordinates are deliberately integer and identical across layers. Side-facing art is mirrored.
    a=math.radians(lean if side or state in ('death','hit','dodge') else lean*.35)
    def xf(x,y):
        x=x-36; y=y-37
        if state=='death':
            yy=x*math.sin(a)+y*math.cos(a)+37+crouch*.85
            xx=x*math.cos(a)-y*math.sin(a)+36
        else:
            xx=x*math.cos(a)-y*math.sin(a)+36
            yy=x*math.sin(a)+y*math.cos(a)+37
        if mirror: xx=71-xx
        return (fnum(xx),fnum(yy))
    layers={k:Image.new('RGBA',(CELL,CELL)) for k in LAYERS}; draws={k:ImageDraw.Draw(im) for k,im in layers.items()}
    def poly(k,points,c): draws[k].polygon([xf(x,y) for x,y in points],fill=c)
    def rect(k,x1,y1,x2,y2,c): poly(k,[(x1,y1),(x2,y1),(x2,y2),(x1,y2)],c)
    def line(k,pts,c,w=1): draws[k].line([xf(x,y) for x,y in pts],fill=c,width=w)
    def dot(k,x,y,c): draws[k].point(xf(x,y),fill=c)
    def limb(k,points,w,c,hi=None,lo=None):
        line(k,points,outline,w+2); line(k,points,c,w)
        if hi: line(k,[(x-1,y) for x,y in points],hi,1)
        if lo: line(k,[(x+1,y) for x,y in points],lo,1)
    shift=bob+crouch*.45; h=9+shift; sh=22+shift; hip=37+shift*.5
    width=5 if side else 8; headx=37 if side else 36
    # footwear and legs: alternating full stride, not just bobbing a fixed image.
    sep=2 if side else 5
    for i,sgn in enumerate([-1,1]):
        x=36+sep*sgn
        foot_x=x+(stride*sgn if side else sgn*(abs(stride)*.35 if state in ('run','dodge') else 0))
        foot_y=54-(max(0,stride*sgn) if not side else max(0,math.cos(phase+math.pi*i)*abs(stride)*.36))
        if state in ('guard','melee','ranged'): foot_x+=sgn*(1 if state=='guard' else abs(reach)*.12); foot_y-=crouch*.25
        if state=='death': foot_y=53-crouch*.35;foot_x+=sgn*2
        knee=(x+(foot_x-x)*.35,44+shift*.25-(54-foot_y)*.4)
        limb('base',[(x,hip),knee,(foot_x,foot_y-5)],4,'#34383a','#575651','#242729')
        limb('base',[(foot_x,foot_y-6),(foot_x,foot_y-2)],5,'#47392d','#79614a','#2e2824')
        rect('base',foot_x-2,foot_y-2,foot_x+(4 if side else 3),foot_y,'#292523')
        line('base',[(foot_x-2,foot_y-2),(foot_x+2,foot_y-2)],'#7e674e')
        dot('base',foot_x-1,foot_y-4,'#ac9470')
    # Cloak: layered independently and occludes armour when facing up.
    hem=45+shift*.3
    poly('cloak',[(36-width-2,sh),(36+width+2,sh),(36+width+5,hem-1),(36+2,hem+1),(36-2,hem-2),(36-width-5,hem)],'#1d2829')
    poly('cloak',[(36-width,sh+1),(36+width,sh+1),(36+width+3,hem-2),(37,hem-1),(35,hem-4),(36-width-3,hem-2)],'#404c48')
    poly('cloak',[(36-width+1,sh+3),(34,sh+2),(32,hem-4),(36-width-2,hem-1)],'#5c6659')
    poly('cloak',[(37,sh+2),(36+width-1,sh+3),(36+width+2,hem-3),(39,hem-2)],'#303d3b')
    for i in range(3): line('cloak',[(36-width+i*3,sh+4),(36-width-1+i*3,hem-4-i%2)],'#293635')
    # torso silhouette + grayscale cloth layers, tinted at runtime.
    poly('cloth',[(36-width,sh),(36+width,sh),(36+width+1,sh+6),(41 if not side else 39,hip+3),(31 if not side else 33,hip+3),(36-width-1,sh+6)],'#272727')
    poly('cloth',[(36-width+1,sh+1),(36+width-1,sh+1),(36+width,sh+6),(40 if not side else 38,hip+2),(32 if not side else 34,hip+2),(36-width,sh+6)],'#c7c7c7')
    poly('cloth',[(36-width+1,sh+2),(35,sh+2),(34,hip),(36-width+2,hip+1)],'#eeeeee')
    poly('cloth',[(37,sh+2),(36+width-1,sh+2),(36+width-1,sh+7),(39,hip+1),(36,hip)],'#858585')
    line('cloth',[(35,sh+4),(34,hip)],'#777777');line('cloth',[(36-width+2,sh+8),(36-width+3,hip)],'#a5a5a5')
    for i in range(3): line('cloth',[(32+i*3,hip-3-i%2),(33+i*3,hip-2-i%2)],'#888888')
    # Arms have independently animated joints; near arm handles actual weapon location.
    arms=[]
    for sgn in [-1,1]:
        sx=36+width*sgn; sy=sh+2
        swing=(stride*.75*sgn if side else -stride*.5*sgn)
        hx=sx+(sgn*2 if not side else swing*.45); hy=sh+15+swing*.5
        if state=='melee':
            if sgn==1:
                hx=36+(width+4+reach*.75 if side else width+3+reach*.45)
                hy=sh+10+reach*.42*(-1 if back else 1)
            else: hx=sx-2;hy=sh+10-reach*.12
        elif state=='ranged':
            hx=36+(width+reach+3 if sgn==1 else 1+reach*.7);hy=sh+3+(sgn==-1)*3
        elif state=='guard': hx=36+sgn*(width*.4+1);hy=sh+5
        elif state=='dodge': hx=sx+sgn*2;hy=sh+9
        elif state=='hit': hx=sx+sgn*4;hy=sh+7
        elif state=='death': hx=sx+sgn*(3+f*.7);hy=sh+10
        elbow=((sx+hx)*.5+sgn*1.5,(sy+hy)*.5+1)
        arms.append((hx,hy))
        limb('cloth',[(sx,sy),elbow,(hx,hy-2)],4,'#a5a5a5','#dedede','#737373')
        limb('base',[(hx,hy-3),(hx,hy-1)],4,'#52483b','#a89169')
        limb('skin',[(hx,hy-1),(hx,hy+1)],3,'#c7c7c7','#f1f1f1','#8d8d8d')
    # Face and neck; up-facing head has no eyes, side has single profile eye.
    rect('skin',headx-2,sh-4,headx+2,sh,'#b3b3b3')
    poly('skin',[(headx-4,h),(headx+4,h),(headx+6,h+4),(headx+5,h+9),(headx+2,h+12),(headx-3,h+12),(headx-5,h+8),(headx-6,h+4)],'#343434')
    poly('skin',[(headx-3,h+1),(headx+3,h+1),(headx+5,h+4),(headx+4,h+9),(headx+2,h+11),(headx-2,h+11),(headx-4,h+8),(headx-5,h+4)],'#c5c5c5')
    if not back:
        poly('skin',[(headx-3,h+3),(headx+2,h+2),(headx+3,h+5),(headx+1,h+7),(headx-3,h+7)],'#ededed')
        if side:
            dot('skin',headx+3,h+5,'#242424');dot('skin',headx+5,h+7,'#dddddd');line('skin',[(headx+2,h+9),(headx+4,h+9)],'#707070')
        else:
            for xx in [headx-2,headx+2]:
                dot('skin',xx,h+5,'#404040' if state=='idle' and f==2 else '#202020')
                dot('skin',xx,h+4,'#6c6c6c')
            dot('skin',headx,h+7,'#f8f8f8');line('skin',[(headx-1,h+9),(headx+1,h+9)],'#777777')
    # Three individual hair silhouettes, grayscale tintable.
    for i in range(3):
        k='hair'+str(i)
        poly(k,[(headx-6,h+4),(headx-6,h+1),(headx-4,h-2),(headx,h-3-(1 if i==2 else 0)),(headx+4,h-2),(headx+6,h),(headx+6,h+4),(headx+3,h+4),(headx+1,h+1),(headx-1,h+3),(headx-4,h+4)],'#303030')
        poly(k,[(headx-5,h+1),(headx-3,h-1),(headx,h-2-(1 if i==2 else 0)),(headx+3,h-1),(headx+5,h+1),(headx+2,h+2),(headx,h),(headx-3,h+2)],'#a9a9a9')
        line(k,[(headx-4,h),(headx-1,h-1),(headx+2,h-1)],'#e0e0e0')
        line(k,[(headx+1,h),(headx+4,h+2)],'#777777')
        if back:
            poly(k,[(headx-5,h+2),(headx+5,h+2),(headx+4,h+10),(headx,h+12),(headx-4,h+10)],'#808080');line(k,[(headx-3,h+3),(headx-2,h+10)],'#c7c7c7');line(k,[(headx+2,h+3),(headx+1,h+11)],'#535353')
        elif side: poly(k,[(headx-5,h+2),(headx-1,h+2),(headx-1,h+8),(headx-4,h+10),(headx-5,h+6)],'#747474')
        else: rect(k,headx-5,h+3,headx-4,h+7,'#777777');rect(k,headx+4,h+3,headx+5,h+6,'#666666')
        if i==1:
            poly(k,[(headx-5,h+4),(headx-3,h+5),(headx-4,h+13),(headx-6,h+14),(headx-6,h+7)],'#777777');poly(k,[(headx+4,h+4),(headx+6,h+5),(headx+6,h+13),(headx+3,h+12)],'#686868')
        if i==2: poly(k,[(headx-1,h-2),(headx+1,h-5),(headx+3,h-3),(headx+5,h-2),(headx+2,h)],'#b9b9b9')
    # hood, independent head equipment; face aperture remains transparent.
    poly('hood',[(headx-8,h+5),(headx-7,h-1),(headx-4,h-4),(headx+4,h-4),(headx+7,h),(headx+8,h+6),(headx+6,h+12),(headx+3,h+13),(headx+4,h+3),(headx+1,h),(headx-3,h),(headx-5,h+4),(headx-4,h+13),(headx-7,h+12)],'#202a2d')
    line('hood',[(headx-6,h+5),(headx-5,h),(headx-3,h-2),(headx+3,h-2),(headx+6,h+1)],'#647675',2)
    line('hood',[(headx-6,h+7),(headx-5,h+12)],'#435655',2)
    if back: poly('hood',[(headx-5,h),(headx+5,h),(headx+6,h+10),(headx,h+13),(headx-6,h+10)],'#38494b');line('hood',[(headx-3,h+1),(headx-2,h+10)],'#657977',2)
    # Belt and outfit hardware, armor independent overlay.
    if not back:
        line('base',[(36-width+1,hip-1),(36+width-1,hip-1)],'#403329',3);line('base',[(36-width+1,hip-2),(36+width-1,hip-2)],'#8d7450');rect('base',35,hip-2,37,hip,'#c0a475');dot('base',36,hip-1,'#514638')
    for k,c,hi,lo in [('leather','#70523a','#a58154','#46352b'),('iron','#69757b','#aab4b3','#3d484e')]:
        poly(k,[(36-width,sh),(36+width,sh),(36+width+2,sh+4),(36+width-1,sh+13),(40 if not side else 38,hip-1),(32 if not side else 34,hip-1),(36-width+1,sh+13),(36-width-2,sh+4)],outline)
        poly(k,[(36-width+1,sh+1),(36+width-1,sh+1),(36+width,sh+4),(36+width-2,sh+12),(40 if not side else 38,hip-2),(32 if not side else 34,hip-2),(36-width+2,sh+12),(36-width,sh+4)],c)
        poly(k,[(36-width+1,sh+1),(35,sh+2),(34,sh+11),(36-width+2,sh+11)],hi)
        poly(k,[(37,sh+2),(36+width-1,sh+2),(36+width-1,sh+8),(39,sh+12)],lo)
        line(k,[(36-width+1,sh+3),(36-width+2,sh+12)],hi);line(k,[(36+width-1,sh+3),(36+width-2,sh+12)],lo)
        for yy in [sh+6,sh+10,sh+13]: line(k,[(36-width+2,yy),(36+width-2,yy)],lo)
        if not back:
            line(k,[(36-width+1,sh+2),(36+width-2,sh+11)],'#a58b60' if k=='leather' else '#c6c7b5',1)
            dot(k,36-width+2,sh+4,'#d0b181');dot(k,36+width-2,sh+4,'#d0b181')
        else: line(k,[(36,sh+2),(36,hip-3)],lo)
    # Attack weapon poses and idle holstered grip are true individual frame layers.
    hx,hy=arms[1]
    if state=='death': hx,hy=arms[1]
    if state=='melee':
        if side: theta=[-2.0,-2.5,-.4,.15,.65,1.0,1.1,-1.2][f]
        elif back: theta=[-.9,-1.1,-1.6,-1.85,-2.1,-2.4,-1.8,-1.1][f]
        else: theta=[-1.6,-2.3,.75,1.4,1.85,2.1,1.1,-1.2][f]
    elif state=='guard': theta=-1.05 if side else -2.35
    elif state=='death': theta=.5
    else: theta=-1.35 if side else -1.6
    dx,dy=math.cos(theta),math.sin(theta); tip=(hx+dx*18,hy+dy*18); root=(hx+dx*3,hy+dy*3); nx,ny=-dy,dx
    line('sword',[(hx-dx*4,hy-dy*4),root],outline,4);line('sword',[(hx-dx*3,hy-dy*3),root],'#76573d',2)
    poly('sword',[(root[0]+nx*2,root[1]+ny*2),(tip[0],tip[1]),(root[0]-nx*2,root[1]-ny*2)],'#273239')
    line('sword',[root,tip],'#a0b0b4',2);line('sword',[(root[0]+nx,root[1]+ny),(tip[0],tip[1])],'#d2d7cb')
    line('sword',[(root[0]-nx*4,root[1]-ny*4),(root[0]+nx*4,root[1]+ny*4)],'#9e8051',2)
    dot('sword',hx-dx*3,hy-dy*3,'#c7ad78')
    # Bow body and tension string; no change to authoritative projectile rule.
    pull=[1,3,5,7,6,2,1,1][f] if state=='ranged' else 1
    rot=0 if side else (-math.pi/2 if back else math.pi/2)
    # Local grip is (5, 0). Pin that point to the same animated hand as
    # the sword, including up/down rotation, before the shared body transform.
    bx,by=hx-5*math.cos(rot),hy-5*math.sin(rot)
    def bow_pt(x,y): return (bx+x*math.cos(rot)-y*math.sin(rot),by+x*math.sin(rot)+y*math.cos(rot))
    pts=[bow_pt(x,y) for x,y in [(-3,-12),(3,-9),(6,-4),(6,4),(3,9),(-3,12)]]
    line('bow',pts,outline,3);line('bow',pts,'#806746',2);line('bow',pts,'#c1a06b',1)
    line('bow',[pts[0],bow_pt(-pull,0),pts[-1]],'#c8c0a1');line('bow',[bow_pt(5,-2),bow_pt(5,2)],'#64503b',3)
    if state=='ranged' and f<5: line('bow',[bow_pt(-pull,0),bow_pt(16,0)],'#d0c29e');dot('bow',*bow_pt(16,0),'#b9c9c8')
    # Readable short visual effect frames, rendered only for the corresponding state.
    if state=='melee' and 2<=f<=4:
        for j in range(7):
            th=theta+(j-3)*.17;rr=20+j*.5
            dot('effect',hx+math.cos(th)*rr,hy+math.sin(th)*rr,'#dbc79a' if j%2==0 else '#ae8d57')
    if state=='guard':
        for j in range(15):
            th=math.pi+j*math.pi/14; dot('effect',36+math.cos(th)*13,40+math.sin(th)*9,'#83a4ad' if (j+f)%3 else '#c5d5cd')
    if state=='dodge':
        for j in range(7): dot('effect',23-j,43+(j%3),'#687e83' if (j+f)%2 else '#94a1a0')
    if state=='hit':
        for j in range(4):
            th=j*math.tau/4+f*.2;dot('effect',36+math.cos(th)*(9+f),sh+math.sin(th)*(9+f),'#e1c49b')
    return layers

row=0
for state,n in STATES:
    for f in range(n):
        for col,direction in enumerate(DIRS):
            for k,im in art(state,f,n,direction).items(): atlases[k].paste(im,(col*CELL,row*CELL))
        row+=1
# Palette optimization exact RGB colors (the renderer tints grayscale masks at runtime).
for k,im in atlases.items():
    p=ROOT/(k+'.png')
    # Lossless indexed palette: exact colors and binary transparency, no quantization.
    import numpy as np
    ar=np.array(im); flat=ar.reshape(-1,4); colors,idx=np.unique(flat,axis=0,return_inverse=True)
    assert len(colors)<=256 and np.all((colors[:,3]==0)|(colors[:,3]==255))
    pal=Image.fromarray(idx.reshape(ar.shape[:2]).astype('uint8'),'P');pal.putpalette(colors[:,:3].flatten().tolist()+[0]*(768-3*len(colors)))
    pal.info['transparency']=bytes(colors[:,3]);pal.save(p,optimize=True,bits=4 if len(colors)<=16 else 8)
    assert Image.open(p).convert('RGBA').tobytes()==im.tobytes()
    # Ensure decode, size and nonzero alpha. Blank effects on non-effect rows are intentional.
    q=Image.open(p).convert('RGBA'); assert q.size==(CELL*4,CELL*ROWS) and q.getchannel('A').getbbox()
# NPC walk atlas: animate bottom legs, preserve head/coat; move existing frame's upper body by small bob.
source=Image.open(args.npc_source).convert('RGBA')
npc=Image.new('RGBA',(128,52*32))
for i in range(4):
    for col,d in enumerate(DIRS):
        cell=source.crop((col*32,i*52,col*32+32,i*52+52))
        for f in range(8):
            dst=Image.new('RGBA',(32,52)); stride=math.sin(f*math.tau/8); bob=-int(abs(stride)>.65)
            upper=cell.crop((0,0,32,38));dst.alpha_composite(upper,(0,bob))
            for j,(x0,x1) in enumerate([(0,16),(16,32)]):
                leg=cell.crop((x0,38,x1,52));dx=int(round(stride*(1 if j==0 else -1)*1.5)) if d in ('left','right') else 0;dy=-int(round(max(0,stride*(1 if j==0 else -1))*2))
                dst.alpha_composite(leg,(x0+dx,38+dy))
            npc.paste(dst,(col*32,(i*8+f)*52))
npc.save(ROOT/'npc_walk.png',optimize=True)
# Preview: actual frames from same compositing layers, no mockup.
preview=Image.new('RGB',(4*242+142,9*184+32),'#202529'); dr=ImageDraw.Draw(preview)
from PIL import ImageFont
try: font=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',20)
except: font=ImageFont.load_default()
row=0
for i,(state,n) in enumerate(STATES):
    dr.text((12,18+i*184),state.upper(),font=font,fill='#d1bda0')
    for j,d in enumerate(DIRS):
        for q,f in enumerate([0,n//4 if state in ('walk','run') else n//2]):
            im=Image.new('RGBA',(72,72)); pos=(j*72,(row+f)*72,j*72+72,(row+f+1)*72)
            for k in (['base','cloth','skin','hair0','leather','cloak','sword','effect'] if d=='up' else ['cloak','base','cloth','skin','hair0','leather','sword','effect']):
                if state=='ranged' and k=='sword': k='bow'
                lay=atlases[k].crop(pos)
                if k in ['cloth','skin','hair0']:
                    from PIL import ImageChops
                    tint={'cloth':(147,131,110),'skin':(225,181,141),'hair0':(146,139,125)}[k]
                    alpha=lay.getchannel('A'); lay=ImageChops.multiply(lay.convert('RGB'),Image.new('RGB',lay.size,tint)).convert('RGBA');lay.putalpha(alpha)
                im.alpha_composite(lay)
            scaled=im.resize((144,144),Image.Resampling.NEAREST)
            preview.paste(scaled,(115+j*242+q*118,i*184+38),scaled)
    row+=n
preview.save(ROOT/'preview.png')
# Actual 224-frame data audit: each complete state/direction row must have nonempty body and multiple distinct frames.
row=0;audit={}
for state,n in STATES:
    counts=[]
    for col in range(4):
        hashes=set()
        for f in range(n):
            cell=(col*CELL,(row+f)*CELL,(col+1)*CELL,(row+f+1)*CELL)
            h=hashlib.sha256()
            for k in ['base','cloth','skin','hair0','sword' if state!='ranged' else 'bow','effect']:
                layer=atlases[k].crop(cell);h.update(layer.tobytes())
                if k=='base': assert layer.getchannel('A').getbbox()
            hashes.add(h.hexdigest())
        counts.append(len(hashes))
    audit[state]={'slots_per_direction':n,'distinct_by_direction':counts}
    row+=n
print('AUDIT',json.dumps(audit))
(ROOT/'audit.json').write_text(json.dumps(audit,indent=2))
