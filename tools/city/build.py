"""Run from the repository root with Blender 5 in background mode."""
import bpy, math, os, sys, random
from mathutils import Vector, Euler, Matrix
from pathlib import Path
from collections import defaultdict

root = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(Path(__file__).parent))
out = root / 'build/city'
out.mkdir(exist_ok=True, parents=True)
palette = {
    'concrete': ('777779','Concrete'), 'soot': ('45484a','Concrete'),
    'limestone': ('b6ac97','Limestone'), 'rust': ('904b32','CorrodedMetal'),
    'metal': ('53616a','Metal'), 'chrome': ('98a6a6','Metal'),
    'glass': ('264253','SmoothPlastic'), 'dark': ('19242a','Metal'),
    'teal': ('18a99f','Neon'), 'amber': ('ed591a','Neon'),
    'white': ('e1dcc4','SmoothPlastic'), 'lit': ('bf8956','Neon'),
    'brick': ('885143','Brick'), 'tar': ('393b3e','Asphalt'),
    'paint': ('d69044','Concrete'), 'cable': ('1b1a1b','Rubber'),
    'water': ('4e6771','SmoothPlastic'), 'tile': ('839398','Marble'),
    'ceramic': ('dad5c6','Marble'), 'blue': ('2b5161','Metal'),
    'ochre': ('b35730','Metal'), 'frost': ('5a9da7','Neon'),
    'opal': ('958c73','Neon'),
}
def material(name):
    hexc, kind = palette[name]
    rgb = tuple((x/255)**2.2 for x in bytes.fromhex(hexc)) + (1,)
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    m.diffuse_color = rgb
    t = m.node_tree
    bs = t.nodes.get('Principled BSDF')
    bs.inputs['Base Color'].default_value = rgb
    bs.inputs['Roughness'].default_value = 0.65
    if kind=='Neon':
        bs.inputs['Emission Color'].default_value = rgb
        bs.inputs['Emission Strength'].default_value = 3.2
        return m
    if name in ('glass','water'):
        bs.inputs['Metallic'].default_value = .65
        bs.inputs['Roughness'].default_value = .17
        return m
    if kind=='Metal':
        bs.inputs['Metallic'].default_value = .54
        bs.inputs['Roughness'].default_value = .34
    tex = t.nodes.new('ShaderNodeTexCoord')
    tex.location = (-1100,0)
    scale = t.nodes.new('ShaderNodeVectorMath')
    scale.operation='MULTIPLY'
    scale.inputs[1].default_value=(1,1,.32)
    scale.location=(-900,0)
    t.links.new(tex.outputs['Object'],scale.inputs[0])
    noise = t.nodes.new('ShaderNodeTexNoise')
    noise.location=(-680,0)
    noise.inputs['Scale'].default_value = 1.9
    noise.inputs['Detail'].default_value = 7
    noise.inputs['Roughness'].default_value = .76
    t.links.new(scale.outputs[0],noise.inputs[0])
    ramp=t.nodes.new('ShaderNodeValToRGB')
    ramp.location=(-400,140)
    for e,v,f in zip(ramp.color_ramp.elements,[.29,.68],[.26,1.28]):
        e.position=v
        e.color=tuple(a*f for a in rgb[:3])+(1,)
    t.links.new(noise.outputs[0],ramp.inputs[0])
    t.links.new(ramp.outputs[0],bs.inputs['Base Color'])
    bump=t.nodes.new('ShaderNodeBump')
    bump.location=(-300,-160)
    bump.inputs['Strength'].default_value=.32
    bump.inputs['Distance'].default_value=.047
    t.links.new(noise.outputs[0],bump.inputs['Height'])
    t.links.new(bump.outputs[0],bs.inputs['Normal'])
    return m

