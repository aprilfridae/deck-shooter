"""Hex / Meridian Interchange. Blender Z up. The preserved play volume is 184 x 104."""
import math as m
import random
from mathutils import Vector
views=[((-56,-36,20),(25,9,42)),((58,16,21),(-22,-20,36)),((-24,2,6),(8,33,24))]
tau=m.tau

def build(b):
    rng=random.Random(227)
    pick,rand=rng.choice,rng.uniform
    box,rod=b.box,b.rod
    # A facade frame. X is horizontal along the wall, Y is depth behind it.
    def wall(x,y,angle):
        c,s=m.cos(angle),m.sin(angle)
        def at(u,d,z):
            return (x+c*u-s*d,y+s*u+c*d,z)
        def panel(u,d,z,w,t,h,mat,tilt=0):
            box(at(u,d,z),(w,t,h),mat,rz=angle,ry=tilt)
        def label(u,d,z,w,h,text,mat):
            panel(u,d,z,w,.21,h,'dark')
            b.sign(at(u,d-.137,z),w*.88,h*.68,text,mat,angle)
        return at,panel,label

    b.group='01  Drowned financial district'
    # Different elevations, setbacks and profiles break the horizon.
    for i in range(37):
        a=i*tau/37+rand(-.04,.04)
        r=rand(165,315)
        x,y=m.cos(a)*r,m.sin(a)*r
        w=rand(24,52)
        h=rand(85,228)
        if i in (2,14,24,34): h+=86
        at,p,l=wall(x,y,a-m.pi/2)
        p(0,17,h/2,w,34,h,pick(['metal','soot','concrete','blue']))
        p(-.31*w,-2,h*.48,w*.28,5,h*.96,'dark')
        p(.15*w,-.6,h*.48,w*.52,1.5,h*.92,'glass')
        for j in range(4,int(h/9)):
            if rng.random()<.2: continue
            p(w*.15,-1.65,j*9,w*.52,.65,1.05,pick(['chrome','dark','metal']))
            if rng.random()<.2: p(w*.18,-1.48,j*9+2,rand(2,8),.4,1,'lit')
        for k in range(3):
            p((k-1)*w*.28,9,h+rand(1,2),w*.26,16,rand(4,20),'soot')
        if i%3==0:
            p(-w*.27,-4.7,h*.73,1.1,1.4,h*.53,'teal' if i%2 else 'amber')
            rod(at(-7,8,h),at(-6,8,h+28),.44,'chrome')
            p(-6,8,h+28,1,1,1,'amber')
    b.group='02  Hospital spire and ruined lift core'
    for sign in (-1,1):
        at,p,l=wall(sign*129,sign*18,-sign*m.pi/2)
        hue='teal' if sign==1 else 'amber'
        p(-13,16,82,16,37,164,'soot')
        p(-14,-3,89,9,2,145,'glass')
        for col in range(4):
            p(-20+4*col,-4.3,86,1,4,155,'chrome')
        for k in range(14):
            z=69+k*7
            cut=rand(14,30) if k>=8 else 30
            p(cut/2-7,12,z,cut,28,1.4,'concrete',rand(-.13,.13) if k>=10 else 0)
            if k<8:
                p(8,1,z+3,30,3,5,'glass')
                p(4,-.66,z+3,15,.5,.8,pick(['dark',hue,'chrome']))
            else:
                for j in range(3):
                    p(-5+j*6,2,z+3,.8,1,6.7,'rust',rand(-.18,.18))
        p(-13,-6.3,139,2,1.45,42,hue)
        p(-13,9,170,9,14,17,'metal')
        for u in (-16,-10):
            rod(at(u,7,166),at(u,7,197+u),.38,'chrome')
        for z in (81,88,95):
            p(18,-2,z,7,4,4,'ochre')
    b.group='03  Residential blocks'
    for side in range(4):
        angle=side*m.pi/2
        is_end=side%2
        depth=92 if is_end else 52
        span=104 if is_end else 184
        at,p,label=wall(-m.sin(angle)*depth,m.cos(angle)*depth,angle)
        n=3 if is_end else 5
        width=span/n
        for j in range(n):
            u=(j+.5)*width-span/2
            floors=rng.randint(3,7)
            h=40+floors*9
            tone=pick(['brick','limestone','concrete','soot','tile'])
            trim=pick(['chrome','concrete','dark'])
            hue='amber' if at(u,0,0)[0]<0 else 'teal'
            setback=rand(2.5,7)
            breach = (side+j)%3==1 and not (is_end and j==1)
            solid = floors-2 if breach else floors
            top = 40+9*solid
            p(u,setback+10,top/2,width-.42,20,top,tone)
            p(u+width*.39,setback-1,h*.5+19,3,2.4,h-37,trim)
            if breach:
                rubble=random.Random(100*side+j)
                p(u+6,setback+16,top+9,19,7,18,'soot')
                for story in (0,1):
                    z=top+story*9
                    p(u+3,setback+8,z,28,17,1,'concrete')
                    p(u-9,setback+5,z-1,11,9,1.16,'limestone',-.2)
                    for col in (-6,3,12):
                        p(u+col,setback+3,z+4.3,1,1,9.8,'rust',.05*story)
                    for n in range(9):
                        p(u+rubble.uniform(-9,9),setback+rubble.uniform(1,11),z+1.1,
                          rubble.uniform(.8,4),2,1.3,rubble.choice(['soot','concrete','brick']),rubble.uniform(-.5,.5))
                    for n in range(6):
                        rod(at(u-10+n,setback+1,z),at(u-10.5+n,setback-2,z-2-n%3),.061,'rust')
                p(u+7,setback+9,h-.2,18,13,1.6,'concrete',-.09)
            else:
                p(u,setback+5,h+1,width,15,2,'soot')
            for k in range(floors):
                z=44.7+9*k
                if k>=solid: continue
                p(u-1,setback-.25,z,width-6.5,.6,5.7,'glass')
                p(u-1,setback-.68,z-3,width-5,.93,.55,'chrome')
                for c in (-.29,-.09,.11,.31):
                    x=u+c*width-1
                    p(x-3.3,setback-.65,z,.61,.8,6,tone)
                    if rng.random()<.27:
                        p(x,setback-.64,z,rand(2.4,5.5),.3,4.4,pick(['lit','lit','dark','chrome']))
                if (j+k)%3==0:
                    p(u-4,setback-2,z-3.1,18,4,.65,trim)
                    p(u-4,setback-3.8,z-1.8,18,.4,2.2,'metal')
                    p(u-4,setback-3.8,z-.63,18,.45,.19,'chrome')
                    p(u+10,setback-1.3,z,4,2,2.6,'white')
                    p(u+10,setback-2.37,z,3,.18,1.9,'soot')
            # Roof-level plant, vent cowls and water tanks.
            if not breach: p(u-5,setback+7,h+4.7,10,11,6,'concrete')
            rod(at(u+7,setback+8,h-.8),at(u+7,setback+8,h+9),4,'metal')
            for z in (h+3,h+8):
                rod(at(u+7,setback+8,z),at(u+7,setback+8,z+.34),4.2,'rust')
            if is_end and j==1: continue
            # Armoured street frontage cut into the surviving concrete.
            low=at(u,0,0)
            on_ramp=abs(low[0])>38 and low[0]*low[1]>0 and not is_end
            if not on_ramp:
                p(u,-.043,7.6,width-3,.12,14.8,'soot')
                p(u-3,-.127,6.6,width-13,.08,11.9,'dark')
                for a in range(7):
                    p(u-3,-.19,1.6+a*1.54,width-14,.09,1.4,'metal' if a%2 else 'blue')
                p(u+width*.35,-.12,6.1,4.8,.12,11.8,'glass')
                p(u+width*.35,-.209,10,3,.07,.43,hue)
                for dx in (-1,1):
                    p(u+dx*(width/2-1.3),-.11,8,1.45,.26,16,'limestone')
                # Shutter keys, sill and segmented caution stripe at pedestrian height.
                p(u-3,-.215,.36,width-12,.12,.7,'rust')
                p(u+width*.35,-.21,6.2,2.56,.14,1.8,'metal')
                p(u+width*.35,-.31,6.5,1.83,.1,.37,'lit')
                for notch in range(5):
                    p(u-7+notch*1.23,-.27,3.2,.57,.09,.85,'paint',.38)
                if (j+side)%2==0:
                    p(u-3,-.29,11,width-14,.13,.47,'rust',.04)
                    for dx in (-5,4):
                        p(u-3+dx,-.29,6.5,.6,.14,11.8,'soot',-.19)
            # Several fractured ledges reveal the rusted armature behind the fascia.
            if breach:
                for k in range(7):
                    p(u-10+3*k,-1.17,37.5+1.06*m.sin(k),2.9,3,2.4,'concrete',.38*m.cos(k))
                    rod(at(u-10+3*k,-2,37.9),at(u-9+3*k,-4,34.2+1.35*m.cos(k)),.09,'rust')
                p(u-3,-2.67,35,18,.8,1.8,'ochre',-.24)
            p(u,-1.75,19,width-.8,3.7,1.12,trim)
            p(u,-3.5,19.6,width-.6,.27,1.5,'rust')
            p(u,-2.9,18.4,width*.52,.3,.18,hue)
            p(u,-.35,30,width-4,.8,9,'glass')
            for col in range(-2,3):
                p(u+col*6.3,-.94,30,.7,1.3,9.6,'limestone')
            p(u,-1.1,26,width-3,2.5,.56,'chrome')
            if j%2==0:
                title=['PORT AUTHORITY','CIVIC HOTEL','NORTH LINE','MIRA CLINIC','UNION BANK','TRANSFER','EAST MARKET','POST OFFICE'][(side*3+j)%8]
                for mount in (-8,8):
                    p(u+mount,-.53,22.6,.68,1.26,4.7,'metal')
                label(u,-1.18,22.6,width-6,4.2,title,'lit' if j==2 else 'white')
            else:
                for mount in (-11,-1):
                    p(u+mount,-1.38,30,.57,1.53,6.4,'metal')
                label(u-6,-2.12,30,15,6.6,'AUX   0'+str(side+1),hue)
            for z in (36.6,38):
                rod(at(u-width*.49,-1,z),at(u+width*.49,-1,z),.36,'rust')
            # Rainwater leader with dislocated elbow.
            x=u-width*.46
            rod(at(x,-1,19),at(x,-1,37),.44,'metal')
            rod(at(x,-1,37),at(x,setback,42),.46,'metal')
        if is_end:
            for u in (-25,25):
                p(u,-1,23,3,2.1,19,'soot')
                for v in (-1,1):
                    p(u+v*1.08,-2.2,24,.34,.54,16,'rust')
        else:
            for i in (-1,1):
                for offset in (0,1.6):
                    prev=None
                    for j in range(10):
                        q=j/9
                        v=at(i*(12+66*q),-4-offset,38-4*m.sin(q*m.pi)+offset*.6)
                        if prev: rod(prev,v,.103,'cable')
                        prev=v
    rail(b)
    import collapse
    b.group='04b  Broken span'
    collapse.build(b)
    ground(b,wall,rng)

