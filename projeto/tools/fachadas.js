// Planta baixa: a soleira de cada módulo medeia a linha (72,146).
// Gerar na raiz com node tools/fachadas.js. Não usa recursos de outros jogos.
const fs=require('fs'),{createCanvas}=require('@napi-rs/canvas')
const W=144,H=160,N=12,canvas=createCanvas(4*W,6*H+48),ctx=canvas.getContext('2d')
let seed,slot,pix
const {round:R,floor:F,sqrt,abs,min,max,cos,sin,PI}=Math
const rng=n=>F((seed=seed*16807%2147483647)*n/2147483647),choose=a=>a[rng(a.length)]
const ramp=s=>s.split(' '),ink='251c36',shade='43283a',butter='fff3bc',gold='ffbf46',cream='f9dd9d'
const oak=ramp('412137 6b3434 975039 bc6f40 e59753 ffcb76')
const pine=ramp('3d2835 683e34 9d6242 cb8b55 efb770 ffdc96')
const warm=ramp('694038 985637 bb7950 da9969 eec589 ffedba')
const white=ramp('574153 93615a c69272 e5b98e ffdfa6 fff4d2')
const stone=ramp('35283e 514058 766177 968697 b8acac e8d4bb')
const iron=ramp('201e37 34314c 474666 626589 8d93af c6d0d0')
const blue=ramp('20233d 263557 2f537b 35749c 5ca7be 91d6d9')
const green=ramp('173338 174741 22614b 33865a 61ae64 a9d568')
const jade=ramp('182842 1e4053 196168 218684 49b69b 9bdfb7')
const brick=ramp('4a2136 792336 a73836 d05838 ed8141 ffb15a')
const wine=ramp('311d3b 552341 802f50 a24357 d7606b ff9781')
const violet=ramp('271d3d 412349 602959 883961 b25778 e1888c')
const brass=ramp('542136 914230 c5732e e89b34 ffc659 fff6a7')
const cyan=ramp('181630 1a2550 214163 276285 31c6d6 9ffff4')
const leaf=ramp('173139 215239 36723c 5d9937 96bc3f d4df65')
function start(n){seed=8409+n*47213;slot=n;pix=Array.from({length:H},()=>Array(W).fill(null))}
function dot(x,y,c){if(typeof c!=="string")throw new Error([slot,x,y,c].join(","));x=R(x);y=R(y);if(x>=0&&x<W&&y>=0&&y<H)pix[y][x]=c}
function box(x,y,w,h,c){for(let v=0;v<h;v++)for(let u=0;u<w;u++)dot(x+u,y+v,c)}
function line(x,y,X,Y,c,d=1){let n=max(1,abs(X-x),abs(Y-y));for(let i=0;i<=n;i++)box(x+(X-x)*i/n,y+(Y-y)*i/n,d,d,c)}
function ellipse(x,y,a,b,c){for(let j=-b;j<=b;j++){let n=R(a*sqrt(1-j*j/b/b));box(x-n,y+j,n*2+1,1,c)}}
function disc(x,y,r,c){ellipse(x,y,r,r,c)}
// A luz do alto à esquerda colore a borda com o próprio material.
// Conservar os vãos escuros e as linhas internas, sem expandir traços já existentes.
const lineColors=new Set([ink,shade,...[oak,pine,stone,iron,blue,green,jade,brick,wine,violet,brass,cyan,leaf].map(p=>p[0])])
const rgb=c=>[0,2,4].map(i=>parseInt(c.slice(i,i+2),16))
function paintEdge(x,y,c){
 if(c&&!lineColors.has(c))return c
 let sum=[0,0,0],count=0,lit=false,open=false
 for(const [dx,dy] of [[0,-1],[-1,0],[1,0],[0,1]]){
  let n=pix[y+dy]?.[x+dx]
  if(n?.length!==6){
   open=true
   if(c&&(dx<0||dy<0))lit=true
   continue
  }
  if(!c){
   if(lineColors.has(n))return null
   if(dx>0||dy>0)lit=true
  }
  if(lineColors.has(n))n=pix[y+2*dy]?.[x+2*dx]
  if(n?.length!==6||lineColors.has(n))continue
  const color=rgb(n)
  for(let j=0;j<3;j++)sum[j]+=color[j]
  count++
 }
 if(!count)return c
 const edge=!c||open
 const amount=edge ? (lit ? .55 : .32) : (c===ink ? .34 : .25)
 let base=rgb(c||ink)
 const line=base.map((v,i)=>R(v+(sum[i]/count-v)*amount).toString(16).padStart(2,'0')).join('')
 return c?line:line+(lit?'bf':'e0')
}
function end(){
 const im=ctx.createImageData(W,H)
 for(let y=0;y<H;y++)for(let x=0;x<W;x++){
  const c=paintEdge(x,y,pix[y][x])
  if(c){let i=(y*W+x)*4;for(let k=0;k<4;k++)im.data[i+k]=parseInt(c.slice(k*2,k*2+2)||'ff',16)}
 }
 ctx.putImageData(im,slot%4*W,F(slot/4)*H)
}
function base(w,r=9){ellipse(72,144,w,r,'37213742');ellipse(72,143,w-7,r-3,'32182f53')}
function panel(x,y,w,h,p=oak,k=3){
 box(x,y,w,h,ink);box(x+1,y+1,w-2,h-2,p[k-1]);box(x+1,y+1,w-3,h-3,p[k]);box(x+1,y+1,w-3,1,p[k+1]);box(x+1,y+1,1,h-3,p[k+1])
}
function wood(x,y,w,h,p=oak,k=3,vertical=false,step=5){
 box(x,y,w,h,p[0])
 let a=vertical?h:w,b=vertical?w:h
 const fill=(u,v,l,m,col)=>vertical?box(x+v,y+u,m,l,col):box(x+u,y+v,l,m,col)
 for(let v=1;v<b-1;v+=step){
  let bh=min(step-1,b-1-v),n=k-+(rng(5)==1)
  fill(1,v,a-2,bh,p[n]);fill(1,v,a-2,1,p[n+1]);fill(1,v+bh-1,a-2,1,p[max(1,n-1)])
  for(let t=0;t<a/6;t++)fill(1+rng(a-6),v+1+rng(max(1,bh-2)),1+rng(4),1,p[n+(rng(2)?1:-1)])
 }
}
function masonry(x,y,w,h,p=stone,k=3,step=6){
 box(x,y,w,h,p[0])
 for(let j=0;j<h;j+=step){
  let v=y+j,bh=min(step-1,h-j)
  for(let i=1-(F(j/step)%2)*5;i<w-1;){
   let bw=7+rng(9),u=x+max(i,1),a=min(x+i+bw-1,x+w-1)-u;i+=bw
   if(a<2)continue
   let n=k-+(rng(4)==0)
   box(u,v,a,bh,p[n-1]);box(u,v,a-1,bh-1,p[n]);box(u+1,v,a-2,1,p[n+1])
   if(bh>3){dot(u+1+rng(a-1),v+2,p[n-1]);dot(u,v+bh-1,p[0])}
  }
 }
}
function trim(x,y,w,p=oak){
 box(x,y,w,6,ink);box(x+1,y,w-2,5,p[1]);box(x+1,y,w-2,2,p[4]);box(x+2,y,w-4,1,p[5])
 for(let i=5;i<w-3;i+=9){box(x+i,y+2,3,4,p[0]);box(x+i,y+2,2,3,p[3])}
}
// Hipped/sloped roof. Staggered courses, exposed edges, recessed tile joints.
function roof(x,y,w,h,p,sl=12,sr=sl,style=0){
 let step=style==1?8:6
 for(let v=0;v<h;v++){
  let a=x+R(sl*(1-v/h)),b=x+w-R(sr*(1-v/h)),t=v%step
  box(a-1,y+v,b-a+2,1,p[0])
  for(let u=a;u<b;u++){
   let dx=u-a,dy=b-u,off=style==1?F(v*.5):0
   let g=(u+F(v/step)*5+off)%(style==2?6:10)
   let k=style==2?(g==0?1:g==1?4:3):(t==step-1?1:g==0?2:t==0?4:g==1?4:3)
   if(style==0&&t==step-2&&(g<2||g>8))k=1
   if(dy<sr*v/h*.95)k--
   else if(dx<sl*v/h*.92)k+=1
   if(rng(20)==0)k-=1
   // Juntas mais rasas na face das telhas. A sombra forte fica sob o beiral.
   if(k<=1&&v<h-1&&dx>0&&dy>1)k=(g==0||g==9||dy<sr*v/h*.95)?1:2
   dot(u,y+v,p[max(0,min(k,5))])
  }
 }
 trim(x-2,y+h,w+4,p)
 panel(x+sl-3,y-3,w-sl-sr+6,6,p,3)
}
function gable(x,y,a,h,p,wall,beam=oak){
 for(let v=0;v<h;v++){
  let r=R(a*v/h)
  box(x-r,y+v,r*2+1,1,wall[v%5==4?2:v%5==0?5:4])
  if(r>4){box(x-r,y+v,3,1,wall[1]);box(x+r-3,y+v,4,1,wall[1])}
 }
 for(let j of [-1,1]){
  for(let v=-4;v<=h+3;v++){
   let r=R((v+4)*(a+5)/(h+7))
   let u=x+j*r
   box(u-5,y+v,11,1,ink)
   box(u-4,y+v,9,1,p[j>0?2:3]);box(u+(j>0?2:-4),y+v,2,1,p[j>0?4:5])
   if((v+4)%6===0)box(u-4,y+v,9,1,p[j<0?2:1])
   dot(u-j*4,y+v,beam[4])
  }
 }
 panel(x-4,y-7,9,6,p,3)
}
function post(x,y,h,p=oak,w=7){
 panel(x,y,w,h,p);box(x+2,y+4,1,h-8,p[4])
 for(let v of [y,y+h-7]){panel(x-1,v,w+2,6,p);dot(x+2,v+2,cream)}
}
function stairs(x,y,w,p=pine){
 for(let j=0;j<3;j++){let a=x-F(w/2)-j*2;box(a,y+j*3,w+j*4,4,ink);box(a+1,y+j*3,w+j*4-2,2,p[3]);box(a+1,y+j*3,w+j*4-2,1,p[5])}
}
function glass(x,y,w,h,sun=false){
 let p=sun?ramp('642836 b54b27 eb8124 ffb938 ffde74 fff7bf'):ramp('1c294a 234264 3b718d 65b3be 9de0dc e4fff0')
 box(x,y,w,h,p[0])
 for(let i=1;i<w-1;i++)for(let j=1;j<h-1;j++){
  let l=i+j
  let k=1+F(3*j/h)+(l%15<3||l%15==5?1:0)
  dot(x+i,y+j,p[min(5,k+(sun?1:0))])
 }
}
function windowAt(x,y,w,h,p=oak,sun=false,cols=2,rows=2){
 panel(x-2,y-2,w+4,h+5,p,2);glass(x,y,w,h,sun)
 for(let i=1;i<cols;i++)box(x+F(i*w/cols)-1,y,2,h,p[0])
 for(let i=1;i<rows;i++)box(x,y+F(i*h/rows)-1,w,2,p[0])
 panel(x-4,y+h,w+8,5,p,3)
}
function roundWindow(x,y,r,p=oak,hot=false){
 for(let [i,c] of [[0,ink],[1,p[4]],[2,p[3]],[3,p[0]],[4,hot?gold:'66aec8']])disc(x,y,r-i,c)
 line(x-r+3,y,x+r-3,y,p[0],2);line(x,y-r+3,x,y+r-3,p[0],2)
 box(x-3,y-3,2,2,butter)
}
function door(x,y,w,h,p=oak,rim=oak,arch=false,split=false){
 let a=F(w/2),b=y-h
 if(arch){disc(x,b+3,a+4,ink);disc(x,b+3,a+2,rim[4]);disc(x,b+3,a,rim[1]);disc(x,b+3,a-2,gold);for(let j=-1;j<=1;j++)line(x,b+4,x+j*(a-4),b-(j?1:5),rim[1])}
 panel(x-a-4,b,w+8,h+1,rim,2);wood(x-a,b+2,w,h-2,p,3,true,4)
 for(let i=0;i<1+split;i++){
  let l=split?a:w,u=x-a+i*l
  glass(u+2,b+4,l-4,10,true)
  box(u+F(l/2),b+4,1,10,rim[0]);box(u+2,b+8,l-4,1,rim[0])
  panel(u+1,b+15,l-2,h-16,p,2)
  box(u+l-5,b+18,3,4,ink);box(u+l-5,b+18,2,2,gold)
 }
}
function chimney(x,y,w,h,p=stone){masonry(x,y,w,h,p,2,5);box(x+w-4,y,3,h,p[1]);panel(x-2,y-4,w+4,6,p);box(x,y-3,w,1,ink)}
function lantern(x,y){
 line(x,y-4,x,y,ink,2);disc(x,y+2,4,ink);box(x-4,y+1,9,10,ink);box(x-3,y+1,7,8,'c6572b');box(x-2,y+2,5,6,gold);box(x-1,y+3,3,4,butter);box(x-2,y+10,5,2,oak[2])
}
function vines(x,y,l,k=1){
 for(let i=0;i<l;i++){
  let u=x+R(2*cos(i*.4)),v=y+i
  dot(u,v,leaf[0])
  if(i%3==0){let sign=rng(2)?1:-1;ellipse(u+sign*2,v,3,2,leaf[1]);box(u+sign*2-1,v-1,3,2,leaf[2+rng(3)]);dot(u+sign*2,v-1,leaf[5]);if(k&&rng(4)==0)box(u+2,v-2,2,2,'ff9382')}
 }
}
function flowers(x,y,w,c='ff8276'){
 panel(x,y-1,w,8,oak)
 for(let j=1;j<w;j+=2){
  let h=3+rng(6)
  box(x+j-1,y-h,3,h+1,leaf[1]);box(x+j,y-h-1,2,h-2,leaf[3+rng(2)])
  if(rng(3)){box(x+j-1,y-h-1,3,3,choose([c,c,butter]));dot(x+j,y-h,brass[3])}
 }
}
function barrel(x,y,w=15,h=20){
 wood(x,y-h,w,h,oak,3,true,4);ellipse(x+F(w/2),y-h,F(w/2),3,oak[5]);ellipse(x+F(w/2),y-h,F(w/2)-1,2,oak[1])
 for(let j of [4,h-5]){box(x-1,y-h+j,w+2,4,ink);box(x,y-h+j,w,2,iron[3]);box(x+2,y-h+j,3,1,iron[5])}
}
function crate(x,y,p=oak,food=''){
 wood(x,y-14,20,14,p);for(let u of [x,x+16])box(u,y-13,3,12,p[4])
 if(food){
  for(let k=0;k<9;k++){let u=x+3+k%5*3,v=y-14+F(k/5)*3;disc(u,v,3,shade);disc(u,v-1,2,food);dot(u-1,v-2,butter);dot(u+1,v-4,leaf[3])}
  box(x,y-10,20,2,p[4])
 }else{line(x+2,y-13,x+15,y-3,p[2],3);line(x+2,y-13,x+15,y-3,p[5])}
}
function awning(x,y,w,h,p,q=white){
 for(let v=0;v<h;v++){
  let u=F(v*4/h)
  box(x-u-1,y+v,w+2*u+2,1,ink)
  for(let j=-u;j<w+u;j++){
   let k=F((j+u)*9/(w+2*u)),c=k%2?q:p
   dot(x+j,y+v,c[v<2?2:v==2||v==h-2?5:v>h-4?3:4])
  }
 }
 for(let k=0;k<9;k++){let a=x-4+R(k*(w+8)/9),b=x-4+R((k+1)*(w+8)/9),c=k%2?q:p
  box(a,y+h,b-a,4,c[1]);box(a+1,y+h,b-a-2,5,c[2]);box(a+1,y+h,b-a-2,3,c[3]);box(a+2,y+h+4,b-a-4,1,c[4])
 }
}
function arch(x,y,r,h,c){disc(x,y,r,c);box(x-r,y,r*2+1,h,c)}
function pennant(x,y,p){
 box(x-1,y,3,22,ink);box(x,y,1,21,cream);disc(x,y,2,gold)
 for(let j=0;j<18;j++){let a=y+3+R(2*sin(j*.3));box(x+2+j,a,1,9-F(j*.42),p[j<8?4:3]);dot(x+2+j,a,p[5])}
}
// 00 · Casa das atas. O relógio é também a referência de tempo da praça.
start(0);base(68)
masonry(12,82,120,62,white,4,8);masonry(12,130,120,14,stone)
roof(8,64,128,25,blue,19,19,1)
for(let u of [15,105]){
 windowAt(u+4,105,17,22,blue,false,3)
 roundWindow(u+12,100,10,blue)
 flowers(u,130,25,'f65e73')
}
for(let u of [42,94])post(u,90,53,white,9)
masonry(49,50,46,93,white,4,7)
for(let u of [49,88])post(u,49,86,blue)
panel(47,85,50,7,brass);trim(44,91,56,blue)
door(72,140,22,32,blue,white,true,true);stairs(72,139,39,stone)
for(let u of [51,93]){lantern(u,114);panel(u-5,133,11,10,stone)}
// Stepped oxidised copper cupola and gilded vanes.
pennant(72,4,brick)
for(let j=0;j<=25;j++){
 let r=R(sqrt(1-((j-25)/25)**2)*23)
 for(let k=-r;k<=r;k++){
  let t=k/max(1,r),n=t<-.87?2:t<-.36?4:t<.1?3:t<.65?2:1
  if(k==0||abs(k)==R(r*.64))n=5
  dot(72+k,22+j,j%7==6?jade[max(1,n-1)]:jade[n])
 }
}
panel(66,20,13,5,brass);trim(44,46,56,blue)
for(let [r,c] of [[18,ink],[17,brass[2]],[16,gold],[15,blue[1]],[13,butter]])disc(72,68,r,c)
for(let j=0;j<12;j++)box(71+sin(j*PI/6)*11,67+cos(j*PI/6)*11,2,2,blue[1])
disc(72,68,2,brass[2]);end()
// 01 · Casa Fio. Sobrado do armarinho, carretel suspenso, mostruário de sementes.
start(1);base(63)
wood(20,71,104,72,white,4);masonry(20,133,104,10,stone)
chimney(97,39,12,30,brick);roof(15,57,115,29,wine,14,7)
wood(21,68,58,68,pine,4,true,6);gable(49,28,30,40,brick,white,oak)
roundWindow(49,54,10,oak);windowAt(31,72,35,16,oak,false,3,1)
for(let u of [21,72,117])post(u,85,56)
panel(22,90,53,6,oak)
flowers(25,89,44,'ee5570')
windowAt(28,103,37,25,oak,true,3,2);awning(20,96,53,10,brick)
door(91,140,18,32,jade,oak,true);stairs(91,139,21)
for(let j=0;j<5;j++){let u=107+j*3;vines(u,87,12+rng(19))}
panel(78,83,49,5,oak);line(112,86,122,96,oak[1],2)
for(let u of [86,103])line(u,86,u,94,ink,2)
panel(82,90,26,16,wine)
for(let u of [87,99])panel(u,91,5,14,brass)
for(let j=0;j<9;j++)box(91,93+j,9,1,j%2?cream:brick[4])
line(99,99,106,103,butter)
crate(15,144,oak,'d84a37');crate(36,144,pine,'8eb63e');flowers(110,137,20,'fa658e')
lantern(73,114);end()
// 02 · Depósito Barlavento. Silo, caixilharia marítima, roda e proa.
start(2);base(69)
masonry(11,74,122,68,blue,2,7);panel(10,83,124,52,blue)
for(let x of [17,93]){windowAt(x,98,33,30,iron,false,3,2);box(x,118,33,3,jade[4])}
for(let x of [15,103]){
 panel(x,54,26,36,blue);ellipse(x+13,54,13,5,iron[5]);ellipse(x+13,54,10,3,blue[2])
 for(let y=60;y<82;y+=6)panel(x+3,y,20,5,iron)
}
panel(41,48,60,43,blue);glass(45,53,52,28)
for(let j=0;j<52;j+=6)box(45+j,52,2,30,blue[1])
panel(37,44,68,8,white)
for(let j=0;j<3;j++)panel(8+j*3,80-j*4,128-j*6,7,j==1?jade:blue)
panel(48,73,48,21,blue);panel(52,78,40,14,jade)
door(72,139,28,36,iron,blue,false,true);glass(60,105,11,30);glass(73,105,11,30)
for(let x of [60,73])box(x,123,11,3,blue[5])
stairs(72,139,32,iron);panel(48,94,48,6,white)
for(let u of [12,49,88,126]){post(u,89,54,blue,6);box(u+2,96,2,27,jade[5]);panel(u-1,127,8,9,brass)}
for(let j=0;j<13;j++){box(63+j,61-j,1,14+j,cream);box(78+j,56+j,1,19-j,brass[4])}
line(61,77,89,77,blue[0],3);line(65,80,86,80,brass[4],2)
for(let j=0;j<2;j++)for(let u=0;u<31;u++)dot(57+u,84+j*3+R(sin(u*.56)),j?jade[5]:butter)
crate(8,144);crate(28,144,blue);crate(16,130,pine);barrel(115,144)
panel(28,35,9,32,iron);disc(32,39,8,blue[0]);disc(32,39,5,brass[4])
// Rotor blades are a live layer.
end()
// 03 · Taverna. Cantaria, mansardas, vitrais e caneca de cobre.
start(3);base(65);masonry(18,78,109,65,brick,2);wood(21,87,103,43,oak,2)
chimney(99,23,15,46,stone)
roof(12,48,119,39,violet,14,16,1);roof(25,34,91,14,violet,17,16)
for(let x of [35,105]){
 wood(x-11,65,22,14,oak);gable(x,50,10,16,violet,warm)
 roundWindow(x,68,8,brass,true);panel(x-13,77,26,4,oak)
 windowAt(x-11,103,24,23,oak,true,3,2)
 for(let j of [-1,1])line(x+9*j,104,x,122,'fff396',1)
}
for(let x of [18,49,88,119])post(x,91,53,pine)
door(72,140,22,31,brick,oak,true);stairs(72,139,31)
for(let u of [51,92])lantern(u,105)
for(let x of [20,109]){barrel(x,145,16,20);barrel(x+11,144,13,16)}
for(let [r,c] of [[21,ink],[20,brass[2]],[19,brass[4]],[17,wine[1]],[15,shade]])disc(72,78,r,c)
panel(76,74,10,13,brass);box(78,76,5,8,wine[1]);panel(61,70,17,19,brass)
for(let u of [64,69,73])box(u,75,2,10,gold)
for(let u of [63,67,72,76])disc(u,70-rng(3),4,butter)
box(65,69,3,9,butter);box(61,87,17,2,cream)
vines(16,89,25);vines(126,88,22);end()
// 04 · Armazém. Lanternim de celeiro, porta em X e caixaria sob toldos de feira.
start(4);base(68);wood(13,80,117,62,warm,3,true,6)
wood(51,40,42,31,green,3,true);roof(44,33,56,12,green,10)
for(let x of [54,75]){panel(x,48,15,12,oak);for(let i=0;i<3;i++)box(x+2,50+3*i,11,1,ink)}
roof(9,62,126,29,green,16,16,2)
for(let x of [14,92]){
 windowAt(x+1,101,35,28,oak,true,3,1)
 awning(x-1,94,40,13,green)
 crate(x-4,143,pine,'e04f2f');crate(x+17,143,oak,'db9a29')
}
for(let u of [50,87])post(u,87,55,pine)
wood(56,96,32,45,green,3,true)
for(let i of [-1,1]){line(71+i*12,103,71-i*12,136,oak[1],4);line(71+i*12,103,71-i*12,136,pine[5],2)}
panel(54,95,36,6,pine);stairs(72,140,31)
for(let j of [-1,1]){panel(70+j*10,114,4,8,brass)}
disc(72,80,17,ink);disc(72,80,16,brass[4]);disc(72,80,14,green[1])
box(71,72,2,20,gold)
for(let i=0;i<3;i++)for(let j of [-1,1]){
 line(71,78+5*i,71+j*6,73+5*i,brass[3],3);line(71,78+5*i,71+j*6,73+5*i,butter)
}
ellipse(72,71,2,4,gold);lantern(53,108);lantern(90,108);end()
// 05 · Equipamentos. Torre de tiragem, bigorna, espadas e boca de fornalha.
start(5);base(66)
masonry(12,85,118,58,iron);roof(9,64,125,25,iron,9,7,2)
masonry(96,36,29,89,stone,2,7);masonry(99,16,23,44,iron,3,7)
for(let v of [16,21,50,62])panel(95,v,31,7,iron)
for(let j=0;j<4;j++){box(102+j*5,32,3,11,ink);box(103+j*5,35,1,7,brick[4])}
wood(14,66,64,68,oak,2,true);gable(45,37,30,31,iron,oak,iron)
panel(14,68,65,6,iron);masonry(14,129,69,14,stone)
door(67,139,17,33,iron,oak);stairs(68,139,20,stone)
windowAt(23,97,23,22,iron,true,3,1);lantern(52,104)
for(let x of [15,77])post(x,79,62,iron)
for(let [r,c] of [[22,ink],[20,iron[4]],[19,iron[1]],[17,blue[0]]])disc(45,75,r,c)
for(let j of [-1,1]){
 line(44-j*12,62,44+j*12,86,iron[4],3);line(44-j*12,62,44+j*12,86,'fcf5d5')
 line(44+j*7,86,44+j*12,81,brass[4],2)
}
for(let j=0;j<5;j++)box(31+j*2,72+j,28-3*j,1,brass[4])
box(32,71,27,2,butter);box(41,76,9,6,brass[3]);box(37,81,18,3,gold)
masonry(90,87,42,56,iron);trim(87,85,47,iron)
arch(111,117,17,22,iron[4]);arch(111,117,15,22,iron[1]);arch(111,117,12,22,ink)
for(let j=0;j<20;j++){let u=102+j,h=5+rng(13);box(u,137-h,1,h,brick[3]);box(u,139-F(h*.8),1,F(h*.8),gold);box(u,135,1,4,butter)}
panel(94,137,35,6,iron);barrel(8,145);panel(26,132,18,12,oak)
for(let j=0;j<5;j++)box(20+j,124+j,28-2*j,1,iron[3])
box(20,124,28,2,iron[5]);box(29,128,10,5,iron[1]);box(25,133,18,2,iron[4]);end()
// 06 · Volta do Rio. Telhas de barro, mezanino, varanda baixa e girassóis.
start(6);base(67)
wood(18,74,108,64,pine,3);masonry(18,135,108,10,stone)
chimney(93,26,14,47,stone);roof(12,44,119,45,brick,17,14)
wood(25,70,49,33,white,4,true);gable(49,27,26,45,brick,warm)
for(let u of [25,67])post(u,72,22,oak,6)
roundWindow(49,62,12,oak,true);flowers(34,82,32,'ff685c')
panel(84,65,22,13,brick);glass(86,66,18,10)
for(let u of [88,94,100])line(u,66,u-3,75,brick[1])
windowAt(28,101,24,20,oak,true);windowAt(94,103,17,18,oak,true)
for(let u of [20,55,87,114])wood(u,101,6,22,green,3)
door(73,138,18,32,jade,oak,true)
wood(10,135,124,11,oak,3);stairs(73,138,28)
roof(13,88,116,9,brick,5,4)
for(let x of [15,56,86,123])post(x,98,40,pine,6)
for(let x of [18,90]){
 for(let j=1;j<36;j+=7)box(x+j,124,3,13,pine[2])
 panel(x-1,123,38,5,pine)
}
lantern(58,105);lantern(89,105)
for(let x of [17,23,27,122,126])vines(x,93,8+rng(19))
flowers(14,134,31,'f96d54');flowers(97,134,30,'f87974')
for(let x of [9,18,107,116,127]){
 let y=113+rng(17)
 box(x-1,y,3,146-y,leaf[1]);ellipse(x+2,y+11,4,2,leaf[3]);ellipse(x-3,y+8,3,2,leaf[4])
 disc(x,y,5,brass[2]);for(let j=0;j<8;j++)disc(x+4*sin(j*.785),y+4*cos(j*.785),2,j%2?gold:brass[5])
 disc(x,y,3,oak[1]);dot(x-1,y-1,oak[3])
}
end()
// 07 · Carro de venda. Rodas raiadas, lona de açafrão e pêssegos.
start(7);base(55,7)
wood(31,96,82,41,oak);for(let x of [27,111])post(x,82,56,pine)
for(let x of [42,102]){
 disc(x,136,13,ink);disc(x,136,11,pine[3]);disc(x,136,9,shade)
 for(let j=0;j<8;j++)line(x,136,x+sin(j*PI/4)*9,136+cos(j*PI/4)*9,pine[3])
 disc(x,136,4,oak[1]);disc(x,136,2,gold)
}
for(let j=0;j<5;j++)crate(22+j*20,127,pine,['d74736','92b830','fa9132','be4a87','71ad3f'][j])
panel(20,123,104,7,pine)
for(let x of [46,92]){box(x,71,3,42,oak[1]);lantern(x+1,99)}
awning(24,74,96,20,brass)
for(let j=0;j<96;j++){
 let k=F(j*9/96)
 for(let i=0;i<12;i++){let x=24+j,y=74-i;dot(x,y,(k%2?white:brass)[i<6?4:3])}
}
panel(22,59,100,6,oak)
for(let j=0;j<8;j++){
 let u=26+j*12
 for(let k=0;k<9;k++){box(u+k,71+k,3,1,j%2?brick[2]:leaf[2]);box(u+8-k,71+k,3,1,j%2?brick[2]:leaf[2])}
}
disc(72,64,13,ink);disc(72,64,11,green[1]);ellipse(72,66,6,6,brick[3]);disc(71,65,3,brick[4]);dot(70,64,butter)
ellipse(75,59,4,2,leaf[4]);line(72,61,70,57,oak[4])
pennant(29,39,green);lantern(118,98);crate(60,144,oak,'f39846');end()
// 08 · Galinheiro elevado, cata-vento, poleiros e palha.
start(8);base(53,7)
for(let u of [28,48,91,109])post(u,115,28,oak,7)
wood(22,82,98,49,brick,3,true,6);wood(88,98,32,29,oak)
roof(16,69,109,22,jade,16,10,1)
wood(34,79,52,48,brick,3,true,6);gable(60,51,25,29,jade,pine,white)
for(let u of [34,81])post(u,85,44,white,5)
for(let u of [25,95]){windowAt(u,99,15,13,white,false,3,2)}
panel(23,125,97,7,pine)
arch(61,110,13,16,warm[5]);arch(61,110,10,16,shade);arch(61,110,8,14,ink)
for(let j=0;j<5;j++)panel(51-j*2,125+j*4,21+j*4,6,pine)
for(let x of [39,88,104]){
 for(let j=0;j<11;j++)line(x+rng(11),124,x+rng(11),116+rng(7),brass[3+rng(2)])
 ellipse(x+4,119,3,4,cream);ellipse(x+7,121,3,4,butter)
}
disc(60,82,15,oak[0]);disc(60,82,14,green[1]);ellipse(60,82,10,7,butter);disc(66,76,5,butter);box(70,76,4,3,gold);box(65,74,2,2,shade);ellipse(57,82,5,3,warm[4]);disc(64,71,2,brick[3]);disc(67,70,2,brick[3]);line(50,82,47,75,cream,3)
box(59,29,3,20,iron[1]);disc(60,30,3,gold);box(45,36,31,2,brass[3])
for(let j=0;j<5;j++)box(73+j,32+j,1,10-2*j,butter)
box(44,33,6,8,brick[3])
for(let x of [13,107]){wood(x,132,20,12,brass);box(x+9,131,2,14,oak[1])}
end()
// 09 · Boca do Lume. Escarpa de basalto, halo de cobre e veios de luz.
start(9);base(69)
function rock(x,y,a,h,p=iron){
 for(let j=0;j<h;j++){
  let r=min(a,R(3+j*.9),R(4+(h-j)*1.2))
  for(let i=-r;i<=r;i++){
   let k=i < -r*.5?3:i<r*.24?2:1
   if(j<5+sin(i*.15)*3)k++
   if(j==0||j==h-1||abs(i)==r)k=0
   if(rng(13)==0)k=max(0,k-1)
   dot(x+i,y+j,p[k])
  }
 }
}
for(let i=0;i<17;i++){let x=17+rng(110),y=32+F(abs(x-72)*.92)+rng(19);rock(x,y,12+rng(6),141-y)}
function crystal(x,y,h,a){
 for(let v=0;v<h;v++){
  let r=min(a,F(v*.38),h-v),u=x+R((h-v)*.12)
  for(let j=-r;j<=r;j++)dot(u+j,y+v,abs(j)==r?cyan[1]:j==0?cyan[5]:cyan[j<0?(v<h*.6?5:4):(v<h*.42?4:3)])
 }
}
for(let a of [[26,60,61,10],[47,23,59,9],[99,35,65,12],[82,12,60,9]])crystal(...a)
arch(72,102,43,41,ink)
for(let i=0;i<19;i++){
 let t=PI*i/18
 let u=72+R(39*cos(t)),v=102-R(39*sin(t))
 rock(u,v-6,7,15,blue)
}
for(let u of [28,105])masonry(u,99,12,44,blue)
for(let [r,c] of [[34,brass[2]],[32,blue[0]],[29,cyan[4]],[28,cyan[2]],[26,cyan[0]]])arch(72,102,r,41,c)
for(let j=0;j<7;j++){
 let a=8+j*3;box(72-a,119+j*4,a*2,4,cyan[1]);box(72-a,119+j*4,a*2,1,cyan[j<4?2:3])
}
for(let i=0;i<11;i++){let a=i*PI/10;disc(72+cos(a)*39,102-sin(a)*39,1,cyan[5])}
for(let x of [34,110]){
 panel(x-7,97,15,42,blue);panel(x-9,98,19,7,brass);box(x-1,109,3,22,cyan[4])
 for(let j=0;j<3;j++)rock(x-13+j*8,122+rng(5),11,20)
}
for(let [x,y,h] of [[16,101,39],[27,114,30],[113,108,34],[126,89,53],[39,128,18]])crystal(x,y,h,5)
for(let j=-17;j<=17;j++){let r=F((17-abs(j))*.58);box(72-r,64+j,2*r+1,1,brass[3]);if(r>1)box(74-r,64+j,2*r-3,1,cyan[4]);if(r>3)box(74-r,64+j,r-2,1,cyan[5])}
for(let i=0;i<28;i++){let x=54+rng(36),y=97+rng(22);dot(x,y,cyan[2+rng(4)])}
stairs(72,138,54,blue);end()
// 10 · Coreto da Gazeta. O jornal fica voltado para a praça.
start(10);base(38,6)
for(let x of [47,91])post(x,92,6+47,oak,6)
wood(48,99,46,39,jade,3,true)
for(let x of [50,72]){
 panel(x,102,21,30,oak);box(x+2,104,17,25,butter);box(x+4,106,13,3,ink);box(x+4,111,6,8,blue[3])
 for(let j=0;j<8;j++)box(x+(j<4?12:4),111+j*2,j<4?5:12,1,stone[2])
}
panel(42,132,60,8,pine)
for(let j=0;j<25;j++){
 let r=3+F(j*1.26)
 for(let i=-r;i<=r;i++){let t=abs(i/r);dot(72+i,70+j,j%6==0?jade[1]:t<.45?jade[4]:i<0?jade[3]:jade[2])}
}
pennant(71,50,wine);trim(36,95,72,brass)
for(let u of [42,102])lantern(u,101)
for(let j=0;j<3;j++){panel(59+j,136-j*3,25,5,white);box(68,130,3,10,wine[2])}
end()
// 11 · Projeto da banca, no mesmo lugar da futura venda.
start(11);base(40,6)
for(let j=0;j<3;j++){wood(36+j*3,141-5*j,71,6,pine);box(48,131,4,15,oak[1]);box(94,131,4,15,oak[1])}
for(let x of [55,83])post(x,105,36,oak,6)
panel(49,101,47,33,pine);box(53,104,39,25,blue[2])
for(let j=0;j<8;j++)box(55+j*5,104,1,25,blue[3])
for(let j=0;j<5;j++)box(53,106+j*5,38,1,blue[3])
for(let j of [-1,1]){line(72,107,72+j*11,114,butter);box(72+j*10,115,1,10,butter)}
box(61,115,23,1,butter);box(62,122,21,2,butter);box(62,126,21,1,butter)
crate(36,146);barrel(99,147,11,16)
end()

