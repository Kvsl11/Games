const { chromium } = require('playwright');
(async () => {
  const b = await chromium.launch();
  const p = await b.newPage({ viewport: { width: 794, height: 1123 }, deviceScaleFactor: 1.5 });
  await p.goto('file://' + process.cwd() + '/broches.html');
  await p.evaluate(() => document.fonts.ready);
  await p.waitForTimeout(800);
  const secs = await p.$$('section.page');
  await secs[0].screenshot({ path: 'previa_folha_1_e_2.png' });
  await secs[2].screenshot({ path: 'previa_folha_3.png' });
  await p.pdf({ path: 'broches_boas_ferias.pdf', format: 'A4', printBackground: true });
  console.log('broches:', await p.evaluate(() => document.querySelectorAll('.c').length));
  await b.close();
})();