def rail(b):
    b.group='04  Line 8 // severed north viaduct'
    p,r=b.box,b.rod
    for y in (25,35):
        p((-31,y,32),(160,1.6,3.3),'soot')
        p((-31,y,31),(160,1.88,.46),'rust')
        p((-31,y,33.6),(160,1.83,.55),'chrome')
        for x in range(-107,48,8):
            p((x,y,32),(.65,1.9,3.3),'metal')
        for j in range(6):
            r((49,y,31+j*.5),(52+j%3,y+.4*m.sin(j),30+.52*j),.12,'rust')
    p((-31,30,34),(160,13,.86),'concrete')
    for x in (-79,-34,10,42):
        p((x,39,30),(4,27,2.6),'metal')
        r((x,52,22),(x,27,30),1,'rust')
        r((x,52,56),(x,37,35),.38,'dark')
        p((x,51,39),(5,3,35),'concrete')
    for y in (27,33):
        p((-31,y,34.75),(160,.32,.68),'rust')
    for index,x in enumerate((-75,-35,5)):
        # Railway car enamel panels, inset sealed doors, vestibules, trucks, HVAC.
        p((x,30,41),(38,9.6,9.5),'ceramic')
        p((x,30,36.5),(38.6,9.8,1.2),'blue')
        p((x,30,46),(36,8.9,.9),'metal')
        p((x,30,46.8),(14,6,.94),'white')
        p((x,30,47.4),(10,4,.33),'soot')
        if index<2: p((x+20,30,41),(2.1,8,8.5),'cable')
        for side in (-1,1):
            y=30+side*4.86
            p((x,y,42),(37,.22,3.6),'dark')
            p((x,y,38),(38,.27,1.34),'ochre')
            for dx in (-16,-7,-2.4,2.4,7,16):
                p((x+dx,y+side*.16,42),(3.88,.19,2.94),'glass' if (dx+index)%3 else 'lit')
            for dx in (-11.8,11.8):
                p((x+dx,y+side*.29,41),(4.65,.24,8.32),'metal')
                for j in (-1,1):
                    p((x+dx+j*1.12,y+side*.45,41),(2.08,.12,8),'tile')
                    p((x+dx+j*1.12,y+side*.53,42),(1.57,.09,3.5),'dark')
                r((x+dx,24.88,35.77),(x+dx,35.12,35.77),.87,'cable')
        b.sign((x,25,39.5),12,.96,'08   MERIDIAN','blue')
    p((24.1,30,42),(.33,8.5,4.8),'glass')
    for y in (26.6,33.4): p((24.15,y,38.4),(.38,1.42,.77),'amber')
    for x in range(-95,39,22):
        p((x,23.7,42),(.38,.38,17),'metal')
        p((x,27.4,50),(.36,8,.36),'metal')
    for y in (28,31): r((-100,y,49),(38,y,49),.089,'cable')

