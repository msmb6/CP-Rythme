// 규칙 대조 시험 (JS 쪽): 원본 CORE.Game을 정해진 난수열과 자동 연주 정책으로 돌리고,
// 입력 목록과 이벤트 기록을 JSON으로 남긴다. Godot 쪽(run_gd.gd)은 같은 입력을 다시 넣어 비교한다.
// 사용: node run_js.js 출력폴더
const fs = require('fs'), path = require('path');
eval(fs.readFileSync(path.join(__dirname, 'core_src.js'), 'utf8'));
const { Game, SONGS, STAGES, FOE } = globalThis.CORE;
const BPM = { road: 112, king: 126, fire: 124, moon: 140 };
const lcg = s => { s = s >>> 0; return () => { s = (Math.imul(s, 1664525) + 1013904223) >>> 0; return s / 4294967296; }; };
const DT = 1 / 120;

function sv(v) {
  if (v == null) return null;
  if (typeof v === 'number') return v;
  if (typeof v === 'boolean') return v ? 1 : 0;
  if (typeof v === 'string') return v;
  if (Array.isArray(v)) return v.map(x => { const y = sv(x); return typeof y === 'number' ? y.toFixed(4) : String(y); }).join(',');
  if (v.k != null && v.id != null && v.d) return 'f' + v.id;
  if (v.T != null && v.slot != null) return 's' + v.T.toFixed(4) + '_' + v.slot;
  if (v.at != null && v.tg != null) return 'q' + v.at.toFixed(4) + '_' + v.i;
  return '?';
}
function ser(e, step) { const o = { step, type: e.type }; for (const k in e) if (k !== 'type') o[k] = sv(e[k]); return o; }
function snap(g, step) { return { step, snap: 1, hp: g.hp, maxhp: g.maxhp, score: g.score, groove: g.groove, ult: g.ult, combo: g.combo, shield: g.shield, stage: g.stage, songs: g.songs.join(','), boons: Object.keys(g.boons).sort().join(','), bias: g.bias, posture: g.posture }; }

function apply(g, a) {
  switch (a.kind) {
    case 'press': g.press(a.key, a.t); break;
    case 'guard': g.guardKey(a.t); break;
    case 'ult': g.goUlt(a.t); break;
    case 'setult': g.ult = 100; break;
    case 'boon': g.choose({ k: 'boon', id: a.id }); break;
    case 'start': g.startStage(a.i, a.t); break;
    case 'next': {
      g.learn(); let picks = g.dare ? 2 : 1; g.dare = false; let offers = g.offers();
      for (let k = 0; k < picks; k++) { g.choose(offers[a.idx[k] % offers.length]); if (k + 1 < picks) offers = g.offers(); }
      g.dare = !!a.dare; g.startStage(a.i, a.t); break;
    }
  }
}

