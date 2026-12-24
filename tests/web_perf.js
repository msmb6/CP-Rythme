// 웹판 시작 시간·프레임 간격·오래 켜 두기(wasm 메모리). 내보낸 웹판을 127.0.0.1:8765로 띄운 뒤 node tests/web_perf.js [분]
// 소프트웨어 GPU(swiftshader)로 돌면 프레임 간격은 실제 기기보다 크게 나온다
const { chromium } = require(process.env.PW || 'playwright');
(async () => {
  const MIN = +(process.argv[2] || 10);
  const b = await chromium.launch({ executablePath: process.env.CHROME || undefined, args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--autoplay-policy=no-user-gesture-required'] });
  const p = await b.newPage({ viewport: { width: 960, height: 540 } });
  await p.addInitScript(() => {
    const oi = WebAssembly.instantiate, os = WebAssembly.instantiateStreaming;
    const grab = r => { try { const ex = (r.instance || r).exports; for (const k in ex) if (ex[k] instanceof WebAssembly.Memory) window.__mem = ex[k]; } catch (e) {} return r; };
    WebAssembly.instantiate = function () { return oi.apply(this, arguments).then(grab); };
    if (os) WebAssembly.instantiateStreaming = function () { return os.apply(this, arguments).then(grab); };
    window.__t0 = performance.now();
  });
  let tEngine = null;
  const t0 = Date.now();
  p.on('console', m => { if (!tEngine && /Godot Engine v/.test(m.text())) tEngine = Date.now() - t0; });
  await p.goto('http://127.0.0.1:8765/index.html');
  await p.waitForFunction(() => document.getElementById('status').style.display === 'none' || getComputedStyle(document.getElementById('status')).visibility === 'hidden' || !document.getElementById('status').offsetParent, null, { timeout: 60000 }).catch(() => {});
  const tReady = Date.now() - t0;
  await p.waitForTimeout(1500);
  const tk = Date.now();
  await p.mouse.click(480, 270);
  // 오프닝이 시작되면(곡·효과음 불러오기 끝) 넘김
  await p.waitForTimeout(2500);
  await p.keyboard.press('Enter'); await p.waitForTimeout(1500);
  const mem = async () => p.evaluate(() => window.__mem ? Math.round(window.__mem.buffer.byteLength / 1048576) : -1);
  const frames = async (ms) => p.evaluate((ms) => new Promise(res => { const a = []; let last = performance.now(); const end = last + ms; function f(t) { a.push(t - last); last = t; if (t < end) requestAnimationFrame(f); else { a.sort((x, y) => x - y); res({ n: a.length, mean: +(a.reduce((s, x) => s + x, 0) / a.length).toFixed(1), p95: +a[Math.floor(a.length * .95)].toFixed(1), max: +a[a.length - 1].toFixed(1) }); } } requestAnimationFrame(f); }), ms);
  await p.keyboard.press('j');
  const keys = ['w', 'j', 'k', 'a', 'j', 'k', 's', 'j', 'k', 'd', 'j', 'k', ' '];
  let ki = 0;
  const hit = setInterval(() => { p.keyboard.press(keys[ki++ % keys.length]).catch(() => {}); }, 268); // 112BPM 8분음 근처
  const m0 = await mem();
  const f0 = await frames(10000);
  console.log(`engine log ${tEngine}ms, loading hidden ${tReady}ms, wasm mem start ${m0}MB, frames(10s) ${JSON.stringify(f0)}`);
  for (let i = 1; i <= MIN; i++) {
    await p.waitForTimeout(60000);
    // 죽거나 결과 화면이면 다시 시작
    await p.keyboard.press('j').catch(() => {});
    console.log(`${i}min wasm ${await mem()}MB`);
  }
  console.log('frames(10s) end', JSON.stringify(await frames(10000)));
  clearInterval(hit);
  await b.close();
})();