def ground(b,wall,rng):
    b.group='05  Municipal paving and tram stops'
    p=b.box
    for sign in (-1,1):
        # Cracked apron flush with the original sloped access. No added step or obstacle.
        for i in range(7):
            p((sign*50,sign*(27.02),1.02+i*1.96),(13.86,.085,1.91),'soot' if i%2 else 'metal')
        p((sign*50,sign*26.94,10),(13.85,.15,1.16),'ochre')
        for x in (44,56):
            p((sign*x,sign*26.88,6.87),(.54,.33,13.73),'dark')
        b.sign((sign*50,sign*26.82,6.6),9.5,1.63,'UPLINK','white',0 if sign==1 else m.pi)
        for y in (-20,20):
            p((sign*66,y,.012),(48,.53,.036),'paint')
            p((sign*66,y+1,.012),(48,.17,.034),'white')
            for j in range(7):
                p((sign*(46+j*1.13),y*.82,.021),(.62,4.8,.04),'limestone')
        for y in (-24,24):
            p((sign*67,y,.01),(43,1.1,.026),'dark')
            for i in range(12):
                p((sign*(46+i*3.77),y,.035),(.23,1,.05),'chrome')
        for x in (-86,-69,-61,-41):
            p((x,sign*29,.01),(.09,44,.024),'soot')
        for j in range(21):
            x,y=rng.uniform(-89,89),sign*rng.uniform(47,51)
            s=rng.uniform(.25,1.6)
            if x*y<=0: p((x,y,s*.13),(s,s*.68,s*.32),rng.choice(['limestone','concrete','brick']),rz=rng.random()*6,ry=rng.random()*.24)
    for k in range(6):
        a=m.radians(30+60*k)
        at,face,label=wall(32*m.cos(a),32*m.sin(a),a-m.pi/2)
        hue='teal' if k in (0,1,5) else 'amber'
        for d in (-1,1):
            face(0,1.87*d,2,27,.17,.66,'tile')
            for i in range(-2,3):
                face(i*5,1.91*d,2,.08,.2,.72,'dark')
        label(0,-1.84,12.3,12,2.9,['CENTRAL','LINE 08','WEST QUAY','CIVIC','SOUTH','EAST QUAY'][k],'white')
    b.group='06  Route proxies // Blender preview only'
    b.export=False
    p((0,0,-.51),(188,108,1.02),'tar')
    for s in (-1,1):
        p((0,s*53,19.5),(184,2,39),'concrete')
        p((s*93,0,19.5),(2,108,39),'concrete')
        p((s*91.4,0,46),(1.5,34,43),'dark')
        p((s*90.49,0,29),(.44,31,1),'teal' if s==1 else 'amber')
        b.sign((s*90.4,0,46),28,25,'02' if s==1 else '01','limestone',-s*m.pi/2)
        p((s*52,0,6.25),(2,28,12.5),'soot')
        p((s*50,s*39.5,7),(14,25,14),'concrete')
        p((s*67.5,s*39.5,6.8),(25.24,25,.4),'soot',ry=s*m.atan2(14,21))
    for k in range(6):
        a=m.radians(30+60*k)
        at,face,label=wall(32*m.cos(a),32*m.sin(a),a-m.pi/2)
        face(0,0,1.9,29,3.5,3.8,'soot')
        face(0,0,11.2,29,3.5,7.6,'concrete')
        for u in (-12.625,0,12.625): face(u,0,5.6,7.5 if not u else 3.75,3.5,3.6,'soot')
        face(0,0,15.08,28,.32,.16,'teal' if k in (0,1,5) else 'amber')
