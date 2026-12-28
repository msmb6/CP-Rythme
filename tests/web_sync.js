// 웹판에서 친 소리가 곡의 박 위에 떨어지는지(TODO 303): 곡 버스와 효과음 버스를 브라우저에서 나란히 녹음한다
//   node tests/web_sync.js <봇 옵션 sync 를 넣은 웹판 주소> <출력 폴더>   → music.f32 · sfx.f32 · plan.json · clk.json
//   python3 tests/web_sync.py <출력 폴더> <프로젝트 폴더>                 → 효과음 오차와 곡 시계 오차
const { chromium } = require(process.env.PW || 'playwright'); const fs = require('fs');
(async () => {
  const [url, out] = [process.argv[2], process.argv[3]]; fs.mkdirSync(out, { recursive: true });
  const b = await chromium.launch({ executablePath: process.env.CHROME || undefined, args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', ...(process.env.POLICY ? [] : ['--autoplay-policy=no-user-gesture-required'])] }); // POLICY=1: 진짜 브라우저처럼 첫 키를 눌러야 소리가 켜진다
  const p = await b.newPage({ viewport: { width: 640, height: 360 } });
  if (process.env.SR) await p.addInitScript(r => { const A = window.AudioContext; window.AudioContext = class extends A { constructor(o) { super({ ...o, sampleRate: r }); } }; }, +process.env.SR); // 소리 장치의 표본 수를 바꿔 본다
  await p.addInitScript(() => {
    const C = AudioNode.prototype.connect; let node = null, master = null, sfx = false;
    window.__a = []; window.__t = []; // 소리 덩어리와, 그 첫 표본의 소리 시계
    const src = `registerProcessor('cap2', class extends AudioWorkletProcessor { constructor() { super(); this.a = new Float32Array(16384); this.n = 0; } process(i) { if (!this.n) this.port.postMessage(currentTime); const l = i[0][0], r = i[1][0]; for (let k = 0; k < 128; k++) { this.a[this.n++] = l ? l[k] : 0; this.a[this.n++] = r ? r[k] : 0; } if (this.n >= 16384) { this.port.postMessage(this.a.slice(0)); this.n = 0; } return true; } })`;
    const u = URL.createObjectURL(new Blob([src], { type: 'text/javascript' }));
    const tap = x => node || (node = x.audioWorklet.addModule(u).then(() => { const n = new AudioWorkletNode(x, 'cap2', { numberOfInputs: 2, channelCount: 1, channelCountMode: 'explicit' }), g = x.createGain(); g.gain.value = 0; n.port.onmessage = e => typeof e.data === 'number' ? window.__t.push(e.data) : window.__a.push(e.data); window.__rate = x.sampleRate; window.__ctx = x; C.call(n, g); C.call(g, x.destination); return n; }));
    AudioNode.prototype.connect = function (d) {
      if (d instanceof BiquadFilterNode) tap(this.context).then(n => C.call(this, n, 0, 0)); // 곡 버스의 출구(필터 앞)
      else if (this instanceof BiquadFilterNode) master = d;
      else if (master && d === master && this instanceof GainNode && !sfx) { sfx = true; tap(this.context).then(n => C.call(this, n, 0, 1)); } // 다음이 효과음 버스
      return C.apply(this, arguments);
    };
  });
  let done = false; const clk = [], keys = [];
  p.on('console', m => { const t = m.text(); if (t.startsWith('SYNCKEY ')) keys.push(+t.slice(8)); else if (t.startsWith('SYNCPLAN ')) fs.writeFileSync(out + '/plan.json', t.slice(9)); else if (t.startsWith('SYNCCLK ')) clk.push(t.slice(8).split(' ').map(Number)); else if (/SYNCEND/.test(t)) done = true; else if (/ERROR/.test(t)) console.log(t); });
  await p.goto(url); const t0 = Date.now();
  await p.evaluate(() => { window.__k = []; addEventListener('keydown', e => window.__k.push(e.timeStamp), true); }); // 브라우저가 적어 둔, 정말 누른 때
  await p.waitForTimeout(9000); await p.evaluate(() => document.getElementById('canvas').focus());
  while (!done && Date.now() - t0 < 180000) { await p.waitForTimeout(350 + Math.random() * 170); if (!done) await p.keyboard.press('v'); } // 아무 때나 키를 하나(처음 화면의 V: 흔들림 켜고 끄기)
  const n = await p.evaluate(() => window.__a.length), I = await p.evaluate(() => ({ rate: window.__rate, t: window.__t, base: window.__ctx.baseLatency, outl: window.__ctx.outputLatency }));
  const L = []; for (let k = 0; k < n; k += 40) { const s = await p.evaluate(([a, z]) => { const c = window.__a.slice(a, z), f = new Float32Array(c.length * 16384); c.forEach((x, i) => f.set(x, i * 16384)); const u = new Uint8Array(f.buffer); let q = ''; for (let j = 0; j < u.length; j += 32768) q += String.fromCharCode.apply(null, u.subarray(j, j + 32768)); return btoa(q); }, [k, Math.min(n, k + 40)]); L.push(Buffer.from(s, 'base64')); }
  fs.writeFileSync(out + '/two.f32', Buffer.concat(L)); fs.writeFileSync(out + '/clk.json', JSON.stringify({ ...I, clk, keys, down: await p.evaluate(() => window.__k) }));
  console.log('녹음', (n * 8192 / I.rate).toFixed(1), '초', done ? '끝까지' : '시간 넘음', JSON.stringify({ ...I, t: I.t.length }), '시계 줄', clk.length); await b.close();
})();
