// Porto de Cima • pintura de terreno em coordenadas globais. Executado por vale.js.
// O ruído e as variantes são independentes da semente da grade de navegação.
const {createCanvas}=require('@napi-rs/canvas'),fs=require('fs')
const {floor:F,round:R,abs:A,max:M,min:m,sin,cos,sqrt,hypot,atan2,PI}=Math
function rnd(x,y,s=0){
 let v=Math.imul(x+3257,374761393)^Math.imul(y-139,668265263)^Math.imul(s,1299709)
 v=Math.imul(v^(v>>>13),1274126177);return ((v^(v>>>16))>>>0)/4294967296
}
function noise(x,y,s=0){
 let a=F(x),b=F(y),t=x-a,u=y-b;t=t*t*(3-2*t);u=u*u*(3-2*u)
 return (rnd(a,b,s)*(1-t)+rnd(a+1,b,s)*t)*(1-u)+(rnd(a,b+1,s)*(1-t)+rnd(a+1,b+1,s)*t)*u
}
const pal=str=>str.split(' ').map(s=>parseInt(s,16))
const clamp=(n,a=0,b=1)=>m(b,M(a,n))
const blend=(a,b,t)=>{let u=1-t;return ((u*(a>>16)+t*(b>>16))<<16)|((u*(a>>8&255)+t*(b>>8&255))<<8)|F(u*(a&255)+t*(b&255))}
const meadow=[
 '153d3c 195637 236c38 36833c 48953a 59aa39 74bb3b 8dc942 aacc4f d5e56e',
 '123b3c 114e3b 14663e 1a783c 278d40 3a9f3b 51ab37 75bb3d 96cd42 c0db65',
 '653237 7d3d32 984932 ae592f c36b2e d78132 e79636 efa83f f6bd53 ffdb77',
 '304966 456088 6685aa 81a0bd 94b3cc a7c6dc b6d7e6 cce7f0 def4f6 f6ffff'].map(pal)
const earth=[
 '98532d b56b33 c8843d d79545 e9a64b f2b54f f9bf59 fbc861 ffd577 ffe49a',
 '99502d b8652e c78136 d9903c e79f42 f5af48 fbbb53 fdc35e ffce70 ffdd8b',
 '853f2d 9e512d b66430 c67e39 d9913c e49f44 f1ac4d f8b958 ffc56d ffd28a',
 '775752 89665b a47a65 bc946e c9a47b d5b88c e2c89e ead6b4 f2e0c1 f9ecd0'].map(pal)
