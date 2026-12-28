// 곡을 파일 없이 시작할 때 합성한다. 층(stem) 4개를 동시에 틀고 몰입도에 따라 볼륨만 바꾼다.
(function(){
const mid=m=>440*Math.pow(2,(m-69)/12);
// chords: [베이스, 구성음 3개]. 두 마디마다가 아니라 한 마디마다 바뀐다
const A=[45,[57,60,64]],F=[41,[57,60,65]],G=[43,[55,59,62]],C=[48,[55,60,64]],E=[40,[56,59,64]],D=[38,[57,62,65]],Em=[40,[55,59,64]],B=[46,[58,62,65]];
const SONG={
 road:{bpm:112,ch:[A,A,F,G,A,C,F,Em],kick:[0,6,8],snare:[4,12],bass:[0,3,6,8,11,14],arp:[0,2,1,2,0,2,1,2],wave:'triangle',lead:[[0,76,4],[4,74,2],[6,72,2],[8,69,8],[32,72,4],[36,74,4],[40,76,8],[64,81,6],[70,79,2],[72,76,8],[96,77,4],[100,76,4],[104,74,4],[108,71,4],[112,71,12]]},
 king:{bpm:126,ch:[D,D,B,A,D,F,B,A],kick:[0,4,8,12],snare:[4,12],bass:[0,2,3,6,8,10,11,14],arp:[0,1,2,1,0,1,2,1],wave:'sawtooth',lead:[[0,74,6],[6,77,2],[8,81,8],[32,82,4],[36,81,4],[40,77,8],[64,74,6],[70,77,2],[72,84,8],[96,82,4],[100,81,4],[104,82,4],[108,81,4],[112,76,14]]},
 fire:{bpm:124,ch:[A,F,C,G,A,F,D,E],kick:[0,4,8,12],snare:[4,12,15],bass:[2,3,6,7,10,11,14,15],arp:[2,1,0,1,2,1,0,1],wave:'sawtooth',lead:[[0,81,3],[3,79,3],[6,76,2],[8,72,8],[16,77,3],[19,76,3],[22,72,10],[32,79,3],[35,76,3],[38,72,2],[40,76,8],[48,74,8],[56,71,8],[64,81,3],[67,79,3],[70,81,2],[72,84,8],[80,81,8],[88,77,8],[96,77,4],[100,81,4],[104,86,8],[112,83,8],[120,80,8]]},
 moon:{bpm:140,ch:[A,A,F,E,A,C,D,E],kick:[0,3,6,8,11,14],snare:[4,12],bass:[0,1,3,4,6,7,8,9,11,12,14,15],arp:[0,2,1,2,1,2,0,2],wave:'sawtooth',lead:[[0,81,8],[8,84,4],[12,83,4],[16,81,12],[32,77,8],[40,81,8],[48,80,12],[64,81,4],[68,84,4],[72,88,8],[80,86,4],[84,84,4],[88,79,8],[96,86,8],[104,81,8],[112,83,4],[116,80,4],[120,76,8]]},
 // 12/26 사용자 요청 "스테이지별로 음악은 달랐으면": 2스테이지·5스테이지가 1·4스테이지 곡을 같이 쓰던 것을 새 곡으로. 템포는 그 스테이지 그대로(규칙·난이도 같음), 화음은 효과음을 녹음한 8가지 안에서만
 // 안개 고개: E 프리지아(F가 반음 위에서 내려앉음) + 마지막 마디 E장조. 세모파 화음, 피리 같은 사인 선율, 성긴 분산화음, 젖은 울림
 mist:{bpm:112,ch:[Em,F,Em,D,Em,C,F,E],kick:[0,8,10],snare:[4,12],bass:[0,8,11],arp:[0,1,2,1,2,1,0,1],wave:'sine',
  opt:{bassLen:3,hat:[.07,.02,.14,.03],padWave:'triangle',padCut:1500,padG:.8,arpOn:[0,2,4,6,8,10,12,14],fill:[12,14],taiko:[0,8],stab:[0,8],leadWave:'sine',vib:5,vibD:14,breath:.06,rev:.45},
  lead:[[0,71,6],[6,69,2],[8,71,8],[16,72,4],[20,69,4],[24,65,8],[32,64,4],[36,65,2],[38,67,2],[40,71,8],[48,72,4],[52,74,4],[56,69,8],[64,76,6],[70,74,2],[72,71,8],[80,72,4],[84,76,4],[88,79,8],[96,77,4],[100,76,4],[104,72,4],[108,69,4],[112,71,6],[118,68,2],[120,64,8]],
  lead2:[[128,79,4],[132,76,4],[136,83,8],[144,84,4],[148,81,4],[152,77,8],[160,76,6],[166,77,2],[168,79,8],[176,81,4],[180,77,4],[184,74,8],[192,83,6],[198,81,2],[200,79,4],[204,76,4],[208,79,4],[212,84,4],[216,88,8],[224,84,4],[228,81,4],[232,77,4],[236,76,4],[240,80,6],[246,83,2],[248,76,8]]},
 // 구름 위 신사: F-G-Em-Am(사-오-삼-육) 진행에 E장조로 매듭, 다시 F로 넘어가며 되풀이. 8분음 베이스, 축제 북, 높은 피리(세모파, 빠른 떨림)
 shrine:{bpm:124,ch:[F,G,Em,A,F,G,C,E],kick:[0,6,8,14],snare:[4,12,15],bass:[0,2,4,6,8,10,12,14],arp:[0,1,2,1,0,2,1,2],wave:'triangle',
  opt:{taiko:[0,3,4,7,8,11,12,14],stab:[0,4,8,12],vib:6.5,vibD:12,breath:.05,rev:.32},
  lead:[[0,81,6],[6,79,2],[8,77,4],[12,79,4],[16,79,4],[20,83,4],[24,86,8],[32,83,6],[38,81,2],[40,79,8],[48,76,4],[52,79,4],[56,81,8],[64,84,6],[70,83,2],[72,81,4],[76,77,4],[80,79,4],[84,81,4],[88,83,8],[96,84,4],[100,88,4],[104,86,4],[108,84,4],[112,83,8],[120,80,8]],
  lead2:[[128,84,4],[132,81,4],[136,77,4],[140,81,4],[144,83,6],[150,86,2],[152,83,8],[160,88,6],[166,86,2],[168,83,8],[176,84,4],[180,83,4],[184,81,8],[192,77,4],[196,81,4],[200,84,8],[208,86,4],[212,84,4],[216,83,8],[224,84,6],[230,86,2],[232,88,8],[240,86,4],[244,83,4],[248,80,8]]},
};
class Sound{
 constructor(){this.buf={};this.vol=.8;this.ready=false;}
 async init(progress,pre){
  const ctx=this.ctx=new (window.AudioContext||window.webkitAudioContext)({latencyHint:'interactive'}); await ctx.resume();
  this.sr=ctx.sampleRate; const comp=ctx.createDynamicsCompressor();comp.threshold.value=-10;comp.ratio.value=4;comp.attack.value=.003;comp.release.value=.12;
  this.master=ctx.createGain();this.master.gain.value=this.vol;this.master.connect(comp);comp.connect(ctx.destination);
  this.mus=ctx.createGain();this.lp=ctx.createBiquadFilter();this.lp.type='lowpass';this.lp.frequency.value=20000;this.mus.connect(this.lp);this.lp.connect(this.master);this.mus.gain.value=.78;
  this.sfx=ctx.createGain();this.sfx.gain.value=.9;this.sfx.connect(this.master);
  this.ir=this.mkIR(ctx,1.6);const rv=ctx.createConvolver();rv.buffer=this.ir;this.rev=ctx.createGain();this.rev.gain.value=.28;this.rev.connect(rv);rv.connect(this.master);
  this.noise=ctx.createBuffer(1,this.sr,this.sr);const d=this.noise.getChannelData(0);for(let i=0;i<d.length;i++)d[i]=Math.random()*2-1;
  this.pl={};for(let m=40;m<=100;m++)this.pl[m]=null;
  this.stems={};this.job={};if(pre)await pre();await this.need('road',progress);this.ready=true;
  (async()=>{for(const n of ['king','fire','moon'])await this.need(n);})(); // 나머지는 첫 스테이지를 하는 동안 뒤에서 합성
 }
 need(n,pg){return this.job[n]=this.job[n]||(async()=>{let k=0;if(pg)this.stems[n]=await Promise.all([0,1,2,3].map(s=>this.render(n,s).then(r=>{pg(++k/4);return r;})));else{const a=[];for(let s=0;s<4;s++){a.push(await this.render(n,s));await new Promise(r=>setTimeout(r,250));}this.stems[n]=a;} /* 플레이 중에는 한 층씩 천천히 */})();
 }
 one(buf,g=1){const s=this.ctx.createBufferSource(),a=this.ctx.createGain();s.buffer=buf;a.gain.value=g;s.connect(a);a.connect(this.master);const at=this.ctx.currentTime+.08;s.start(at);return{at,stop:()=>{a.gain.setTargetAtTime(0,this.ctx.currentTime,.08);s.stop(this.ctx.currentTime+.6);}};}
 mkIR(c,len){const b=c.createBuffer(2,len*c.sampleRate,c.sampleRate);for(let ch=0;ch<2;ch++){const d=b.getChannelData(ch);let l=0;for(let i=0;i<d.length;i++){l+=(Math.random()*2-1-l)*.45;d[i]=l*Math.pow(1-i/d.length,3.2);}}return b;}
 // 현 뜯는 소리(Karplus-Strong). 정수 길이 고리의 실제 음높이를 계산해 rate로 정확히 맞춘다
 pluck(m,bright=.5){const key=m+'_'+bright;if(this.pl[key])return this.pl[key];const sr=this.sr,f=mid(m),a=.5+bright*.22,N=Math.max(4,Math.floor(sr/f-(1-a))),n=Math.floor(sr*1.5),b=this.ctx.createBuffer(1,n,sr),d=b.getChannelData(0),dec=Math.pow(.001,1/(f*(m>80?1.5:2.4)));
  let z=0,mean=0;for(let i=0;i<N;i++){z+=((Math.random()*2-1)-z)*(.2+bright*.8);d[i]=z;mean+=z/N;}for(let i=0;i<N;i++)d[i]-=mean;const pk=Math.floor(N*.13)||1;for(let i=N-1;i>=pk;i--)d[i]-=d[i-pk]*.7;
  for(let i=N;i<n;i++)d[i]=dec*(a*d[i-N]+(1-a)*(i>N?d[i-N-1]:0));
  let e=0;const q=Math.floor(sr*.12);for(let i=0;i<q;i++)e+=d[i]*d[i];const g=.26/Math.sqrt(e/q);for(let i=0;i<n;i++)d[i]=Math.tanh(d[i]*g)*Math.min(1,i/24,(n-i)/3000);
  b.rate=f/(sr/(N+1-a));return this.pl[key]=b;}
 async render(name,stem){
  const S=SONG[name],b=60/S.bpm,s16=b/4,BARS=stem>1?16:8,L=b*4*BARS,tail=2.2,o=new OfflineAudioContext(2,Math.ceil((L+tail)*this.sr),this.sr),out=o.createGain();out.connect(o.destination);
  const O=S.opt||{}; // 곡마다 고를 수 있는 값. 없으면 원래 소리 그대로
  // 'neon'(12/27 사용자: katana_zero를 참고해 게임에 어울리게): 템포·화음·가락은 그대로, 소리만 — 깊은 북·서브 베이스, 덜 촘촘한 박, 넓은 패드, 메아리 신스 선율
  // 12/27 23:39 사용자 "좋은데? 이런식으로해줘" → 모든 곡의 기본. 예전 소리는 S.style='classic' 또는 CP_STYLE=classic
  const NE=!(S.style==='classic'||(typeof process!=='undefined'&&process.env&&process.env.CP_STYLE==='classic'));
  const rv=o.createConvolver();rv.buffer=this.ir;const send=o.createGain();send.gain.value=O.rev??.3;send.connect(rv);rv.connect(out);
  const duck=o.createGain();duck.connect(out);duck.connect(send);
  // 넓은 패드: 어긋난 톱니 둘을 왼쪽·오른쪽으로 벌리고 천천히 부풀게
  const W=(t,m,dur,g,cut,dst=duck)=>{for(const [dt,pn] of [[-9,-.7],[9,.7]]){const s=o.createOscillator();s.type='sawtooth';s.frequency.value=mid(m);s.detune.value=dt;const F=o.createBiquadFilter();F.type='lowpass';F.frequency.value=cut;F.Q.value=.7;const a=o.createGain();a.gain.setValueAtTime(0,t);a.gain.linearRampToValueAtTime(g,t+.22);a.gain.setValueAtTime(g,t+dur*.75);a.gain.linearRampToValueAtTime(0,t+dur);const p=o.createStereoPanner();p.pan.value=pn;s.connect(F);F.connect(a);a.connect(p);p.connect(dst);s.start(t);s.stop(t+dur+.02);}};
  // 서브 베이스: 뿌리음을 40~80Hz 사이로 내려 길게. duck(북에 눌림)으로 보내 숨쉬듯
  const SUBF=m=>{let f=mid(m);while(f>=80)f/=2;while(f<40)f*=2;return f;};
  const SUB=(t,m,dur,g,dst=duck)=>{const s=o.createOscillator();s.type='sine';s.frequency.value=SUBF(m);const a=o.createGain();a.gain.setValueAtTime(0,t);a.gain.linearRampToValueAtTime(g,t+.02);a.gain.setValueAtTime(g,t+dur*.85);a.gain.linearRampToValueAtTime(0,t+dur);s.connect(a);a.connect(dst);s.start(t);s.stop(t+dur+.02);};
  // 신스 선율의 메아리(점8분)
  let echo=null;if(NE&&stem===3){const dl=o.createDelay(1);dl.delayTime.value=3*s16;const fb=o.createGain();fb.gain.value=.3;const lp=o.createBiquadFilter();lp.type='lowpass';lp.frequency.value=2600;const eg=o.createGain();eg.gain.value=.32;dl.connect(lp);lp.connect(fb);fb.connect(dl);lp.connect(eg);eg.connect(out);echo=dl;}
  const N=(t,dur,g,type,f,q,dst=out)=>{const s=o.createBufferSource();s.buffer=this.noise;s.loop=true;const F=o.createBiquadFilter();F.type=type;F.frequency.value=f;F.Q.value=q;const a=o.createGain();a.gain.setValueAtTime(g,t);a.gain.exponentialRampToValueAtTime(.001,t+dur);s.connect(F);F.connect(a);a.connect(dst);s.start(t,Math.random()*.8);s.stop(t+dur);};
  const T=(t,f,dur,g,type='sine',f2,dst=out,at=.002)=>{const s=o.createOscillator();s.type=type;s.frequency.setValueAtTime(f,t);if(f2)s.frequency.exponentialRampToValueAtTime(f2,t+dur*.35);const a=o.createGain();a.gain.setValueAtTime(0,t);a.gain.linearRampToValueAtTime(g,t+at);a.gain.exponentialRampToValueAtTime(.001,t+dur);s.connect(a);a.connect(dst);s.start(t);s.stop(t+dur+.02);};
  const P=(t,m,g,br=.5,pan=0,dst=duck)=>{const s=o.createBufferSource();s.buffer=this.pluck(m,br);s.playbackRate.value=s.buffer.rate;const a=o.createGain();a.gain.value=g;const p=o.createStereoPanner();p.pan.value=pan;s.connect(a);a.connect(p);p.connect(dst);s.start(t);};
  const X=(t,m,dur,g,type,cut,dst=duck)=>{const F=o.createBiquadFilter();F.type='lowpass';F.Q.value=3;F.frequency.setValueAtTime(cut,t);F.frequency.exponentialRampToValueAtTime(Math.max(90,cut*.3),t+dur);const a=o.createGain();a.gain.setValueAtTime(0,t);a.gain.linearRampToValueAtTime(g,t+.006);a.gain.setValueAtTime(g,t+dur*.7);a.gain.linearRampToValueAtTime(0,t+dur);F.connect(a);a.connect(dst);for(const dt of[-6,6]){const s=o.createOscillator();s.type=type;s.frequency.value=mid(m);s.detune.value=dt;s.connect(F);s.start(t);s.stop(t+dur+.02);}};
  for(let bar=0;bar<BARS;bar++)for(const k of S.kick){const t=bar*b*4+k*s16;if(stem!==0||true){duck.gain.setValueAtTime(.45,t);duck.gain.linearRampToValueAtTime(1,t+.16);}}
  for(let bar=0;bar<BARS;bar++){const t0=bar*b*4,[bs,ch]=S.ch[bar%8],second=bar>=8;
   if(stem===0&&NE){ // neon: 깊고 긴 북, 크게 울리는 작은북, 서브 베이스 + 낮게 깎은 톱니 베이스
    S.kick.forEach(k=>{const t=t0+k*s16,v=k%8===0?1:.75;T(t,128,.55,.62*v,'sine',41);T(t,62,.6,.2*v,'sine',38);N(t,.02,.2*v,'lowpass',2600,.7);});
    S.snare.forEach(k=>{const t=t0+k*s16,v=k%4===0?1:.5;N(t,.22,.4*v,'bandpass',1900,.6);N(t,.09,.13*v,'highpass',6000,.5);T(t,200,.12,.17*v,'triangle',140);N(t,.38,.15*v,'bandpass',2200,.6,send);});
    [0,8].forEach(k=>SUB(t0+k*s16,bs,b*2,.14));
    S.bass.forEach((k,i)=>X(t0+k*s16,bs-(bs>43?12:0)+(i%4===3?12:0),s16*1.4,.09,'sawtooth',480));
    if(bar%4===3)(O.fill??[10,11,13,14]).forEach((k,i)=>T(t0+k*s16,160-i*20,.3,.26,'sine',60,out));
   }
   else if(stem===0){ // 북 + 베이스: 언제나 들리는 뼈대
    S.kick.forEach(k=>{const t=t0+k*s16,v=k%8===0?1:.72;T(t,150,.34,.68*v,'sine',46);T(t,95,.5,.3*v,'sine',60,send);N(t,.03,.28*v,'lowpass',1800,.7);});
    S.snare.forEach(k=>{const t=t0+k*s16,v=k%4===0?1:.5;N(t,.16,.5*v,'bandpass',2300,.5);N(t,.1,.16*v,'highpass',5200,.5);T(t,230,.1,.2*v,'triangle',150);N(t,.2,.05*v,'highpass',5000,.5,send);});
    S.bass.forEach((k,i)=>X(t0+k*s16,bs-(bs>43?12:0)+(i%4===3?12:0),s16*(O.bassLen??1.5),.15,'sawtooth',760));
    if(bar%4===3)(O.fill??[10,11,13,14]).forEach((k,i)=>T(t0+k*s16,180-i*22,.22,.34,'sine',70,out));
   }
   if(stem===1&&NE){ // neon: 하이햇은 8분음만(뒷박을 조금 열어서), 화음은 넓게 벌린 패드
    for(let k=0;k<16;k+=2)N(t0+k*s16,k%4===2?.14:.04,k%4===2?.17:.08,'highpass',8000,.6);
    ch.forEach(m=>W(t0,m,b*3.95,.09,1700));
   }
   else if(stem===1){ // 하이햇 + 화음 받침
    for(let k=0;k<16;k++)N(t0+k*s16,k%4===2?.09:.03,(O.hat??[.15,.07,.3,.09])[k%4],'highpass',7600,.6);
    ch.forEach((m,i)=>{X(t0,m,b*3.9,.075*(O.padG??1),O.padWave??'sawtooth',O.padCut??2100);});
   }
   if(stem===2&&NE){ // neon: 고토는 그대로 두되 8분음만, 왼쪽·오른쪽으로 넓게
    for(let k=0;k<16;k+=2){const i=second?S.arp[(k*3+bar)%8]:S.arp[k%8],m=ch[i]+12+((second?k%6===0:k>=8&&k%8===0)?12:0);P(t0+k*s16,m,k%4===0?.34:.24,.55,(k/2)%2?.6:-.6);}
   }
   else if(stem===2){ // 고토 분산화음
    for(let k=0;k<16;k++){if(second&&![0,3,6,8,11,14].includes(k)&&bar%2===0)continue;if(!second&&O.arpOn&&!O.arpOn.includes(k))continue;const i=second?S.arp[(k*3+bar)%8]:S.arp[k%8],m=ch[i]+12+((second?k%3===0:k>=8&&k%4===0)?12:0);P(t0+k*s16,m,k%4===0?.36:.22,.6,k%2?.45:-.45);}
    [2,6,10,14].forEach(k=>N(t0+k*s16,.05,.2,'bandpass',3600,2));
   }
   if(stem===3&&NE){ // neon: 큰북은 마디에 둘, 찌르는 화음은 뺌(선율이 들리게)
    [0,8].forEach(k=>{const t=t0+k*s16;T(t,k?120:105,.45,.3,'sine',46);});
   }
   else if(stem===3){ // 무아지경: 큰북 + 합주
    (O.taiko??[0,3,6,10,12,14]).forEach(k=>{const t=t0+k*s16;T(t,k%4?170:120,.3,.34,'sine',k%4?110:52);});
    ch.forEach(m=>(O.stab??[0,6,12]).forEach(k=>X(t0+k*s16,m+12,s16*2.4,.05,'sawtooth',3800)));
   }}
  // 뒤 여덟 마디의 가락은 같은 화음 위에서 셋셋둘 걸음으로 새로 짠다
  const B2=S.lead2?S.lead2.slice():[];if(stem===3&&!S.lead2)for(let q=0;q<8;q++){ /* lead2가 있으면 뒤 여덟 마디 가락도 곡에 적힌 대로 */ const c=S.ch[q][1].map(m=>m+(m<60?24:12)).sort((x,y)=>x-y),o=128+q*16,up=q%4<2;(q%4===3?[[0,c[1],4],[4,c[2],4],[8,c[0]+12,8]]:[[0,c[up?0:2],6],[6,c[1],6],[12,c[up?2:0],4]]).forEach(([k,m,d])=>B2.push([o+k,m,d]));}
  if(stem===3&&NE)S.lead.concat(B2).forEach(([k,m,d])=>{const t=k*s16,dur=d*s16*.96,F=o.createBiquadFilter();F.type='lowpass';F.Q.value=.8;F.frequency.setValueAtTime(900,t);F.frequency.linearRampToValueAtTime(2400,t+.06);F.frequency.exponentialRampToValueAtTime(1600,t+dur);const a=o.createGain();a.gain.setValueAtTime(0,t);a.gain.linearRampToValueAtTime(.1,t+.02);a.gain.setValueAtTime(.085,t+dur*.8);a.gain.linearRampToValueAtTime(0,t+dur);F.connect(a);a.connect(out);a.connect(send);if(echo)a.connect(echo);
   const v=o.createOscillator(),vg=o.createGain();v.frequency.value=4.8;vg.gain.setValueAtTime(0,t);vg.gain.linearRampToValueAtTime(7,t+dur*.7);v.connect(vg);v.start(t);v.stop(t+dur);
   for(const dt of[-7,7]){const s=o.createOscillator();s.type='sawtooth';s.frequency.value=mid(m);s.detune.value=dt;vg.connect(s.detune);s.connect(F);s.start(t);s.stop(t+dur);}});
  else if(stem===3)S.lead.concat(B2).forEach(([k,m,d])=>{const t=k*s16,dur=d*s16*.96,s=o.createOscillator(),v=o.createOscillator(),vg=o.createGain(),a=o.createGain();s.type=O.leadWave??'triangle';s.frequency.value=mid(m);v.frequency.value=O.vib??5.6;vg.gain.setValueAtTime(0,t);vg.gain.linearRampToValueAtTime(O.vibD??9,t+dur*.7);v.connect(vg);vg.connect(s.detune);a.gain.setValueAtTime(0,t);a.gain.linearRampToValueAtTime(.15,t+.03);a.gain.setValueAtTime(.13,t+dur*.8);a.gain.linearRampToValueAtTime(0,t+dur);s.connect(a);a.connect(out);a.connect(send);s.start(t);v.start(t);s.stop(t+dur);v.stop(t+dur);N(t,Math.min(.12,dur),O.breath??.035,'bandpass',mid(m)*2,3);});
  const r=await o.startRendering(),n=Math.round(L*this.sr),z=this.ctx.createBuffer(2,n,this.sr);
  for(let c=0;c<2;c++){const a=r.getChannelData(c),q=z.getChannelData(c);for(let i=0;i<n;i++)q[i]=a[i]+(i+n<a.length?a[i+n]:0);}
  return z;
 }
 // 곡을 at(오디오 시각)에 시작. 이 시각이 곡 시간 0
 play(name,at){
  const c=this.ctx;at=Math.max(at||0,c.currentTime+.12);if(this.cur)this.cur.g.forEach((g,i)=>{g.gain.cancelScheduledValues(at);g.gain.setTargetAtTime(0,at-.01,.02);this.cur.s[i].stop(at+.3);});
  const s=[],g=[];this.stems[name].forEach((b,i)=>{const n=c.createBufferSource();n.buffer=b;n.loop=true;const q=c.createGain();q.gain.value=i===0?1:0;n.connect(q);const d=c.createGain();q.connect(d);d.connect(this.mus);(this.duck=i?this.duck:[]).push(d);n.start(at);s.push(n);g.push(q);});
  this.cur={name,at,s,g,lv:-1,len:this.stems[name][0].duration};this.anchor=null;return at;
 }
 level(l){if(!this.cur||this.cur.lv===l)return;this.cur.lv=l;const t=this.ctx.currentTime,v=[1,l>=1?1:.0,l>=2?1:0,l>=4?1:l>=3?.55:0];this.cur.g.forEach((g,i)=>g.gain.setTargetAtTime(v[i],t,.08));}
 solo(on){if(this.so===on||!this.duck)return;this.so=on;const t=this.ctx.currentTime;[[2,on?.35:1.25],[3,on?.6:1]].forEach(([i,v])=>this.duck[i].gain.setTargetAtTime(v,t,on?.03:.12));} // 악구를 치는 동안 반주가 물러나고, 쉬는 박에 대답한다
 muffle(on){this.lp.frequency.setTargetAtTime(on?520:20000,this.ctx.currentTime,.12);}
 get lat(){const c=this.ctx;return Math.min(.25,(c.outputLatency||c.baseLatency||0));}
 // 귀에 들리는 곡 시간. 오디오 시계는 계단식이라 performance 시계로 매끈하게 잇는다
 time(perf){perf=perf==null?performance.now():perf;const raw=this.ctx.currentTime-performance.now()/1000;if(this.anchor==null||Math.abs(raw-this.anchor)>.06){this.anchor=raw;this.warm=0;}else{this.warm++;this.anchor+=(raw-this.anchor)*Math.max(.015,1/(this.warm+1));}return perf/1000+this.anchor-this.cur.at-this.lat;}
 at(song){return this.cur.at+song;} // 곡 시간 → 오디오 시각
 chord(song){const S=SONG[this.cur.name],b=Math.floor(song/(240/S.bpm)+1e-4);return S.ch[((b%8)+8)%8];}
 when(song){return Math.max(this.ctx.currentTime,this.at(song));}
 N(t,dur,g,type,f,q=1,f2){const c=this.ctx,s=c.createBufferSource();s.buffer=this.noise;s.loop=true;const F=c.createBiquadFilter();F.type=type;F.frequency.setValueAtTime(f,t);if(f2)F.frequency.exponentialRampToValueAtTime(f2,t+dur);F.Q.value=q;const a=c.createGain();a.gain.setValueAtTime(g,t);a.gain.exponentialRampToValueAtTime(.001,t+dur);s.connect(F);F.connect(a);a.connect(this.sfx);s.start(t,Math.random()*.5);s.stop(t+dur);}
 T(t,f,dur,g,type='sine',f2,wet){const c=this.ctx,s=c.createOscillator();s.type=type;s.frequency.setValueAtTime(f,t);if(f2)s.frequency.exponentialRampToValueAtTime(f2,t+dur*.5);const a=c.createGain();a.gain.setValueAtTime(g,t);a.gain.exponentialRampToValueAtTime(.001,t+dur);s.connect(a);a.connect(this.sfx);if(wet)a.connect(this.rev);s.start(t);s.stop(t+dur+.02);}
 P(t,m,g,br=.7){const c=this.ctx,s=c.createBufferSource();s.buffer=this.pluck(m,br);s.playbackRate.value=s.buffer.rate;const a=c.createGain();a.gain.value=g;s.connect(a);a.connect(this.sfx);a.connect(this.rev);s.start(t);}
 pitch(key,song){const ch=this.chord(song)[1].slice().sort((a,b)=>a-b),i='SADJKW'.indexOf(key);return ch[i%3]+12*(1+Math.floor(i/3));}
 // 누른 음은 그 순간의 화음에 맞는 음높이로. 조금 일찍 누르면 박자 위에 떨어지게 미룬다
 // 닿았을 때의 '탁'은 여기서 뺐다(TODO 287): 게임이 정말 맞았을 때만 hit()을 함께 튼다. 헛치면 칼바람과 음만 남는다
 note(key,song,g,parry){const now=this.ctx.currentTime,t=g==='off'?now:Math.max(now,Math.min(now+.07,this.at(song))),m=this.pitch(key,song);
  this.N(now,.06,.13,'highpass',3000,.7,7000);
  if(g==='off'){this.T(t,mid(m-13),.12,.16,'square',mid(m-18));return;}
  this.P(t,m,.88,.8);this.P(t,m+12,g==='perfect'?.3:.1,.95);this.N(t,.09,.14,'bandpass',2600,.8,900);
  if(g==='perfect')this.T(t,mid(m+24),.22,.05,'sine',0,1);}
 // 맞은 소리(TODO 287). kind: J 약공, K 강공(낮고 길게), S 방패에 막힘(쇳소리). v: 잇달아 칠 때 똑같이 들리지 않게 조금씩 다른 세 벌
 hit(kind,v=0){const t=this.ctx.currentTime,k=[1,.93,1.08][v];
  if(kind==='J'){this.N(t,.08,.22,'bandpass',2900*k,.8,1000*k);this.T(t,190*k,.1,.4,'sine',70);}
  else if(kind==='K'){this.N(t,.11,.26,'lowpass',3600*k,.8,420);this.T(t,150*k,.19,.62,'sine',46);}
  else{[1310,1967,2903,4210].forEach((f,i)=>this.T(t,f*k,.26-i*.03,.15-i*.02,'triangle'));this.N(t,.035,.3,'highpass',4200,1);this.T(t,300*k,.07,.26,'sine',150);}}
 // 방패가 깨지는 소리(TODO 287): 쇠가 갈라지고 조각이 떨어진다
 crack(){const t=this.ctx.currentTime;this.N(t,.16,.34,'bandpass',1800,.7,500);this.T(t,210,.16,.42,'sine',60);[1.5,2.62,4.1].forEach((q,i)=>this.T(t+.02+i*.035,620*q,.14-i*.03,.05,'triangle'));}
 // 결과 정산(TODO 289): 줄마다 한 음씩 높아지는 작은 소리, 등급이 찍히는 소리
 tick(i){const t=this.ctx.currentTime;this.P(t,69+[0,3,5,7,10,12][i],.2,.6);}
 stamp(){const t=this.ctx.currentTime;this.T(t,130,.26,.55,'sine',46);this.N(t,.08,.3,'lowpass',2400,.8,300);[57,64,69].forEach((m,i)=>this.P(t+i*.01,m,.3,.75));}
 finish(song,pw,flaw){const t=this.when(song),[b,ch]=this.chord(song);this.T(t,110,.7,.8,'sine',36,1);this.N(t,.35,.36,'lowpass',5200,.7,300);ch.forEach((m,i)=>this.P(t+i*.012,m+12,.4,.95));this.P(t,b+12,.6,.9);if(flaw)ch.forEach((m,i)=>this.T(t+.04*i,mid(m+24),.6,.06,'triangle',0,1));}
 blow(song,i=0,n=1){const t=this.when(song),ch=this.chord(song)[1].slice().sort((a,b)=>a-b);this.P(t,ch[i%3]+12*(1+Math.floor(i/3))+12,.5,.95);if(i===n-1&&n>1){this.P(t,ch[0]+24,.5,.95);this.T(t,90,.5,.5,'sine',34,1);}this.N(t,.14,.36,'bandpass',3200,.7,700);this.T(t,160,.2,.5,'sine',48);}
 // up: 잇달아 쳐낼 때 올라가는 높이(TODO 291)
 parry(song,up=1){const t=Math.max(this.ctx.currentTime,Math.min(this.ctx.currentTime+.07,this.at(song)));[2093,3136,4710].forEach((f,i)=>this.T(t,f*up*(1+Math.random()*.01),.35-i*.07,.1,'triangle',0,1));this.N(t,.05,.4,'highpass',4500,1);}
 cue(song,slot){const t=this.when(song);this.T(t,slot%2?520:392,.16,.17,'triangle',slot%2?500:370,1);this.N(t,.03,.12,'bandpass',1400,3);}
 elem(el,song,v){if(!el)return;const t=Math.max(this.ctx.currentTime,Math.min(this.ctx.currentTime+.07,this.at(song)));if(el==='S')this.N(t,.32,.2*v,'bandpass',500,.6,1800);else if(el==='A')[3,5.4,8.1].forEach((q,i)=>this.T(t+i*.018,mid(72)*q*.5,.3,.05*v,'sine',0,1));else if(el==='D'){this.T(t,1700,.11,.1*v,'sawtooth',180);this.N(t,.07,.2*v,'highpass',6000,1);}else this.N(t,.28,.2*v,'bandpass',2600,1.4,700);}
 weak(song){const t=this.ctx.currentTime,ch=this.chord(song)[1];this.T(t,70,.4,.6,'sine',34);this.P(t,ch[0]+24,.4,.95);this.P(t+.03,ch[2]+24,.4,.95);}
 // 필살기 자유 입력: 아무리 빨리 갈겨도 16분음표 격자와 화음 위에 얹힌다
 ultIn(){const t=this.ctx.currentTime;this.us=-1;this.T(t,60,1.4,.8,'sine',30,1);this.N(t,.9,.3,'lowpass',300,1,6000);this.mus.gain.setTargetAtTime(.34,t,.08);this.lp.frequency.setTargetAtTime(900,t,.1);}
 ultKey(k,song,n){const now=this.ctx.currentTime,s16=60/SONG[this.cur.name].bpm/4;this.N(now,.07,.2,'bandpass',2400+n*60,.8,900);let i=Math.ceil((now-this.cur.at)/s16-.15);if(i<=this.us)i=this.us+1;if(this.cur.at+i*s16>now+s16*1.6)return;this.us=i;const t=Math.max(now,this.cur.at+i*s16),m=this.pitch(k,song)+(n>10?12:0);this.P(t,m,.85,.85);this.P(t,m+12,.25,.95);if(k==='K')this.T(t,120,.22,.6,'sine',42);this.elem('WASD'.includes(k)?k:null,song,.8);}
 ultHit(song,last,kind){const t=this.when(song),[b,ch]=this.chord(song);if(kind==='void'){ch.forEach((m,i)=>this.T(t+i*.06,mid(m+24),1.6,.1,'sine',0,1));this.T(t,70,.9,.6,'sine',34,1);return;}this.N(t,last?.7:.16,last?.5:.34,'lowpass',last?7000:4200,.7,260);this.T(t,last?90:150,last?1:.22,last?1:.5,'sine',last?28:46,1);ch.forEach((m,i)=>this.P(t,m+12,last?.55:.22,.95));if(last){this.P(t,b+12,.8,.9);ch.forEach((m,i)=>this.T(t,mid(m+24),1.1,.07,'triangle',0,1));}if('WASD'.includes(kind))this.elem(kind,song,1.6);}
 ultOut(){const t=this.ctx.currentTime;this.mus.gain.setTargetAtTime(.78,t,.04);this.lp.frequency.setTargetAtTime(20000,t,.05);}
 swell(song){const t=this.ctx.currentTime;this.N(t,.9,.16,'highpass',5200,.5);this.chord(song)[1].forEach((m,i)=>this.P(t+i*.05,m+24,.3,.9));}
 hurt(){const t=this.ctx.currentTime;this.T(t,140,.3,.6,'sawtooth',45);this.N(t,.2,.4,'lowpass',900,1);this.lp.frequency.cancelScheduledValues(t);this.lp.frequency.setValueAtTime(700,t);this.lp.frequency.exponentialRampToValueAtTime(20000,t+.45);}
 kill(song,k){const t=this.ctx.currentTime;this.N(t,.3,.3,'lowpass',2600,.8,200);this.T(t,320,.16,.16,'triangle',90);}
 ui(i=0){if(!this.ctx)return;const t=this.ctx.currentTime;this.P(t,69+[0,3,7,12][i%4],.4,.8);}
}
window.Sound=Sound;window.SONGDEF=SONG;
})();
