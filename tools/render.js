const WA=require('node-web-audio-api');const fs=require('fs');const {execFileSync}=require('child_process');
global.OfflineAudioContext=WA.OfflineAudioContext;
global.window={};global.document={createElement:()=>({getContext:()=>({})})};
eval(fs.readFileSync('sound_src.js','utf8'));eval(fs.readFileSync('opening_src.js','utf8'));
const Sound=window.Sound,SONG=window.SONGDEF,OP=window.OPENING;
const SR=44100,LEAD=0.12,OUT=(process.env.CP_OUT||__dirname+'/../audio')+'/';
Math.random=(()=>{let s=12345;return()=>{s=(s*1664525+1013904223)>>>0;return s/4294967296;};})(); // 재현 가능하게
const snd=new Sound();const base=new OfflineAudioContext(2,SR,SR);snd.ctx=base;snd.sr=SR;snd.ir=snd.mkIR(base,1.6);
snd.noise=base.createBuffer(1,SR,SR);{const d=snd.noise.getChannelData(0);for(let i=0;i<d.length;i++)d[i]=Math.random()*2-1;}snd.pl={};
function wav(path,chans,sc=1){ // float -> 16bit wav, then ogg
 const n=chans[0].length,nc=chans.length,b=Buffer.alloc(44+n*nc*2);b.write('RIFF',0);b.writeUInt32LE(36+n*nc*2,4);b.write('WAVEfmt ',8);b.writeUInt32LE(16,16);b.writeUInt16LE(1,20);b.writeUInt16LE(nc,22);b.writeUInt32LE(SR,24);b.writeUInt32LE(SR*nc*2,28);b.writeUInt16LE(nc*2,32);b.writeUInt16LE(16,34);b.write('data',36);b.writeUInt32LE(n*nc*2,40);
 let o=44,pk=0;for(let i=0;i<n;i++)for(let c=0;c<nc;c++){const v=Math.max(-1,Math.min(1,chans[c][i]*sc));pk=Math.max(pk,Math.abs(chans[c][i]));b.writeInt16LE(Math.round(v*32767),o);o+=2;}
 fs.writeFileSync(path,b);return pk;}