const fern=['15363a 155138 196937 268038 4a9d34 72b837 a2d744 d7ec7c','0b343d 10483d 155e41 197843 348d39 54aa33 7ec343 c4db69','502837 7b3831 953d27 b95221 d97224 f19731 ffba3d ffe079','293b5b 3a5774 456e87 5b8d9d 7fb4bf b0d6e5 daebed f4ffff'].map(pal)
const rocks=pal('402437 593337 724234 895135 9d6036 b8793c cb9044 dda959 f6c465')
const stone=pal('75493e 815449 94624e ae7c5d bd916d caa27d d4af89 e1c29e e8d4b2 ffe6b8')
const plaza=pal('543741 704851 865950 996957 ac7c61 ba8f70 c99f80 d8b598 ebc9a4 ffebcd')
const waterStone=pal('352739 4c3444 68404a 874b42 a76544 c47f45 dc964a f3b54e f8ce75')
const groveColors=[0xff8d9f,0xffdd54,0xfff2bc,0xff8285,0xadb8ff]
const N=0,G=1,S=2,P=3,B=4,C=5,RD=6,V=7,DECK=8
// The architectural grid and lake masks stay immutable across seasons.
const patches=[]
function paint({f,W,H,w,h,A:road,depth,grid,ST,d}){
 const total=w*h,type=new Uint8Array(total),variation=new Float32Array(total),elevation=new Float32Array(total),bank=new Float32Array(total),field=new Float32Array(total)
 const source=d.getImageData(0,0,w,h)
 const value=(x,y)=>x>=0&&y>=0&&x<w&&y<h?type[x+w*y]:N
 const rand=(x,y)=>rnd(x,y,271*f+16)
 const spec=ST.map(([u,v],k)=>[u*16+8,v*16+8,k]).filter(a=>Number(a[2]>=6&&a[2]<=9)==f)
 const gateY=f?26:32
 const lip=new Int16Array(w)
 for(let x=0;x<w;x++)lip[x]=R(24+noise(x/80,19)*12+sin(x/11)*1.8+5*noise(x/12,2))
 for(let y=0;y<h;y++)for(let x=0;x<w;x++){
  let i=x+w*y,tx=x/16,ty=y/16
  let fine=noise(x/6,y/7,4),n=noise(x/37,y/35,2),l=noise(x/86,y/82,8),grain=rand(x,y)
  let a=(n*.45+l*.37+fine*.18)
  variation[i]=.32*n+.42*noise(x/18,y/14)+.26*fine
  field[i]=a
  let D=depth(tx,ty)+.052*sin(y*.87+x*.4)+.023*sin(y*2)
  bank[i]=D
  if(!f&&x>=700&&x<1060){
   let h0=y-(y<580?368:752)
   let post=((x-700)%32)<8
   if((post&&((h0>=-12&&h0<3)||(h0>=34&&h0<49)))||(x>=704&&x<1056&&h0>=-6&&h0<53)){type[i]=DECK;continue}
  }
  if(D>0){type[i]=N;continue}
  let z=y-lip[x], yy=h-y,side=m(x,w-x)
  if(A(y-gateY*16-8)>32&&D<-.5){
   if(z>=0&&y<60){type[i]=C;elevation[i]=z;continue}
   if(side<44&&side>15+8*n&&y>54&&yy>31){type[i]=C;elevation[i]=side-15-8*n;continue}
   if(yy<39&&yy>5&&side>20){type[i]=C;elevation[i]=39-yy+fine*2;continue}
  }
  if(D>-(.36+.26*n)){type[i]=B;continue}
  let scatter=(fine-.5)*.48+(grain-.5)*.16
  let dist=road[i]+scatter
  let edgeX=A(x-488),edgeY=A(y-504)
  if(!f&&edgeX<=124&&edgeY<=94&&edgeX+edgeY<=196){type[i]=P;continue}
  if(dist<1.64){
   type[i]=RD
   if(!f&&((A(y-520)<24&&x>264&&x<727)||(y>=735&&y<805&&x>647&&x<1100)||(x>=1020&&x<1265&&y>300&&y<468)))type[i]=V
   continue
  }
  // Open central farm, thicker grass around the perimeter and adjoining woodland.
  let rim=m(x,w-x,y*1.08,(h-y)*1.3)
  let green=!f
  if(f){
   let shore=clamp((5+D)/4), orchard=noise(x/142,y/120,137)
   let open=clamp((148-hypot(x-474,(y-482)*1.28))/42)
   let line=.395+.13*(orchard-.5)+clamp((187-rim)/173)*.53+scatter*.22+.093*shore
   green=a<line-open*.18
   for(let [cx,cy,rx,ry] of [[616,321,122,78],[263,259,96,70],[1060,153,122,79]]){
    if(A(x-cx)<rx*1.5&&hypot((x-cx)/rx,(y-cy)/ry)<.96+.6*(n-.5)+scatter*.8)green=true
   }
  }
  if(D>-.90-scatter)green=false
  type[i]=green?G:S
 }
 // Só em relva natural, longe das portas e das trilhas de uso.
 const rows=Array.from({length:H},()=>[])
 for(let y=2;y<H-2;y++)for(let x=2;x<W-2;x++){
  if(grid[y][x]!=='.')continue
  let u=x*16+8,v=y*16+10
  if(value(u,v)!=G||value(u-6,v)!=G||value(u+6,v)!=G)continue
  if(spec.some(([a,b])=>A(u-a)<102&&v>b-66&&v<b+40))continue
  let density=noise(x/4,y/4,561+f)
  if(rand(x,y)>.06+clamp((density-.3)*1.25))continue
  rows[y].push(x)
 }
 patches[f]=rows
 if(f)fs.writeFileSync('Prado.gd','extends RefCounted\n# Gerado por tools/solo.js com a máscara da relva.\nconst ROWS='+JSON.stringify(patches).replaceAll('],[','],\n[')+'\n')
 // Irregular rocky shelves in the northern wall, soil lips and fine turf.
 for(let y=1;y<h-1;y++)for(let x=1;x<w-1;x++){
  let i=y*w+x
  if(type[i]!=G)continue
  let a=field[i],b=variation[i]
  elevation[i]=a>.62?2:a>.515?1:0
 }
 function relief(x,y,t,a,b,n){
  let row=F(t/10),cross=x+row*7+F(3*sin(y*.28)),j=F(cross/15),u=(cross%15+15)%15
  let v=(t+F(4*rnd(j,row,5)))%10
  let k=4+F(rnd(j,row,27)*3)-F(t/11)
  if(u<=1||v>7)k-=2
  if((u<3||u>12)&&(v<2||v>6))k--
  if(v<2&&u>1&&u<12)k++
  if(b<.31||n<.08)k--
  if(t<2)k=7
  if(t>20&&n<.6)k--
  return rocks[clamp(k,0,8)]
 }
 function pave(x,y,i,n,main){
  let dx=x-488,dy=y-504
  let edge=m(124-A(dx),94-A(dy),(196-A(dx)-A(dy))*.71)
  let wide=main?12:10,high=main?8:7
  let v=y%high,u=(x+F(y/high)*F(wide/2))%wide,t=rnd(F((x-u)/wide),F(y/high),17)
  let k=4+F(t*3)
  if(u==0||v==high-1)k=1
  else if((u==1||u==wide-1)&&(v==0||v==high-2))k=2
  else if(v==0||u==1)k+=2
  else if(v==high-2||u==wide-1)k-=2
  else if(n<.09)k--
  let col=(main?plaza:stone)[clamp(k,0,9)]
  if(!main)return col
  if(edge<=8){
   let seam=(A(dx)>115?y:x)%13==0
   return edge<1||edge>=7||seam?0x72453d:edge<2?0xffdaa2:edge>5?0x904939:0xc7734c
  }
  // Inlaid rose of the tides. A ring of alternating cut stones and brass inlays.
  let u0=x-459,v0=y-496,r=hypot(u0,v0),a=atan2(v0,u0)
  if(r>48)return col
  if(r>46||r>39&&r<41)return 0x793942
  if(r>44||r>38&&r<39)return 0xf6be6c
  if(r>40)return F(40*a/PI)%2?0xb05044:0xd7764e
  if(r>35)return 0x864449
  let a0=(a+2*PI+PI/8)%(PI/4)-PI/8
  let u1=cos(a0)*r,v1=sin(a0)*r,L=R(a*4/PI)%2==0?34:24
  let margin=(L-u1)*.235-A(v1)
  if(r<6)return r<4?0xffdd83:0x743639
  if(margin>=-1)return margin<0?0x6c3940:v1>0?0xf6c875:0xc97a49
  return blend(col,0x305b66,.78)
 }
 for(let season=0;season<4;season++){
  const raw=d.createImageData(w,h),pix=raw.data,soil=earth[season],grass=meadow[season],leaves=fern[season],snow=season===3,fall=season===2
  let state=37293+f*123531
  let r=n=>F((state=state*16807%2147483647)*n/2147483647)
  function put(i,c){pix[4*i]=c>>16;pix[4*i+1]=(c>>8)&255;pix[4*i+2]=c&255;pix[4*i+3]=255}
  function dot(x,y,c){x=R(x);y=R(y);if(x<0||x>=w||y<0||y>=h)return;put(y*w+x,c)}
  function box(x,y,a,b,c){for(let v=0;v<b;v++)for(let u=0;u<a;u++)dot(x+u,y+v,c)}
  function oval(x,y,a,b,c){for(let v=-b;v<=b;v++){let u=R(a*sqrt(1-v*v/(b*b)));box(x-u,y+v,u*2+1,1,c)}}
  let tuftSites=[],flowers=[],pebbles=[],edgeSprigs=[]
  for(let y=0;y<h;y++)for(let x=0;x<w;x++){
   let i=y*w+x,t=type[i],n=rand(x,y),a=field[i],b=variation[i],D=bank[i],col
   if(t==N||t==DECK){put(i,source.data[i*4]<<16|source.data[i*4+1]<<8|source.data[i*4+2]);continue}
   if(t==C){
    col=relief(x,y,elevation[i],a,b,n)
    if(elevation[i]<3&&n<.44)edgeSprigs.push([x,y])
    if(elevation[i]>7&&n>.995)flowers.push([x,y,2])
   }else if(t==B){
    let r0=-D*16,l=rnd(F((x+y*.35)/9),F(y/6))
    let k=F(r0*.67)+(l>.57?1:0)
    if(r0<1)k=0
    if(r0>6)k=7
    if(n<.15)k--
    if((x+R(y*.35))%9===0&&r0>2&&r0<6)k-=2
    col=waterStone[clamp(k,0,8)]
    if(snow&&r0>5)col=grass[7]
    if(r0>5&&n>.988)pebbles.push([x,y,0])
   }else if(t==P||t==V){
    col=pave(x,y,i,n,t==P)
   }else if(t==G){
    let blade=(x+2*(y%3)+F(x/11))%5===0
    let k=F(3.1+3.8*b+2*(a-.5)+(n-.5)*1.6)+elevation[i]*.5
    if(blade)k+=n>.38?1:-1
    if(a<.335)k-=.75
    if(elevation[i]>0&&type[i+w]==G&&elevation[i+w]<elevation[i])k-=2.4
    if(elevation[i]>0&&type[i-w]==G&&elevation[i-w]<elevation[i])k+=1.2
    col=grass[clamp(F(k),1,9)]
    if(n>.984||n>.947&&a>.64)tuftSites.push([x,y])
    if(n>.9985&&b>.44)flowers.push([x,y,0])
    if((type[i+w]!=G||type[i-w]!=G||type[i-1]!=G||type[i+1]!=G)&&n>.35)edgeSprigs.push([x,y])
   }else{
    let k=F(4.4+2.4*b+(n-.5)*1.2)
    if(t==RD){
     let track=road[i]
     k+=track<.48?1:track<.68?-1:0
     if(track>1.43)k--
     if(f)k-=1
    }
    if(D>-.95)k--
    if(n<.013)k-=2
    if(snow&&t==S)col=grass[clamp(k+1,2,9)]
    else col=soil[clamp(k,0,9)]
    if(type[i-w]==G||type[i-2*w]==G||type[i-1]==G)col=snow?grass[3]:soil[1]
    if(type[i-w]==C||type[i-3*w]==C)col=blend(col,0x482632,.42)
    if(n>.9976||n>.995&&t==RD)pebbles.push([x,y,1])
    if(t==S&&n<.0007)flowers.push([x,y,1])
   }
   put(i,col)
  }
  function rock(x,y,l){
   let a=l,b=M(1,F(l*.62)),color=snow?pal('64778a 92aac3 b5cdd3 e3f2f2'):pal('a66838 be8b51 d7bc86 ffe2a7')
   oval(x+1,y+1,a,b,color[0]);oval(x,y,a,b,color[1]);oval(x,y-1,a-1,b,color[2]);box(x-a+1,y-b-1,a,1,color[3])
  }
  for(let [x,y,l] of pebbles){
   if(!l){if(x>2&&y>2)rock(x,y,1+r(2));continue}
   if(value(x,y)!=RD&&r(4)){box(x,y,2,1,soil[3]);dot(x+1,y+1,soil[7]);continue}
   let k=r(10)
   if(k<6){box(x,y,2,1,soil[3]);box(x+1,y-1,2,1,soil[8])}
   else if(value(x+4,y+2)==value(x,y)&&value(x-4,y-2)==value(x,y))rock(x,y,1+r(3))
  }
  function grassTuft(x,y,sz){
   let k=r(2)
   for(let j=0;j<sz;j++){
    let u=x+j*2+1,v=y-r(2),l=2+r(sz)
    box(u,v-l,1,l,leaves[2+k]);box(u+1,v-l,1,l-1,leaves[4+k])
    dot(u+1,v-l-1,leaves[6]);dot(u-1,v-l,leaves[4]);dot(u+1,v,leaves[1])
   }
  }
  for(let [x,y] of tuftSites)if(!snow||r(6)==0)grassTuft(x,y,1+r(2))
  for(let [x,y] of edgeSprigs){
   let u=1+r(3)
   box(x,y,1,u,grass[2]);box(x,y-1,1,u,grass[4+r(3)])
   dot(x+1,y-1,grass[7+r(2)])
  }
  function bloom(x,y,k){
   if(snow){box(x,y,2,1,grass[9]);return}
   box(x,y-3,1,4,leaves[1]);dot(x+1,y-1,leaves[4])
   let col=fall?0xffcc59:groveColors[k%5]
   box(x-1,y-4,3,2,col);dot(x,y-5,col);dot(x,y-4,0xfff1a2);dot(x,y-2,0xbb4e35)
  }
  for(let [x,y,k] of flowers){
   if(k==2){
    if(!r(2))for(let j=0;j<4;j++){box(x+r(3),y+j*2,2,3,leaves[1]);dot(x,y+j*2,leaves[4])}
   }else if(k==1){if(!snow)grassTuft(x,y,2)}
   else{
    let flower=r(5)
    for(let j=0;j<2+r(3);j++){
     let u=x+r(12)-6,v=y+r(9)-4
     if(value(u,v)==G)bloom(u,v,flower)
    }
   }
  }
  // Woodland fringes: clumps alternate with low open turf.
  for(let y=8;y<h-2;y+=2)for(let x=3;x<w-8;x+=3){
   const i=y*w+x
   if(type[i]!=G||road[i]<2.1||noise(x/42,y/33,123)+field[i]*.4<.935||r(3)==0)continue
   if(!snow)grassTuft(x,y,2+r(4))
   if(r(9)==0)bloom(x+2,y,r(5))
  }
  // Rough stepping stones, small plank walks, shallow grooves and curb.
  function slab(x,y,a,b,material){
   let shades=material||stone,n=4+r(3)
   for(let j=-b;j<=b;j++){
    let cut=M(0,A(j)-b+2),u=x-a+cut,v=y+j,wide=2*(a-cut)+1
    box(u,v+2,wide,1,shades[1]);box(u,v+1,wide,1,shades[3])
    box(u,v,wide,1,shades[j==-b?8:j==b?3:n])
    dot(u,v,shades[7]);dot(u+wide-1,v,shades[2])
    if(j>-b&&r(2))dot(x-a+3+r(a),v,shades[n-1])
   }
  }
  function plank(x,y,vertical){
   let n=18+r(7),q=pal('6b392d 99482c bc6835 ce8141 e39f55 f8bf6d'),k=2+r(2)
   let fill=(u,v,a,b,col)=>vertical?box(x+v,y+u,b,a,col):box(x+u,y+v,a,b,col)
   fill(0,0,n,7,q[0]);fill(1,0,n-1,6,q[k]);fill(1,0,n-2,1,q[5]);fill(2,5,n-3,1,q[1])
   fill(4+r(5),2,6+r(3),1,q[k+1]);fill(2,2,1,2,q[0]);fill(n-3,2,1,2,q[0])
  }
  if(f){
   for(let j=0;j<21;j++)plank(278+j*10,333+F(j*1.16)+r(2),true)
   for(let j=0;j<5;j++)plank(904+r(2),393+j*10,false)
   for(let j=0;j<4;j++)plank(254+r(3),313+j*10,false)
   for(let j=0;j<9;j++)for(let col=-1;col<=1;col++){
    let x=617+j*9+col*6,y=375+4*j-col*10
    if(road[x+y*w]<1.38)slab(x,y,4,3)
   }
  }
  for(let [x,y,k] of spec){
   if([7,8,10].includes(k))continue
   for(let j=0;j<3;j++)for(let u=-1;u<=1;u++){
    let cx=x+u*13+(j%2)*3+(k==1?18:0),cy=y+8+10*j
    if(f&&grid[F(cy/16)][F(cx/16)]!='=')continue
    if((value(cx,cy)==G||value(cx,cy)==S||value(cx,cy)==RD)&&value(cx,cy+6)!=P)slab(cx,cy,5+r(2),3)
   }
  }
  // Beds around the square, carefully kept out of the crossing.
  if(!f){
   for(let [a,b,n] of [[21,29,3],[37,29,3],[20,36,4],[37,36,4],[61,20,2],[76,21,3],[14,46,3],[35,40,3],[77,44,3],[8,28,2],[36,15,4]]){
    for(let k=0;k<n;k++){
     if(grid[b][a+k]=='~'||grid[b][a+k]=='#')continue
     let x=(a+k)*16,v=b*16
     box(x,v+10,16,5,0x603443);box(x+1,v+10,15,3,0xc1805a);box(x,v+9,16,2,0xf3bd74)
     oval(x+7,v+6,9,5,leaves[0])
     for(let z=0;z<24;z++){let u=x+r(15),l=v+r(9);oval(u,l,2,2,leaves[2+r(4)]);if(z%4==0)bloom(u,l+2,r(3))}
    }
   }
  }
  // Preserve the original floating plants, reeds, water and bridge outlines.
  for(let i=0;i<total;i++){
   if(type[i]==DECK)continue
   if(!snow&&bank[i]<0&&bank[i]>-.55&&source.data[i*4+1]>source.data[i*4]*1.2){
    put(i,source.data[i*4]<<16|source.data[i*4+1]<<8|source.data[i*4+2])
   }
  }
  let cv=createCanvas(w,h);cv.getContext('2d').putImageData(raw,0,0)
  fs.writeFileSync('arte/'+(f?'fazenda':'vila')+(season||'')+'.png',cv.toBuffer('image/png'))
 }
}
module.exports=paint
