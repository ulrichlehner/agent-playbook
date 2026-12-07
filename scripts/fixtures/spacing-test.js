// Run by scripts/check.sh: spacing-check.js fires on spacing-bad.html, stays quiet on spacing-good.html.
const { chromium } = require('playwright');
const dir = __dirname, js = require('path').join(dir, '../../kit/.agents/skills/ui-design/spacing-check.js');
(async () => {
  let b;
  try { b = await chromium.launch(); } catch (e) { console.log('browser: ' + e.message.split('\n')[0]); process.exit(2); }
  const p = await b.newPage(), errs = [];
  const run = async (f) => {
    await p.goto('file://' + dir + '/spacing-' + f + '.html');
    await p.addScriptTag({ path: js });
    return p.evaluate(() => spacingCheck());
  };
  const bad = (await run('bad')).map((x) => x.rule);
  for (const r of ['heading', 'inside-between', 'touch']) if (!bad.includes(r)) errs.push('bad page: no ' + r);
  const good = await run('good');
  if (good.length) errs.push('good page flagged: ' + JSON.stringify(good));
  const n = await p.evaluate(() => { spacingCheck({ overlay: true }); return document.querySelectorAll('.spacing-overlay').length; });
  const m = await p.evaluate(() => { spacingCheck.clear(); return document.querySelectorAll('.spacing-overlay').length; });
  if (!n || m) errs.push('overlay add/clear: ' + n + '/' + m);
  await b.close();
  if (errs.length) { console.log(errs.join('\n')); process.exit(1); }
})().catch((e) => { console.log(e.message.split('\n')[0]); process.exit(1); });
