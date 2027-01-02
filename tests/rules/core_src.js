// 규칙 전용. 화면·소리와 분리되어 있어 node에서 그대로 돌릴 수 있다. 시간 단위는 곡 시작부터의 초.
(function(root){
const KEYS=['S','A','D','J','K','W']; // 낮은 음 → 높은 음
// slots: 8분음표 칸. hits: 마무리 타격 [8분음표 뒤, 피해, 대상]
// W 바람 · A 얼음 · S 불 · D 번개는 칼에 속성을 입힌다. J 약공, K 강공.
const ELEM={W:'바람',A:'얼음',S:'불',D:'번개'};
const SONGS={
 // 1단: 모두 정박 세 음. 2단: 정박 네 음이거나 조금 다른 손. 3단: 엇박·빠른 음. 4단: 여섯 음짜리 큰 기술
 ilseom: {name:'일섬', keys:'JJK', slots:[0, 2, 4], hits:[[0, 40, 'front']], fx:'dash', tier:1, desc:'무속성. 앞의 적을 지나치며 벤다'},
 crescent: {name:'초승달', keys:'WJK', slots:[0, 2, 4], hits:[[0, 17, 'all'], [2, 10, 'all']], fx:'moon', tier:1, desc:'전체를 띄워 올린다'},
 frost: {name:'서리꽃', keys:'AKK', slots:[0, 2, 4], hits:[[0, 32, 'front']], fx:'ice', tier:1, chill:1, desc:'앞의 적을 얼려 예고된 공격을 끊는다'},
 ember: {name:'불씨', keys:'SKJ', slots:[0, 2, 4], hits:[[0, 15, 'all']], fx:'fire', tier:1, burn:5, desc:'전체에 불을 붙인다. 5박 동안 박자마다 피해'},
 spark: {name:'뇌격', keys:'DJJ', slots:[0, 2, 4], hits:[[0, 28, 'front'], [1, 9, 'all']], fx:'bolt', tier:1, desc:'벼락이 앞의 적에 떨어져 옆으로 번진다'},
// 2단
 triple: {name:'삼연섬', keys:'JJJK', slots:[0, 2, 4, 6], hits:[[0, 38, 'front'], [1, 48, 'front']], fx:'dash', tier:2, desc:'무속성. 두 번 지나치며 벤다'},
 whirl: {name:'돌개바람', keys:'WJJK', slots:[0, 2, 4, 6], hits:[[0, 20, 'all'], [1, 20, 'all'], [2, 20, 'all']], fx:'wind', tier:2, desc:'회오리로 전체를 세 번 벤다'},
 gale: {name:'질풍', keys:'WWK', slots:[0, 2, 4], hits:[[0, 18, 'all'], [1, 14, 'all'], [2, 14, 'all']], fx:'wind', tier:2, desc:'좌우로 세 번 꿰뚫는 전체 베기'},
 icicle: {name:'고드름', keys:'AKJK', slots:[0, 2, 4, 6], hits:[[0, 44, 'front'], [2, 44, 'front']], fx:'ice', tier:2, chill:1, desc:'얼음 기둥 두 개. 예고된 공격을 끊는다'},
 breath: {name:'맑은 샘', keys:'AAK', slots:[0, 2, 4], hits:[[0, 22, 'front']], fx:'heal', tier:2, heal:7, desc:'체력 7 회복'},
 wall: {name:'얼음벽', keys:'AKA', slots:[0, 2, 4], hits:[[0, 22, 'front']], fx:'ward', tier:2, shield:1, desc:'다음 공격 한 번을 막아낸다'},
 firework: {name:'불꽃놀이', keys:'SKSK', slots:[0, 2, 4, 6], hits:[[0, 20, 'all'], [2, 30, 'all']], fx:'fire', tier:2, burn:4, desc:'터지는 불꽃. 4박 동안 불탄다'},
 inferno: {name:'업화', keys:'SKK', slots:[0, 2, 4], hits:[[0, 38, 'front'], [2, 38, 'front']], fx:'fire', tier:2, burn:3, desc:'강공 두 번으로 한 적을 불사른다'},
 chain: {name:'연쇄뇌격', keys:'DJKK', slots:[0, 2, 4, 6], hits:[[0, 36, 'front'], [1, 18, 'all'], [2, 18, 'all']], fx:'bolt', tier:2, desc:'벼락이 적 사이를 튄다'},
 draw: {name:'발도', keys:'KK', slots:[0, 4], hits:[[0, 125, 'front']], fx:'dash', tier:2, desc:'무속성. 한 박을 참았다가 단칼에'},
// 3단
 twin: {name:'쌍월', keys:'WJWK', slots:[0, 3, 4, 6], hits:[[0, 40, 'all'], [1, 40, 'all']], fx:'moon', tier:3, desc:'엇박의 두 달. 강한 전체 베기'},
 glacier: {name:'빙주', keys:'AKJA', slots:[0, 3, 4, 6], hits:[[0, 70, 'front'], [2, 70, 'front']], fx:'ice', tier:3, chill:1, desc:'엇박 얼음 기둥. 예고된 공격을 끊는다'},
 phoenix: {name:'불새', keys:'SKSJK', slots:[0, 1, 2, 4, 5], hits:[[0, 34, 'all'], [1, 34, 'all']], fx:'fire', tier:3, heal:4, burn:4, desc:'몰아치는 불길. 체력 4 회복'},
 thunder: {name:'낙뢰', keys:'DKK', slots:[0, 3, 4], hits:[[0, 44, 'front'], [2, 22, 'all']], fx:'bolt', tier:3, stun:1, desc:'엇박 벼락. 예고된 공격을 모두 끊는다'},
 storm: {name:'뇌우', keys:'DJDJK', slots:[0, 1, 2, 4, 5], hits:[[0, 26, 'all'], [1, 26, 'all'], [2, 30, 'all']], fx:'bolt', tier:3, desc:'번개와 약공을 번갈아 몰아친다'},
 petals: {name:'난무', keys:'JKJJK', slots:[0, 1, 2, 4, 5], hits:[[0, 36, 'front'], [1, 36, 'front'], [2, 36, 'front'], [3, 60, 'front']], fx:'petal', tier:3, desc:'무속성. 사라진 채 쏟아내는 연속 베기'},
// 4단
 typhoon: {name:'천풍', keys:'WJJWJK', slots:[0, 1, 2, 4, 5, 6], hits:[[0, 40, 'all'], [1, 34, 'all'], [2, 34, 'all'], [3, 50, 'all']], fx:'wind', tier:4, desc:'하늘을 가르는 네 겹 바람'},
 snow: {name:'설경', keys:'AKJJAK', slots:[0, 1, 2, 4, 5, 6], hits:[[0, 70, 'all'], [2, 90, 'all']], fx:'ice', tier:4, stun:1, desc:'온 세상을 얼려 모든 공격을 끊는다'},
 dragon: {name:'화룡', keys:'SKSJJK', slots:[0, 1, 2, 4, 5, 6], hits:[[0, 44, 'all'], [1, 44, 'all'], [2, 60, 'all']], fx:'fire', tier:4, burn:6, desc:'불의 용이 쓸고 간다. 6박 동안 불탄다'},
 raiju: {name:'뇌룡', keys:'DJDKJK', slots:[0, 1, 2, 4, 5, 6], hits:[[0, 100, 'front'], [1, 40, 'all'], [2, 40, 'all'], [3, 50, 'all']], fx:'bolt', tier:4, desc:'벼락의 용을 부른다'},
 requiem: {name:'진혼곡', keys:'ASDWJK', slots:[0, 1, 2, 4, 5, 6], hits:[[0, 44, 'all'], [1, 24, 'all'], [2, 24, 'all'], [3, 24, 'all'], [4, 64, 'all']], fx:'moon', tier:4, rare:1, desc:'모든 속성을 담은 궁극. 언제나 약점'},
};
const START=['ilseom','crescent','frost','ember','spark'];
const BOONS={
 leech:   {name:'피리 부는 칼', desc:'PERFECT 세 번마다 체력 1 회복'},
 metro:   {name:'메트로놈',     desc:'PERFECT 판정 +20ms, PERFECT 베기 피해 +50%'},
 riposte: {name:'되받아치기',   desc:'쳐내기 반격 피해 3배'},
 encore:  {name:'앙코르',       desc:'마무리가 한 마디 뒤 40% 위력으로 다시 울린다'},
 cresc:   {name:'크레셴도',     desc:'악구를 끊김 없이 이을수록 +12% (최대 +96%)'},
 offbeat: {name:'엇박의 달인',  desc:'엇박 음의 베기 피해 3배'},
 downbeat:{name:'첫 박의 무게', desc:'마디 첫 박에 시작한 악구의 마무리 +50%'},
 variety: {name:'변주',         desc:'직전과 다른 악구를 쓰면 마무리 +35%'},
 refrain: {name:'후렴',         desc:'같은 악구를 되풀이할 때마다 +35% (최대 +140%)'},
 reson:   {name:'속성 공명',   desc:'약점 피해가 1.6배에서 2.2배로'},
 light:   {name:'약공 수련',   desc:'J 피해 2배. J가 이어질수록 몰입이 더 찬다'},
 heavy:   {name:'강공 수련',   desc:'K 피해 2배, K로 끝낸 마무리 +25%'},
 finale:  {name:'클라이맥스',   desc:'필살기 위력 +50%'},
 vigor:   {name:'질긴 삿갓',    desc:'최대 체력 +25'},
};
const FOE={
 goblin: {hp:105, weak:'A',  dmg:12},
 eye:    {hp:80, weak:'W',  dmg:11,  air:1},
 skull:  {hp:150, weak:'D', dmg:15, guard:1},
 shroom: {hp:250, weak:'S', dmg:18},
 spear:  {hp:120, weak:'S', dmg:15, pat:[[3,6],[0,3,6]]}, // 엇박 찌르기
 ronin:  {hp:300, weak:'W', dmg:16, pat:[[0,2,4],[2,3,4]]}, // 세 번 연달아 벤다
 king:   {hp:5800,dmg:12, weak:'D', boss:1, cyc:'DA', name:'망국의 왕'},
 sorcerer:{hp:20000,dmg:12, weak:'W', boss:1, cyc:'WSAD', name:'달을 삼킨 자'},
};
// pat: 한 마디(8칸) 안에서 적이 치는 자리
const STAGES=[
 {name:'달빛 대숲', bg:0, music:'road',  waves:[['goblin'],['goblin','goblin'],['eye','goblin'],['goblin','goblin','eye'],['skull','goblin']], pats:[[0],[0,4],[4]], every:2, pow:1.15},
 {name:'안개 고개', bg:3, music:'road',  waves:[['skull','goblin'],['eye','eye','goblin'],['skull','skull'],['shroom','eye'],['goblin','skull','eye']], pats:[[4],[0,4],[0,2]], every:2, pow:1.7},
 {name:'망국의 왕', bg:4, music:'king',  waves:[['king']], pats:[[0,4],[0,2,4],[4,6],[0,2,4,6],[0,4,6]], every:2},
 {name:'불타는 성하', bg:1, music:'fire', waves:[['goblin','skull'],['spear','goblin'],['eye','spear','eye'],['skull','shroom'],['spear','spear','goblin']], pats:[[0,4],[2,4],[4,6],[0,3,4]], every:2, pow:3.2},
 {name:'구름 위 신사', bg:2, music:'fire',waves:[['skull','spear'],['ronin'],['eye','eye','eye','eye'],['shroom','spear','skull'],['ronin','eye','goblin']], pats:[[0,2,4],[0,3,4],[4,5,6],[2,6]], every:2, pow:3.9},
 {name:'달을 삼킨 자', bg:5, music:'moon',waves:[['sorcerer']], pats:[[0,2,4],[0,3,4],[0,2,4,6],[0,3,6],[0,2,3,4],[4,5,6],[0,1,2,4]], every:2},
];
// 필살기: 자유 입력의 특징을 읽어 연출을 고른다. hits: [박, 비율]
const ULT={
 void:  {name:'무념',     how:'아무것도 누르지 않기', el:null, hits:[[2,.5]], dur:3.5},
 issen: {name:'달 가르기', how:'단 한 번 누르기',     el:null, hits:[[1.5,1.15]], dur:3.2},
 cross: {name:'십자월',   how:'두 번에서 네 번 누르기',    el:null, hits:[[.5,.3],[1,.3],[2,.45]], dur:3.2},
 season:{name:'사계',     how:'여섯 키를 모두 섞기',  el:'*',  hits:[[0,.16],[.5,.16],[1,.16],[1.5,.16],[2.5,.2]], dur:3.5},
 W:     {name:'태풍의 눈', how:'바람 위주로',         el:'W',  hits:[[0,.12],[.5,.12],[1,.12],[1.5,.12],[2,.12],[2.5,.4]], dur:3.4},
 A:     {name:'만년설',   how:'얼음 위주로',          el:'A',  hits:[[.5,.3],[2,.7]], dur:3.4},
 S:     {name:'홍염',     how:'불 위주로',            el:'S',  hits:[[0,.2],[.5,.2],[1,.2],[2,.4]], dur:3.4},
 D:     {name:'뇌신',     how:'번개 위주로',          el:'D',  hits:[[0,.15],[.5,.15],[.75,.15],[1.5,.15],[2,.4]], dur:3.4},
 crush: {name:'산 무너뜨리기', how:'강공(K) 위주로',  el:null, hits:[[2,1.1]], dur:3.6},
 band:  {name:'달맞이 합주', how:'박자에 딱딱 맞춰',  el:null, hits:[[0,.13],[.5,.13],[1,.13],[1.5,.13],[2,.13],[2.5,.5]], dur:3.6},
 flurry:{name:'천화난무', how:'마구 갈기기',          el:null, hits:[0,.25,.5,.75,1,1.25,1.5,1.75].map(x=>[x,.075]).concat([[2.5,.5]]), dur:3.5},
};
function readUlt(keys,e8,origin){ // keys: [{k,t}]
 const n=keys.length; if(!n)return'void'; if(n===1)return'issen'; if(n<=4)return'cross';
 const c={};keys.forEach(q=>c[q.k]=(c[q.k]||0)+1); if(Object.keys(c).length>=6)return'season';
 for(const e of'WASD')if((c[e]||0)>=n*.5)return e;
 if((c.K||0)>=n*.6)return'crush';
 const on=keys.filter(q=>{const x=(q.t-origin)/e8;return Math.abs(x-Math.round(x))*e8<.055;}).length; if(n<=14&&on>=n*.75)return'band';
 return'flurry';
}
const WIN={perfect:.045,great:.085,good:.13};
const GM={perfect:1.5,great:1.2,good:1,off:.4}, GG={perfect:2,great:1.5,good:.6,off:-5};
const EPS=1e-6;

class Game{
 constructor(o={}){
  this.rng=o.rng||Math.random; this.bpmOf=o.bpmOf||(()=>120); this.easy=!!o.easy; this.depth=o.depth||0; this.train=o.train||{};
  this.out=[]; this.maxhp=100+(this.train.hp||0)*10; this.hp=this.maxhp; this.groove=0; this.shield=0;
  this.songs=START.slice(); this.up={}; this.boons={}; this.stage=-1; this.chain=0; this.last=null; this.same=0;
  this.st={perfect:0,great:0,good:0,off:0,parry:0,hurt:0,songs:0,flawless:0,best:0,kills:0,use:{}};
  this.ult=45; this.u=null; this.score=0; this.combo=0; this.offs=0; this.bias=0; this.state='idle';
 }
 emit(type,d={}){d.type=type;this.out.push(d);}
 drain(){const o=this.out;this.out=[];return o;}
 pick(a){return a[Math.floor(this.rng()*a.length)];}
 // t0: 이 스테이지가 시작되는 마디 첫 박의 시각. 격자는 origin 기준
 startStage(i,t,origin=0){
  this.stage=i; this.def=STAGES[i]; this.beat=60/this.bpmOf(this.def.music); this.e8=this.beat/2; this.bar=this.beat*4; this.origin=origin;
  this.wave=-1; this.foes=[]; this.strikes=[]; this.queue=[]; this.phrase=null; this.state='play'; this.stunUntil=-9; this.gStun=-9; this.lastPress=t;
  this.u=null; this.sug=null; this.nextBar=this.barAt(t)+1; this.posture=0; this.breakUntil=-9; this.bossBar=0; this.tStart=t; this.burnBeat=this.beatAt(t); this.nextWaveAt=this.gridUp(t+this.beat,4);
  this.emit('stage',{i,t});
 }
 beatAt(t){return Math.floor((t-this.origin)/this.beat+EPS);}
 barAt(t){return Math.floor((t-this.origin)/this.bar+EPS);}
 gridUp(t,n8){const g=this.e8*n8;return this.origin+Math.ceil((t-this.origin)/g-EPS)*g;}
 slotOf(t){return ((Math.round((t-this.origin)/this.e8)%8)+8)%8;}
 get level(){return this.groove>=90?4:this.groove>=65?3:this.groove>=40?2:this.groove>=18?1:0;}
 get wg(){return this.easy?.17:WIN.good;}
 get mult(){return (1+this.level*.12)*(1+(this.train.atk||0)*.05);}
 alive(){return this.foes.filter(f=>f.hp>0);}
 here(t){return this.foes.filter(f=>f.hp>0&&t>=f.arrive-.05);}
 charge(x){if(!this.u)this.ult=Math.min(100,this.ult+x*(1+(this.train.ult||0)*.1));}
 gain(g){this.groove=Math.max(0,Math.min(100,this.groove+g));}
 spawn(t){
  this.wave++; this.bossBar=0; const w=this.def.waves[this.wave]; const arr=this.gridUp(t+this.beat*1.5,4);
  w.forEach((k,j)=>{const d=FOE[k],sc=(this.easy?.75:1)*(this.def.pow||1)*(1+this.depth*.15)*(this.dare?1.3:1);this.foes.push({k,id:this.wave*10+j,hp:d.hp*sc,max:d.hp*sc,d,born:t,arrive:arr+(d.boss?0:j*this.e8),i:j,weak:this.stage>=3&&!d.boss&&this.rng()<.45?this.pick(['W','A','S','D']):d.weak,guard:!!d.guard,burn:0,hitT:-9});});
  this.emit('wave',{t,n:this.wave,boss:FOE[w[0]].boss?w[0]:null});
 }
 direct(b){ // b번째 마디의 공격을 한 마디 앞서 예고
  const B0=this.foes.find(f=>f.hp>0&&f.d.boss); if(B0&&b%4===0){const c=B0.d.cyc,n=c[(c.indexOf(B0.weak)+1)%c.length];B0.weak=n;this.emit('shift',{foe:B0,w:n});} // 보스 약점은 네 마디마다 바뀐다
  const bt=this.origin+b*this.bar, fs=this.foes.filter(f=>f.hp>0&&f.arrive<=bt-this.beat*.9); if(!fs.length)return;
  this.bossBar++; const rage=fs[0].d.boss&&fs[0].hp<fs[0].max*.4; if(rage&&!fs[0].rage){fs[0].rage=1;this.emit('rage',{foe:fs[0]});}
  if(this.u)return; const dense=rage||this.dare||this.stage>=3&&!this.easy; if(dense&&this.bossBar%3===0)return;
  if(!dense&&this.bossBar%this.def.every!==(fs[0].d.boss?0:1)%this.def.every&&this.def.every>1)return;
  if(bt<this.breakUntil-.01)return;
  let pats=this.def.pats; const boss=fs[0].d.boss;
  if(boss){const p=1-fs[0].hp/fs[0].max,n=Math.max(2,Math.ceil(pats.length*(.4+p*.75)));pats=pats.slice(0,n);}
  if(this.stage===0&&this.wave===0)return; // 첫 적은 때리지 않는다
  const own=fs.find(f=>f.d.pat); const pat=own&&this.rng()<.65?this.pick(own.d.pat):this.pick(pats), by=own&&own.d.pat.includes(pat)?[own]:fs;
  pat.forEach((s,i)=>this.strikes.push({T:bt+s*this.e8,foe:by[i%by.length],slot:s,cued:false,done:null,dmg:by[i%by.length].d.dmg*(this.easy?.5:1)*(1+this.depth*.1)}));
 }
 suggest(t){ // 다음에 칠 악구를 제안. 화면의 유령 음표가 된다
  let t0=this.gridUp(t+this.beat*.9,4); const b=this.barAt(t0+EPS),down=this.origin+b*this.bar;
  if(t0>down+EPS&&this.st.songs<6)t0=this.gridUp(t+this.beat*.9,8);
  const strikes=this.strikes.filter(s=>!s.done&&s.T>=t0-.01&&s.T<t0+this.bar), here=this.alive();
  let best=null,bs=-1e9;
  for(const id of this.songs){const S=SONGS[id];let v=this.rng()*3;
   const ts=S.slots.map(x=>t0+x*this.e8); for(const k of strikes)if(k.T<ts[ts.length-1]+this.e8*.9&&k.T>ts[0]-this.e8*.9)v-=this.stage>=3&&!this.easy?1.5:14; // 후반에는 막으면서 친다
   if(id===this.last)v-=this.boons.refrain?-5:4; if(S.heal)v+=this.hp<this.maxhp*.5?7:-5; if(S.shield)v+=this.shield?-6:0;
   if(here.length>1&&S.hits[0][2]==='all')v+=3; if(here.length<2&&S.hits[0][2]==='front')v+=3; const el=ELEM[S.keys[0]]&&S.keys[0]; if(el||S.rare){if(here[0]&&(S.rare||here[0].weak===el))v+=8; if(S.hits[0][2]==='all')v+=2*here.filter(f=>f.weak===el).length;} v+=(S.tier-1)*(this.easy?.5:1.6);
   if(this.st.songs<2)v+=id==='ilseom'?50:0; if(v>bs){bs=v;best=id;}}
  if(bs<-6){ // 공격과 겹치지 않는 자리가 날 때까지 미룬다
   const k=strikes[strikes.length-1];this.sug={id:best,t0:k?this.gridUp(k.T+this.e8*1.5,2):t0};return;}
  this.sug={id:best,t0};
 }
 tick(t){
  if(this.state!=='play')return;
  if(this.u)this.tickUlt(t);
  if(!this.alive().length&&!this.queue.some(q=>!q.enc)){
   if(this.u)return;
   if(this.wave>=this.def.waves.length-1){this.state='clear';this.healed=Math.round(Math.min(this.maxhp-this.hp,this.maxhp*(.3+(this.train.heal||0)*.04)));this.hp+=this.healed;this.strikes=[];this.phrase=null;this.emit('clear',{t});return;}
   if(this.nextWaveAt==null)this.nextWaveAt=t+this.e8; if(t>=this.nextWaveAt){this.nextWaveAt=null;this.spawn(t);}
  }
  while(t>=this.origin+(this.nextBar-1)*this.bar-.02){this.direct(this.nextBar);this.nextBar++;}
  for(const s of this.strikes){
   if(s.done)continue;
   if(s.foe.hp<=0){s.done='cancel';this.emit('cancel',{s,t});continue;}
   if(!s.cued&&t>=s.T-this.bar-.06){s.cued=true;this.emit('cue',{at:s.T-this.bar,s});}
   if(t>s.T+this.wg+.005){
    if(this.shield>0){this.shield--;s.done='ward';this.emit('ward',{t,s});this.damage(s.foe,18,t,'parry');}
    else{s.done='hit';this.hp-=s.dmg;this.gain(-14);this.combo=0;this.st.hurt++;this.emit('hurt',{t,s});
     if(this.hp<=0){this.hp=0;this.state='dead';this.emit('dead',{t});return;}}
   }
  }
  this.strikes=this.strikes.filter(s=>!s.done||t<s.T+1);
  for(const q of this.queue)if(!q.done&&t>=q.at-EPS){q.done=1;this.strikeAll(q,t);}
  this.queue=this.queue.filter(q=>!q.done);
  const b=this.beatAt(t); if(b>this.burnBeat){this.burnBeat=b;for(const f of this.alive())if(f.burn>0){f.burn--;this.damage(f,5*this.mult,t,'burn');}
   if(t-this.lastPress>this.bar*1.5)this.gain(-2);if(this.groove>92&&b%4===0)this.gain(-2);}
  if(this.phrase&&!this.u){const nx=Math.max(...this.phrase.c.map(id=>this.phrase.t0+SONGS[id].slots[this.phrase.n]*this.e8)); if(t>nx+this.wg+.07)this.brk(t,'late');}
  if(!this.phrase&&!this.u&&(!this.sug||t>this.sug.t0+this.wg+.03))this.suggest(t);
  this.foes=this.foes.filter(f=>f.hp>0||t<f.deadT+1.5);
 }
 brk(t,why){this.phrase=null;this.chain=0;this.sug=null;this.emit('break',{t,why});}
 grade(dt,cap){const a=Math.abs(dt),p=WIN.perfect+(this.boons.metro?.02:0)+(this.easy?.015:0)+(this.train.win||0)*.004;return a<=Math.min(p,cap)?'perfect':a<=Math.min(WIN.great+(this.easy?.02:0),cap)?'great':a<=Math.min(this.wg,cap)?'good':'off';}
 // 필살기: 다음 마디 절반 이상까지 자유 입력, 그 뒤 마무리 연출
 goUlt(t){
  if(this.state!=='play'||this.ult<100||this.u||!this.alive().length)return false;
  this.ult=0;this.phrase=null;this.sug=null;this.strikes.forEach(s=>{if(!s.done)s.done='void';});this.queue=[];
  this.u={t0:t,end:this.gridUp(t+this.beat*3.5,4),keys:[],kind:null};this.emit('ult',{t,end:this.u.end});return true;
 }
 tickUlt(t){
  const u=this.u;
  if(!u.kind&&t>=u.end){u.kind=readUlt(u.keys,this.e8,this.origin);const U=ULT[u.kind];u.fin=u.end;u.stop=u.end+U.dur*this.beat;u.done=0;this.st.ults=(this.st.ults||0)+1;
   if(u.kind==='void'){const h=Math.min(this.maxhp-this.hp,this.maxhp*.35);this.hp+=h;this.emit('heal',{t,h});}
   this.emit('ultfin',{t,e:u.end,kind:u.kind,n:u.keys.length});}
  if(u.kind){const U=ULT[u.kind],pw=(430+this.stage*70)*(1+this.level*.06)*(this.boons.finale?1.5:1);
   while(u.done<U.hits.length&&t>=u.fin+U.hits[u.done][0]*this.beat){const h=U.hits[u.done],last=++u.done===U.hits.length;const fs=this.alive();this.emit('ulthit',{t,e:u.fin+h[0]*this.beat,kind:u.kind,i:u.done-1,n:U.hits.length,last,fs});fs.forEach(f=>{f.guard=false;this.damage(f,pw*h[1],t,'ult',last,U.el);});}
   if(t>=u.stop){this.u=null;this.lastPress=t;this.bossBar=0;this.emit('ultend',{t});}}
 }
 guardKey(raw){ // L: 쳐내기. 공격이 없을 때 누르면 잠깐 빈틈
  if(this.state!=='play'||this.u)return; const t=raw-this.bias;
  if(t<this.gStun){this.gStun=Math.max(this.gStun,t+.12);return;}
  const S=this.strikes.filter(s=>!s.done&&Math.abs(s.T-t)<=this.wg).sort((a,b)=>Math.abs(a.T-t)-Math.abs(b.T-t))[0];
  if(!S){this.gStun=t+.22;this.gain(-1);this.emit('whiff',{t});return;}
  const dt=t-S.T,p=Math.abs(dt)<=WIN.perfect+(this.easy?.02:0.01); S.done='parry';this.st.parry++;if(p)this.st.pparry=(this.st.pparry||0)+1;
  this.gain(p?4:2);this.charge(p?7:4);this.combo++;this.st.best=Math.max(this.st.best,this.combo);this.score+=p?250:150;this.lastPress=t;
  this.emit('parry',{t,e:S.T,s:S,p,dt});
  this.damage(S.foe,(p?30:18)*this.mult*(this.boons.riposte?3:1),t,'parry');
  if(S.foe.d.boss&&t>this.breakUntil){this.posture+=(S.foe.k==='king'?12:9)+(p?5:0);if(this.posture>=100){this.posture=0;this.breakUntil=this.gridUp(t+.1,8)+this.bar*2;this.strikes.forEach(s=>{if(!s.done)s.done='cancel';});this.emit('posture',{t});}}
 }
 press(key,raw){
  if(this.state!=='play')return;
  if(this.u){if(!this.u.kind){this.u.keys.push({k:key,t:raw-this.bias});this.emit('ultkey',{key,t:raw-this.bias,n:this.u.keys.length});}return;}
  const t=raw-this.bias;
  if(t<this.stunUntil){this.stunUntil=Math.max(this.stunUntil,t+.13);this.emit('dull',{t});return;} // 연타하면 계속 비틀거린다
  let P=this.phrase,e=null,keep=null;
  if(P){
   const m=P.c.filter(id=>SONGS[id].keys[P.n]===key).map(id=>({id,e:P.t0+SONGS[id].slots[P.n]*this.e8}));
   if(m.length){m.sort((a,b)=>Math.abs(a.e-t)-Math.abs(b.e-t));e=m[0].e;keep=m.filter(x=>Math.abs(x.e-e)<EPS).map(x=>x.id);}
   else{this.brk(t,'wrong');P=null;}
  }
  if(!P){
   e=this.origin+Math.round((t-this.origin)/this.beat)*this.beat;
   keep=this.songs.filter(id=>SONGS[id].keys[0]===key);
   P=this.phrase={t0:e,c:keep,n:0,g:[]};
  }
  const dt=t-e,g=this.grade(dt,this.e8*.54); this.lastPress=t; this.st[g]++; this.gain(GG[g]);
  if(g!=='off'){this.offs=0;this.combo++;this.st.best=Math.max(this.st.best,this.combo);this.bias+=(Math.max(-.08,Math.min(.08,raw-e))-this.bias)*.03;}
  else{this.combo=0;this.offs++;this.stunUntil=t+(P.n>0?Math.min(.07+.02*this.offs,.14):Math.min(.16+.04*this.offs,.3));}
  P.c=keep;P.n++;P.g.push(g);
  this.charge({perfect:1.3,great:.9,good:.5,off:0}[g]);
  if(g==='perfect'&&this.boons.leech&&this.st.perfect%3===0)this.hp=Math.min(this.maxhp,this.hp+1);
  const off=this.slotOf(e)%2===1;
  const el=ELEM[key]?key:P.el||null; P.el=el; const front=this.here(t)[0]; const fin=P.c.find(id=>SONGS[id].keys.length===P.n);
  this.emit('note',{t,e,dt,g,key,el,n:P.n,c:P.c.slice(),fin,hit:front||null,song:P.c[0]||null});
  if(this.boons.light&&key==='J'&&g!=='off')this.gain(1);
  if(front){if(key==='K'&&g!=='off'&&front.guard){front.guard=false;this.emit('guard',{t,f:front});}this.damage(front,(key==='K'?9:key==='J'?5:4)*GM[g]*(g==='perfect'&&this.boons.metro?1.5:1)*this.mult*(off&&this.boons.offbeat?3:1)*(key==='J'&&this.boons.light||key==='K'&&this.boons.heavy?2:1),t,'slash',0,el);}
  if(!P.c.length){this.phrase=null;this.sug=null;}
  else if(fin)this.finish(fin,P,t,e);
  else this.sug=null;
 }
 finish(id,P,t,e){
  const S=SONGS[id],flawless=P.g.every(g=>g==='perfect'||g==='great')&&P.g.filter(g=>g==='perfect').length*2>=P.g.length;
  let pw=P.g.reduce((a,g)=>a+GM[g],0)/P.g.length*this.mult*(1+(this.up[id]||0)*.6);
  if(flawless){pw*=1.3;this.st.flawless++;}
  if(this.boons.cresc)pw*=1+Math.min(8,this.chain)*.12;
  if(this.boons.downbeat&&this.slotOf(P.t0)===0)pw*=1.5;
  if(this.last===id)this.same++;else{this.same=0;if(this.boons.variety&&this.last)pw*=1.35;}
  if(this.boons.refrain)pw*=1+Math.min(4,this.same)*.35;
  if(this.boons.heavy&&S.keys.endsWith('K'))pw*=1.25;
  this.last=id;this.chain++;this.st.songs++;this.st.use[id]=(this.st.use[id]||0)+1;this.score+=Math.round(200*pw);
  this.gain(flawless?2.5:1);
  S.hits.forEach(([o,d,tg],i)=>this.queue.push({at:e+o*this.e8,d:d*pw,tg,id,i,el:S.rare?'*':P.el,n:S.hits.length}));
  if(this.boons.encore)S.hits.forEach(([o,d,tg],i)=>this.queue.push({at:e+this.bar+o*this.e8,d:d*pw*.4,tg,id,i,el:S.rare?'*':P.el,n:S.hits.length,enc:1}));
  if(S.heal){const h=S.heal*(1+(this.up[id]||0)*.6);this.hp=Math.min(this.maxhp,this.hp+h);this.emit('heal',{t,h});}
  if(S.shield)this.shield=Math.min(2,this.shield+1);
  if(S.burn)this.alive().forEach(f=>f.burn=Math.max(f.burn,S.burn+(this.up[id]||0)*4));
  if(S.stun)this.strikes.forEach(s=>{if(!s.done&&s.T>t+.02){s.done='cancel';this.emit('cancel',{s,t});}});
  if(S.chill){const f=this.here(t)[0];if(f)this.strikes.forEach(s=>{if(!s.done&&s.foe===f&&s.T>t+.02&&(!f.d.boss||s.T<t+this.beat*1.1)){s.done='cancel';this.emit('cancel',{s,t});}});}
  this.emit('finish',{t,e,id,el:S.rare?'*':P.el,flawless,pw,chain:this.chain});
  this.phrase=null;this.sug=null;
 }
 strikeAll(q,t){
  const fs=this.here(t),tg=q.tg==='all'?fs:fs.slice(0,1),S=SONGS[q.id];
  this.emit('blow',{t,q,fx:S.fx,tg:tg.slice()});
  tg.forEach(f=>{f.guard=false;this.damage(f,q.d,t,'fin',q.i===q.n-1,q.el);});
 }
 damage(f,d,t,src,big,el){
  if(f.hp<=0)return; const weak=el&&(el==='*'||el===f.weak); if(weak){d*=this.boons.reson?2.2:1.6;this.st.weak=(this.st.weak||0)+1;if(src==='fin'){this.gain(1);this.charge(1.2);if(f.d.boss&&t>this.breakUntil)this.posture=Math.min(99,this.posture+2);}} if(f.guard&&src==='slash')d*=.25; if(f.d.boss&&t<this.breakUntil)d*=1.8;
  f.hp-=d;f.hitT=t;this.score+=Math.round(d);
  this.emit('dmg',{t,f,d,src,big,weak,el});
  if(f.hp<=0){f.deadT=t;this.st.kills++;this.gain(1);this.emit('kill',{t,f,src});}
 }
 // 스테이지를 깰 때마다 파생 악구 둘을 저절로 익힌다
 learn(){
  const want=[2,2,3,3,4][Math.min(4,this.stage)],r=[];
  for(let q=0;q<2;q++){
   const pool=Object.keys(SONGS).filter(s=>!this.songs.includes(s)&&SONGS[s].tier<=want&&!SONGS[s].rare); if(!pool.length)break;
   const n=e=>this.songs.filter(s=>(ELEM[SONGS[s].keys[0]]?SONGS[s].keys[0]:'J')===e).length, sc=s=>SONGS[s].tier*4-n(ELEM[SONGS[s].keys[0]]?SONGS[s].keys[0]:'J')*2+this.rng()*3;
   const id=pool.map(s=>[sc(s),s]).sort((a,b)=>b[0]-a[0])[0][1]; this.songs.push(id);r.push(id);
  }
  this.sortSongs(); return r;
 }
 sortSongs(){const o='JKWASD';this.songs.sort((a,b)=>(SONGS[a].rare?9:o.indexOf(SONGS[a].keys[0]))-(SONGS[b].rare?9:o.indexOf(SONGS[b].keys[0]))||SONGS[a].tier-SONGS[b].tier);}
 offers(){ // 강화 3택: 비결 위주, 가끔 악구 강화나 한 단 높은 악구
  const r=[],up=Math.min(4,2+Math.floor((this.stage+1)/2)),ns=Object.keys(SONGS).filter(s=>!this.songs.includes(s)&&SONGS[s].tier<=up&&(!SONGS[s].rare||this.stage>=2)),bs=Object.keys(BOONS).filter(b=>b==='vigor'||!this.boons[b]);
  const take=a=>a.splice(Math.floor(this.rng()*a.length),1)[0];
  r.push(ns.length&&this.rng()<.7?{k:'song',id:ns.map(s=>[SONGS[s].tier+this.rng()*1.5,s]).sort((a,b)=>b[0]-a[0])[0][1]}:{k:'boon',id:take(bs)}); r.push({k:'boon',id:take(bs)});
  const used=this.songs.slice().sort((a,b)=>(this.st.use[b]||0)-(this.st.use[a]||0)).slice(0,3);
  r.push(this.rng()<.45?{k:'up',id:this.pick(used)}:{k:'boon',id:take(bs)});
  return r;
 }
 choose(o){
  if(o.k==='song'){this.songs.push(o.id);this.sortSongs();} else if(o.k==='up')this.up[o.id]=(this.up[o.id]||0)+1;
  else{this.boons[o.id]=(this.boons[o.id]||0)+1; if(o.id==='vigor'){this.maxhp+=25;this.hp+=25;}}
 }
}
// 한 악구가 다른 악구의 앞부분이면 긴 쪽을 칠 수 없으므로 금지
for(const a in SONGS)for(const b in SONGS)if(a!==b&&SONGS[b].keys.startsWith(SONGS[a].keys))throw Error('prefix clash '+a+' '+b);
root.CORE={ULT,readUlt,ELEM,KEYS,SONGS,START,BOONS,FOE,STAGES,WIN,Game};
if(typeof module!=='undefined')module.exports=root.CORE;
})(typeof window!=='undefined'?window:globalThis);