// Iluminação localizada. O segundo conjunto mantém os mesmos contornos.
const lights=[
 [[51,119,22],[93,119,22],[72,68,29],[27,115,19],[115,115,19]],
 [[44,115,37],[73,117,19],[91,116,16],[50,78,25]],
 [[35,113,24],[109,113,24],[71,116,29]],
 [[34,113,32],[106,113,32],[71,115,26],[72,74,21]],
 [[27,114,23],[110,114,23],[53,108,19],[90,108,19]],
 [[110,128,39],[35,105,24],[110,37,13]],
 [[39,112,30],[103,112,30],[49,63,17],[73,113,19]],
 [[48,102,24],[93,102,23],[119,101,21]],
 [[32,106,13],[101,106,13],[60,82,16]],
 [[72,62,45],[72,109,44],[23,115,33],[123,115,33]],
 [[42,103,23],[102,103,23]],[]]
for(let k=0;k<N;k++){
 const X=k%4*W,Y=F(k/4)*H,im=ctx.getImageData(X,Y,W,H),a=im.data
 for(let i=0;i<a.length;i+=4){
  if(a[i+3]<180)continue
  let x=i/4%W,y=F(i/4/W),q=0
  for(let [u,v,r] of lights[k])q+=max(0,1-((x-u)**2+(y-v)**2)/r**2)**2
  let cool=k==2||k==9,glow=cool?[25,157,156]:[194,99,18]
  let win=a[i+2]>124&&a[i+1]>100&&a[i]<174&&q>.09&&!cool
  if(win){a[i]=255;a[i+1]=155+a[i+1]*.28;a[i+2]=89}
  for(let c=0;c<3;c++)a[i+c]=min(255,a[i+c]*(.86+.14*c)+glow[c]*q*(a[i]<80?.35:.82))
 }
 ctx.putImageData(im,X,Y+3*H)
}
// 12 poses do rotor. Contornos discretos na malha, sem rotação filtrada.
for(let n=0;n<12;n++){
 start(0)
 for(let j=0;j<4;j++){
  let a=(j+n/12)*PI/2,u=cos(a),v=sin(a)
  for(let i=3;i<=21;i++)for(let k=-1;k<=6;k++){
   if(k>1&&i<8)continue
   let x=24+i*u-v*k,y=24+i*v+u*k
   if(k<0||k==6||i==21)dot(x,y,k<0?oak[2]:oak[1])
   else box(x-1,y-1,2,2,k==0||i==8?brass[3]:k==5||i>18?brick[3]:butter)
  }
 }
 disc(24,24,5,ink);disc(24,24,4,brass[3]);disc(24,24,2,butter)
 for(let j=0;j<48;j++)for(let i=0;i<48;i++)if(pix[j][i]){ctx.fillStyle='#'+pix[j][i];ctx.fillRect(48*n+i,960+j,1,1)}
}
fs.writeFileSync('arte/fachadas.png',canvas.toBuffer('image/png'))
