const { chromium }=require('playwright'), assert=require('node:assert/strict')
;(async()=>{
 const browser=await chromium.launch({executablePath:process.env.CHROME || '/usr/bin/chromium',headless:true,args:['--no-sandbox','--disable-dev-shm-usage']})
 try{
 const page=await browser.newPage({viewport:{width:852,height:393},hasTouch:true,isMobile:true})
 page.setDefaultTimeout(2500)
 const errors=[]
 page.on('pageerror',err=>errors.push(String(err)))
 await page.goto(require('url').pathToFileURL(process.argv[2]).href)
 let count=0
 async function click(...names){
  for(let name of names){
   await page.getByRole('button',{name,exact:false}).first().tap()
   count++
   assert(await page.evaluate(()=>document.documentElement.scrollWidth<=innerWidth),name+' overflow')
  }
 }
 await page.screenshot({path:'/tmp/mobile.png'})
 await click('हिन्दी','English','New case','Accept duty','East / West','Take your time','Parking rail','Examine','Locations','Iqbal','What did','Locations','Pharmacy','Review','06:15')
 await page.screenshot({path:'/tmp/case.png'})
 await click('Locations','Iqbal','Show the footage','Locations','Rekha','Who issued','Return','Check the driver','Locations','Dev','Where','Request order','Ravi')
 assert(await page.getByText(/Request refused/).isVisible())
 await page.reload()
 await click('Continue','Evidence','Broken seal','Yard copy','Camera 03','T-9 register')
 await page.setViewportSize({width:360,height:800})
 await page.screenshot({path:'/tmp/board.png',fullPage:true})
 await click('Request order','Dev','Explain the order','An unauthorized')
 assert(await page.getByText(/11 more/).isVisible())
 assert.deepEqual(errors,[])
 console.log('Phone case OK:',count,'taps, reload, wrong request and review')
 }finally{await browser.close()}
})().catch(e=>{console.error(e);process.exit(1)})
