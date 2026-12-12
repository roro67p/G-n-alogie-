const fs=require('node:fs'),cp=require('node:child_process'),url=require('node:url');
const fixture={p:['Camille Martin','Alex Martin','Sophie Bernard','Michel Martin','Marie Vallet','Louis Bernard','Jeanne Durand'].map((name,i)=>({id:'@I'+[3,1,2,4,5,6,7][i]+'@',name,birth:i>2?'1830':i?'1860':'1890',death:i>2?'1899':'1940',dead:true,sex:i%2?'M':'F'})),f:[[1,2,3],[4,5,1],[6,7,2]].map(([a,b,c])=>({id:'@F'+c+'@',parents:['@I'+a+'@','@I'+b+'@'],children:['@I'+c+'@']}))};
const html=fs.readFileSync('index.html','utf8').replace(/connect-src [^;]+;/,"connect-src 'none';").replace('<head>',`<head><script>
window.err=[];onerror=(m,s,l)=>err.push([m,l]);window.fetch=async u=>new Response(JSON.stringify(String(u).includes('racines_public_tree140')?${JSON.stringify(fixture)}:{version:245}));
</script>`).replace('</body>',`<script>setTimeout(()=>{let out=[];try{
go('Arbre');
const check=stage=>{
const v=document.querySelector('.mfnew'),r=v.getBoundingClientRect(),boxes=[...v.querySelectorAll('button.person')].map(e=>{let b=e.getBoundingClientRect();return [e.dataset.key,Math.round(b.left-r.left),Math.round(b.right-r.left),Math.round(b.top-r.top),Math.round(b.bottom-r.top)]});
const bad=boxes.filter(([k,l,h,t,b])=> (k.length<3||innerWidth>=800)&&(l<0||h>v.clientWidth+1||t<0||b>v.clientHeight+1));
out.push([stage,Math.round(r.top),v.clientWidth,v.clientHeight,boxes.length,bad,document.documentElement.scrollWidth-document.documentElement.clientWidth]);
};
check('initial');expand246();check('full');expand246();reset246();check('reset');mobileMode();out.push(['complete',!!document.querySelector('.tree'),document.querySelector('.toolbar .zoom246')?.offsetWidth]);mobileMode();document.querySelector('.mfactions .fan169switch').click();out.push(['fan',!!document.querySelector('#fan169panel')]);
}catch(e){err.push(e.message)}parent.postMessage([innerWidth,out,err],'*');},700)</script></body>`);
for(const w of [320,375,390,430,768,1366,1920]){
 fs.writeFileSync('simulation.html','<!doctype html><body><script>window.onmessage=e=>document.body.textContent="REPORT"+JSON.stringify(e.data);const f=document.createElement("iframe");f.width='+w+';f.height='+(w===1366?768:844)+';f.srcdoc='+JSON.stringify(html).replaceAll('<','\\u003c')+';document.body.append(f)</script>');
 const r=cp.spawnSync('google-chrome',['--headless','--disable-background-networking','--disable-gpu','--no-first-run','--disable-extensions','--host-resolver-rules=MAP * ~NOTFOUND','--user-data-dir=/tmp/rh'+w,'--window-size='+w+',850','--virtual-time-budget=1500','--dump-dom',url.pathToFileURL('simulation.html').href],{encoding:'utf8',timeout:15000,maxBuffer:5000000});
 const report=r.stdout?.match(/<body[^>]*>REPORT(.*?)<\/body>/s)?.[1];
 console.log('RESULT',w,report||r.stderr?.slice(-250));
 if(!report||JSON.parse(report)[0]!==w||JSON.parse(report)[2].length||JSON.parse(report)[1].some(x=>x[5]?.length||x[6]||!x[1]))process.exitCode=1;
}