cube = [Vector((x,y,z))*.5 for z in (-1,1) for y in (-1,1) for x in (-1,1)]
quads = [(0,2,3,1),(4,5,7,6),(0,1,5,4),(3,2,6,7),(2,0,4,6),(1,3,7,5)]
class District:
    def __init__(self):
        self.geo=defaultdict(lambda:([],[]))
        self.rows=[]
        self.group='Street'
        self.export=True
        self.detail=False
        self.mats={k:material(k) for k in palette}
    def add(self,pos,size,mat,rot,shape):
        assert min(size)>.004 and max(size)<2048,(pos,size)
        matrix=Matrix.LocRotScale(Vector(pos),rot,Vector(size))
        verts,faces=self.geo[(self.group,mat)]
        i=len(verts)
        if shape=='B':
            verts.extend(matrix@v for v in cube)
            faces.extend(tuple(i+j for j in face) for face in quads)
        else:
            n=12
            verts.extend(matrix@Vector((x*.5,.5*math.cos(j*math.tau/n),.5*math.sin(j*math.tau/n))) for x in (-1,1) for j in range(n))
            faces.extend((i+j,i+(j+1)%n,i+n+(j+1)%n,i+n+j) for j in range(n))
            faces.extend([tuple(i+j for j in reversed(range(n))),tuple(i+n+j for j in range(n))])
        if self.export:
            self.record(shape,mat,pos,size,rot)
    def record(self,shape,mat,pos,size,rot):
        # Blender X/Y/Z to Studio X/Z/-Y. Store the two basis vectors needed by fromMatrix.
        r=rot.to_matrix()
        def world(v): return v[0],v[2],-v[1]
        a=(*world(pos),size[0],size[2],size[1])
        data=[round(v*100) for v in a]
        if max(abs(v) for v in rot)>.00001:
            data.extend(round(v*10000) for v in (*world(r.col[0]),*world(r.col[2])))
        self.rows.append(' '.join(map(str,[shape,mat,*data])))
    def box(self,pos,size,mat,rz=0,ry=0,rx=0):
        self.add(pos,size,mat,Euler((rx,ry,rz)),'B')
    def rod(self,a,b,r,mat):
        d=Vector(b)-Vector(a)
        if d.length>.01:
            self.add((Vector(a)+Vector(b))*.5,(d.length,2*r,2*r),mat,d.to_track_quat('X','Z').to_euler(),'C')
    def sign(self,pos,width,height,text,mat,rz=0):
        curve=bpy.data.curves.new(text,'FONT')
        curve.body=text
        curve.align_x='CENTER'
        curve.align_y='CENTER'
        curve.extrude=.009
        curve.materials.append(self.mats[mat])
        obj=bpy.data.objects.new(text,curve)
        bpy.context.collection.objects.link(obj)
        obj.location=pos
        obj.rotation_euler=(math.pi/2,0,rz)
        obj.scale=(min(height,width/max(1,len(text)*.62)),)*3
        if self.export:
            self.record('T'+text.replace(' ','_'),mat,pos,(width,.04,height),Euler((0,0,rz)))
    def finish(self,name):
        groups={}
        for (g,m),(vs,fs) in self.geo.items():
            if g not in groups:
                groups[g]=bpy.data.collections.new(g)
                bpy.context.scene.collection.children.link(groups[g])
            mesh=bpy.data.meshes.new(g+' '+m)
            mesh.from_pydata(vs,[],fs)
            assert not mesh.validate(), (g,m)
            mesh.materials.append(self.mats[m])
            obj=bpy.data.objects.new(mesh.name,mesh)
            groups[g].objects.link(obj)
            if m not in ('water','lit','glass','amber','teal','cable'):
                bevel=obj.modifiers.new('Edge catch','BEVEL')
                bevel.width=.039
                bevel.segments=2
                bevel.use_clamp_overlap=False
                bevel.harden_normals=True
        lines=['-- Generated by tools/city/build.py from the Blender scene, in hundredths of a stud.', 'return {','\tmaterials = {']
        for key,(color,material_name) in palette.items():
            lines.append('\t\t%s = {Color3.fromRGB(%s), Enum.Material.%s},' % (key,', '.join(map(str,bytes.fromhex(color))),material_name))
        lines+=['\t},','\tgeometry = [[',*self.rows,']],','}']
        (root/'src/client'/('City'+name+'.luau')).write_text('\n'.join(lines)+'\n',encoding='utf-8')
        print('CITY',name,len(self.rows),'instances',sum(len(v) for v,f in self.geo.values()),'vertices')
def setup(name):
    scene=bpy.context.scene
    scene.render.engine='CYCLES'
    scene.cycles.samples=8
    scene.cycles.use_denoising=True
    scene.cycles.max_bounces=4
    try:
        opt=bpy.context.preferences.addons['cycles'].preferences
        opt.compute_device_type='OPTIX'
        opt.get_devices()
        for d in opt.devices: d.use=d.type=='OPTIX'
        if any(d.use for d in opt.devices): scene.cycles.device='GPU'
    except Exception as e: print(e)
    scene.render.resolution_x=1280
    scene.render.resolution_y=720
    scene.render.resolution_percentage=100
    scene.world=bpy.data.worlds.new('Storm break')
    scene.world.use_nodes=True
    bg=scene.world.node_tree.nodes.get('Background')
    bg.inputs[0].default_value=(.49,.69,1,1)
    bg.inputs[1].default_value=.62
    bpy.ops.object.light_add(type='SUN',location=(0,0,190))
    sun=bpy.context.object
    sun.data.energy=5
    sun.data.angle=.12
    sun.data.color=(1,.76,.49)
    sun.rotation_euler=(.46,-.32,-.3)
    scene.view_settings.view_transform='AgX'
    scene.view_settings.look='AgX - Medium High Contrast'
    scene.view_settings.exposure=.62
    if name=='Hex':
        bpy.ops.mesh.primitive_cube_add(size=2,location=(0,0,180))
        fog=bpy.context.object
        fog.name='Atmospheric perspective'
        fog.scale=(580,580,230)
        m=bpy.data.materials.new('Sea mist')
        m.use_nodes=True
        t=m.node_tree
        t.nodes.remove(t.nodes.get('Principled BSDF'))
        vol=t.nodes.new('ShaderNodeVolumeScatter')
        vol.inputs['Density'].default_value=.0027
        vol.inputs['Color'].default_value=(.72,.86,1,1)
        t.links.new(vol.outputs[0],t.nodes.get('Material Output').inputs[1])
        fog.data.materials.append(m)
        fog.display_type='WIRE'
    bpy.ops.object.camera_add()
    scene.camera=bpy.context.object
    scene.camera.data.lens=20
    scene.camera.data.clip_end=1800
    return scene

def run(name):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene=setup(name)
    b=District()
    mod=__import__(name.lower()+'_district')
    mod.build(b)
    b.finish(name)
    for i,(eye,target) in enumerate(mod.views):
        cam=scene.camera
        cam.location=eye
        cam.rotation_euler=(Vector(target)-Vector(eye)).to_track_quat('-Z','Y').to_euler()
        scene.render.filepath=str(out/(name+str(i)+'.png'))
        if i==0:
            bpy.ops.wm.save_as_mainfile(filepath=str(out/(name+'.blend')),compress=True)
        if os.getenv('CITY_QUICK')!='1':
            bpy.ops.render.render(write_still=True)

for name in sys.argv[sys.argv.index('--')+1:]:
    run(name)
