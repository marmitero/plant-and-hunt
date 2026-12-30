// Máscaras de luz difusa para o exterior. Gerar com node tools/feixes.js.
const fs=require('fs'), {createCanvas}=require('@napi-rs/canvas')
const w=1024,h=640,canvas=createCanvas(w,h),d=canvas.getContext('2d'),im=d.createImageData(w,h)
const {sin,cos,sqrt,exp,abs,min,max,pow}=Math
const sat=x=>min(1,max(0,x)),smooth=x=>sat(x)**2*(3-2*sat(x))
function pixel(x,y,a){im.data.set([255,255,255,Math.round(255*sat(a))],4*(y*w+x))}
function band(x,c,r){return exp(-((x-c)**2)/(r*r))}
let seed=42,rand=()=> (seed=seed*16807%2147483647)/2147483647
// A luz que passa pela copa se abre rumo ao chão. As faixas mais finas
// terminam em alturas diferentes e cada grupo tem um perfil próprio.
for(let k=0;k<3;k++){
 let streaks=[]
 for(let i=0;i<24;i++)streaks.push([rand()*2-1,.008+rand()**3*.16,rand()*.40,rand()*.35])
 for(let j=0;j<384;j++)for(let i=0;i<320;i++){
  let y=j/384,x=(i-160)/320,slope=[.57,.39,.68][k],u=(x-slope*(y-.48))/(.074+.14*y)
  let fade=smooth(y/.23)*smooth((1-y)/.47)
  let mist=(.08*sin(i*.11+j*.053)+.06*cos(j*.14-i*.04)+1)
  let a=.16*band(u,0,.78)+.42*band(u,-.22,.20)+.19*band(u,.48,.15)
  for(let [c,r,p,l] of streaks)a+=p*band(u,c,r)*smooth((1-y-l)/.38)
  a*=fade*mist*smooth((1.3-abs(u))/.4)
  a+=.085*band(x,.19,.16)*band(y,.82,.049)
  pixel(k*320+i,j,a*smooth(min(i,319-i)/20))
 }
}
// Halo, feixe de lampião e poeira iluminada
for(let j=0;j<256;j++)for(let i=0;i<256;i++){
 let x=(i-127.5)/128,y=(j-127.5)/128,t=j/256
 let dist=sqrt(x*x+y*y)
 pixel(i,j+384,pow(1-smooth(dist),2)*.36+.64*exp(-dist*dist*24))
 let q=abs(x)/(.06+.86*t)
 pixel(i+256,j+384,smooth(t/.08)*smooth((1-t)/.36)*(1-smooth((q-.4)/.65))*(1-t*.65))
 pixel(i+512,j+384,(1-smooth(dist))**2)
 // Véu azulado. O centro fica ligeiramente mais claro que os cantos.
 pixel(i+768,j+384,.42+.58*(1-smooth(dist*.73)))
}
d.putImageData(im,0,0)
fs.writeFileSync('arte/feixes.png',canvas.toBuffer('image/png'))
