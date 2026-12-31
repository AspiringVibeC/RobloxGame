// Bake the supplied 30 Hz GLB clip to a small R6 retargeting data module.
// Run: node cast/import.cjs "path/to/Action_-_cast_a_fishing_rod.glb"
const fs = require('node:fs')
const assert = require('node:assert/strict')
const b = fs.readFileSync(process.argv[2])
const u32 = at => b.readUInt32LE(at)
assert.equal(b.toString('ascii',0,4),'glTF')
assert.equal(u32(4),2)
assert.equal(u32(8),b.length)
const end = 20+u32(12)
const gltf = JSON.parse(b.toString('utf8',20,end))
assert.equal(u32(end+4),0x004e4942)
const clip = gltf.animations.find(a=>a.name==='Action_-_cast_a_fishing_rod')
assert.equal(clip.channels.length,67)
assert(gltf.skins.length && gltf.nodes.every(n=>!n.matrix))
function sample(index,i) {
  const a = gltf.accessors[index]
  const v = gltf.bufferViews[a.bufferView]
  const n = {SCALAR:1,VEC3:3,VEC4:4}[a.type]
  assert(a.count===55 && n && a.componentType===5126 && !a.sparse && !v.buffer)
  const base = end+8+(v.byteOffset||0)+(a.byteOffset||0)+i*(v.byteStride||4*n)
  return Array.from({length:n},(_,k)=>b.readFloatLE(base+k*4))
}
const add = (a,b)=>a.map((x,i)=>x+b[i])
const mul = (a,k)=>a.map(x=>x*k)
const cross = ([x,y,z],[a,b,c])=>[y*c-z*b,z*a-x*c,x*b-y*a]
function transform(n,p) {
  const q=n.rotation||[0,0,0,1]
  const v=n.scale?p.map((x,i)=>x*n.scale[i]):p
  const twice=mul(cross(q,v),2)
  return add(n.translation||[0,0,0],add(v,add(mul(twice,q[3]),cross(q,twice))))
}
const parents = []
gltf.nodes.forEach((n,i)=>n.children?.forEach(c=>parents[c]=i))
const joints = ['pelvis','spine_03','clavicle_l','clavicle_r','hand_l','hand_r','foot_l','foot_r','Head']
const bounds=gltf.meshes.map(m=>gltf.accessors[m.primitives[0].attributes.POSITION])
const scale=5/(Math.max(...bounds.map(a=>a.max[1]))-Math.min(...bounds.map(a=>a.min[1])))
let origin
function frame(i) {
  for(const ch of clip.channels) {
    const s=clip.samplers[ch.sampler]
    assert(Math.abs(sample(s.input,i)[0]-i/30)<1e-5)
    gltf.nodes[ch.target.node][ch.target.path]=sample(s.output,i)
  }
  const out={}
  for(const joint of joints){
    let k=gltf.nodes.findIndex(n=>n.name===joint)
    assert(k>=0)
    let p=[0,0,0]
    while(k!==undefined) {
      p=transform(gltf.nodes[k],p)
      k=parents[k]
    }
    origin??=p
    const [x,y,z]=mul(add(p,mul(origin,-1)),scale)
    out[joint]=[-x,y,-z].map(v=>+v.toFixed(5))
    assert(out[joint].every(Number.isFinite))
  }
  return out
}
const frames=Array.from({length:55},(_,i)=>frame(i))
const rows=frames.map(f=>'  {'+joints.map(j=>j+'=v('+f[j]+')').join(',')+'},')
fs.writeFileSync(__dirname+'/Frames.luau', [
  '-- Quaternius, Universal Animation Library 2 (CC0). GLB world joints, 30 fps.',
  '-- Origin at initial pelvis. R6 scale, -Z forward. Frame 1 is time 0.',
  'local v=Vector3.new','return {',...rows,'}',''
].join('\n'))
for(const [i,f] of frames.entries()) if(i%3===0)
  console.log(i+1,...['pelvis','Head','hand_l','hand_r','foot_l','foot_r'].map(j=>f[j].map(v=>v.toFixed(2)).join(' ')))