function run(o) {
  const rng = lcg(o.seed), pr = lcg(o.seed * 7 + 1);
  const g = new Game({ rng, bpmOf: m => BPM[m], easy: !!o.easy, depth: o.depth || 0 });
  const log = [], inputs = []; let step = 0, t = 0; const q = []; const done = new Set();
  let ph = 'init'; const act = a => { a.step = step; a.ph = ph; inputs.push(a); apply(g, a); g.drain().forEach(e => log.push(ser(e, step))); };
  const sched = (key, a) => { if (done.has(key)) return; done.add(key); q.push(a); q.sort((x, y) => x.t - y.t); };
  (o.boons || []).forEach(id => act({ kind: 'boon', id }));
  act({ kind: 'start', i: o.stage || 0, t: 0 });
  let fr = null, ultPlanI = 0, lastSet = -99, ended = 'max';
  const MAX = Math.round((o.secs || 900) / DT);
  while (step < MAX) {
    ph = 'pre'; while (q.length && q[0].t <= t) { const a = q.shift(); act(a); }
    g.tick(t); ph = 'post'; g.drain().forEach(e => log.push(ser(e, step)));
    if (g.state === 'dead') { ended = 'dead'; break; }
    if (g.state === 'clear') {
      log.push(snap(g, step));
      if (g.stage >= (o.last ?? 5)) { ended = 'clear'; break; }
      const nx = g.stage + 1, same = STAGES[nx].music === g.def.music, bar = g.bar;
      const T = same ? Math.ceil((t + 1.5 + .1) / bar) * bar : 0;
      q.length = 0; done.clear();
      act({ kind: 'next', i: nx, t: T, idx: [Math.floor(pr() * 3), Math.floor(pr() * 3)], dare: !FOE[STAGES[nx].waves[0][0]].boss && pr() < (o.dare || 0) });
      t = T; step++; continue;
    }
    if (g.state === 'play') {
      const jit = () => (pr() - .5) * 2 * (o.jit ?? .02);
      if (g.u) {
        if (!g.u.kind && !done.has('u' + g.u.t0)) {
          done.add('u' + g.u.t0);
          const plan = (o.ultPlan || ['band'])[ultPlanI++ % (o.ultPlan || ['band']).length];
          const e8 = g.e8, base = g.gridUp(g.u.t0 + .3, 1); let ks = [];
          if (plan === 'void') ks = [];
          else if (plan === 'issen') ks = ['K'];
          else if (plan === 'cross') ks = ['J', 'K', 'J'];
          else if (plan === 'season') ks = ['W', 'A', 'S', 'D', 'J', 'K', 'W'];
          else if ('WASD'.includes(plan)) ks = [plan, plan, 'J', plan, plan, 'K', plan];
          else if (plan === 'crush') ks = ['K', 'K', 'K', 'J', 'K', 'K'];
          else if (plan === 'band') ks = ['J', 'K', 'J', 'K', 'J', 'K', 'J', 'K'];
          else ks = Array.from({ length: 20 }, () => 'WASDJK'[Math.floor(pr() * 6)]);
          ks.forEach((k, i) => q.push({ kind: 'press', key: k, t: plan === 'band' ? base + i * e8 : plan === 'flurry' ? g.u.t0 + .2 + i * .07 : base + i * e8 * 1.5 + .013 }));
          q.sort((x, y) => x.t - y.t);
        }
      } else {
        if (o.forceUlt && g.ult < 100 && g.alive().length && t - lastSet > o.forceUlt) { lastSet = t; act({ kind: 'setult' }); }
        if (g.ult >= 100 && g.alive().length && (o.ultPlan || o.useUlt)) { if (!done.has('L' + Math.floor(t / 4))) { q.length = 0; } sched('L' + Math.floor(t / 4), { kind: 'ult', t: t + .013 }); }
        for (const s of g.strikes) if (!s.done) { const k = 's' + s.T.toFixed(4) + s.slot + s.foe.id; if (!done.has(k)) { if (pr() < (o.parry ?? .9)) sched(k, { kind: 'guard', t: s.T + jit() }); else done.add(k); } }
        const P = g.phrase; let id = null, t0 = 0, n = 0;
        if (o.free) {
          if (P && fr && P.c.includes(fr.id)) { id = fr.id; t0 = P.t0; n = P.n; }
          else if (!P) { if (!fr || t > fr.t0 + 1) fr = { id: g.songs[Math.floor(pr() * g.songs.length)], t0: g.gridUp(t + g.beat * .9, 2) }; id = fr.id; t0 = fr.t0; }
        } else if (P) { id = P.c[0]; t0 = P.t0; n = P.n; } else if (g.sug) { id = g.sug.id; t0 = g.sug.t0; }
        if (id && SONGS[id].keys.length > n) {
          const S = SONGS[id], e = t0 + S.slots[n] * g.e8, k = 'p' + e.toFixed(4);
          if (!done.has(k) && e > t - .05) {
            let key = S.keys[n]; if (pr() < (o.wrong || 0)) key = 'WASDJK'[Math.floor(pr() * 6)];
            if (pr() > (o.skip || 0)) sched(k, { kind: 'press', key, t: e + jit() }); else done.add(k);
          }
        }
        if (o.mash && pr() < o.mash) { const b = t + .05; for (let i = 0; i < 6; i++) q.push({ kind: 'press', key: 'J', t: b + i * .03 }); q.sort((x, y) => x.t - y.t); }
      }
    }
    t += DT; step++;
  }
  log.push(snap(g, step));
  return { name: o.name, steps: step, ended, inputs, log };
}

const SC = [
  { name: 'full_normal', seed: 11, jit: .025 },
  { name: 'full_easy', seed: 22, easy: 1, jit: .06, parry: .6 },
  { name: 'deep2_dare', seed: 33, depth: 2, dare: .8, jit: .03, useUlt: 1 },
  { name: 'sloppy', seed: 44, jit: .12, wrong: .08, skip: .1, parry: .5, mash: .004 },
  { name: 'all_boons', seed: 55, boons: ['leech', 'metro', 'riposte', 'encore', 'cresc', 'offbeat', 'downbeat', 'variety', 'refrain', 'light'], jit: .03, useUlt: 1 },
  { name: 'ults_all', seed: 66, forceUlt: 6, ultPlan: ['void', 'issen', 'cross', 'season', 'W', 'A', 'S', 'D', 'crush', 'band', 'flurry'], jit: .02, secs: 300, last: 1 },
  { name: 'boss_king', seed: 77, stage: 2, jit: .03, useUlt: 1, last: 2 },
  { name: 'freestyle', seed: 99, free: 1, jit: .02, useUlt: 1, ultPlan: ['season', 'void', 'band'] },
  { name: 'boss_moon', seed: 88, stage: 5, jit: .03, useUlt: 1, last: 5 },
  { name: 'mix_easy_deep9_dare', seed: 101, easy: 1, depth: 9, dare: 1, jit: .04, parry: .6, useUlt: 1 },
  { name: 'mix_deep5_dare_sloppy', seed: 102, depth: 5, dare: 1, jit: .09, wrong: .05, skip: .05, parry: .5 },
];
const out = process.argv[2] || '.';
fs.mkdirSync(out, { recursive: true });
for (const o of SC) { const r = run(o); fs.writeFileSync(path.join(out, o.name + '.json'), JSON.stringify(r)); console.log(o.name, 'steps', r.steps, 'events', r.log.length, 'inputs', r.inputs.length, 'last', JSON.stringify(r.log[r.log.length - 1]).slice(0, 160)); }
