// 시험 봇을 넣은 웹판을 Chrome(WebGL2)에서 돌려 REPORT 줄을 모은다. tests/web_bot.sh 가 부른다
// node tests/web_bot.js <주소> <기다릴 최대 초> [찾을 글자(이게 나오면 끝)] — 콘솔의 REPORT·SCRIPT ERROR 줄을 그대로 찍고,
// 발도 동안(먹 화면) 프레임 간격 최대값을 'WEBFRAME 최대 …ms'로 찍는다(requestAnimationFrame으로 잼)
const { chromium } = require(process.env.PW || 'playwright');
(async () => {
  const [url, tmax, until] = [process.argv[2], +(process.argv[3] || 300), process.argv[4] || 'FALLOK|FALLBAD'];
  const b = await chromium.launch({ executablePath: process.env.CHROME || undefined, args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--autoplay-policy=no-user-gesture-required'] });
  const p = await b.newPage({ viewport: { width: 1280, height: 720 } });
  let done = false, errs = 0;
  const re = new RegExp(until);
  p.on('console', m => {
    const t = m.text();
    if (/^REPORT|SCRIPT ERROR|USER ERROR|^ERROR:/.test(t)) console.log(t);
    if (/SCRIPT ERROR|USER ERROR|^ERROR:/.test(t)) errs++; // 엔진 오류(ERROR: …)도 센다
    if (re.test(t)) done = true;
  });
  p.on('pageerror', e => { console.log('PAGE ERROR ' + e.message); errs++; });
  await p.goto(url);
  // 프레임 간격 재기(페이지 안에서)
  await p.evaluate(() => { window.__gaps = []; let last = performance.now(); const f = (t) => { window.__gaps.push(t - last); last = t; requestAnimationFrame(f); }; requestAnimationFrame(f); });
  const t0 = Date.now();
  while (!done && Date.now() - t0 < tmax * 1000) await p.waitForTimeout(1000);
  const g = await p.evaluate(() => { const a = window.__gaps.slice(5).sort((x, y) => x - y); return [a.length, a[a.length >> 1] || 0, a[Math.floor(a.length * .99)] || 0, a[a.length - 1] || 0]; });
  console.log(`WEBFRAME 프레임 ${g[0]} 가운데 ${g[1].toFixed(1)}ms 상위1% ${g[2].toFixed(1)}ms 최대 ${g[3].toFixed(1)}ms`);
  console.log(`WEBDONE ${done} 초 ${((Date.now() - t0) / 1000) | 0} 오류 ${errs}`);
  await b.close();
})();
