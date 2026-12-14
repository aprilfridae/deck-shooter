"""Meridian exchange / sheltered concourse at the head of the flooded docks."""
import bpy
import math as m
from mathutils import Vector

views=[((37,-66,12),(-5,-66,19)),((-14,-43,12),(4,-96,19)),((-84,-72,12),(-5,-61,20)),((42,-16,21),(92,31,20))]
pi=m.pi

def build(b):
    box,rod,sign=b.box,b.rod,b.sign
    b.group='01  Tide clock'
    def polar(a,r,z):
        return r*m.cos(a),-66+r*m.sin(a),z
    # An open core leaves the original rain shaft intact. The clock can be read from all four approaches.
    for i in range(32):
        a=2*pi*i/32
        for z,r,w,h,mat in [(21.6,8.6,.65,.49,'chrome'),(22.1,8.6,.38,.22,'teal'),(24,8.5,.54,3.52,'dark'),(26.1,8.7,1.03,.52,'ochre'),(30,7,.52,.74,'metal')]:
            box(polar(a,r,z),(w,r*.201,h),mat,rz=a)
        box(polar(a,8.84,23.5),(.22,.18,2 if i%4==0 else .88),'white',rz=a)
        if i%4==0:
            rod(polar(a,8.4,26),polar(a,7,30),.23,'chrome')
            rod(polar(a,7,30),polar(a,10,41),.12,'cable')
        if i%8: continue
        n=Vector((m.cos(a),m.sin(a),0))
        t=Vector((-m.sin(a),m.cos(a),0))
        center=Vector(polar(a,9,24))
        rod(center-n,center+n*.33,3.91,'metal')
        rod(center+n*.32,center+n*.45,3.65,'opal')
        for j in range(12):
            theta=pi*j/6
            offset=t*m.sin(theta)+Vector((0,0,m.cos(theta)))
            rod(center+n*.51+offset*2.84,center+n*.51+offset*3.4,.14,'dark')
        for v in (t*1.58+Vector((0,0,1.1)),-t*2.54+Vector((0,0,1.67))):
            rod(center+n*.6,center+n*.6+v,.16,'dark')
        rod(center+n*.55,center+n*.91,.33,'ochre')
    for i in range(48):
        a=i*pi/24
        box(polar(a,11,6.012),(.26,1.43,.05),'paint',rz=a)
        if i%3==0: box(polar(a,12,6.02),(1.26,.24,.055),'chrome',rz=a)

    b.group='02  Riveted galleries'
    # Gallery coordinates are relative to the concourse crossing.
    for arm in range(4):
        a=arm*pi/2
        c,s=m.cos(a),m.sin(a)
        def loc(u,v,z): return (c*u-s*v,-66+s*u+c*v,z)
        def panel(u,v,z,x,y,h,mat,tilt=0):
            box(loc(u,v,z),(x,y,h),mat,rz=a,rx=tilt)
        length=113 if arm%2==0 else 45
        ribs=[22,40,58,76,94,111] if length>50 else [22,39]
        for u in ribs:
            for k in range(14):
                angle=pi*(k+.5)/14
                y,z=m.cos(angle),m.sin(angle)
                panel(u,18.8*y,24+18.8*z,1.4,1,4.31,'metal',angle)
                if k in (2,3,10,11):
                    panel(u,18.18*y,24+18.18*z,1.55,.35,4.22,'lit',angle)
            for side in (-1,1):
                # Columns meet the original spring line above the public walkways.
                panel(u,side*18.7,23.4,2.5,1.75,1.8,'ochre')
                panel(u,side*18.7,21.4,1.6,1.45,2.7,'chrome')
        for side in (-1,1):
            for y,z,r,mat in [(12,37,.4,'rust'),(13,36,.32,'chrome'),(9,39,.26,'cable')]:
                rod(loc(22,side*y,z),loc(ribs[-1],side*y,z),r,mat)
            panel((length+11)/2,side*6,6.023,length-11,.3,.05,'limestone')
            panel((length+11)/2,side*6.6,6.02,length-11,.16,.055,'paint')
            for u in range(15,length,6):
                panel(u,side*6.76,6.02,1,.49,.052,'paint')
            if length>50:
                for u in range(26,110,18):
                    panel(u,side*18.94,23.2,16,1.8,1.3,'blue')
                    panel(u,side*17.96,23.1,14,.24,.29,'frost')
                    for offset in (-5,5):
                        panel(u+offset,side*18.97,24.44,.54,1.74,1.44,'metal')
        # A departure board suspended from each arch. Front faces the crossing.
        u=24
        for y in (-7.7,7.7):
            rod(loc(u,y,24),loc(u,y,42),.12,'cable')
        panel(u,0,23,1.14,18,4,'dark')
        panel(u,0,21,1.21,18.1,.22,'chrome')
        hue='amber' if arm in (0,1) else 'teal'
        panel(u,0,25,1.23,18.2,.23,hue)
        for side,text in [(-1,['RANGE  /  03','PLAY  /  01','WEST  /  04','MARKET  /  02'][arm]),(1,'MERIDIAN')]:
            sign(loc(u+.62*side,0,23),15.6,2.08,text,'white',a+side*pi/2)
        if length>50:
            for u in (47,82,102):
                for y in (-8,8):
                    rod(loc(u,y,30),loc(u,y,42.5),.08,'cable')
                panel(u,0,30,.9,17,.62,'metal')
                panel(u,0,29.62,.69,16.7,.21,'lit')
                for j in range(-3,4):
                    panel(u,j*2.45,30,1,.26,.88,'dark')
            # Colour-coded freight shutters, conduits and ceramic dado beyond the computer bays.
            for side in (-1,1):
                for i in range(5):
                    u=46+18*i
                    if u>111 or (side==1 and u in (46,82)) or (side==-1 and u in (64,100)): continue
                    panel(u,side*19.91,14,13.5,.28,15.7,'blue')
                    panel(u,side*19.69,13.7,11,.22,13.8,'dark')
                    for j in range(9):
                        panel(u,side*19.53,8.1+j*1.25,10.5,.25,1.06,'metal')
                    panel(u,side*19.5,20.9,11,.27,.55,'ochre')
                    for dx in (-6,6):
                        rod(loc(u+dx,side*19.6,6),loc(u+dx,side*19.6,22),.22,'chrome')
                    panel(u,side*19.31,18.5,7,.3,1.9,'dark')
                    sign(loc(u,side*19.12,18.5),6,1.1,'DOCK  0'+str(i+1),'white',a+(pi if side<0 else 0))
        else:
            # Painted steel kiosks wrapping the existing market and queue counters.
            d=40 if arm==1 else 38
            for side in (-1,1):
                panel(d+1.4,side*10,13,2,1.26,14,'blue')
                for z in (7,17.6,19.2):
                    panel(d+1.4,side*10,z,2.3,1.63,.47,'chrome')
                panel(d+.33,side*10,13,.23,.26,8,hue)
            panel(d,0,22,6,22,.85,'metal')
            panel(d-3,0,21.7,.34,22,1.22,'ochre' if arm==1 else 'blue')
            panel(d-3.2,0,21.9,.14,21,.15,hue)
            for y in range(-9,10,2):
                panel(d,y,22.64,6,.17,.6,'dark')
            for y in (-7,7):
                rod(loc(d,y,22),loc(d,y,42),.14,'chrome')
            for j in range(-3,4): panel(d-5,j*1.31,6.02,1.65,.67,.049,'paint')

    b.group='03  Floodgates and salvage desks'
    for side in (-1,1):
        for i in range(4):
            # Arched service windows viewed from the inner side of both platforms.
            x=side*(46+i*18)
            y=-66+side*(20 if i%2 else -20)
            normal=1 if y<-66 else -1
            for dx in (-5.35,5.35):
                box((x+dx,y+.17*normal,15),(.55,.75,13.4),'metal')
            for z in (8.88,21.12):
                box((x,y+.33*normal,z),(11.4,1,.49),'ochre')
            box((x,y+.82*normal,9),(11.3,1.86,.38),'chrome')
        for x in (32,55,92,111):
            box((side*x,-66,6.019),(.09,38,.046),'dark')
        for y in (-78,-54):
            box((side*73,y,6.02),(96,.13,.046),'chrome')

    b.group='04  Customs passage'
    for i in range(5):
        x=125+5*i
        for side in (-1,1):
            y=-66+side*7.87
            box((x,y,11),(4.79,.33,9.8),'tile')
            box((x,y-side*.21,10.3),(4.79,.16,1.27),'blue')
            box((x,y-side*.31,10.8),(4.79,.08,.14),'teal')
            box((x,y-side*.22,6.46),(4.79,.21,.89),'metal')
            box((x,-66+side*4,6.15),(4.7,.22,.34),'paint')
        box((x,-66,18.77),(.35,15.95,.62),'dark')
    b.group='05  Offshore salvage'
    import harbor
    harbor.build(b)
    # The original collision shell is shown in Blender only, and is retained in game.
    b.export=False
    b.group='06  Existing interchange shell'
    box((0,-66,5.47),(242,40,1.06),'tar')
    for side in (-1,1):
        box((0,-66+side*37,5.47),(40,34,1.06),'tar')
        box((0,-66+side*52,15),(40,2,18),'concrete')
        for dx in (-20,20):
            box((dx,-66+side*36,15),(1,32,18),'soot')
        box((0,-66+side*43,8),(18,5,4),'metal')
        box((0,-66+side*48,14),(19,1,15),'brick')
        box((0,-66+side*47.4,16),(13,.35,6),'glass')
        box((0,-66+side*42,19.35),(19,1,2.9),'blue')
        for x in (-8,8):
            box((x,-66+side*42.32,15.4),(.54,.7,11.2),'chrome')
        sign((0,-66+side*41.42,19.35),16,2,'PLAY' if side==1 else 'MARKET','white',0 if side==1 else pi)
        box((side*120,-66,15),(1,40,18),'soot')
        for j in range(3):
            y=-66+(j-1)*9
            box((side*119.3,y,13),(1,7,14),'metal')
            box((side*118.7,y,18),(.4,6,.33),'frost')
            for k in range(6):
                box((side*118.7,y,7+k*1.7),(.43,6,1.37),'dark')
        for j in range(7):
            z=24+(j+.5)*2.8
            w=2*m.sqrt(20**2-((j+.5)*2.8)**2)
            box((side*120,-66,z),(1,w,2.8),'concrete')
            box((0,-66+side*52,z),(w,1,2.8),'concrete')
        for signum in (-1,1):
            y=-66+20*signum
            cursor=20
            for x in ([46,82] if side==signum else [64,100]):
                box((side*(cursor+x-5)/2,y,15),(x-5-cursor,.8,18),'soot')
                for z in (7.5,22.5): box((side*x,y,z),(10,.8,3),'soot')
                cursor=x+5
            box((side*(cursor+120)/2,y,15),(120-cursor,.8,18),'soot')
    box((136,-66,5.5),(30,18,1),'tile')
    box((136,-66,19.5),(30,18,1),'soot')
    for dy in (-8,8):
        box((136,-66+dy,12.5),(30,.5,13),'tile')
    for axis,length in [(0,242),(pi/2,104)]:
        for k in range(24):
            t=pi*(k+.5)/24
            for s in (-1,1):
                along=s*(length/2+19)/2
                box((along*m.cos(axis)-20.5*m.sin(axis)*m.cos(t),
                    -66+along*m.sin(axis)+20.5*m.cos(axis)*m.cos(t),24+20.5*m.sin(t)),
                    (length/2-19,1,2.75),'concrete',rz=axis,rx=t)
    box((0,-66,-1.1),(820,790,2.14),'water')
    for x,y in [(0,-66),(0,-34),(0,-99),(-63,-66),(63,-66),(-103,-66),(103,-66)]:
        bpy.ops.object.light_add(type='AREA',location=(x,y,34))
        light=bpy.context.object.data
        light.energy=10500
        light.shape='DISK'
        light.size=17
        light.color=(.64,.84,1) if x or y==-66 else (1,.61,.31)
