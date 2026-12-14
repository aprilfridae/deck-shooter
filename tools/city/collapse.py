"""Line 08 fracture. Call while the district's export flag is enabled."""
from math import cos, sin, atan2, hypot


def build(b):
    box, rod = b.box, b.rod

    def frame(origin, pitch, yaw=0):
        # Local X follows the falling member. Z measures offsets from its web.
        c, s = cos(pitch), sin(pitch)
        u, v = cos(yaw), sin(yaw)

        def point(x, y=0, z=0):
            a = c*x + s*z
            return origin[0]+u*a-v*y, origin[1]+v*a+u*y, origin[2]-s*x+c*z

        def plate(x, y, z, w, d, h, mat, tilt=0):
            box(point(x,y,z), (w,d,h), mat, rz=yaw, ry=pitch+tilt)

        return point, plate

    def wire(points, radius, mat):
        for a, end in zip(points, points[1:]):
            rod(a, end, radius, mat)

    # The near girder tore away below the bearing. Its far twin twists outward.
    for y, length, pitch, yaw in ((25,12,.55,-.19), (35,9,.19,.24)):
        pt, plate = frame((48.5,y,32), pitch, yaw)
        plate(length/2,0,0,length,.56,2.78,'soot')
        plate(length/2-.34,0,1.43,length+.68,1.85,.45,'chrome')
        plate(length/2+.36,0,-1.34,length+1.3,1.92,.45,'rust')
        for x in (1.2, 4, length-1):
            plate(x,0,0,.26,1.72,2.72,'metal')
            for z in (-.86,.86):
                rod(pt(x,-.81,z),pt(x,-.98,z),.105,'chrome')
        # Torn web, delaminated flange and zigzag split across the visible face.
        for i, reach in enumerate((1.1,.41,1.85,.74)):
            plate(length+reach/2-.15,0,i*.58-.9,reach,.48,.56,'rust',.13-i*.11)
        wire([pt(length-d,-.28,z) for d,z in
              ((2,1.34),(1.55,.5),(1.93,.28),(1.44,-.44),(1.6,-1.31))],.065,'dark')
        plate(length+.55,.53,-1.63,2.3,.63,.19,'ochre',.43)
        if y == 25:
            near = pt

    # Jagged strips of deck and hooked reinforcement emerging from each end.
    for i, (length, pitch) in enumerate(((6,.46),(5.1,.38),(3,.17),(4,.3),
                                         (2.6,.22),(6,.13),(7.4,.16),(8.1,.18))):
        pt, plate = frame((48.8,24.31+1.625*i,34),pitch)
        plate(length/2,0,0,length,1.63,.86,'concrete')
        plate(length-.28,.21,-.26,.97,1.09,.55,'soot',.32)
        for j, side in enumerate((-.52,.43)):
            run = length + 1.12 + (i*3+j*2)%5*.41
            wire([pt(length-.36,side,.02), pt(run,side,.04),
                  pt(run+.52,side+.24*(-1)**i,-.41),
                  pt(run+.68,side+.34,-.83-.38*((i+j)%4))],.073,'rust')
    for y, pitch, length, yaw in ((27,.37,8.6,-.07),(33,.14,10.2,.08)):
        pt, plate = frame((48.8,y,34.75),pitch,yaw)
        plate(length/2,0,0,length,.32,.68,'rust')
        plate(length/2,0,.33,length,.47,.13,'chrome')
        plate(length+.79,0,-.55,2.22,.33,.53,'rust',.58)

    # One hinge remains on the crossarm. A safety tether arrests the other end.
    pivot = (47,22,29.6)
    box((47,23.6,30.3),(.64,4.6,.57),'metal')
    rod((47,25,33),(47,21.7,30.3),.17,'rust')
    box(pivot,(.74,.68,1.13),'rust')
    pt, plate = frame(pivot,.33)
    plate(5,0,-1.96,12,.48,4,'dark')
    plate(5,-.25,-1.96,11.65,.09,3.63,'blue')
    for x in (0,10):
        plate(x,.28,-1.79,.33,.33,4.65,'metal')
        rod(pt(x,-.42,0),pt(x,.59,0),.23,'chrome')
    rod(pt(10,.48,.08),near(10,-.52,.25),.095,'cable')
    for z in (-.13,-3.8):
        plate(5,-.28,z,12,.19,.15,'chrome')
    # Geometric numerals keep their baseline on the tilted panel.
    for x in (1.2,3.9):
        for z in (-.74,-3.16):
            plate(x,-.32,z,1.93,.08,.36,'white')
        for dx in (-.81,.81):
            plate(x+dx,-.32,-1.95,.34,.08,2.43,'white')
    plate(3.9,-.32,-1.95,1.65,.08,.33,'white')
    plate(8,-.32,-1.95,4.88,.09,2.86,'dark')
    for i in range(5):
        plate(6.33+i*.83,-.38,-1.95,.41,.07,2.75,'paint',.34)

    # Service loop between torn clamps and a second, severed insulated lead.
    start, end = (45,24.13,31), near(11,-.72,-.74)
    box(start,(.52,.44,.62),'metal')
    box(end,(.52,.44,.62),'rust')
    loop = []
    for i in range(15):
        t = i/14
        x,y,z = (a+(d-a)*t for a,d in zip(start,end))
        loop.append((x,y,z-20*t*(1-t)))
    wire(loop,.128,'cable')
    wire([(49,34.4,31),(52,32,29),(53,31.6,27),(53.2,31.7,23.3)],.19,'cable')
    for i in (-1,0,1):
        rod((53.2,31.7,23.4),(53.2+i*.36,31.7+i*.13,22.32+i*.3),.054,'ochre')

    # Fallen parapet rests on a sheared footing. Both lower corners bear weight.
    box((80,50.48,1.12),(3,2.24,2.24),'soot')
    angle = -atan2(2.24,7.8)
    span = hypot(2.24,7.8)
    pt, plate = frame((70.7,50.34,0),angle)
    plate(span/2,0,.54,span,2.12,1.08,'concrete')
    plate(span/2,-1.06,.57,span,.08,.77,'dark')
    for i in range(10):
        plate(.49+i*.79,-1.115,.57,.41,.05,.74,'paint',.39)
    for i in range(4):
        wire([pt(span-.1,-.83+i*.49,.55),pt(span+.72,-.83+i*.49,.58),
              pt(span+1.32,-.73+i*.49,.33+i*.19)],.084,'rust')
    for x,y,w,d,h,turn in ((76,50.48,2,1.5,.93,.19),(73.5,50,.85,.74,.36,-.3),
                           (84,50.4,4.72,1.87,.87,-.12),(87.6,50.14,1.74,1.63,.51,.24),
                           (88.4,51.34,.76,.56,.29,-.15),(81.96,49.39,.58,.51,.4,.14)):
        box((x,y,h/2),(w,d,h),'concrete',rz=turn)
    box((83.66,50.45,1.24),(3.24,1.48,.74),'soot',rz=.07)
    box((83.66,50.45,1.69),(3.42,.65,.16),'rust',rz=.07)
