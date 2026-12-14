"""Flooded approaches to the Outpost. The map supplies the sea at z=0."""
from math import atan, cos, sin


def build(b):
    box, rod = b.box, b.rod

    def beacon(x, y, z, height):
        rod((x, y, z), (x, y, z+height), .26, 'chrome')
        box((x, y, z+height), (1, 1, 1.4), 'amber')
        box((x, y, z+height*.7), (4, .45, .45), 'metal')

    def crane(x, y, direction, reach, rise, load):
        # Portal legs straddle the machinery well. Positive u points offshore
        # along the boom, with the counterweight behind the pivot.
        def p(u, v, h):
            return x+direction*u, y+v, h

        box(p(0, 0, 1), (26, 20, 9), 'soot')
        box(p(0, 0, 5), (28, 22, 2), 'concrete')
        for v in (-1, 1):
            for u in (-1, 1):
                box(p(11*u, 10*v, 3), (2, 3, 6.5), 'cable')
                box(p(11*u, 10*v, 6.5), (2, 3, .6), 'teal')
                rod(p(8*u, 6*v, 6), p(4*u, 4*v, 18), 1.15, 'ochre')
            rod(p(-8, 6*v, 6), p(4, 4*v, 18), .45, 'paint')
            rod(p(8, 6*v, 6), p(-4, 4*v, 18), .45, 'paint')
            rod(p(-6, 3*v, 22), p(-3, 2*v, 38), .6, 'paint')
            rod(p(4, 3*v, 22), p(-3, 2*v, 38), .6, 'paint')
            rod(p(-3, 2*v, 38), p(-15, 3*v, 22), .17, 'cable')
            rod(p(-3, 2*v, 38), p(reach, v, 22+rise), .16, 'cable')
        rod(p(0, 0, 17), p(0, 0, 20), 6, 'dark')
        box(p(-4, 0, 21), (24, 9, 2), 'paint')
        box(p(-13, 0, 23), (6, 10, 6), 'metal')
        box(p(-13, 0, 24), (6.2, 10.2, 1), 'white')
        box(p(4, direction*4, 24), (5, 4, 5), 'glass')
        box(p(4, direction*4, 26.6), (6, 5, .6), 'paint')
        box(p(4, direction*6, 23), (4, .2, .36), 'lit')
        box(p(-3, 0, 38), (2, 5, 1), 'metal')
        beacon(*p(-3, 0, 38), 3)

        def chord(i, top):
            return p(reach*i/10, 0, 22+rise*i/10+top*(4-.2*i))

        for top in (0, 1):
            rod(chord(0, top), chord(10, top), .59, 'paint')
        for i in range(10):
            rod(chord(i, i%2), chord(i+1, 1-i%2), .32, 'ochre')
        rod(chord(10, 0), chord(10, 1), .8, 'dark')
        box(chord(10, 1), (1.1, 1.1, 1.1), 'amber')
        for u in (-1, 1):
            rod(p(reach+.45*u, 0, 22+rise), p(reach+.45*u, 0, load+8), .11, 'cable')
            rod(p(reach, 0, load+8), p(reach+6*u, 0, load+3), .14, 'cable')
        box(p(reach, 0, load+8), (2, 2, 2.5), 'paint')
        box(p(reach, 0, load), (14, 6, 6), 'blue')
        for i in range(-6, 7, 2):
            box(p(reach+i, 0, load), (.35, 6.3, 6.2), 'chrome')

    crane(97, 28, -1, 42, 13, 9)
    crane(-86, -170, 1, 35, 23, 4)

    # The ferry has grounded stern first. Pitch every fitting with the deck.
    angle = .105
    def ferry(x, z, size, mat, y=0):
        box((-75+x*cos(angle)-z*sin(angle), 22+y, 1+x*sin(angle)+z*cos(angle)),
            size, mat, ry=-angle)

    ferry(0, -2, (66, 16, 8), 'blue')
    ferry(0, 1, (66.3, 16.3, .8), 'ochre')
    ferry(0, 2, (67, 17, .7), 'dark')
    ferry(-4, 5, (48, 14, 5.5), 'ceramic')
    ferry(-4, 6, (48.3, 14.3, 2.3), 'glass')
    ferry(-4, 8, (52, 16, .8), 'white')
    for x in range(-27, 21, 4):
        ferry(x, 6, (.55, 14.5, 2.5), 'ceramic')
    for x in (-20, -10, 0, 10, 20, 30):
        ferry(x, 1.6, (1.4, 17.4, 3.6), 'cable')
    ferry(11, 10, (15, 11, 4), 'white')
    ferry(11, 11, (15.4, 11.4, 2), 'glass')
    ferry(11, 12.3, (17, 13, .7), 'blue')
    ferry(-12, 11, (6, 7, 6), 'ochre')
    ferry(-12, 14, (6.3, 7.3, 2), 'dark')
    ferry(7, 16, (.5, .5, 8), 'chrome')
    ferry(7, 19, (6, .8, .6), 'white')
    ferry(7, 20, (.8, .8, .9), 'teal')
    for x in (23, 27, 31):
        ferry(x, 3.5, (.3, .3, 2.6), 'chrome', -8)
    ferry(27, 4.8, (10, .3, .3), 'chrome', -8)
    for x, h in ((-101, 6), (-94, 8), (-51, 5)):
        rod((x, 10, -2), (x, 10, h), .9, 'rust')
        rod((x, 10, h), (x, 10, h+.6), .95, 'white')

    # Utility viaduct. Both torn ends carry exposed conduit and slack lines.
    for x in (16, 46, 105, 138):
        box((x, -165, 6), (5, 9, 18), 'concrete')
        box((x, -165, 14), (9, 14, 3), 'soot')
        box((x, -165, 2), (7, 11, 5), 'rust')
        box((x, -159, 20), (.6, .6, 8), 'metal')
        box((x, -159, 24), (2, 1, .6), 'lit')
    for start, end in ((5, 55), (98, 152)):
        box(((start+end)/2, -165, 16), (end-start, 13, 2), 'concrete')
        for y in (-168, -164, -160):
            rod((start, y, 17.75), (end, y, 17.75), .85, 'metal')
    for x, dx, drop in ((55, 18, 20), (98, -12, 6)):
        rod((x, -160, 18), (x+dx, -159, 18-drop), .85, 'rust')
        rod((x, -167, 18), (x+dx, -167, 17-drop), .9, 'chrome')
        box((x+dx/2, -165, 16-drop/2), ((dx*dx+drop*drop)**.5, 12, 2),
            'soot', ry=atan(drop/dx))
        for i in range(4):
            rod((x, -163+i, 16), (x+dx*.55, -163+i, 13-i), .16, 'rust')
    for a, c in ((16, 46), (46, 105), (105, 138)):
        points = [(a+(c-a)*i/6, -159, 23-(c-a)*.018*i*(6-i)) for i in range(7)]
        for p, q in zip(points, points[1:]):
            rod(p, q, .13, 'cable')

    # Stagger the deep skyline behind the lower, stripped concrete frames.
    for side in (-1, 1):
        for i, (x, depth, w, h) in enumerate((
            (-134, 196, 29, 72), (-105, 232, 24, 112), (-79, 195, 20, 49),
            (-45, 260, 33, 83), (-16, 228, 21, 105), (16, 199, 28, 52),
            (65, 244, 30, 96), (94, 210, 22, 69), (132, 190, 32, 43),
        )):
            x *= side
            y = -66+side*depth
            h += (i%3-1)*12*side
            box((x, y, h/2-2), (w, 26, h+4), 'soot' if i%2 else 'metal')
            box((x+w*.2, y, h), (w*.5, 19, 12), 'concrete')
            box((x-w*.28, y-13*side, h/2), (w*.23, 2, h), 'dark')
            for j in range(5):
                box((x, y, h-5-j*6), (w+.4, 26.4, 2), 'glass')
            if i%3 == 1:
                beacon(x+w*.2, y, h+6, 17)
                box((x, y-13.3*side, h-5), (w*.7, .4, .8), 'teal')
        for x, depth, floors in ((-128, 133, 3), (-25, 151, 2), (41, 142, 3), (126, 132, 2)):
            x *= side
            y = -66+side*depth
            for u in (-10, 0, 10):
                for v in (-7, 7):
                    top = floors*8+(u+10)*.33
                    box((x+u, y+v, top/2-1), (1.4, 1.4, top+2), 'concrete')
            for j in range(floors):
                box((x, y, 3+8*j), (23, 17, 1.3), 'soot')
            box((x+6, y, floors*8-1), (12, 16, 1), 'rust', ry=-.32)
