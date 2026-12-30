// Origem no centro da célula de 24 px. Executar na raiz do projeto.
const {createCanvas}=require('@napi-rs/canvas'),fs=require('fs')
const image=createCanvas(24*16,24*21),c=image.getContext('2d')
let X,Y,dir,seed
function cell(i,j,flip=false){X=i*24+12;Y=j*24+12;dir=flip?-1:1}
const {round:R,abs,min,max,floor}=Math
function box(x,y,w,h,col){
 c.fillStyle='#'+col
 c.fillRect(X+(dir===1?R(x):-R(x)-w+1),Y+R(y),w,h)
}
const dot=(x,y,p)=>box(x,y,1,1,p)
const rand=n=>floor((seed=seed*16807%2147483647)/2147483647*n)
const pal=s=>s.split(' ')
const turf=['194032 256136 388632 60ab34 93cc41 d7e967','123e39 155938 227335 409d38 86c53d cdeb66','743630 974528 c76129 e79835 f6bf41 ffe678','3e5676 536d8a 6797aa a5c8d4 d3ecf5 f9ffff'].map(pal)
const bloom=['ffe5bc ff9cbb ffeb8c','ff9161 ffc13e fffce0','ffbf55 f36630 fff1b3','dc5653 e7f9ff ffffff'].map(pal)
// Folhas curvas, hastes com flores, espigas e raminhos com bagas no inverno.
for(let s=0;s<4;s++)for(let type=0;type<4;type++)for(let b=-3;b<=3;b++){
 cell(b+3,s*4+type);seed=5241+type*287
 const p=turf[s]
 box(-7,0,14,1,'2c324237')
 for(let i=0;i<19;i++){
  let x=rand(14)-7,h=2+rand(5)+type-floor(abs(x)/3),y=rand(3)-1
  if(s===3)h-=2
  const k=rand(3)
  for(let a=0;a<h;a++){
   let r=a/h,u=x+R((b+(x<0?-2:2))*r*r)
   box(u,y-a,2,1,p[k+floor(2*r)])
   if(a===h-1)dot(u,y-h,p[3+k])
  }
 }
 if(!type)continue
 for(let j=0;j<type+1;j++){
  let x=j*5-type*2-1,h=6+rand(5),u=x+b
  for(let a=0;a<h;a++)dot(x+b*(a/h)**2,-a,p[a%2+1])
  let color=bloom[s][(type+j)%3]
  if(type===3&&s!==3){
   for(let i=0;i<4;i++)box(u+(i%2)-1,-h+2-i,2,1,i%2?p[5]:p[4])
  }else{
   box(u-1,-h,3,2,s===3?'873d45':'9c4e47')
   box(u-1,-h,3,1,color);dot(u,-h-1,color);dot(u,-h,s===3?'fffefa':'ffdb58')
  }
 }
}
const dark='352444',white='fff7db'
for(let k=0;k<4;k++)for(let f=0;f<4;f++){
 cell(k*4+f,16)
 const edge=['603452','20467a','8e3d2a','493979'][k]
 const light=['ff9caf','50eadd','ffaa2e','cfa5ff'][k]
 const w=[5,4,2,1][f]
 for(let d of [-1,1]){
  for(let a=1;a<=w;a++){
   let u=R(a/w*3)
   box(a*d,-u-1,1,5,edge)
   if(a<w)box(a*d,-u,1,3,light)
   if(a>=w-1)dot(a*d,-u,white)
   if(a<w&&a<=3)box(a*d,1,1,2,a===2?light:edge)
  }
  dot(d,-2,dark)
 }
 box(0,-1,1,4,dark);dot(0,0,'ffe6a1')
}
// Sabiá de dorso azul. Cauda, bico e asas mudam de pose em voo.
for(let air=0;air<2;air++)for(let d=0;d<2;d++)for(let f=0;f<8;f++){
 cell(f+d*8,17+air,d)
 const wing='284269',sky='59add0',blue='26748e',gold='ef8e39'
 let y=air?-1:f==2?2:f==3?3:0
 if(!air){box(-2,4,1,2,dark);box(1,4,1,2,dark);box(-2,6,5,1,'47333899')}
 for(let i=0;i<7;i++)box(-3-i,-(air?0:R(i*.48)),1,3,i>4?wing:blue)
 box(-5,-2,9,6,wing);box(-3,0,7,5,dark);box(-3,0,7,4,gold)
 box(1,0,4,3,'ca6532');box(0,0,4,3,'ffae43');dot(3,2,'ffe89d')
 box(-2,3,5,1,white);box(0,-5+y,6,6,wing);box(1,-6+y,4,2,blue)
 box(1,-5+y,4,1,sky);box(3,-4+y,2,2,dark);dot(4,-4+y,white)
 dot(2,-2+y,white);box(5,-2+y,3,1,'ffbf44');dot(5,-1+y,'ac5832');box(2,-1+y,3,2,'ffb457')
 let tip=air?[-9,-7,-3,3,7,5,1,-5][f]:-1
 for(let i=0;i<7;i++){
  let u=-1-i,v=R(tip*i/7)
  box(u,v-1,1,4,wing);box(u,v-2,1,3,blue);dot(u,v-2,sky);dot(u,v+1,'243351')
  if(i===3||i===4)dot(u,v,white)
  if(i===1||i===2)dot(u,v-1,'93dfe4')
 }
}
for(let k=0;k<5;k++)for(let f=0;f<3;f++){
 cell(k*3+f,19)
 let a=['ae4d72','366330','ad3b24','79a3c9','99663e'][k],b=['ffb8d1','bbde45','ff9f27','f9ffff','ffe383'][k]
 let n=f===1?1:2
 box(-n,0,2*n,1,a);box(1-n,-1,n+1,1,b);dot(1,0,b);dot(0,-1,white)
 if(k===2&&f!==1){box(-1,-2,2,1,'fb6a20');dot(-2,1,'924131');dot(1,1,'ffcd36')}
 if(k===3){box(0,-2,1,4,b);box(-1,0,3,1,b)}
}
for(let f=0;f<4;f++){
 cell(f,20)
 box(-3,-1,6,3,dark);box(-2,-1,2,2,'ffb926');box(1,-1,1,2,'ffe054')
 box(-2,f%2?-2:-3,2,2,'dbfcff');box(0,-2,2,1,'90d7ee')
 cell(4+f,20)
 for(let d of [-1,1])for(let x=1;x<=6;x++){
  dot(x*d,-R(x*(f%2?.25:.65)),'caedea')
  dot(x*d,1+R(x*(f%2?.25:.45)),'75dcde')
 }
 box(-1,-2,3,3,'194458');box(0,0,1,6,'1c6c89');dot(-1,-2,white);dot(1,-2,white)
}
fs.writeFileSync('arte/brisa.png',image.toBuffer('image/png'))
