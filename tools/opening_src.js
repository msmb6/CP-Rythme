// 오프닝: 그림 여덟 장을 천천히 흘려 보낸다. 자막 없음. 곡의 마디에 맞춰 장면이 바뀐다.
(function(){
const BPM=84,B=60/BPM,BAR=B*4;
// s,e: 마디. x: 카메라 가로 이동(0 왼쪽 끝 ~ 1 오른쪽 끝). z: 확대. wv: 일렁임 [위, 아래, 세기]. p: 입자
const SH=[
 {im:'op1',s:0,   e:2,   x:[0,1],    y:[0,.1], z:[1.1,1.1],  wv:[.62,1,1.2], p:'petal', in:1.4},
 {im:'op2',s:2,   e:3.5, x:[.5,.5],  y:[1,.15], z:[1.22,1.12],wv:[0,.55,1.6], p:'ember2'},
 {im:'op3',s:3.5, e:5,   x:[.35,.65],y:[.1,.5], z:[1.06,1.26],wv:[.6,1,1],    p:'ash', shake:1},
 {im:'op4',s:5,   e:6.5, x:[.15,.75],y:[.5,.4], z:[1.05,1.12],wv:[0,0,0],     p:'dust', dark:1},
 {im:'op5',s:6.5, e:8,   x:[1,0],    y:[.5,.5], z:[1,1],      wv:[0,.5,1.4],  p:'ember', march:1},
 {im:'op6',s:8,   e:9.5, x:[.5,.5],  y:[.35,.6],z:[1.3,1.08], wv:[0,0,0],     p:'ash', dark:1},
 {im:'op7',s:9.5, e:11,  x:[.2,.8],  y:[.5,.5], z:[1.04,1.2], wv:[0,0,0],     p:'ember', dark:1},
 {im:'op8',s:11,  e:13,  x:[.5,.5],  y:[.9,.35],z:[1.34,1.02],wv:[0,.6,1.5],  p:'ember2'},
];
const ED=[
 {im:'ed1',s:0,e:2.5,x:[.5,.5],y:[1,0],  z:[1.3,1.06],wv:[.7,1,1.2],p:'petal',in:.5},
 {im:'ed2',s:2.5,e:5.5,x:[1,.1],y:[.5,.5],z:[1.04,1.04],wv:[0,0,0],p:'petal'},
 {im:'ed3',s:5.5,e:8.5,x:[.5,.6],y:[.6,.4],z:[1.3,1.02],wv:[.55,1,.8],p:'petal',out:1.1},
];
const END=13.25,SLASH=13; // 13마디에 일섬, 그리고 제목
const cl=(x,a=0,b=1)=>Math.max(a,Math.min(b,x)),sm=x=>{x=cl(x);return x*x*(3-2*x);},R=n=>{const x=Math.sin(n*91.7+1.3)*43758.5;return x-Math.floor(x);};
const buf=document.createElement('canvas');buf.width=480;buf.height=270;const c=buf.getContext('2d');
const t2=document.createElement('canvas');t2.width=480;t2.height=270;const q=t2.getContext('2d');
function shot(I,S,k,t){
 const im=I[S.im];if(!im||!im.width)return;const z=S.z[0]+(S.z[1]-S.z[0])*k,h=270*z,w=im.width*h/im.height,sx=S.x[0]+(S.x[1]-S.x[0])*k,sy=S.y[0]+(S.y[1]-S.y[0])*k;
 let ox=-(w-480)*sx,oy=-(h-270)*sy;if(S.march)oy+=Math.abs(Math.sin(t/B*3.1416))*-1.6;if(S.shake)ox+=Math.sin(t*41)*1.6*(1-k);
 q.imageSmoothingEnabled=false;q.drawImage(im,ox,oy,w,h);
 const[a,b,m]=S.wv;if(m)for(let y=Math.floor(a*270);y<b*270;y+=2){const f=Math.sin((y/270-a)/(b-a||1)*3.14),d=Math.round(Math.sin(y*.11+t*3.2)*m*f+Math.sin(y*.31-t*5)*m*.5*f);if(d)q.drawImage(t2,0,y,480,2,d,y,480,2);}
}
function parts(S,t,k){const n=S.p==='dust'?26:46;for(let i=0;i<n;i++){const r=R(i),s=R(i*3+1),v=R(i*7+2);let x,y,col,sz=1+Math.floor(v*2);
 if(S.p==='petal'){x=(r*560+t*(22+s*26))%560-40;y=(s*300+t*(12+v*16)+Math.sin(t*1.7+i)*10)%300-15;col=i%3?'#ffc2d4':'#ff9ab8';sz=2;}
 else if(S.p==='ash'){x=(r*520-t*(8+s*12)+520*9)%520-20;y=(s*300+t*(14+v*20))%300-15;col=i%4?'#b9b2c4':'#7d7488';}
 else if(S.p==='dust'){x=(r*500+Math.sin(t*.5+i)*14)%500;y=(s*270-t*4*v+2700)%270;col='#8fb4e8';sz=1;}
 else{x=(r*540+Math.sin(t*1.3+i*2)*16-t*(S.p==='ember'?30:10)*s+5400)%540-30;y=(s*300-t*(26+v*44)+3000)%300-15;col=S.p==='ember2'?(i%3?'#c77dff':'#ff9bf0'):(i%3?'#ff8a3d':'#ffd75e');}
 q.globalAlpha=(.35+.65*Math.abs(Math.sin(t*2+i)))*(S.p==='dust'?.5:.9);q.fillStyle=col;q.fillRect(Math.round(x),Math.round(y),sz,sz);}q.globalAlpha=1;}
// 반환: 끝났으면 true
function draw(X,cw,ch,I,t,ending){
 const b=t/BAR;c.globalAlpha=1;c.fillStyle='#000';c.fillRect(0,0,480,270);
 for(const S of(ending?ED:SH)){const d=b-S.s,L=S.e-S.s;if(d<0||d>L+.16)continue;const k=cl(d/(L+.16));q.globalAlpha=1;q.fillStyle='#000';q.fillRect(0,0,480,270);shot(I,S,k,t);parts(S,t,k);
  if(S.dark){const g=q.createLinearGradient(0,0,480,0),m=cl(k*1.5-.15);g.addColorStop(0,`rgba(0,0,0,${.95-m*.75})`);g.addColorStop(cl(m*.8,.02,.98),`rgba(0,0,0,${.55-m*.5})`);g.addColorStop(1,`rgba(0,0,0,${.95-m*.6})`);q.fillStyle=g;q.fillRect(0,0,480,270);}
  const fin=sm(d/(S.in||.3)),out=sm((L+.16-d)/(S.out||.3));c.globalAlpha=Math.min(fin,out);c.drawImage(t2,0,0);}
 c.globalAlpha=1;
 // 달이 깨지는 순간과 마지막 일섬의 섬광
 const f1=ending?9:b-3.5;if(f1>=0&&f1<.22){c.fillStyle=`rgba(240,225,255,${(1-f1/.22)*.8})`;c.fillRect(0,0,480,270);}
 const f2=ending?-9:b-SLASH;if(f2>=-.12){if(f2<0){c.fillStyle=`rgba(0,0,0,${sm((f2+.12)/.1)})`;c.fillRect(0,0,480,270);}else{c.fillStyle='#000';c.fillRect(0,0,480,270);const w=f2<.1?ease(f2/.04)*500:500,h=f2<.1?1.5:1.5+(f2-.1)*900;c.save();c.translate(240,135);c.rotate(-.12);c.fillStyle='#fff';c.fillRect(-w,-h/2,w*2,h);c.restore();}}
 c.fillStyle='#000';c.fillRect(0,0,480,26);c.fillRect(0,244,480,26);
 X.imageSmoothingEnabled=false;X.globalAlpha=1;X.drawImage(buf,0,0,cw,ch);return b>=(ending?8.8:END);
}
function ease(x){return 1-Math.pow(1-cl(x),3);}
// 소리: 저음 지속음 + 장면마다 큰북 + 피리 가락 + 고토. 마지막 직전 한 박은 완전히 비운다
async function music(snd,ending){
 const sr=snd.sr,L=BAR*(ending?10.4:14.6),o=new OfflineAudioContext(2,Math.ceil(L*sr),sr),out=o.createGain();out.connect(o.destination);const rv=o.createConvolver();rv.buffer=snd.mkIR(snd.ctx,3.2);const wet=o.createGain();wet.gain.value=.5;wet.connect(rv);rv.connect(out);
 const mid=m=>440*Math.pow(2,(m-69)/12),A=b=>b*BAR;
 const env=(a,t,g,at,du)=>{a.gain.setValueAtTime(0,t);a.gain.linearRampToValueAtTime(g,t+at);a.gain.setValueAtTime(g,Math.max(t+at,t+du*.75));a.gain.linearRampToValueAtTime(0,t+du);};
 const osc=(type,m,t,du,g,at=.4,cut=800,vib=0)=>{const f=o.createBiquadFilter();f.type='lowpass';f.frequency.value=cut;const a=o.createGain();env(a,t,g,at,du);f.connect(a);a.connect(out);a.connect(wet);for(const d of(vib?[0]:[-7,7])){const s=o.createOscillator();s.type=type;s.frequency.value=mid(m);s.detune.value=d;if(vib){const v=o.createOscillator(),vg=o.createGain();v.frequency.value=5;vg.gain.setValueAtTime(0,t);vg.gain.linearRampToValueAtTime(vib,t+du*.6);v.connect(vg);vg.connect(s.detune);v.start(t);v.stop(t+du);}s.connect(f);s.start(t);s.stop(t+du+.05);}};
 const noise=(t,du,g,type,fr,q=.7,at=.002)=>{const s=o.createBufferSource();s.buffer=snd.noise;s.loop=true;const f=o.createBiquadFilter();f.type=type;f.frequency.value=fr;f.Q.value=q;const a=o.createGain();a.gain.setValueAtTime(0,t);a.gain.linearRampToValueAtTime(g,t+at);a.gain.exponentialRampToValueAtTime(.001,t+du);s.connect(f);f.connect(a);a.connect(out);a.connect(wet);s.start(t,Math.random()*.5);s.stop(t+du);};
 const taiko=(t,g=1)=>{const s=o.createOscillator(),a=o.createGain();s.frequency.setValueAtTime(120,t);s.frequency.exponentialRampToValueAtTime(38,t+.3);a.gain.setValueAtTime(g,t);a.gain.exponentialRampToValueAtTime(.001,t+1.5);s.connect(a);a.connect(out);a.connect(wet);s.start(t);s.stop(t+1.5);noise(t,.12,.5*g,'lowpass',900);};
 const koto=(t,m,g)=>{const s=o.createBufferSource();s.buffer=snd.pluck(m,.6);s.playbackRate.value=s.buffer.rate;const a=o.createGain();a.gain.value=g;s.connect(a);a.connect(out);a.connect(wet);s.start(t);};
 const finish=async()=>{const r=await o.startRendering();let pk=0;for(let k=0;k<2;k++){const d=r.getChannelData(k);for(let i=0;i<d.length;i++)pk=Math.max(pk,Math.abs(d[i]));}for(let k=0;k<2;k++){const d=r.getChannelData(k);for(let i=0;i<d.length;i++)d[i]*=(ending?.7:.9)/pk;}return r;};
 if(ending){ // 오프닝과 같은 가락이 장조로 풀린다
  [[0,1.5,[41,57,60,65]],[1.5,2.5,[43,55,59,62]],[2.5,4,[48,55,60,64]],[4,5,[45,57,60,64]],[5,6,[41,57,60,65]],[6,7,[43,55,59,62]],[7,9.4,[48,55,60,64]]].forEach(([s,e,n],i)=>n.forEach((m,j)=>osc('triangle',m,A(s),A(e-s)+.6,j?.06:.11,.7,900)));
  [[0,77,2],[2,76,1],[3,72,3],[6,74,4],[10,76,2],[12,77,1],[13,76,3],[16,72,2],[18,69,2],[20,72,2],[22,77,2],[24,79,2],[26,74,2],[28,76,6]].forEach(([b,m,d])=>osc('triangle',m,b*B,d*B*1.08,.2,.1,3000,14));
  for(let b=0;b<32;b+=.5){const c=b<6?[65,69,72]:b<10?[67,71,74]:b<16?[67,72,76]:b<20?[69,72,76]:b<24?[65,69,72]:b<28?[67,71,74]:[67,72,76];koto(b*B,c[[0,1,2,1][Math.round(b*2)%4]]+(b%4===2?12:0),.17);}taiko(0,.5);taiko(A(7),.3);return finish();}
 const ch=[[0,2,[45,57,60,64]],[2,3.5,[41,57,60,65]],[3.5,5,[40,56,59,64]],[5,6.5,[38,57,62,65]],[6.5,8,[41,57,60,65]],[8,9.5,[45,57,60,64]],[9.5,11,[43,55,59,62]],[11,12.75,[40,56,59,64]]];
 ch.forEach(([s,e,n],i)=>{const d=A(e-s)+.5,g=.045+i*.008;n.forEach((m,j)=>osc('sawtooth',m,A(s),d,j?g:g*2,i?.5:1.6,j?500+i*190:260));if(i)taiko(A(s),.75+i*.04);});
 [[0,76,2],[2,77,1],[3,76,3],[6,72,2],[8,76,2],[10,77,2],[12,81,2],[20,74,2],[22,77,2],[24,74,2],[32,76,3],[35,72,1],[36,71,2],[38,72,4],[42,74,1],[43,76,3],[46,79,2],[48,80,2],[50,83,1]].forEach(([b,m,d])=>osc('triangle',m,b*B,d*B*1.05,.15,.09,3000,14)); // 피리
 for(let b=0;b<8;b+=.5)koto(b*B,[69,72,76,81,76,72][Math.round(b*2)%6],.16);for(let i=0;i<12;i++)koto(A(8)+i*B*.5,[69,71,72,76,77,76][i%6],.22);
 for(let i=0;i<12;i++)taiko(A(6.5)+i*B*.5,i%4?.3:.6); // 행군
 for(let i=0;i<24;i++)taiko(A(11)+i*B*.25,.12+i*.022);for(let i=0;i<4;i++)noise(A(11.5)+i*B,B*1.4,.05+i*.03,'highpass',3000,.5,B);
 noise(A(3.5),2.6,.7,'lowpass',1400);noise(A(3.5),1.2,.3,'highpass',4000);
 const z=A(SLASH);noise(z,.5,.55,'bandpass',3600,1);[2093,3136,4710,6271].forEach((f,i)=>{const s=o.createOscillator(),a=o.createGain();s.type='triangle';s.frequency.value=f;a.gain.setValueAtTime(.12,z);a.gain.exponentialRampToValueAtTime(.001,z+1.6-i*.2);s.connect(a);a.connect(out);a.connect(wet);s.start(z);s.stop(z+1.6);});taiko(z+.1,1.4);[57,60,64,69].forEach(m=>koto(z+.1,m+12,.5));
 return finish();
}
window.OPENING={draw,music,BAR,SH};
})();
