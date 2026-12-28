// 웹판에서 실제로 나가는 소리를 녹음해 잰다(TODO 297). Godot의 웹 소리는 버스 효과(필터·압축기)를 쓰지 못해서
// export_presets.cfg 의 '웹판의 소리 사슬'이 브라우저의 것을 끼우는데, 그것이 제대로 끼워졌는지 본다
//   PW=<playwright 폴더> CHROME=<chrome> node tests/web_audio.js <내보낸 웹판 주소>      (1분 남짓. 소리 장치는 없어도 된다)
//   sh tests/web_bot.sh <godot> 가 마지막에 함께 돌린다
// 보는 것: 처음 화면의 곡이 먹먹한가(2kHz 위가 전체보다 28dB 넘게 작음. 고치기 전에는 -16dB), 연주에서는 다시 밝은가, 넘친(1.0) 샘플이 없는가 → WEBAUDIOOK / WEBAUDIOBAD
const { chromium } = require(process.env.PW || 'playwright');
(async () => {
  const b = await chromium.launch({ executablePath: process.env.CHROME || undefined, args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--autoplay-policy=no-user-gesture-required'] });
  const p = await b.newPage({ viewport: { width: 640, height: 360 } });
  await p.addInitScript(() => { // 마지막에 스피커로 가는 연결을 녹음기에도 잇는다
    const C = AudioNode.prototype.connect, node = new Map();
    window.__a = []; window.__rate = 0;
    const src = `registerProcessor('cap', class extends AudioWorkletProcessor { constructor() { super(); this.a = new Float32Array(16384); this.n = 0; } process(i) { const l = i[0][0], r = i[0][1] || l; for (let k = 0; k < 128; k++) { this.a[this.n++] = l ? l[k] : 0; this.a[this.n++] = r ? r[k] : 0; } if (this.n >= 16384) { this.port.postMessage(this.a.slice(0)); this.n = 0; } return true; } })`;
    const url = URL.createObjectURL(new Blob([src], { type: 'text/javascript' }));
    const tap = x => { if (!node.has(x)) node.set(x, x.audioWorklet.addModule(url).then(() => { const n = new AudioWorkletNode(x, 'cap', { outputChannelCount: [2], channelCount: 2, channelCountMode: 'explicit' }), g = x.createGain(); g.gain.value = 0; n.port.onmessage = e => window.__a.push(e.data); window.__rate = x.sampleRate; C.call(n, g); C.call(g, x.destination); return n; })); return node.get(x); };
    AudioNode.prototype.connect = function (d) { if (d === this.context.destination) tap(this.context).then(n => C.call(this, n)); return C.apply(this, arguments); };
  });
  let errs = 0;
  p.on('pageerror', e => { console.log('PAGE ERROR ' + e.message); errs++; });
  p.on('console', m => { if (/SCRIPT ERROR|USER ERROR|^ERROR:/.test(m.text())) { console.log(m.text()); errs++; } });
  await p.goto(process.argv[2]);
  const len = () => p.evaluate(() => window.__a.length), wait = s => p.waitForTimeout(s * 1000);
  // 그 사이에 나간 소리: 크기(dB), 2kHz 위가 차지하는 크기(dB), 넘친 샘플 수
  const seg = (a, z) => p.evaluate(([a, z]) => {
    let o = 0, h = 0, n = 0, over = 0, max = 0, x1 = 0, x2 = 0, y1 = 0, y2 = 0;
    const w = 2 * Math.PI * 2000 / window.__rate, q = Math.sin(w) / 1.414, c = Math.cos(w), a0 = 1 + q; // 2kHz 고역 통과(2차)
    const b0 = (1 + c) / 2 / a0, b1 = -(1 + c) / a0, a1 = -2 * c / a0, a2 = (1 - q) / a0;
    for (const s of window.__a.slice(a, z)) for (let k = 0; k < s.length; k += 2) {
      const m = Math.max(Math.abs(s[k]), Math.abs(s[k + 1])); if (m > 1) over++; if (m > max) max = m;
      const x = (s[k] + s[k + 1]) / 2, y = b0 * x + b1 * x1 + b0 * x2 - a1 * y1 - a2 * y2; x2 = x1; x1 = x; y2 = y1; y1 = y; o += x * x; h += y * y; n++;
    }
    return { rms: 10 * Math.log10(o / n + 1e-12), hi: 10 * Math.log10((h + 1e-12) / (o + 1e-12)), over, max };
  }, [a, z]);
  while (!(await len())) await wait(1); // 소리가 켜질 때까지
  await wait(4); await p.keyboard.press('Space'); await wait(7); await p.keyboard.press('Space'); // 오프닝을 켜고, 넘긴다
  await wait(4); const t0 = await len(); await wait(8); const t = await seg(t0, await len()); // 처음 화면
  await p.keyboard.press('Space'); await wait(5); const g0 = await len(); // 첫 스테이지: 마구 쳐서 소리를 겹친다
  for (let i = 0; i < 120; i++) { await p.keyboard.press('JKWASDJK'[i % 8]); await wait(.1); }
  const g = await seg(g0, await len());
  const ok = t.hi < -28 && g.hi > -30 && g.over === 0 && t.over === 0 && t.rms > -40 && g.rms > -40 && errs === 0;
  console.log(`WEBAUDIO 처음 화면 ${t.rms.toFixed(1)}dB, 2kHz 위 ${t.hi.toFixed(1)}dB · 연주 ${g.rms.toFixed(1)}dB, 2kHz 위 ${g.hi.toFixed(1)}dB, 최대 ${g.max.toFixed(2)}, 넘친 샘플 ${g.over} · 오류 ${errs} ${ok ? 'WEBAUDIOOK' : 'WEBAUDIOBAD'}`);
  await b.close(); process.exit(ok ? 0 : 1);
})();
