const {createCanvas}=require('@napi-rs/canvas'),fs=require('fs')
let c,d,X,Y,seed
let r=n=>Math.floor((seed=seed*16807%2147483647)/2147483647*n)
let box=(x,y,w,h,col)=>{d.fillStyle='#'+col;d.fillRect(Math.floor(X+x),Math.floor(Y+y),Math.floor(w),Math.floor(h))}
let dot=(x,y,col)=>box(x,y,1,1,col)
let oval=(x,y,w,h,col)=>{for(let j=-h;j<=h;j++){let n=Math.round(w*Math.sqrt(1-(j/h)**2));box(x-n,y+j,2*n+1,1,col)}}
let ink='30233a',dark='57354a',oak='995041',amber='cf814f',sun='ffda80',glass='3e6578',light='fff3c1'
const {floor,abs,min,max,sin}=Math
// Layered oak, fir, flowering pear and field debris. Registration at (24,60).
// Repetir exatamente as mesmas folhas e flores para as sete poses.
function draw(bend){
 seed=733027812
 c=createCanvas(48*15,256);d=c.getContext('2d')
for(let s=0;s<4;s++)for(let k=0;k<11;k++){
 X=k*48+24;Y=s*64+60
 d.save();d.beginPath();d.rect(X-24,Y-60,48,64);d.clip()
 let palette=['154448 206245 38823b 5da534 8ac83d c1e95a','163c45 155947 217451 329742 6dbc3c b1d946','603042 9f4039 c9532c e97e30 f6a439 ffdb60','29385b 456086 5293aa 82becc b9e6e8 f0fffb'][s]
 if(k==2&&s==0)palette='573045 953d62 bd5781 e37f9d ffaeb4 ffe7cd'
 if(k==1&&s!=3)palette='122f40 174445 15624d 218458 40a958 99d663'
 let p=palette.split(' ')
 oval(0,-1,k<3?20:8,k<3?4:2,'16333756')
 if(k<3||k==4){
  for(let j=0;j<6;j++)box(-7+j,-2-j,15-j*2,3,dark)
  box(-4,k==4?-7:-31,9,k==4?6:29,dark);box(-3,-7,6,6,oak);box(-3,-6,2,5,amber)
  if(k!=4){
   box(-3,-21,6,17,oak);box(-3,-19,2,13,amber)
   for(let i=0;i<9;i++){box(-i-1,-10-i,3,4,oak);box(i,-13-i,3,3,dark)}
  }else{oval(0,-7,6,3,amber);oval(0,-7,4,2,sun);box(-2,-7,4,1,oak)}
 }
 function tuft(x,y,a,b,m){
  // Ramos independentes, com o peso das folhas apoiado no tronco.
  x=max(a-24,min(23-a,x+Math.round(bend*(-y-12)/40)))
  y+=Math.round(bend*x/45)
  oval(x,y,a,b,p[0]);oval(x,y-1,a-1,b-1,p[m])
  for(let i=0;i<a*b*.77;i++){
   let u=r(a*2)-a,v=r(b*2)-b
   if(u*u/a/a+v*v/b/b>.9)continue
   let l=min(5,max(0,m+r(3)-1-floor((v+.36*u)/b*1.5)))
   box(x+u,y+v,2+r(2),1+r(2),p[l]);if(r(4)==0)dot(x+u+1,y+v-1,p[min(5,l+1)])
  }
 }
 if(k==0||k==2){
  for(let [x,y,a,b,l] of [[0,-30,18,16,1],[8,-23,10,10,1],[-7,-21,10,8,1],[13,-30,9,10,2],[-13,-30,9,11,2],[1,-28,9,10,2],[9,-39,10,10,2],[-9,-38,11,10,3],[0,-39,8,9,3],[1,-48,11,9,3],[-3,-51,7,6,4]])tuft(x,y,a,b,l)
 }else if(k==1){
  for(let j=0;j<4;j++){
   let a=18-j*3
   for(let y=0;y<=17;y++)for(let x=-a;x<=a;x++){
    let t=abs(x)/a,v=y-11*t-2*sin(x*.92)
    if(v<0||v>10)continue
    box(x+Math.round(bend*(j+1)/5),-31-j*9+y,1,3,p[max(0,min(5,4-floor(v*.45)+r(2)-+(x>0)))])
   }
  }
 }else if(k==3){
  oval(0,-4,8,5,'393747');oval(-1,-5,6,4,'636177');oval(-2,-7,4,2,'a09ca3');box(1,-5,4,2,'777789');box(-4,-8,3,1,'ded2be')
 }else if(k==5){
  for(let j=0;j<13;j++){box(j-6,-floor(j/2)-1,2,3,dark);dot(j-6,-floor(j/2)-1,amber)}
  box(-2,-7,2,5,oak);dot(-2,-7,sun)
 }else if(k==6){
  for(let j=0;j<24;j++){let a=r(15)-7,b=r(6);box(a,-b,2,b+1,p[1]);box(a,-b-1,1,b,p[3]);dot(a-1,-b-1,p[5])}
 }else if(k==7){
  box(-2,-29,4,29,dark);box(-1,-28,1,27,amber)
  box(-5,-29,10,12,ink);box(-4,-28,8,8,'ffad4b');box(-3,-27,5,5,light);box(-6,-29,12,2,dark);box(-4,-31,8,2,oak);box(-1,-33,2,2,sun)
 }else if(k==8){
  for(let y of [-10,-5]){box(-8,y,16,5,dark);box(-8,y,16,3,amber);box(-8,y,16,1,sun)}
  box(-3,-14,6,14,dark);box(-2,-13,4,12,oak);box(-2,-13,4,3,sun);dot(-1,-8,light)
 }else if(k>=9){
  box(-2,-17,4,17,dark);box(-11,-19,22,11,ink);box(-10,-18,20,9,oak);box(-9,-18,18,1,amber);box(-6,-14,13,2,sun)
  for(let j=0;j<4;j++)box((k==9?-1:1)*(7-j),-14-j,2,2+2*j,sun)
 }
 d.restore()
}
// Touceiras removíveis, sem modificar as posições ou a semente das árvores.
for(let s=0;s<4;s++)for(let k=0;k<5;k++){
 X=(k?10+k:6)*48+24;Y=s*64+60
 let p=['16432c 176137 348939 5aad34 92c93b c9e550','134231 13613a 22843d 53af39 8bc73d cfed61','763436 9c4529 bc5b27 e58b2c f2b63a ffdb64','35445c 4e6787 6c8eab 8fbbcb b4dce7 e8ffff'][s].split(' ')
 oval(1,0,8,2,'3f203044');oval(0,-1,7,2,p[0])
 for(let j=0;j<19;j++){
  let x=r(13)-6,y=j<11?-1:0,l=3+r(3)+Math.floor((7-abs(x))*.7)+(k==1?3:0)-(k==3?2:0)
  let dir=x<0?-1:1,t=r(2)+(j<11?0:1)
  for(let n=1;n<l;n++){
   let a=x+Math.round(bend*n*n/(l*l))+dir*floor(n*n/(l*2.7))
   box(a-1,y-n,3,1,p[t]);dot(a,y-n,p[t+1+floor(n*2/l)])
   if(n==l-1)dot(a+dir,y-n-1,p[t+3])
  }
 }
 if(k==2||k==4)for(let j=0;j<3;j++){
  let x=j*5-5+Math.round(bend*.65),y=-6-r(5),col=s==3?'e7faff':s==2?'ffe165':k==2?'fba6ba':'fff591'
  box(x-1,y,3,2,col);dot(x,y-1,col);dot(x,y,'fff6dd');dot(x,y+2,'c17441')
 }
}

 return c
}
const poses=createCanvas(720,7*256)
for(let bend=-3;bend<=3;bend++){
 const image=draw(bend)
 poses.getContext('2d').drawImage(image,0,256*(bend+3))
 if(!bend)fs.writeFileSync('arte/bosque.png',image.toBuffer('image/png'))
}
fs.writeFileSync('arte/rajadas.png',poses.toBuffer('image/png'))
