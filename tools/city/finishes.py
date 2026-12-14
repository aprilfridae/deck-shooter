"""World-scale architectural finishes. A stud has the same grain size across separate meshes."""
import bpy


def finish(m, name, kind, rgb):
    tree = m.node_tree
    link = tree.links.new
    shader = tree.nodes.get('Principled BSDF')
    shader.location = (720, 240)
    tree.nodes.get('Material Output').location = (1030, 240)

    def node(type_name, x, y, label):
        n = tree.nodes.new('ShaderNode' + type_name)
        n.location = (x, y)
        n.label = label
        return n

    def color(factor, tint=(1, 1, 1)):
        return tuple(min(1, rgb[i]*tint[i]*factor) for i in range(3))+(1,)

    def gradient(x, y, label, source, stops):
        ramp = node('ValToRGB', x, y, label)
        link(source, ramp.inputs[0])
        elems = ramp.color_ramp.elements
        for i, (pos, value) in enumerate(stops):
            stop = elems[i] if i < 2 else elems.new(pos)
            stop.position = pos
            stop.color = value
        return ramp.outputs[0]

    def texture(coords, x, y, label, scale, detail):
        n = node('TexNoise', x, y, label)
        link(coords, n.inputs[0])
        n.inputs['Scale'].default_value = scale
        n.inputs['Detail'].default_value = detail
        n.inputs['Roughness'].default_value = .68
        return n.outputs[0]

    def product(base, patina, x, y, amount):
        n = node('MixRGB', x, y, 'Surface variation')
        n.blend_type = 'MULTIPLY'
        n.inputs[0].default_value = amount
        link(base, n.inputs[1])
        link(patina, n.inputs[2])
        return n.outputs[0]

    metal = kind in ('Metal', 'CorrodedMetal', 'DiamondPlate')
    glazing = name in ('glass', 'water')
    paving = name in ('tar', 'tile')
    shader.inputs['Metallic'].default_value = .58 if metal or glazing else .025
    geo = node('NewGeometry', -1560, 200, 'Stud coordinates')
    point = geo.outputs['Position']
    stretch = node('VectorMath', -1300, 660, 'Rain runoff')
    stretch.operation = 'MULTIPLY'
    stretch.inputs[1].default_value = (1, 1, .105)
    link(point, stretch.inputs[0])
    rain = texture(stretch.outputs[0], -1050, 650, 'Runoff', .86, 5)
    cloud = texture(point, -1050, 290, 'Salt and oxidation', .24, 6)
    grain = texture(point, -1050, -90, 'Aggregate', 24 if metal else 9.8, 4)
    pitting = texture(point, -1050, -460, 'Pores', 62, 2)
    stain = (.30, .155, .075, 1) if metal else (.30, .265, .232, 1)
    base = gradient(-740, 320, 'Weathering', cloud, [
        (.28, stain if metal else color(.17)), (.69, color(1.26)),
        (.39, color(.49, (1.19, .95, .76))), (.49, color(.95))])
    streaks = gradient(-740, 660, 'Drip edge', rain, [
        (.32, (.16, .13, .10, 1)), (.55, (1, 1, 1, 1))])
    base = product(base, streaks, -380, 580, .19 if paving else .68)
    chips = gradient(-720, -90, 'Flakes', grain, [
        (.36, (.12, .12, .12, 1)), (.62, (1, 1, 1, 1))])
    base = product(base, chips, -110, 530, .26 if glazing else .57)
    height = product(chips, pitting, -120, -250, .73)
    if name in ('tile', 'brick', 'tar', 'concrete', 'soot'):
        # Project horizontally on slabs and along the wall tangent on vertical runs.
        separate = node('SeparateXYZ', -1270, -830, 'World elevation')
        link(point, separate.inputs[0])
        axes = node('CombineXYZ', -770, -710, 'Coursing')
        add = node('Math', -1020, -870, 'Horizontal course')
        add.operation = 'ADD'
        link(separate.outputs[0], add.inputs[0])
        link(separate.outputs[1], add.inputs[1])
        link(add.outputs[0], axes.inputs[0])
        link(separate.outputs[2], axes.inputs[1])
        seam = node('TexBrick', -456, -690, 'Recessed joints')
        link(point if paving else axes.outputs[0], seam.inputs[0])
        seam.inputs['Scale'].default_value = {'brick': .56, 'tile': .3, 'tar': .063}.get(name, .112)
        seam.offset = .5 if name == 'brick' else 0
        seam.inputs['Mortar Size'].default_value = .008 if name == 'brick' else .002
        seam.inputs['Mortar Smooth'].default_value = .002
        seam.inputs['Color1'].default_value = (1, 1, 1, 1)
        seam.inputs['Color2'].default_value = (.69, .69, .69, 1)
        seam.inputs['Mortar'].default_value = (.2, .18, .15, 1)
        base = product(base, seam.outputs[0], 164, 520, .82)
        height = product(height, seam.outputs[0], 116, -260, .95)
    rough = gradient(-378, 207, 'Polish and water', cloud, [
        (.33, (.085,)*3+(1,)), (.61, ((.3 if glazing else .59 if metal else .84),)*3+(1,))])
    bump = node('Bump', 400, -116, 'Cast relief')
    bump.inputs['Strength'].default_value = .17 if glazing else .35 if metal else .62
    bump.inputs['Distance'].default_value = .005 if glazing else .019 if metal else .062
    link(height, bump.inputs['Height'])
    link(bump.outputs[0], shader.inputs['Normal'])
    link(rough, shader.inputs['Roughness'])
    link(base, shader.inputs['Base Color'])
    return m
