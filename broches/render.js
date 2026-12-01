const {chromium}=require('playwright');
(async()=>{const b=await chromium.launch();const p=await b.newPage({viewport:{width:794,height:1123},deviceScaleFactor:2});
await p.goto('file://'+process.cwd()+'/broches.html');await p.evaluate(()=>document.fonts.ready);await p.waitForTimeout(800);
await p.screenshot({path:'previa_folha.png',clip:{x:0,y:0,width:794,height:1123}});
const p2=await b.newPage({viewport:{width:400,height:400},deviceScaleFactor:2});
await p2.setContent(`<html><head><link href="https://fonts.googleapis.com/css2?family=Fredoka:wght@600;700&family=Pacifico&display=swap" rel="stylesheet"></head><body style="margin:0;background:#fff"><svg width="0" height="0" style="position:absolute">${require('fs').readFileSync('sticker.svg.part','utf8')}</svg><svg width="400" height="400" viewBox="0 0 200 200"><use href="#st"/></svg></body></html>`);
await p2.evaluate(()=>document.fonts.ready);await p2.waitForTimeout(800);await p2.screenshot({path:'previa_broche.png'});
await p.pdf({path:'broches_boas_ferias.pdf',format:'A4',printBackground:true});await b.close();})();