function ogg(wavp,oggp,q=6){execFileSync('ffmpeg',['-y','-loglevel','error','-i',wavp,'-c:a','libvorbis','-q:a',String(q),oggp]);fs.unlinkSync(wavp);}
const CH={A:[45,[57,60,64]],F:[41,[57,60,65]],G:[43,[55,59,62]],C:[48,[55,60,64]],E:[40,[56,59,64]],D:[38,[57,62,65]],Em:[40,[55,59,64]],B:[46,[58,62,65]]};
const log=[];
// CP_ONLY='^hit_|^note_' node render.js sfx → 이름이 맞는 것만 새로 쓴다. 나머지도 난수는 똑같이 써서 파일마다의 소리는 모두 만들 때와 같다
const ONLYN=process.env.CP_ONLY?new RegExp(process.env.CP_ONLY):null;
async function sfx(name,fn,len=3){
 const o=new OfflineAudioContext(2,Math.ceil(len*SR),SR);
 const ctx=new Proxy(o,{get(t,p){if(p==='currentTime')return LEAD;const v=t[p];return typeof v==='function'?v.bind(t):v;}});
 snd.ctx=ctx;snd.sfx=o.createGain();snd.sfx.gain.value=.9;snd.sfx.connect(o.destination);
 const rv=o.createConvolver();rv.buffer=snd.ir;snd.rev=o.createGain();snd.rev.gain.value=.28;snd.rev.connect(rv);rv.connect(o.destination);
 snd.master=o.destination;const stub={gain:{setTargetAtTime(){}},frequency:{setTargetAtTime(){},cancelScheduledValues(){},setValueAtTime(){},exponentialRampToValueAtTime(){}}};snd.mus=stub;snd.lp=stub;
 snd.cur={name:'road',at:0};
 fn();if(ONLYN&&!ONLYN.test(name))return;const r=await o.startRendering();const L=r.getChannelData(0),R=r.getChannelData(1);
 let end=L.length;while(end>1&&Math.abs(L[end-1])<2e-4&&Math.abs(R[end-1])<2e-4)end--;end=Math.min(L.length,end+256);
 const pk=wav(OUT+"sfx/"+name+".wav",[L.slice(0,end),R.slice(0,end)],0.4);ogg(OUT+'sfx/'+name+'.wav',OUT+'sfx/'+name+'.ogg');log.push([name,end/SR,pk]);
}
(async()=>{
 const only=process.argv[2];
 if(!only||only==='sfx'){
 const origN=snd.N.bind(snd);
 await sfx('note_click',()=>origN(LEAD,.06,.13,'highpass',3000,.7,7000),.3);
 for(const ch in CH){snd.chord=()=>CH[ch];
  for(const k of 'SADJKW'){
   for(const g of['perfect','great','good']){snd.N=(t,d,gn,...a)=>{if(d===.06&&gn===.13)return;origN(t,d,gn,...a);};await sfx(`note_${k}_${ch}_${g}`,()=>snd.note(k,LEAD,g));snd.N=origN;}
   snd.N=(t,d,gn,...a)=>{if(d===.06&&gn===.13)return;origN(t,d,gn,...a);};await sfx(`note_${k}_${ch}_off`,()=>snd.note(k,LEAD,'off'),1);snd.N=origN;
   for(const hi of[0,1]){snd.N=(t,d,gn,...a)=>{if(d===.07&&gn===.2)return;origN(t,d,gn,...a);};
    // ultKey 본체: 격자 위 t. cur.at=0, s16 격자 i: at+i*s16 = LEAD 가 되도록 now를 LEAD로 두고 i 계산 대신 직접 그린다
    await sfx(`ultkey_${k}_${ch}_${hi}`,()=>{const t=LEAD,m=snd.pitch(k,LEAD)+(hi?12:0);snd.P(t,m,.85,.85);snd.P(t,m+12,.25,.95);if(k==='K')snd.T(t,120,.22,.6,'sine',42);snd.elem('WASD'.includes(k)?k:null,LEAD,.8);});snd.N=origN;}
  }
  for(const f of[0,1])await sfx(`finish_${ch}_${f}`,()=>snd.finish(LEAD,1,f));
  for(let i=0;i<5;i++)for(const last of[0,1])await sfx(`blow_${ch}_${i}_${last}`,()=>snd.blow(LEAD,i,last?i+1:(i+2)));
  await sfx(`weak_${ch}`,()=>snd.weak(LEAD));
  await sfx(`swell_${ch}`,()=>snd.swell(LEAD));
  for(const last of[0,1])await sfx(`ulthit_${ch}_${last}`,()=>snd.ultHit(LEAD,last,'x'));
  await sfx(`ultvoid_${ch}`,()=>snd.ultHit(LEAD,1,'void'));
 }
 for(let n=1;n<=40;n++)await sfx(`ultclick_${n}`,()=>origN(LEAD,.07,.2,'bandpass',2400+n*60,.8,900),.3);
 await sfx('parry',()=>snd.parry(LEAD));
 for(const s of[0,1])await sfx('cue_'+s,()=>snd.cue(LEAD,s));
 for(const e of'WASD')await sfx('elem_'+e,()=>snd.elem(e,LEAD,1));
 await sfx('ultin',()=>snd.ultIn(),3);
 await sfx('hurt',()=>snd.hurt());await sfx('kill',()=>snd.kill());
 for(let i=0;i<4;i++)await sfx('ui_'+i,()=>snd.ui(i));
 for(const k of'JKS')for(let v=0;v<3;v++)await sfx(`hit_${k}_${v}`,()=>snd.hit(k,v),.6); // 새 소리는 늘 맨 뒤에: 앞의 난수 차례가 그대로여야 한다
 await sfx('crack',()=>snd.crack(),.8);
 for(let i=0;i<6;i++)await sfx('tick_'+i,()=>snd.tick(i),1.2);
 await sfx('stamp',()=>snd.stamp(),1.6);
 for(const[i,st]of[2,4,7].entries())await sfx('parry_'+(i+1),()=>snd.parry(LEAD,2**(st/12)));
 if(!ONLYN)fs.writeFileSync('sfx_log.json',JSON.stringify(log));console.log('sfx',log.length,Math.max(...log.map(x=>x[2])));
 }
 if(!only||only==='music'){
 snd.ctx=base;
 // node render.js music mist shrine → 그 곡만 (다른 곡 파일과 기록은 그대로 둔다)
 const pick=process.argv.slice(3),names=pick.length?pick:Object.keys(SONG);
 const meta=pick.length&&fs.existsSync('music_meta.json')?JSON.parse(fs.readFileSync('music_meta.json','utf8')):{};
 const len0={};for(const n of names)for(let s=0;s<4;s++){const b=await snd.render(n,s);let ch=[b.getChannelData(0),b.getChannelData(1)];if(s===0)len0[n]=b.length;else if(s>1&&b.length!==2*len0[n]){ /* 긴 층은 짧은 층의 정확히 2배여야 루프가 어긋나지 않는다. 모자라면 끝과 처음의 중간값으로 채운다 */ const N=2*len0[n];ch=ch.map(a=>{const o=new Float32Array(N);o.set(a.subarray(0,Math.min(N,a.length)));for(let i=a.length;i<N;i++)o[i]=(a[a.length-1]+a[0])/2;return o;});console.log('pad',n,s,b.length,'->',N);}const p=OUT+`music/${n}_${s}.wav`;const pk=wav(p,ch);ogg(p,OUT+`music/${n}_${s}.ogg`,5);meta[`${n}_${s}`]={len:ch[0].length/SR,samples:ch[0].length,pk};console.log(n,s,ch[0].length,pk);}
 if(!pick.length)for(const ed of[false,true]){const b=await OP.music(snd,ed);const p=OUT+`music/${ed?'ending':'opening'}.wav`;wav(p,[b.getChannelData(0),b.getChannelData(1)]);ogg(p,OUT+`music/${ed?'ending':'opening'}.ogg`,5);meta[ed?'ending':'opening']={len:b.length/SR};}
 fs.writeFileSync('music_meta.json',JSON.stringify(meta,null,1));
 }
})();
