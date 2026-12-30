// A origem local de cada endereço é a soleira. Unidades em píxeis do mundo.
// Executar depois de vale.js e fachadas.js. Os PNGs prontos acompanham o jogo.
const {createCanvas,loadImage}=require('@napi-rs/canvas'),fs=require('fs')
const {abs,min,max,floor:F,round:R,hypot,sin}=Math
const pal=s=>s.split(' ')
const front=createCanvas(224*8,192*6),flooring=createCanvas(224*4,112*12)
const lights=createCanvas(224*4,96*3)
const doors=[0,19,0,0,0,-4,1,0,-11,0,0,0]
const span=[60,55,60,55,59,61,62,50,48,66,29,37]
const eaves=[-54,-57,-58,-58,-51,-64,-48,-47,-54,-61,-42,-19]
const wood=pal('452638 733838 9b4d32 bc6939 e69348 f9c46b')
const slate=pal('34283e 514051 776071 a48b83 c8ad90 ecd5ae')
const grass=['103c3a 195133 237338 428c31 69ab32 9dcb44 d2e96b','0b3737 114936 1a6a3a 2e8538 4fa536 86bc37 bddd56','512e35 80362d a34126 c36122 e68828 f3ac33 ffdb63','334560 496079 648899 81a9b9 a2c5dc def5f8 fffeff'].map(pal)
const fruit=pal('e9464b f17449 f5c237 98ca32')
let ctx,seed,season,k,p,snow,x0,y0
const rnd=n=>F((seed=seed*16807%2147483647)*n/2147483647)
function layer(cv,w,h,dx,dy,row){
 ctx=cv.getContext('2d')
 if(row===undefined)row=F(k/4)+season*3
 let col=k%4
 if(cv===front){col+=4*(row%2);row=F(row/2)}
 x0=col*w+dx;y0=row*h+dy
 ctx.save();ctx.beginPath();ctx.rect(col*w,row*h,w,h);ctx.clip()
}
function box(x,y,w,h,c){ctx.fillStyle='#'+c;ctx.fillRect(R(x)+x0,R(y)+y0,w,h)}
const dot=(x,y,c)=>box(x,y,1,1,c)
function oval(x,y,a,b,c){
 for(let j=-b;j<=b;j++){let w=b?R(a*Math.sqrt(1-j*j/b/b)):a;box(x-w,y+j,2*w+1,1,c)}
}
function stroke(x,y,u,v,c){
 let n=max(1,abs(u-x),abs(v-y))
 for(let i=0;i<=n;i++)dot(x+(u-x)*i/n,y+(v-y)*i/n,c)
}
function haze(x,y,w,h,c,a){
 for(let j=-h;j<=h;j++)for(let i=-w;i<=w;i++){
  let q=1-i*i/(w*w)-j*j/(h*h)
  if(q>0){let t=R(a*q*q);if(t)dot(x+i,y+j,c+t.toString(16).padStart(2,'0'))}
 }
}
function slab(x,y,w,h,m=slate){
 let l=3+rnd(2)
 for(let j=-h;j<=h;j++){
  let b=w-max(0,abs(j)-h+2)
  box(x-b,y+j+2,b*2+1,1,m[1]);box(x-b,y+j+1,b*2+1,1,m[2])
  box(x-b,y+j,b*2+1,1,m[j==-h?5:j==h?2:l]);dot(x-b,y+j,m[4])
  if(rnd(2))dot(x+rnd(b*2)-b,y+j,m[l-1])
 }
}
function contact(x,y,w,h){oval(x+2,y+1,w+2,h+1,'28183434');oval(x,y,w,h,'28132976')}
function yard(){
 let W=span[k],D=doors[k],urban=k===10||k===0
 // Pouso da taverna sobre a margem. A mesa fica num tablado apoiado em estacas.
 if(k==3){
  box(43,-12,55,40,'0b233764')
  for(let u of [62,90]){
   oval(u+2,34,8,2,'0922388e');box(u-3,22,7,13,'392335');box(u-2,23,4,10,'744032')
   box(u-6,35,5,1,'94e9ea80');box(u+3,36,7,1,'83d6e699')
  }
  frame(38,19,58,8)
  for(let j=0;j<6;j++){
   let y=-13+6*j
   box(38,y,58,6,wood[0]);box(39,y,56,5,wood[2+j%2]);box(39,y,55,1,wood[4])
   box(42+rnd(22),y+2,13,1,wood[1]);dot(92,y+2,wood[0])
  }
  frame(54,-18,40,5)
  for(let x of [56,90])frame(x,-21,6,13)
  frame(90,-16,6,37)
  for(let y of [-17,21]){oval(93,y,4,3,wood[0]);oval(93,y-1,3,2,wood[4]);dot(93,y-1,wood[2])}
 }
 // Sombra de contato e cor refletida na faixa junto às paredes.
 let earth=snow?'94a5c5':k==5?'7e4f41':k==9?'245352':k==8?'d9953c':urban?'8d6053':'b06734'
 for(let u=-W-9;u<W+10;u+=7){
  haze(u,1+rnd(5),22,12+rnd(8),earth,70)
  if(k!=7||abs(u)>16)haze(u,-2,18,11,'28162c',90)
 }
 if(k==11||k==7){
  for(let i of [-1,1])for(let x=-61;x<63;x++){
   let y=i*5+9+R(2*sin(x/25))
   if(rnd(8)){box(x,y,1,2,'87503980');dot(x,y+2,'ffdd8788')}
  }
 }else if(k!=10){
  // Os degraus encontram o traçado de cada trilha. Desgaste entre as pedras.
  let L=[24,29,18,34,34,39,26,0,29,49][k]
  for(let y=3;y<L;y+=7)haze(D*.9,y,34,19,earth,snow?54:78)
  let pavement=k==9?pal('25263d 283549 395061 537276 7e9685 bedcb2'):k==5?pal('2c2132 443348 5a4754 7b6062 98736b c8a98a'):slate
  if(k!=8)for(let j=0;j*10<L-4;j++){
   let x=R(D*(1-j*.14))+(j%2?3:-2)
   for(let col=-1;col<=1;col++){
    if(k==6&&j>0||j*10>L-12&&col&&rnd(2))continue
    slab(x+col*13+rnd(2),7+j*10+rnd(2),5+rnd(2),3,pavement)
   }
  }
 }
 if(k!=10)for(let a of [-1,1]){
  let x=a*(W+2)
  for(let j=0;j<78;j++){
   let u=x+rnd(39)-21,y=rnd(36)-12
   if(k==3&&u>49)continue
   if(urban&&y>14||abs(u)>95)continue
   if(rnd(6)==0){oval(u,y,2,1,'532c365c');box(u-1,y-1,2,1,slate[4])}
   else box(u,y,1+rnd(3),1,rnd(2)?'4324325a':'ffdc9264')
  }
  if(k==4||k==2)for(let j=0;j<36;j++){
   let u=(a*22)+R(sin(j/15)*4)+(k==2?0:-R(j*.44))
   box(u,j+8,3,1,'7e453541');dot(u+3,j+8,'fff0b882')
  }
 }
 if(k==8){
  for(let t=0;t<128;t++){
   let x=rnd(116)-58,y=rnd(37)
   stroke(x,y,x+rnd(6)-2,y+rnd(3)-1,rnd(2)?'b97426b8':'ffe385cc')
  }
  for(let j=0;j<5;j++){
   let x=15+j*4+(j%2)*4,y=12+j*7
   for(let u of [-1,0,1])stroke(x,y,x+u*2,y-3+abs(u),'82472fb6')
  }
  for(let [x,y] of [[-45,18],[-34,26],[33,15],[10,31]]){stroke(x,y,x+4,y-3,'fff4c6');box(x+1,y-2,3,2,'fff5d9');dot(x+3,y-2,'dfb484')}
 }
 if(k==5){
  haze(38,7,49,22,'342335',186)
  for(let n=0;n<130;n++){
   let x=24+rnd(54),y=rnd(25)-5
   box(x,y,1+rnd(3),1,rnd(3)?'49313aab':'ffc25690')
  }
 }
 if(k==9){
  haze(0,7,80,39,'0ac9bc',95)
  for(let i of [-1,1])for(let y=5;y<39;y+=6){
   let x=i*(22+rnd(5));dot(x,y,'91ffe0');stroke(x,y+1,x+i*3,y+4,'358075')
  }
 }
 if(season==2||snow)for(let j=0;j<65;j++){
  let x=rnd(165)-82,y=rnd(38)-6
  if(abs(x-D)<19||abs(x)>W+14)continue
  if(snow)oval(x,y,1+rnd(3),1,'e6ffffa3')
  else {box(x,y,3,2,p[1]+'a0');box(x,y-1,2,2,p[4+rnd(3)]);dot(x+2,y-2,p[3])}
 }
}
function sprig(x,y,n=6){
 for(let i=0;i<n;i++){
  let a=x+rnd(9)-4,h=2+rnd(5),b=a+(a>x?1:-1)*rnd(4)
  stroke(a,y,b,y-h,p[1]);stroke(a+1,y-1,b+1,y-h,p[3+rnd(2)]);dot(b+1,y-h-1,p[5])
 }
}
function bud(x,y,c){
 box(x-2,y,5,2,'602d37');box(x-1,y-2,3,4,c);box(x-2,y-1,5,2,c);dot(x-1,y-1,'fff5cb');dot(x,y,'ffc440')
}
function bush(x,y,w,h,c='ff8b9a'){
 contact(x,y,w,2)
 oval(x,y-h+1,w,h,p[0])
 for(let j=0;j<w*h*.66;j++){
  let u=rnd(2*w)-w,v=rnd(h*2)-h
  if(u*u/w/w+v*v/h/h>1)continue
  let a=x+u,b=y-h+v,n=max(1,min(4,2+rnd(2)-R(v/h+u/w*.6)))
  box(a-1,b,4,2,p[n-1]);box(a,b-1,3,2,p[n]);dot(a,b-1,p[n+1])
 }
 if(snow){oval(x,y-h*1.7,w-1,3,'aed3e5');oval(x-1,y-h*1.7-1,w-2,2,'f4fffd')}
 else if(c)for(let j=0;j<w/3;j++)bud(x+R((j*5)% (w*2-3))-w+2,y-h-rnd(h),season==2?'ffb12f':c)
}
function ivy(x,y,n,side){
 for(let j=0;j<n;j++){
  let a=x+R(2*sin(j*.31))+side*F(j/13),b=y+j
  dot(a,b,p[0])
  if(j%3)continue
  let s=rnd(2)?-1:1
  box(a-2,b+1,5,3,'20203760');box(a-1,b,4,3,p[1])
  box(a+s-1,b-1,3,3,p[3+rnd(2)]);dot(a+s-1,b-1,p[5]);dot(a+s+1,b+2,p[2])
  if(j%12==3&&!snow&&rnd(2))bud(a,b+1,k==3?'ee6784':'f9e098')
 }
}
function frame(x,y,w,h,pal=wood){
 box(x,y,w,h,pal[0]);box(x+1,y+1,w-2,h-2,pal[1]);box(x+1,y+1,w-3,h-3,pal[3]);box(x+1,y+1,w-3,1,pal[5]);box(x+1,y+1,1,h-3,pal[4])
}
function barrel(x,y,h=19){
 contact(x,y,10,3)
 oval(x,y-3,8,3,wood[0]);box(x-9,y-h,19,h-2,wood[0])
 for(let i=-8;i<=8;i+=3)box(x+i,y-h,2,h-1,wood[i>3?2:3])
 for(let i of [3,h-5]){box(x-9,y-i,19,3,slate[0]);box(x-8,y-i,17,1,slate[3]);box(x-6,y-i,4,1,slate[5])}
 oval(x,y-h,9,4,wood[0]);oval(x,y-h,8,3,wood[4]);oval(x,y-h,7,2,wood[2])
 box(x-6,y-h,13,1,wood[3]);box(x+3,y-h,2,2,wood[0])
 if(snow)oval(x,y-h-2,7,2,'ebffff')
}
function crate(x,y,food=-1){
 contact(x,y,10,2);frame(x-10,y-14,21,15)
 for(let i of [-10,-6,-2])box(x-8,y+i,16,1,wood[1])
 if(food<0){stroke(x-8,y-1,x+8,y-12,wood[1]);stroke(x-8,y-2,x+8,y-13,wood[5]);return}
 for(let n=0;n<10;n++){
  let u=x-8+n%5*4,v=y-14+F(n/5)*3
  oval(u,v,2,2,wood[1]);oval(u,v-1,2,2,fruit[food]);dot(u-1,v-2,'fff293')
  if(n%2)box(u,v-4,2,2,p[2])
 }
 frame(x-10,y-11,21,4)
}
function bench(x,y){
 contact(x,y,16,2)
 for(let a of [-12,10])frame(x+a,y-13,4,14,slate)
 frame(x-16,y-16,33,7)
 frame(x-17,y-8,35,6)
 if(snow)box(x-15,y-17,30,2,'edfafe')
}
function logpile(x,y){
 contact(x,y,16,3)
 for(let j=0;j<3;j++)for(let u=0;u<4-j;u++){
  let a=x-11+7*u+4*j,b=y-3-6*j
  oval(a+3,b-2,5,5,wood[0]);oval(a+2,b-2,4,4,wood[2])
  oval(a,b,4,4,wood[0]);oval(a,b,3,3,wood[4]);oval(a,b,2,2,wood[3]);dot(a,b,wood[1])
 }
 if(snow)oval(x,y-20,10,2,'ecffff')
}
function crystal(x,y,h){
 for(let j=0;j<h;j++){
  let w=min(4,F(j/2),h-j),a=x+R((x<0?-1:1)*(h-j)/5)
  box(a-w,y-h+j,2*w+1,1,'203156')
  box(a-w+1,y-h+j,w,1,'42d8d7');box(a+1,y-h+j,w,1,'2886b5')
  dot(a-w+1,y-h+j,'a6ffff')
 }
}
function verge(){
 if(k==10||k==11||k==7)return
 let W=span[k]
 for(let a of [-1,1]){
  if(k==3&&a==1)continue
  // Vegetação em pequenos grupos, junto à quina e sob as janelas laterais.
  let x=a*(W+4)
  if(k!=5&&k!=2){
   bush(x,-17,11,11,null)
   bush(x+8*a,-6,10,8,k==6||k==0?'fff7aa':null)
  }
  for(let j=0;j<12;j++){
   let u=x+(rnd(29)-8)*a,y=-rnd(19)
   sprig(u,y,4)
   if(!snow&&j%4==0)bud(u,y-4,season==2?'ffc349':j%8?'ff8693':'fffdd2')
  }
 }
}
function trim(){
 // A vegetação cobre alguns píxeis da base. A faixa central fica livre.
 let W=span[k]
 if(k!=10){
  for(let a of [-1,1]){
   let x=a*72
   contact(x,17,17,4)
   if([0,1,6,9].includes(k)){
    for(let j=0;j<2;j++)for(let b=-1;b<=1;b++)slab(x+b*11,14-j*6,5,2)
   }else{
    for(let j of [-11,-5])frame(x-16,17+j,33,5)
    for(let j of [-16,11])frame(x+j,0,6,19)
   }
   for(let i=0;i<6;i++){
    let u=a*(24+rnd(max(4,W-20)))
    if(abs(u-doors[k])<20)continue
    if(![2,5,7,11].includes(k))sprig(u,rnd(6)+2,4)
    else slab(u,rnd(4)+1,3,1)
   }
   if(k!=5&&k!=11&&k!=7)bush(a*W,-3,10,9,k==9?'99e7ff':null)
   if(k!=3||a!=1)sprig(a*88,18)
  }
 }
 if(k==0){
  for(let s of [-1,1]){
   bush(40*s,5,13,7,'ff7578');bush(76*s,6,15,13,'fff099')
   if(s<0)bench(-72,20)
   else bush(70,16,14,7,'ff8575')
   ivy(s*57,-55,25,-s)
  }
 }else if(k==1){
  bush(-72,13,16,12,'ff97bf');bush(-30,5,10,5,'f4ebff')
  for(let j=0;j<3;j++){
   let x=61+10*j
   // Rolos de tecido e de linha.
   frame(x-4,-6,9,23)
   box(x-3,-4,7,18,['c55558','417987','e49f30'][j]);box(x-2,-4,1,18,'ffe4ad')
   for(let n=0;n<4;n++)box(x-3,n*4-2,7,1,'5c204949')
  }
  ivy(-49,-41,27,1)
 }else if(k==2){
  crate(-78,13);crate(-63,17);crate(-72,0)
  barrel(76,16,24)
  for(let j=0;j<3;j++){oval(62,15-j*3,7,3,wood[1]);oval(62,14-j*3,6,2,'d5a04c');oval(62,13-j*3,3,1,'805038')}
  for(let u of [-80,62])sprig(u,19)
 }else if(k==3){
  // Mesinha, dois bancos e caneca.
  barrel(-79,14,23);barrel(-64,17,16)
  for(let s of [59,84]){frame(s-3,9,6,10);oval(s,8,6,3,wood[0]);oval(s,7,5,2,wood[4])}
  frame(67,1,8,17);oval(71,3,12,6,wood[0]);oval(71,1,12,5,wood[4]);box(62,2,18,1,wood[2])
  frame(68,-6,5,8);box(69,-7,4,3,'fff4ce');box(73,-4,2,3,'ffe48d')
  ivy(-47,-56,23,-1);ivy(49,-55,20,1)
 }else if(k==4||k==7){
  for(let i of [-1,1]){
   crate(i*76,6);crate(i*62,15,k==4?0:3);crate(i*81,18,k==4?3:1)
  }
  if(k==4)for(let i of [-1,1])ivy(56*i,-46,19,-i)
 }else if(k==5){
  barrel(-76,15,22)
  // Ferragens, carvão e brasa na boca da forja.
  for(let j=0;j<3;j++){
   let x=-67+j*5
   stroke(x,14,x+5,-9,wood[0]);stroke(x+1,14,x+6,-9,wood[4]);frame(x+1,-10,9,6,slate)
  }
  for(let j=0;j<52;j++){
   let x=59+rnd(26),y=rnd(13)
   oval(x,y,4,3,'282039');box(x-2,y-2,4,2,'5a5362');dot(x+1,y-2,'908392')
  }
  frame(55,9,33,10,slate)
  for(let j=0;j<6;j++)dot(56+rnd(30),8,'ed6f2f')
 }else if(k==6){
  logpile(-72,16);bush(-38,6,14,7,'f67452');bush(38,6,15,7,'ffc344')
  bush(71,11,17,13,'ff7896');bush(79,17,9,6,'fff49b')
  for(let a of [-1,1]){ivy(a*55,-46,24,-a);ivy(a*51,-46,14,-a)}
 }else if(k==8){
  for(let i=0;i<2;i++){
   let x=-85+i*15;frame(x,-2+i*4,15,18)
   for(let j=0;j<23;j++)box(x+1+rnd(12),rnd(13)+i*4,1,4,rnd(2)?'df9429':'fdd963')
   box(x+7,-2+i*4,2,18,wood[1])
  }
  // Bebedouro e balde de ração.
  barrel(77,14,15);frame(54,8,23,10);oval(65,8,11,4,wood[0]);oval(65,8,10,3,'539aa1');box(59,7,8,1,'affff1')
 }else if(k==9){
  for(let a of [-1,1]){
   for(let u of [70,81,60])crystal(a*u,12,14+rnd(16))
   for(let n=0;n<14;n++)slab((55+rnd(31))*a,11+rnd(7),3+rnd(3),2)
   for(let i of [31,56,83])sprig(a*i,7+rnd(9),6)
   ivy(54*a,-51,20,-a)
  }
 }else if(k==10){
  for(let x of [-32,32]){frame(x-7,-10,15,14);bush(x,-7,8,7,'ff9a70')}
 }else{
  for(let j=0;j<4;j++)frame(-85+rnd(4),14-4*j,30,5)
  crate(73,16)
 }
}
function patina(src){
 // Recupera a cor do próprio material nas linhas externas e dá volume sob o beiral.
 const solid=(x,y)=>x>=0&&y>=0&&x<144&&y<160&&src[(x+y*144)*4+3]>248
 for(let y=0;y<150;y++)for(let x=0;x<144;x++){
  if(!solid(x,y))continue
  let u=x-72,v=y-146,idx=(x+y*144)*4
  let edge=!solid(x-1,y)||!solid(x+1,y)||!solid(x,y-1)||!solid(x,y+1)
  let dark=src[idx]+src[idx+1]+src[idx+2]<170
  let cool=[0,2,5,8,9].includes(k)
  let tone=cool?'3c555b':'7a4027'
  if(edge)dot(u,v,(v>-12?'86592f':tone)+(dark?'a9':'46'))
  else if(dark)dot(u,v,tone+'52')
  // Oclusão sob o beiral e junto aos suportes. A sombra perde força ao
  // afastar-se do telhado e se aprofunda nas quinas, sem tapar as janelas.
  if(k!=9&&k<11&&v>=eaves[k]){
   const depth=v-eaves[k],edgeDist=span[k]-abs(u)
   const lip=138*Math.exp(-depth/6.5)
   const corner=edgeDist>=0?63*Math.exp(-edgeDist/5):0
   const sill=(v>=-8?45*Math.exp(-abs(v+2)/3):0)
   let ao=R(min(153,lip+corner+sill))
   if(ao>2)dot(u,v,'30162d'+ao.toString(16).padStart(2,'0'))
  }
  if(v>-12)dot(u,v,(snow?'7aa8c1':season==2?'c45a21':'718332')+(abs(u)>24?'32':'17'))
  else if(k!==9){
   dot(u,v,['ffc05914','badd7917','ed741c27','7395c42f'][season])
   if(rnd(18)<2)dot(u,v,rnd(2)?'ffeba520':'44223026')
  }
  if(snow&&v< -13&&k!=9&&(!solid(x,y-1)||v==eaves[k]-4&&abs(u)<span[k]-3)&&solid(x,y+4)){
   let h=2+R(sin(x/5))+rnd(2)
   box(u,v-1,1,h+2,'9cc1df');box(u,v-2,1,h+1,'e7ffff')
   if(rnd(8)==1)box(u,v+h+1,1,rnd(5),'c1eaf7')
  }
  if(season==2&&y>45&&v<eaves[k]&&rnd(580)==1){box(u,v,3,1,'ffb82b');dot(u+1,v+1,'bf531c')}
 }
}
function glow(src){
 // Os reflexos acompanham a janela e os dois lampiões, abaixo da faixa do telhado.
 for(let v=102;v<144;v++)for(let u=0;u<144;u++){
  const i=(v*144+u)*4
  if(src[i+3]<240||src[i]<212||src[i+1]<133||k===9||k===11)continue
  dot(u-72,v-146,src[i+1]>195?'ffdf85b5':'ff9b3240')
 }
 let color=k==9?'23ffe0':k==2?'61f9ff':'ffad36'
 if(k==11)return
 for(let x of [-1,1])if(k!=10){haze(x*48,15,30,16,'ffb02b',136);haze(x*48,-6,15,14,'ffd479',108)}
 if(k==5)haze(41,-3,41,29,'ff650e',196)
 else if(k==9)haze(0,2,77,42,color,154)
 else{
  haze(doors[k],4,36,28,color,94)
  if(k<8)for(let sign of [-1,1])haze(36*sign,-19,26,27,color,73)
 }
}
async function render(){
 let fac=await loadImage('arte/fachadas.png'),trees=await loadImage('arte/bosque.png')
 let buf=createCanvas(720,480).getContext('2d')
 buf.drawImage(fac,0,0)
 for(k=0;k<12;k++){
  let src=buf.getImageData(k%4*144,F(k/4)*160,144,160).data
  layer(lights,224,96,112,44,F(k/4));glow(buf.getImageData(k%4*144,F(k/4)*160,144,160).data);ctx.restore()
  for(season=0;season<4;season++){
   seed=4081+k*389;p=grass[season];snow=season==3
   layer(flooring,224,112,112,44);yard();seed=4429+k;verge();ctx.restore()
   layer(front,224,192,112,164);patina(src);seed=2343+k*109;trim();ctx.restore()
  }
 }
 const crops=await loadImage('arte/porto.png')
 const layers=require('./sombras.js')(fac,trees,crops,span,doors)
 for(let [name,image] of Object.entries({patios:flooring,beirais:front,...layers,reflexos:lights}))fs.writeFileSync('arte/'+name+'.png',image.toBuffer('image/png'))
}
render().catch(error=>{console.error(error);process.exitCode=1})
