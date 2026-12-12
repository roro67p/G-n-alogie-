const fs=require('fs'),vm=require('vm'),assert=require('assert/strict');
const s=fs.readFileSync(require('path').join(__dirname,'../index.html'),'utf8');
let n=0;for(const m of s.matchAll(/<script\b[^>]*>([\s\S]*?)<\/script>/gi)){new vm.Script(m[1]);n++}assert.ok(n>0);
let part=(a,b)=>{let i=s.indexOf(a),j=s.indexOf(b,i);assert(i>=0&&j>i,a);return s.slice(i,j)+'\n'},line=a=>part(a,'\n');
let code=line('function index86(')+part('function get(id)','function parse(raw)')+line('function siblings(id)')+line('function validate57(')+part('function validateLinks246','function validateImport166')+line('function validateImport166(')+part('function dateKind224','function visibleYear183')+part('function publicData140','async function refreshPublic140')+part(' const E=s=>esc(String(s??',' const home=()')+line(' const unslug=')+part(' function relation(sosa',' window.fiche230=')+line('function fullDate(')+line('function ageInfo(')+line('function frenchDate(')+line('var marriageCache106;')+part('function backup111Write','const savePipeline151')+part('function safeRemoval141','let publicBusy140');
const cases=String.raw`
let lookup86,unlocked68=false,esc=String,jsAttr162=String,sosaOf=()=>0,view="Accueil",publicLast147=0,publicActivity147=0;
let p=['Alex TEST','Anne TEST','Jean TEST','Luc TEST','Paul TEST','Rose TEST'].map((name,i)=>({name,id:'@I'+i+'@',birth:'1800',sex:'M'}));
Object.assign(p[0],{birth:'30 DEC 1800',death:'2 JAN 1870',dead:true,place:'Paris'});
p[1].sex='F';p[5].birth='2000';p[5].place='Paris';
let fam=(i,pa,ch)=>({id:'@F'+i+'@',parents:pa.map(i=>p[i].id),children:ch.map(i=>p[i].id)});
let db=publicData140({p,f:[fam(1,[1,2],[0]),fam(2,[1,3],[4]),fam(3,[0,5],[])]});
let html=fichePage('@I0@');
assert.match(html,/69 ans/);assert.doesNotMatch(html,/épouse|Mariage avec|des 2 enfants|se trouve dans/);assert.match(html,/demi-frère · côté maternel/);assert.match(html,/Piste de recherche/);
assert.equal(db.p[5].birth,'');assert.equal(db.p[5].place,'');assert.equal(unslug('%'),'');assert.equal(unslug('I1'),'@I1@');
assert.equal(when245('ABT 1800'),'vers 1800');assert.equal(when245('BEF 1800'),'avant 1800');
assert.equal(ageLabel245({birth:'1 JAN 1810',death:'2 JAN 1810'}),'moins d’un an');
assert.equal(ageLabel245({birth:'1810',death:'1850'}),'environ 40 ans');
db.raw+='\n0 @F3@ FAM\n1 MARR Y';assert.match(fichePage('@I0@'),/épouse Rose Test à une date inconnue/);
db.raw+='\n2 DATE 1 JAN 1820';assert.match(fichePage('@I0@'),/épouse Rose Test le 1 janvier 1820/);
const valid=f=>validateImport166({p,f,notes:[]});
assert.throws(()=>valid([fam(1,[0],[1]),fam(2,[1],[0])]),/Cycle/);
assert.throws(()=>valid([fam(1,[1],[1])]),/Cycle/);
assert.throws(()=>valid([fam(1,[0,1,2],[4])]),/deux parents/);
assert.throws(()=>valid([fam(1,[1],[0,0])]),/répété/);
valid([fam(1,[0],[1,2]),fam(2,[1],[3]),fam(3,[2],[4]),fam(4,[3,4],[5])]);
`;
vm.runInNewContext(code+cases,{assert,console},{timeout:2000});
console.log('OK',n,require('crypto').createHash('sha1').update('blob '+Buffer.byteLength(s)+'\0'+s).digest('hex'));

const remove=vm.runInNewContext('('+part('async function removeAttachments247',' window.inbox230Open')+')',{cloudToken230:()=>true,SB:'',KEY:'',fetch:async()=>response});
let path='inbox/2026-12/test.pdf',row={files:[{path}]},response={ok:false};
(async()=>{await assert.rejects(remove(row));response={ok:true,json:async()=>[]};await assert.rejects(remove(row));response.json=async()=>[{name:path}];await assert.rejects(remove({files:[{path},{path:'inbox/2026-12/other.pdf'}]}));await remove(row);await remove({files:[]});console.log('documents ok')})();
let paths=[],rev=1,ctx={session:{expires_at:Infinity},unlocked68:true,table:'table',owner:'test',remote:null,validate57:x=>x,request:async path=>{paths.push(path);return [{revision:rev,updated_at:'today',payload:{}}]}};
const check=vm.runInNewContext('('+part('async function check(light','async function send()')+')',ctx);
(async()=>{await check(true);await check(true);rev++;await check(true);await check();assert.deepEqual(paths.map(x=>x.includes('payload')),[true,false,false,true,true]);console.log('sync ok')})();

