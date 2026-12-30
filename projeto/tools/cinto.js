// Atlas da superfície. Geometria em pixels inteiros, sem suavização.
const fs=require('fs'),{createCanvas}=require('@napi-rs/canvas')
const sheet=createCanvas(512,384),ctx=sheet.getContext('2d'),im=ctx.createImageData(512,384)
let X=0,Y=0
const edge='482939',bark='764332',wood='ab6340',honey='da9053',brass='efb95d',gold='ffe196',ivory='fff3c6',paper='f5dca7',shade='d9ac72',deep='343040',green='265753',leaf='54965b',mint='9ac36c',blue='578997',sky='9acbc9',ice='d5ebdc'
function at(x,y){X=x;Y=y}
const colors={}
function p(x,y,c){
 if(!c)return
 if(!colors[c])colors[c]=(c.length==6?c+'ff':c).match(/../g).map(x=>parseInt(x,16))
 im.data.set(colors[c],4*((Math.round(y)+Y)*512+Math.round(x)+X))
}
function box(x,y,w,h,c){for(let j=0;j<h;j++)for(let i=0;i<w;i++)p(x+i,y+j,c)}
function line(x,y,u,v,c,r=0){
 let n=Math.max(1,Math.abs(u-x),Math.abs(v-y))
 for(let i=0;i<=n;i++)box(x+(u-x)*i/n-r,y+(v-y)*i/n-r,1+2*r,1+2*r,c)
}
function oval(x,y,a,b,c){for(let j=-b;j<=b;j++)for(let i=-a;i<=a;i++)if(i*i/a/a+j*j/b/b<=1.03)p(x+i,y+j,c)}
function slab(x,y,w,h,r,c){for(let i=0;i<h;i++){let j=Math.max(r-i,0,i-h+1+r);box(x+j,y+i,w-j*2,1,c)}}
function poly(c,...a){
 for(let y=0;y<24;y++)for(let x=0;x<24;x++){
  let on=false
  for(let i=0,j=a.length-2;i<a.length;j=i,i+=2){
   if((a[i+1]>y)!=(a[j+1]>y)&&x<(a[j]-a[i])*(y-a[i+1])/(a[j+1]-a[i+1])+a[i])on=!on
  }
  if(on)p(x,y,c)
 }
 for(let i=0;i<a.length;i+=2)line(a[i],a[i+1],a[(i+2)%a.length],a[(i+3)%a.length],c)
}
function rivet(x,y){oval(x,y,2,2,bark);box(x-1,y-1,3,3,brass);box(x-1,y-1,2,1,ivory);p(x+1,y+1,honey)}
function sprig(x,y,d){
 line(x,y,x+8*d,y-9,green)
 for(let [i,j,k] of [[3,0,1],[1,-4,-1],[6,-4,1],[4,-8,-1],[9,-10,1]]){
  let u=x+i*d,v=y+j
  line(u,v,u+2*k*d,v-1,green,1);line(u,v-1,u+2*k*d,v-2,leaf);box(u,v,2,1,leaf);p(u+k*d,v-1,mint)
 }
}
function blossom(x,y){
 for(let [a,b] of [[0,-2],[-2,0],[2,0],[-1,2],[1,2]]){oval(x+a,y+b,2,2,'8c4147');box(x+a-1,y+b-1,2,2,'ee8883');p(x+a-1,y+b-1,'ffd0ad')}
 oval(x,y,1,1,brass);p(x,y,ivory)
}
// Relógio de latão, miniatura da paisagem sob vidro
for(let k=0;k<4;k++){
 at(k*48,0)
 for(let [r,c] of [[22,'37253564'],[21,edge],[20,bark],[19,brass],[18,honey],[16,gold],[15,bark],[14,deep]])oval(23,23+(r==22?1:0),r,r,c)
 for(let n=0;n<24;n++){
  let x=Math.cos(n*Math.PI/12),y=Math.sin(n*Math.PI/12)
  line(23+x*17,23+y*17,23+x*(n%3?17:19),23+y*(n%3?17:19),n%3?bark:ivory)
 }
 for(let y=-14;y<=14;y++)for(let x=-14;x<=14;x++){
  if(x*x+y*y>189)continue
  let c=[['529db7','89d4d5','ffe5a5'],['525e94','ed9d72','ffd594'],['203354','384575','747ea6'],['586984','82969b','b8c5b4']][k][y< -5?0:y<1?1:2]
  if(y>1-Math.abs(x*.46+1)&&x<-3)c=k==2?'424e7c':'65868a'
  if(y>3+Math.sin(x*.33)*2)c=k==2?'25475c':'6b9c64'
  if(y>=6+Math.sin(x*.27)*2)c=k==2?'22334e':'386959'
  if(y>8&&Math.abs(x+2*Math.sin(y))<(y-7)*.7)c=k==2?'6787a3':sky
  p(23+x,23+y,c)
 }
 if(k<2){
  let y=k?22:17
  oval(25,y,5,5,brass);oval(25,y,4,4,gold);oval(25,y,3,3,ivory)
  box(13,20,9,1,ivory);box(15,19,4,1,ivory);box(29,22,6,1,paper)
 }else if(k==2){
  oval(24,17,5,5,ivory);oval(26,16,4,4,'293961')
  for(let i of [[15,19],[31,19],[17,15],[27,23],[21,24]])p(...i,gold)
 }else{
  for(let i of [18,23,27])oval(i,i==23?17:19,5,3,'ccd7d0')
  box(15,20,16,2,'91abab')
  for(let i=18;i<33;i+=4)line(i,23,i-1,25,ice)
 }
 for(let [x,y] of [[14,27],[18,29],[31,27],[33,26]]){
  for(let i=0;i<=4;i++)box(x-(i>>1),y+i,1+(i>>1)*2,1,k==2?'182841':green)
 }
 line(13,16,16,13,ivory);line(14,17,17,14,'ffffff77')
 sprig(34,41,1);sprig(12,40,-1);blossom(11,39)
}
// Plaquinhas, moeda e estrela de reputação
function plank(w,h){
 slab(0,2,w,h-2,4,'38233570');slab(0,0,w,h-2,4,edge);slab(1,1,w-2,h-4,3,bark)
 slab(2,2,w-4,h-7,2,honey);slab(3,2,w-6,h-9,2,gold);slab(3,3,w-6,h-9,2,paper)
 box(5,h-7,w-10,1,shade);box(6,3,w-12,1,ivory)
}
at(200,0);plank(89,34);box(5,15,79,1,'d8ad77');box(5,16,79,1,ivory);rivet(84,5);rivet(84,24)
at(300,0);plank(116,23);rivet(5,9)
at(420,0);plank(82,18)
at(200,36);oval(5,5,5,5,bark);oval(5,5,4,4,brass);oval(5,5,3,3,honey);oval(5,5,2,2,brass);box(4,2,3,1,ivory);box(5,4,1,4,gold)
at(214,36);poly(bark,5,0,7,3,11,4,8,7,9,11,5,9,1,11,2,7,0,4,4,3);poly('dc7552',5,2,6,4,9,4,7,6,7,9,5,8,3,9,3,6,2,5,4,5);line(4,5,5,3,gold)
at(232,33);slab(0,1,16,14,2,edge);box(2,0,12,13,bark);box(3,1,11,11,'5d9a83');box(3,3,10,7,green);box(2,12,11,2,paper);line(6,7,10,4,mint,1);line(6,8,10,4,gold);box(10,13,2,3,'be5845')
at(255,34);sprig(2,11,1)
// Cinto com encaixes de couro, filete de latão e pontas com folhas.
for(let i=0;i<2;i++){
 at(0,50+i*44)
 let w=i?264:212
 slab(0,5,w,36,7,'38203176');slab(0,3,w,36,6,edge);slab(1,4,w-2,33,5,bark)
 slab(2,5,w-4,30,4,honey);slab(3,6,w-6,27,3,wood)
 box(6,5,w-12,1,gold);box(7,33,w-14,1,brass);box(8,35,w-16,1,wood)
 for(let d=0;d<2;d++){
  let x=d?w-5:4
  box(x-1,10,3,19,bark);box(x,11,1,17,brass)
  rivet(x,11);rivet(x,28);sprig(x,35,d?-1:1)
 }
}
for(let i=0;i<2;i++){
 at(277+i*30,56)
 slab(0,0,26,28,3,edge);slab(1,1,24,26,2,i?brass:bark);slab(2,2,22,24,2,i?ivory:honey)
 slab(2,3,22,22,2,i?'9dc6a3':'d7ae79');box(4,3,18,1,i?'74a38c':'b78a64')
 box(5,24,16,1,i?'c7e0b6':'efc993')
 if(i){box(6,0,14,1,ivory);box(4,26,18,1,gold)}
}
at(338,54);poly(edge,0,1,12,1,6,8);poly(brass,2,2,10,2,6,6);box(3,2,7,1,ivory)
// Cabos de madeira, punhos de couro e aço azulado
function haft(){
 line(4,20,17,7,edge,2);line(4,20,17,7,honey,1)
 line(5,21,18,8,bark);line(3,19,15,7,gold)
 for(let i=0;i<3;i++)line(3+i*2,18-i*2,6+i*2,21-i*2,bark)
 line(11,10,14,13,brass)
}
function icon(i){
 at(i*26,142)
 if(i<4)haft()
 if(i==0){
  poly(edge,9,6,15,1,18,4,17,6,23,10,22,15,19,18,13,14,14,10)
  poly(blue,11,6,15,3,16,5,15,7,21,11,21,14,19,16,15,13,16,10)
  poly(ice,21,10,22,11,21,15,19,16,17,15,20,13);line(12,6,14,4,sky)
  line(16,9,18,7,brass);line(15,8,17,6,bark)
 }else if(i==1){
  poly(edge,4,4,9,2,14,3,16,4,18,2,21,5,19,7,22,12,22,18,20,21,19,14,15,10,13,10,12,8,8,6,3,6)
  poly(blue,6,4,10,3,15,5,19,9,21,13,21,17,19,12,15,8,10,5)
  line(7,4,12,4,ice);line(18,8,20,11,sky);line(21,12,21,16,ice)
  line(14,8,17,5,bark,1);line(14,8,17,5,brass);p(18,4,honey)
 }else if(i==2){
  poly(edge,6,2,14,1,19,3,22,7,22,12,19,16,14,17,10,14,12,11,16,12,18,10,17,6,13,4,5,4)
  poly(blue,7,3,14,2,18,4,21,7,21,11,18,15,14,15,12,13,17,13,19,10,18,6,14,3)
  line(19,5,21,8,ice);line(21,10,19,13,ice);line(18,14,15,14,sky);line(10,11,13,14,brass)
  line(12,9,16,5,edge,2);line(12,9,16,5,'00000000',1)
 }else if(i==3){
  poly(edge,11,6,16,2,19,4,21,3,23,6,18,11,22,15,17,20,11,15,12,12,15,10)
  poly(blue,13,6,16,4,18,5,15,8);poly(blue,13,14,17,11,21,15,17,18)
  poly(ice,15,16,19,13,21,15,17,18);line(14,9,18,5,brass);p(20,5,honey)
 }else if(i==4){
  oval(15,9,6,7,deep);oval(15,9,5,6,sky);oval(15,9,3,5,'00000000')
  poly(deep,12,14,4,8,1,8,3,13,11,20);poly(blue,11,15,4,10,5,13,11,18)
  line(1,11,5,7,deep,1);line(1,11,5,7,ice);line(5,11,10,15,sky)
  slab(9,9,14,13,3,deep);slab(10,10,12,11,2,blue);box(11,11,7,8,'62a7ac');box(11,12,2,6,sky)
  box(10,10,12,2,green);box(11,9,10,1,ice);box(11,19,10,1,sky);oval(16,15,2,2,brass);p(16,14,ivory)
 }else if(i==5){
  oval(12,10,7,9,edge);oval(12,10,6,8,honey);oval(12,11,5,7,'00000000')
  poly(edge,2,11,22,11,19,21,6,21);poly(honey,3,12,21,12,18,20,7,20)
  box(2,11,21,2,bark);box(3,11,19,1,gold)
  for(let y=14;y<20;y+=2)for(let x=6+(y%4);x<=17;x+=4){box(x,y,2,1,bark);box(x-1,y-1,2,1,gold)}
  box(7,20,11,1,bark);sprig(12,13,1);blossom(12,11)
 }else{
  let k=i-6,c=['7dab50','c95257','639b6b','da5139','e68235','b17c58','4c8a6f','b594ad'][k]
  slab(4,3,16,19,2,edge);box(5,4,14,16,shade);box(6,7,12,12,ivory);box(5,4,14,3,c);box(6,4,11,1,'ffffff66')
  box(5,19,14,2,c)
  oval(12,14,5,4,bark);oval(12,14,4,3,c)
  if(k==0){line(9,15,15,12,green,1);for(let u=0;u<3;u++)oval(9+u*3,15-u*2,1,1,mint)}
  else if(k==1||k==7){line(12,16,11,17,ivory);box(10,13,1,2,'ffc5a2')}
  else if(k==4||k==2||k==6){line(11,12,10,15,gold);line(14,12,15,15,mint)}
  else {box(10,13,2,1,'ffd493');p(14,15,brass)}
  line(12,11,15,8,leaf,1);line(12,11,9,8,green);line(13,10,15,8,mint)
 }
}
for(let i=0;i<14;i++)icon(i)
// Cantoneiras em couro para a numeração e bandeirinhas de estoque.
at(370,55);slab(0,0,8,9,2,edge);slab(1,1,6,7,1,bark);box(2,1,4,1,honey)
at(383,55);slab(0,0,13,9,2,edge);slab(1,1,11,7,1,green);box(2,1,9,1,leaf)
// Friso dos medidores. O preenchimento muda com os atributos do viajante.
at(280,94);slab(0,1,101,11,3,edge);slab(1,1,99,9,2,honey);slab(2,2,97,7,2,bark)
box(4,1,93,1,gold);box(4,9,93,1,wood);rivet(97,5)
at(386,94);oval(7,7,7,7,edge);oval(7,7,6,6,brass);oval(7,7,5,5,bark)

// Animações orientadas pela empunhadura, amostragem pelo vizinho mais próximo
for(let i=0;i<14;i++)for(let f=0;f<8;f++){
 let a=[-1.34,-.85,-.43,.08,.57,.97,1.24,1.55][f]
 if(i>=4)a=(i==4?1:-1)*[.15,0,-.2,-.35,-.55,-.72,-.83,-.9][f]
 const co=Math.cos(a),si=Math.sin(a)
 let x0=i<4?6:13,y0=i<4?18:14,scale=i<4?.72:.65
 at(f*30+(i>=7?240:0),168+i%7*30)
 for(let y=-15;y<15;y++)for(let x=-15;x<15;x++){
  let u=Math.round(x0+(x*co+y*si)/scale),v=Math.round(y0+(y*co-x*si)/scale)
  if(u<0||u>=24||v<0||v>=24)continue
  let src=4*((142+v)*512+i*26+u)
  if(im.data[src+3])im.data.set(im.data.slice(src,src+4),4*((Y+15+y)*512+X+15+x))
 }
}
ctx.putImageData(im,0,0)
fs.writeFileSync('arte/cinto.png',sheet.toBuffer('image/png'))
