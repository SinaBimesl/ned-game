const {chromium}=require(process.env.NED_PLAYWRIGHT_MODULE || '/workspace/web-tests/node_modules/playwright');
const assert=require('node:assert/strict');
const fs=require('node:fs');
const out=process.env.NED_VALIDATION_OUTPUT || '/workspace/deliverables';
fs.mkdirSync(out,{recursive:true});
(async()=>{
 const browser=await chromium.launch({executablePath:'/usr/bin/chromium',headless:true,args:['--no-sandbox','--disable-dev-shm-usage','--enable-unsafe-swiftshader']});
 const page=await browser.newPage({viewport:{width:390,height:844}});
 const errors=[],remote=[];
 page.on('pageerror',e=>errors.push(e.message));
 page.on('request',r=>{if(!/^(http:\/\/127\.0\.0\.1:4173|data:|blob:)/.test(r.url()))remote.push(r.url())});
 await page.addInitScript(()=>{
  window.__players=[];
  const play=HTMLMediaElement.prototype.play;
  HTMLMediaElement.prototype.play=function(){
   if(!window.__players.includes(this))window.__players.push(this);
   return play.apply(this,arguments);
  };
 });
 const enableSemantics=async()=>{
  const placeholder=page.locator('flt-semantics-placeholder');
  if(await placeholder.count())await placeholder.evaluate(e=>e.click());
 };
 const button=async(name)=>{
  await page.getByRole('button',{name,exact:typeof name==='string'}).click();
  await page.waitForTimeout(500);
 };
 const semantics=()=>page.locator('flt-semantics-host').evaluate(e=>e.innerHTML);
 await page.goto('http://127.0.0.1:4173');
 await page.locator('flt-semantics-placeholder').waitFor({state:'attached'});
 await enableSemantics();
 await button(/Kids/);
 await page.screenshot({path:out+'/v11-home.png'});
 await page.mouse.wheel(0,350);
 await page.waitForTimeout(500);
 await button(/Challenge arcade/);
 assert.ok((await semantics()).includes('Explorer'));
 assert.ok((await semantics()).includes('Food'));
 assert.ok((await semantics()).includes('Travel'));
 await button(/Meaning match/);
 await button('Start challenge');
 assert.ok((await semantics()).includes('20 points'));
 await page.screenshot({path:out+'/v11-arcade.png'});
 const words={cat:'گربه',dog:'سگ',cow:'گاو',pig:'خوک',duck:'اردک',fish:'ماهی',bird:'پرنده',bee:'زنبور'};
 for(let i=0;i<5;i++){
  const html=await semantics();
  const correct=Object.keys(words).find(w=>html.includes(words[w]));
  assert.ok(correct,'A visible age-appropriate meaning');
  if(i===0){
   const names=await page.getByRole('button').evaluateAll(ns=>ns.map(n=>n.getAttribute('aria-label')||n.textContent));
   const choices=names.filter(n=>Object.keys(words).includes(n));
   assert.equal(choices.length,3,'Explorer children get three choices');
   const wrong=choices.find(n=>n!==correct);
   await button(wrong);
   assert.ok((await semantics()).includes('Almost!'));
  }
  await button(correct);
  if(i===2)assert.ok((await semantics()).includes('Streak bonus! +15'));
  await button(i===4?'Finish quest':'Next question');
 }
 await page.getByRole('button',{name:'Choose another challenge'}).waitFor();
 const html=await semantics();
 assert.ok(html.includes('Quest complete!'));
 assert.ok(html.includes('75 points'),'20 welcome + 50 answers + 5 streak');
 await page.waitForFunction(()=>localStorage.getItem('flutter.progress.level')==='2');
 const music=await page.evaluate(()=>window.__players.map(p=>({paused:p.paused,time:p.currentTime,volume:p.volume})));
 assert.ok(music.some(p=>!p.paused&&p.time>0&&p.volume<=.12),'Real low-volume media playback');
 await page.screenshot({path:out+'/v11-arcade-result.png'});
 await button('Choose another challenge');
 assert.ok((await semantics()).includes('Level 2'));
 await button('Back');
 await page.mouse.wheel(0,700);
 await button('Settings');
 const musicSwitch=page.getByRole('switch',{name:/Background music/});
 assert.equal(await musicSwitch.count(),1,'One independent music switch');
 await musicSwitch.click();
 await page.waitForFunction(()=>localStorage.getItem('flutter.settings.music_enabled')==='false');
 assert.ok(await page.evaluate(()=>window.__players.filter(p=>p.volume<=.12).every(p=>p.paused)),'Music stops when disabled');
 await button('Back');
 await page.reload();
 await page.waitForTimeout(2500);
 await enableSemantics();
 assert.equal(await page.evaluate(()=>localStorage.getItem('flutter.settings.music_enabled')),'false');
 await page.mouse.wheel(0,700);
 await button('Settings');
 const savedSwitch=page.getByRole('switch',{name:/Background music/});
 assert.equal(await savedSwitch.getAttribute('aria-checked'),'false');
 assert.deepEqual(errors,[]);
 assert.deepEqual(remote,[]);
 console.log('PASS meaning quest with deliberate wrong answer, three child choices, 20 welcome points, streak bonus, 75-point result, saved next level, live low-volume MP3 playback, music switch stop and persistence. No browser errors or external resources.');
 await browser.close();
})().catch(e=>{console.error(e);process.exit(1)});
