// Pixel art do tempo. Linhas em coordenadas inteiras para todos os níveis de zoom.
const {createCanvas}=require('@napi-rs/canvas'),fs=require('fs')
const canvas=createCanvas(512,416),ctx=canvas.getContext('2d')
const {round:R,floor:F,sin,cos,min,max,abs,PI,exp}=Math
let X=0,Y=0,seed=1007
const rnd=n=>F((seed=seed*16807%2147483647)*n/2147483647)
function at(x,y){X=x;Y=y}
function rect(x,y,w,h,c){ctx.fillStyle='#'+c;ctx.fillRect(X+R(x),Y+R(y),w,h)}
const dot=(x,y,c)=>rect(x,y,1,1,c)
function oval(x,y,a,b,c){
 for(let j=-b;j<=b;j++){
  let w=R(a*Math.sqrt(1-(j/b)**2))
  rect(x-w,y+j,w*2+1,1,c)
 }
}
const alpha=a=>R(max(0,min(a,1))*255).toString(16).padStart(2,'0')
function ring(x,y,r,power){
 for(let j=0;j<42;j++){
  let t=j*PI/21
  if((j+R(r))%9==0)continue
  dot(x+cos(t)*r,y+sin(t)*r*.39,(j>21?'669cbe':'dbffff')+alpha(power))
 }
}
// Poças irregulares. A película azul segue o céu. As bordas mais claras pegam a luz.
for(let type=0;type<2;type++)for(let f=0;f<8;f++){
 at(20+40*f,20+40*type);seed=277+type
 const radius=type?11:8
 for(let y=-7;y<=7;y++){
  let l=R(radius*Math.sqrt(max(0,1-y*y/(type?40:23))))
  if(!l)continue
  let u=R(sin(y*.8)*3+cos(y*.6)),a=-l+u-rnd(2),w=2*l+rnd(4)
  rect(a-1,y,w+2,2,'48324163')
  rect(a,y,w,1,y<-1?'577794b0':'729ba9b6')
  if(y==-2||y==1)rect(a+3,y,3+(f>>2),1,'bce6e5aa')
  if(y>=2)dot(a+w-1,y+1,'f4deaaa4')
 }
 oval(-radius-2,3,3,1,'5163878e')
 rect(-radius-3,3,3,1,'aecbd7b0')
 if(f<6)ring(3,0,1+f,.84-f*.125)
 if(f==0){dot(2,-2,'ffffff');dot(4,-1,'d3fbff')}
 if(f>2)ring(-4,-1,f-2,.74-(f-3)*.13)
}
for(let f=0;f<8;f++){
 at(12+24*f,92)
 if(f<5){
  for(let j of [-1,1]){
   dot(j*(f+1),-R(3*sin(f*.76)), 'dcffff'+alpha(1.-f*.14))
   if(f<3)dot(j*f,-1,'a4e8f7d7')
  }
 }
 rect(-1-f*.5,0,3+f,1,'d2f5ff'+alpha(.82-f*.102))
 at(12+24*f,116)
 ring(0,0,1+f,.94-.118*f)
 if(f<3)rect(-1,-2+f,2,2,'dbffffdf')
}
// Duas distâncias das gotas, em três inclinações. Flocos com cristais de seis pontas.
for(let j=0;j<6;j++){
 at(12+j*24,140)
 let h=[4,7,7,11,9,16][j]
 for(let a=0;a<h;a++)dot(R(a*[.13,.13,.24,.24,.43,.43][j]),-a+5,'d4f3ff'+alpha(.22+.78*(1-a/h)))
}
for(let f=0;f<4;f++){
 at(156+24*f,140)
 if(f>0){rect(-1,0,3,1,'d3f4ff');rect(0,-1,1,3,'effcff')}
 if(f>1)for(let j of [-1,1])for(let k of [-1,1])dot(j,k,'bddff9ea')
 if(f===3)for(let j of [-1,1]){dot(0,j*3,'efffff');dot(0,j*2,'e6faff');dot(j*2,1,'d7ecff');dot(j*2,-1,'d7ecff')}
 dot(0,0,'ffffff')
}
// Marcas dos pés e respingos do passo.
for(let f=0;f<8;f++){
 for(let snow=0;snow<2;snow++){
  at(12+24*f,164+snow*24)
  let a=f*PI/4
  for(let j=-2;j<=2;j++)for(let i=-1;i<=1;i++){
   if(j===-1||(abs(i)&&j===2))continue
   let x=R(j*cos(a)-i*sin(a)),y=R(j*sin(a)+i*cos(a))
   dot(x,y,snow?'507193cd':'452837ba')
   if(i==1)dot(x,y+1,snow?'ebfdffcc':'cabc9b7c')
  }
 }
 at(204+f*24,164)
 for(let j=0;j<7;j++){
  let a=j*2.4
  dot((2+f)*sin(a),f*.4*cos(a)-4*sin(f*.45),j%2?'c2ecff':'f4fcff')
 }
}
// Reflexos quebrados dos lampiões no piso molhado.
for(let f=0;f<8;f++){
 at(32+64*f,216)
 seed=223
 for(let j=0;j<21;j++){
  let x=R(2*sin(j*3+PI*f/4)+rnd(3)-1)
  let w=R(2+5*abs(sin(.4*j+f*PI/4)))+rnd(3)
  if(j%5===4)continue
  rect(x-w,j-10,w*2,1,'ffad41'+alpha(.52-j*.022))
  if(j%3)rect(x-2,j-10,4,1,'fff1a4'+alpha(.7-j*.033))
 }
}
// Miniaturas sob o vidro do relógio.
for(let k=0;k<5;k++){
 at(16+k*32,256)
 for(let y=-13;y<=13;y++)for(let x=-13;x<=13;x++){
  if(x*x+y*y>183)continue
  let color=['839ba8','65839b','475c81','27335a','94bace'][k]
  if(y>0)color=['adc2b2','99bbc2','698a9c','566081','bad9e8'][k]
  if(y>5+2*sin(x*.35))color=k==4?'eaffff':k===3?'38465d':'44746a'
  if(y>9)color=k==4?'c6e5ff':'376057'
  dot(x,y,color)
 }
 if(k===0){
  oval(1,-6,4,4,'fff1b1')
  for(let j=0;j<4;j++)rect(-10+(j%2)*5,-3+j*3,15,2,'e7f0dc')
 }else{
  for(let [x,y,r] of [[-5,-4,4],[0,-6,5],[5,-4,4]]){
   oval(x,y,r,r-1,k===3?'7c829c':'edf8f4');oval(x,y+1,r,r-2,k===3?'596781':'bad5de')
  }
  rect(-8,-3,17,3,k===3?'5b6078':'b0c5d3')
  if(k===3)for(let [x,y,w] of [[0,0,4],[-1,1,4],[-2,2,4],[-3,3,6],[0,4,3],[-1,5,3],[-2,6,3],[-3,7,2],[-4,8,2]])rect(x,y,w,1,'ffdf74')
  else if(k===4)for(let x of [-6,0,6]){
   let y=x===0?6:3;rect(x-1,y,3,1,'ffffff');rect(x,y-1,1,3,'ffffff')
  }
  else for(let x=-6;x<8;x+=k===1?6:4)for(let j=0;j<(k===1?2:5);j++)dot(x-F(j/2),j+2,'ceffff')
 }
}
// Bancos de neblina em faixas que passam pelas margens de rios e lagoas.
for(let n=0;n<2;n++){
 at(n*256,288)
 for(let x=0;x<256;x++)for(let y=0;y<128;y++){
  let wave=10*sin(x*.036+n+sin(y*.13)) + 4*cos(x*.12+y*.05)
  let t=(y-62+wave)/27
  let a=sin(x*PI/256)**2*exp(-t*t)*(.69+.17*sin(y*.24+x*.04)+.12*cos(x*.09+sin(y*.3)))
  if(a>.016)dot(x,y,(n?'adcbef':'deeedf')+alpha(a))
 }
}
fs.writeFileSync('arte/clima.png',canvas.toBuffer('image/png'))
