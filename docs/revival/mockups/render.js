// Render mockup HTML files to PNG. Usage: node render.js <dpr> file.html...
const { chromium } = require('playwright');
(async () => {
  const dpr = Number(process.argv[2]);
  const browser = await chromium.launch();
  const ctx = await browser.newContext({ viewport: { width: 1280, height: 800 }, deviceScaleFactor: dpr });
  for (const f of process.argv.slice(3)) {
    const page = await ctx.newPage();
    await page.goto('file://' + f);
    await page.evaluate(() => document.fonts.ready);
    await page.waitForTimeout(300);
    const out = f.replace(/\.html$/, dpr === 1 ? '@1x.png' : '.png');
    await page.screenshot({ path: out });
    console.log('wrote', out);
    await page.close();
  }
  await browser.close();
})();
