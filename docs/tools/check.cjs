// Optional Node 18+ checks for generated content. No browser or network needed.
const assert=require('node:assert/strict');
const fs=require('node:fs'),path=require('node:path'),vm=require('node:vm');
const dir=path.resolve(__dirname,'..');
const read=f=>fs.readFileSync(path.resolve(dir,f),'utf8');
const file=read('index.html');
assert(!file.includes('__PAYLOAD__'));
const payload=file.match(/<script id="data" type="application\/json">([\s\S]*?)<\/script>/)[1];
const source=file.match(/<script>([\s\S]*?)<\/script>/)[1];
new vm.Script(source);
let links=0;
function check(p){
 assert(fs.existsSync(path.resolve(dir,p)),p);
 links++
}
for(const p of ['SYSTEMS.md','CATALOG.md','CODE.md']){
 for(const m of read(p).matchAll(/\]\(([^)]+)\)/g))if(!m[1].startsWith('#'))check(m[1])
}
const {groups,chapters}=JSON.parse(payload);
for(const group of Object.values(groups))for(const a of group){
 assert(a.name&&a.key&&a.rows.length&&a.src.length,JSON.stringify(a));
 for(const s of a.src)check('../'+s);
 if(a.icon)check('../'+a.icon)
}
const core=source.slice(0,source.indexOf('function menu(show)'));
const run=vm.runInNewContext(core+'\n({match,chapter,sections,card,records,list:o=>{state=o;return catalog()}})',{
 URLSearchParams,document:{getElementById:id=>{assert.equal(id,'data');return {textContent:payload}}}
});
assert.deepEqual([...Object.values(run.sections).flat()].sort(),Object.keys(groups).sort());
for(const [i,[title]] of chapters.entries()){
 const result=run.chapter(i);
 assert(result.includes(title.slice(3))&&!result.includes('](../'),title);
 for(const m of result.matchAll(/(?:href|src)="([^"]+)"/g))if(!m[1].startsWith('#'))check(m[1]);
}
for(const [g,rows] of Object.entries(groups)){
 for(let p=1;p<=Math.ceil(rows.length/20);p++){
  const result=run.list({g,p});
  assert(result.includes(g)&&!result.includes('没有匹配的结果'),g)
 }
 for(const a of run.records.filter(a=>a.g===g)){
  const html=run.card(a,true);
  assert(html.includes('单条链接')&&!html.includes('>undefined<'),a.key)
 }
}
for(const [q,g,key] of [['风暴之主','套装','set_storm'],['fireball','技能','fireball'],['tusk','任务','tusk'],['_on_monster_died','脚本','world.gd'],['70级','等级成长','70'],['s_storm_crown','套装','set_storm'],['火球 crit','技能','fireball'],['冰里的人','任务物品','ice_saved']]){
 const a=run.match(q).find(a=>a.g===g&&a.key===key);
 assert(a,q);
 assert(run.list({q,g,id:a.i}).includes(a.name),q);
 console.log(q,'->',a.g,a.name)
}
assert(run.list({g:'技能',tag:'元素法师 / 火焰 / 主动'}).includes('fireball'));
assert(run.list({g:'等级成长'}).includes('>790<'));
assert(run.list({g:'深渊曲线'}).includes('>100<'));
assert(!run.list({q:'<div>test</div>'}).includes('<div>test</div>'));
console.log('OK',chapters.length,'chapters',Object.keys(groups).length,'groups',run.records.length-chapters.length,'records',links,'references');
