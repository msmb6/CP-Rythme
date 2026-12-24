// 웹판 시험: 내보낸 웹판을 로컬 http 서버(127.0.0.1:8765)로 띄운 뒤 node tests/web_check.js vis|blur
// 연주 중 탭 숨김(vis) 또는 캔버스 포커스 잃음(blur) 뒤 화면을 /tmp/pw/3_after_*.png로 저장한다. playwright와 Chrome 필요
const { chromium } = require(process.env.PW || 'playwright');
(async () => {
  const b = await chromium.launch({ executablePath: process.env.CHROME || undefined, args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--autoplay-policy=no-user-gesture-required'] });
  const p = await b.newPage({ viewport: { width: 960, height: 540 } });
  const logs = [];
  p.on('console', m => logs.push(m.type() + ': ' + m.text()));
  await p.goto('http://127.0.0.1:8765/index.html');
  await p.waitForTimeout(15000);
  await p.mouse.click(480, 270); await p.waitForTimeout(3000);
  await p.keyboard.press('Enter'); await p.waitForTimeout(3000);
  await p.screenshot({ path: '/tmp/pw/1_title.png' });
  await p.keyboard.press('j'); await p.waitForTimeout(4000);
  await p.screenshot({ path: '/tmp/pw/2_play.png' });
  const mode = process.argv[2];
  if (mode === 'vis') {
    await p.evaluate(() => { Object.defineProperty(document, 'hidden', { configurable: true, get: () => true }); document.dispatchEvent(new Event('visibilitychange')); });
  } else {
    await p.evaluate(() => document.querySelector('canvas').dispatchEvent(new Event('blur')));
  }
  await p.waitForTimeout(1500);
  await p.screenshot({ path: '/tmp/pw/3_after_' + mode + '.png' });
  console.log(logs.filter(l => /error|ERROR/.test(l)).slice(0, 10).join('\n'));
  await b.close();
})();
