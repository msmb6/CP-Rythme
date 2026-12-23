// readUlt 대조: 무작위 입력 1000가지의 결과를 남긴다
const fs=require('fs'),path=require('path');eval(fs.readFileSync(path.join(__dirname,'core_src.js'),'utf8'));
const {readUlt}=globalThis.CORE;let s=12345;const r=()=>{s=(Math.imul(s,1664525)+1013904223)>>>0;return s/4294967296;};
const out=[];for(let i=0;i<1000;i++){const e8=[60/112,60/126,60/124,60/140][i%4]/2,origin=r()<.5?0:r()*3,n=Math.floor(r()*r()*24),bias=['WASDJK','WWWJK','KKKKJ','AAAD','SSSJ','DDK','JK'][i%7];
 const keys=[];let t=origin+r()*2;for(let j=0;j<n;j++){const on=r()<(i%3?0.8:0.3);t=on?origin+Math.round((t-origin)/e8)*e8+(r()-.5)*.08:t+r()*.2;keys.push({k:bias[Math.floor(r()*bias.length)],t});t+=e8*(1+Math.floor(r()*2));}
 out.push({keys,e8,origin,res:readUlt(keys,e8,origin)});}
fs.writeFileSync(process.argv[2],JSON.stringify(out));const c={};out.forEach(o=>c[o.res]=(c[o.res]||0)+1);console.log(c);
