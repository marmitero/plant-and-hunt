// Cada coluna é uma máscara N, L, S, O. Os quatro sulcos variam por posição.
// O estado de cada planta determina a umidade, sem interromper a borda comum.
const {createCanvas}=require('@napi-rs/canvas'),fs=require('fs')
const cv=createCanvas(256,160),d=cv.getContext('2d')
let seed=1088, rand=n=>Math.floor((seed=seed*16807%2147483647)/2147483647*n)
function rect(x,y,w,h,c){d.fillStyle='#'+c;d.fillRect(x,y,w,h)}
function oval(x,y,w,h,c){
 for(let i=-h;i<=h;i++){
  let a=Math.round(w*Math.sqrt(1-i*i/(h*h)))
  rect(x-a,y+i,2*a+1,1,c)
 }
}
for(let row=0;row<8;row++){
 const wet=row>=4
 const p=(wet?'522d32 693435 793d32 85472f 904e31 9b5832 ad6b41 c38e5d ffe4aa':'86472d 974d2c aa5829 b86630 c67335 d2823b df9349 f2a959 ffc875').split(' ')
 let grain=Array.from({length:256},()=>rand(100))
 for(let mask=0;mask<16;mask++){
  for(let y=0;y<16;y++)for(let x=0;x<16;x++){
   let a=mask&1?16:y,b=mask&2?16:15-x,c=mask&4?16:15-y,l=mask&8?16:x
   // Dentes curtos nas bordas soltas, sempre preenchendo as pontas que se unem.
   if(x>2&&x<13){
    if(a<16&&((x+row*3)%9)<2)a--
    if(c<16&&((x+row*5)%11)<3)c--
   }
   if(y>2&&y<13){
    if(b<16&&((y+row*2)%11)<2)b--
    if(l<16&&((y+row*3)%10)<2)l--
   }
   let dx=Math.min(b,l),dy=Math.min(a,c),g=grain[x+y*16],dist=Math.min(dx,dy,dx+dy-3)
   if(dist<0)continue
   let f=(y+Number(g<9))%4
   let shade=[3,4,4,5][f]+(g<10?1:g>92?-1:0)
   if(dist==0)shade=a==0||l==0?1:2
   else if(dist==1)shade=a==1?2:c==1?6:3
   else if(g==18||g==23)shade=6
   if(wet&&[54,118,119,211].includes(x+y*16))shade=7
   rect(mask*16+x,row*16+y,1,1,p[shade])
  }
 }
}
// Silhueta de copa ancorada ao pé da árvore. Renderizada somente se ela existe.
for(let i=0;i<3;i++){
 let x=32+i*64
 oval(x,144,23,10,'21183926')
 for(let j=0;j<18;j++)oval(x+rand(36)-17,139+rand(11),4+rand(4),3+rand(3),'1714360d')
 oval(x-5,146,12,5,'2116332a')
}
// Reflexos em poças rasas. Pequena ondulação quando uma gota atinge o chão.
for(let i=0;i<4;i++){
 let x=200+i*16
 oval(x,147,7,3,'54333a64')
 oval(x+2,145,5,2,'45547a60')
 rect(x-5,147,3,1,'bdedf9aa');rect(x+2,149,4,1,'c8e7f799')
 if(i<3){
  let a=1+i*2
  rect(x-a,145,1,1,'eefbffba');rect(x+a,145,1,1,'eefbffba')
  rect(x-i,144,2*i+1,1,'ebfaff95');rect(x-i,146,2*i+1,1,'ebfaff86')
 }
}
fs.writeFileSync('arte/canteiros.png',cv.toBuffer('image/png'))
