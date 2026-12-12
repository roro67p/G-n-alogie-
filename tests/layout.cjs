const fs=require('node:fs'),cp=require('node:child_process'),url=require('node:url');
const fixture={p:Array.from({length:40},(_,i)=>({id:'@I'+i+'@',name:'Alexandre DUPONTDUMONTLONGUENOMDEFAMILLE',birth:'30 DEC 1800',death:'2 JAN 1870',dead:true,sex:i%2?'M':'F'})),f:[{id:'@F1@',parents:['@I1@','@I2@'],children:['@I3@','@I4@']}]};
const html=fs.readFileSync('index.html','utf8').replace(/connect-src [^;]+;/,"connect-src 'none';").replace('<head>',`<head><script>
window.err=[];onerror=(m,s,l)=>err.push([m,l]);window.fetch=async u=>new Response(JSON.stringify(String(u).includes('racines_public_tree140')?${JSON.stringify(fixture)}:{version:245}));
</script>`).replace('</body>',`<script>setTimeout(()=>{let out=[];try{for(let v of ['Accueil','Fiche','Les familles','Personnes','Arbre']){if(v==='Fiche')fiche230('@I3@');else go(v);let m=document.querySelector('main');out.push([v,document.documentElement.scrollWidth-innerWidth,m.querySelectorAll('h1').length,m.innerText.includes('69 ans'),m.innerText.length]);}}catch(e){err.push(e.message)}document.body.textContent='REPORT'+JSON.stringify([innerWidth,out,err]);},700)</script></body>`);
fs.writeFileSync('simulation.html',html);
for(const w of [320,375,390,430,768,1366,1920]){
 const r=cp.spawnSync('google-chrome',['--headless','--disable-background-networking','--disable-gpu','--no-first-run','--disable-extensions','--host-resolver-rules=MAP * ~NOTFOUND','--user-data-dir=/tmp/rh'+w,'--window-size='+w+',850','--virtual-time-budget=1500','--dump-dom',url.pathToFileURL('simulation.html').href],{encoding:'utf8',timeout:15000,maxBuffer:5000000});
 const report=r.stdout?.match(/<body[^>]*>REPORT(.*?)<\/body>/s)?.[1];
 console.log('RESULT',w,report||r.stderr?.slice(-250));
 if(!report||JSON.parse(report)[2].length||JSON.parse(report)[1].some(x=>x[1]||!x[4]))process.exitCode=1;
}