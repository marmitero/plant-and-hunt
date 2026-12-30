// A soleira é (0,0). As três passadas compartilham o alinhamento da porta,
// mas o piso, a alvenaria e os objetos do primeiro plano têm profundidades distintas.
module.exports=function({k,D,S,snow,p,box,dot,oval,stroke,haze,sprig,bud,contact,frame,rnd,phase}){
 const {round:R,abs,min,max,sin}=Math
 const palette=s=>s.split(' ')
 const ash=palette('4c323e 513443 75504e 987063 c59774 f0c28c')
 const granite=palette('423848 443849 695564 907473 b69c88 e2c29c')
 const cream=palette('402d3e 64434b 956552 ba8961 e4b178 ffde9e')
 const shale=palette('34334c 33324a 484761 686580 92879a c1b5b2')
 const red=palette('402237 622837 8a3c36 b95337 dd8046 f6af60')
 const oak=palette('522d31 572838 79372c a4502d ca7334 ec9e51')
 const pine=palette('613538 672d2c 954430 bf6531 e18b3d f9bc61')
 const sea=palette('1e3643 233d4f 315a6b 427e84 66b2ae ade4c6')
 const brass=palette('502e2a 7b4525 ab602c d18a36 f1b746 ffe18a')
 const rock=[granite,red,shale,ash,red,shale,ash,oak,cream,sea,granite,pine][k]
 const trim=[cream,pine,sea,oak,pine,shale,pine,oak,pine,sea,red,pine][k]
 const W=[57,51,60,54,57,57,60,48,47,61,31,39][k]
 const reach=[50,46,59,51,52,54,36,42,40,52,24,28][k]
 const bend=[0,-15,0,-10,8,11,6,0,9,-13,0,0][k]
 const winter='dff5f8'
 const dot2=(x,y,c)=>box(x,y,2,1,c)
 function walk(){
  // Solos gastos na direção da trilha. Não há retângulo opaco em volta do lote.
  let soil=snow?'819bb4':k==5?'674d49':k==9?'486467':k==0||k==10?'986746':'ab663a'
  let dust=snow?'e3f8ff':k==9?'a1c4a8':k==5?'dc9e6b':'ffe09b'
  if(k!==10)for(let i=-W+6;i<W;i+=11){
   haze(i,9+rnd(7),24,12+rnd(6),soil,81)
   if(k!==7&&k!==11)haze(i,7,18,9,'312036',63)
  }
  let center=y=>R(D+bend*Math.pow(y/reach,1.5)+2*sin(.14*y+k))
  for(let y=8;y<reach;y+=4){
   let x=center(y),w=18+rnd(6)
   haze(x,y,w+6,10,soil,60)
   haze(x,y,w-2,8,dust,46)
   for(let i=0;i<12;i++){
    let u=x+rnd(w*2)-w,v=y+rnd(6)
    box(u,v,1+rnd(4),1,(rnd(3)?dust:soil)+(rnd(3)?'5d':'95'))
   }
  }
  // Cada logradouro tem sua própria pavimentação.
  if(k===9){
   for(let r of [29,33,43])for(let i=0;i<122;i++){
    let a=i/121*Math.PI,u=R(Math.cos(a)*r),v=R(13+sin(a)*r*.56)
    if(i%16>1){dot(u,v+1,sea[1]);dot(u,v,r==33?'7cfae5':sea[4])}
   }
   for(let a=1;a<8;a++){
    let u=R(38*Math.cos(a*Math.PI/8)),v=R(13+21*sin(a*Math.PI/8))
    for(let j=-2;j<=2;j++)box(u-2+abs(j),v+j,5-2*abs(j),1,sea[2])
    dot(u,v,'a9fff5')
   }
  }else if(k===0||k===2||k===5||k===10){
   for(let j=0;j<(reach-15)/7;j++){
    let y=14+7*j,x=center(y)
    for(let i=-2;i<=2;i++){
     let u=x+i*10-4*(j%2)
     if(abs(i)==2&&j>1&&rnd(3))continue
     let a=k===5?shale:k===2?sea:granite
     let top=j>2?2:3
     box(u-4,y-2,9,6,a[1]+'97');box(u-5,y-1,11,3,a[1]+'86')
     box(u-4,y-2,9,4,a[top+rnd(2)]+'cf');box(u-3,y-2,7,1,a[5]+'bf')
     box(u-3+rnd(5),y,2,1,a[4]);dot(u+3,y+1,a[2])
    }
   }
  }else if([1,3,4,6].includes(k)){
   for(let j=0;j<(reach-22)/8;j++){
    let y=19+j*8,x=center(y)
    for(let i of [-1,1]){
     let u=x+i*(7+rnd(3)),v=y+rnd(3)
     if(j>0&&rnd(6)==0)continue
     let a=k==6?cream:ash,w=5+rnd(3)
     oval(u+1,v+2,w+1,3,a[0]+'64')
     oval(u,v+1,w,3,a[2]);oval(u,v,w,3,a[3+rnd(2)])
     box(u-w+1,v-2,w+1,1,a[5]);dot2(u+2,v+1,a[3])
     if(j==0)box(u-3,v,4,1,a[5]+'85')
    }
   }
  }
  if([2,4,7,11].includes(k)){
   for(let i of [-1,1])for(let y=8;y<reach;y++){
    let x=center(y)+i*(k==7?31:21)+R(2*sin(y/15))
    box(x,y,3,1,soil+'77');dot(x+3,y,dust+'ac')
   }
  }
  if([1,3,6,8,11].includes(k))for(let i=0;i<6;i++){
   let y=18+5*i,x=center(y)+(i%2?4:-3)+rnd(3)
   if(k==8){for(let a of [-1,0,1])stroke(x,y,x+a*2,y-3+abs(a),soil+'97')}
   else{dot2(x,y+2,soil+'70');oval(x,y-1,1,1,soil+'5f')}
  }
  for(let i of [-1,1]){
   for(let j=0;j<46;j++){
    let y=8+rnd(reach-4),x=center(y)+i*(14+rnd(15))
    if(k===9&&y<39)continue
    let r=1+rnd(3)
    box(x,y+1,r+1,1,soil+'96');box(x,y,r,1,dust+'cf')
    if(j%14===0&&k!==0&&k!==10)sprig(x,y,3)
   }
  }
 }
 function course(l,y,w,a,h=5){
  box(l,y,w,h,a[0])
  let end=l+w-1
  for(let x=l+1;x<end;){
   let n=min(end-x,7+rnd(8))
   if(n>2){
    box(x,y,n-1,h-1,a[2+rnd(2)])
    box(x+1,y,n-2,1,a[4]);box(x,y+1,1,h-2,a[3])
    if(n>6){dot(x+2+rnd(n-4),y+1,a[2]);dot2(x+n-4,y+h-2,a[1])}
   }
   x+=n
  }
 }
 function board(l,y,w,a){
  box(l,y,w,4,a[0]);box(l+1,y,w-2,3,a[3]);box(l+1,y,w-2,1,a[4])
  for(let i=l+2;i<l+w-5;i+=8+rnd(6))box(i,y+1+rnd(2),2+rnd(4),1,a[2])
  for(let u of [l+2,l+w-4]){dot(u,y+1,a[0]);dot(u+1,y+1,a[5])}
 }
 function beam(x,y,h,a){
  contact(x,y,5,1)
  box(x-3,y-h,7,h,a[0]);box(x-2,y-h+1,5,h-2,a[2]);box(x-2,y-h+1,2,h-3,a[4])
  frame(x-4,y-h-2,9,5,a);dot2(x-2,y-h,a[5])
  if(snow)box(x-3,y-h-3,7,2,winter)
 }
 function step(y,w,n,a,timber){
  contact(D,y+4*n,w+2*n+1,3)
  for(let i=0;i<n;i++){
   let b=w+i*2,l=D-b,v=y+4*i
   if(timber)board(l,v,b*2+1,a)
   else{
    course(l,v,b*2+1,a,4)
    box(l+1,v,b*2-1,2,a[4]);box(l+2,v,b*2-3,1,a[5])
    for(let x=l+9;x<D+b-2;x+=9+rnd(8))box(x,v,1,2,a[2])
   }
   box(D-4-rnd(3),v+1,7+rnd(5),1,a[5]+'80')
   if(snow)for(let x of [l+2,D+b-6])box(x,v-1,4,2,winter)
  }
 }
 function base(){
  if(k===7||k===11){
   if(k===7)for(let d of [-1,1]){
    let x=d*32
    contact(x,7,15,3)
    for(let i=0;i<6;i++)box(x+6*d-(d<0?i:0),2+i,i+1,1,oak[3])
    box(x-10,8,21,1,oak[1]);dot2(x+d*6,4,pine[5])
   }
   else{
    for(let d of [-1,1])for(let j=0;j<2;j++){
     let x=d*(42+j*4),y=j?16:0
     beam(x,y,8,oak);box(x-2,y-8,5,2,'e6b06c')
    }
    for(let i=-45;i<46;i++)if(abs(i)>=17)dot(i,14+R(2*sin((abs(i)-17)*Math.PI/28)),'f5ddaa')
    for(let j=0;j<16;j++)dot(-33+rnd(65),2+rnd(12),'ffe8b6')
   }
   return
  }
  if(k===8){
   for(let x of [-39,-28,15,35]){course(x-6,0,13,granite);beam(x,3,11,oak)}
   for(let y=0;y<5;y++){
    box(D-10-y,-7+y*5,21+y*2,5,oak[0])
    board(D-10-y,-7+y*5,21+y*2,pine)
   }
   for(let x of [-1,1])stroke(D+10*x,-9,D+15*x,16,oak[0])
   return
  }
  let raised=[3,4,6].includes(k)
  let floor=k==10?-7:-4
  contact(0,8,W+2,4)
  for(let a of [-1,1])contact(a*(W-8),8,17,3)
  if(raised){
   // Tabuleiro sobre travessas e sapatas. As emendas fogem da porta.
   for(let x of [-W+5,-25,25,W-5])course(x-6,6,13,rock,6)
   box(-W,0,W*2,9,oak[0])
   for(let x=-W+8;x<W-6;x+=11)box(x,3,5,6,oak[1])
   for(let i=0;i<3;i++){
    let seam=-17+i*19
    board(-W,floor+4*i,W+seam,trim);board(seam,floor+4*i,W-seam+1,trim)
   }
   box(-W+1,7,W*2-1,2,oak[1])
   for(let a of [-1,1])for(let x of [24,W-6]){
    frame(a*x-3,3,7,7,oak);dot(a*x,5,brass[5])
   }
   if(k==3)for(let i=0;i<4;i++)board(43,-1+4*i,40,oak)
   step(1,13,4,trim,true)
  }else{
   let h=k===10?0:4
   course(-W,floor,2*W+1,rock,6)
   course(-W-1,h,2*W+3,rock,6)
   course(-W+1,h-4,2*W-1,rock,5)
   box(-W,floor-1,2*W+1,2,rock[0])
   box(-W+1,floor,2*W-1,1,rock[4])
   for(let i of [-1,1]){
    let x=i*(W-4)
    for(let y of [floor,h-2,h+2])course(x-5,y,11,rock,4)
    if(k==5||k==2){frame(x-2,-7,6,14,trim);dot(x,4,brass[4]);dot(x,-4,brass[4])}
   }
   if(k==10){step(-3,12,3,granite,false);return}
   step(-3,[18,10,16,0,0,11,0,0,0,23][k],5,k==0?granite:k==1?pine:rock,k==1)
   if(k==0||k==9)for(let d of [-1,1]){
    let b=k==0?25:31
    for(let j=0;j<4;j++){
     let x=d*(b+j*2)
     frame(x-4,-6+4*j,9,10,rock)
     box(x-2,-4+4*j,5,1,k==9?'7ffff3':cream[5])
    }
   }
  }
  // Agrupamentos irregulares nas juntas. O centro é pisado e fica exposto.
  if(k!==10)for(let side of [-1,1])for(let j=0;j<9;j++){
   let x=side*(W-rnd(24)),y=8+rnd(5)
   if(abs(x-D)<(k==9?35:22)||k==3&&x>38)continue
   for(let i=0;i<7;i++){
    let u=x+rnd(10)-5,v=y-rnd(4)
    oval(u,v,2,1,p[0]+'ae');dot2(u-1,v-1,p[2+rnd(3)])
    if(snow)dot2(u,v-2,winter)
   }
   if(j%3==0)sprig(x,y,4)
  }
 }
 function garden(){
  // Silhuetas baixas, alinhadas aos pés dos personagens.
  if(k===6||k===3){
   for(let side of [-1,1]){
    if(k==3&&side>0)continue
    let x=side<0?-52:23
    for(let j=2;j<29;j+=5)frame(x+j,1,3,10,oak)
    frame(x,-2,30,5,trim)
    for(let u of [x,x+29])beam(u,12,16,trim)
    if(snow)box(x,-3,30,2,winter)
   }
  }
  if(k===0||k===6){
   // Urna de correspondência com bandeirola ou lacre municipal.
   let x=k===0?37:-32,y=16
   beam(x,y,14,oak);frame(x-6,y-21,14,12,k===0?sea:red)
   frame(x-7,y-23,16,4,trim);box(x-4,y-17,10,2,oak[0])
   if(k==6){box(x+5,y-28,2,11,oak[0]);box(x+6,y-28,6,4,'ff6146');dot2(x+7,y-28,'ffca84')}
   else {oval(x,y-12,2,2,brass[3]);dot(x,y-13,brass[5])}
   if(snow)box(x-6,y-24,14,2,winter)
  }else if(k===1){
   // Cesto de novelos
   contact(-21,15,10,2);frame(-30,6,19,10,pine)
   for(let [x,y,c] of [[-26,6,'ef8185'],[-17,6,'5da99c'],[-22,2,'e8b552']]){
    oval(x,y,5,5,oak[0]);oval(x,y,4,4,c)
    for(let n of [-1,2])stroke(x-2,y+n-2,x+2,y+n+1,'fff2bf')
   }
   frame(-31,8,21,4,oak)
  }else if(k===2){
   // Cabeços de amarração e corda do cais.
   for(let x of [-36,35]){
    frame(x-6,11,13,5,shale);beam(x,14,10,sea)
    for(let j of [6,8,10])box(x-4,j,9,1,cream[4])
   }
  }else if(k===3){
   // Cavalete com menu e desenho de uma caneca.
   contact(-34,19,11,2)
   for(let i of [-1,1]){stroke(-34+6*i,0,-34+9*i,19,oak[0]);stroke(-34+5*i,0,-34+8*i,19,pine[4])}
   frame(-42,-4,17,20,oak);box(-40,-2,13,15,'27363c')
   box(-37,2,6,7,brass[4]);box(-37,1,7,2,'fff4cc');box(-31,4,2,3,brass[5]);box(-38,11,9,1,'e8ddbc')
  }else if(k===4){
   // Balança de dois pratos.
   let x=33
   frame(x-8,12,17,5,oak);box(x-1,-3,3,16,brass[1]);box(x,-4,1,15,brass[4])
   stroke(x-10,-4,x+10,-2,brass[0]);stroke(x-10,-5,x+10,-3,brass[5])
   for(let i of [-1,1]){
    let u=x+9*i
    for(let a of [-4,4])stroke(u,-4+i,u+a,5+i,brass[1])
    oval(u,6+i,5,2,brass[1]);box(u-4,5+i,9,2,brass[4]);dot2(u-3,5+i,brass[5])
   }
  }else if(k===5){
   // Rebolo montado em cavalete e eixo de bronze.
   contact(-33,15,11,3);frame(-42,8,19,8,oak)
   for(let [r,c] of [[10,shale[0]],[9,shale[4]],[7,shale[2]],[6,shale[3]],[3,brass[0]],[2,brass[4]]])oval(-33,2,r,r,c)
   stroke(-39,-4,-35,-6,shale[5]);stroke(-33,2,-28,7,brass[1]);dot2(-28,7,brass[5])
  }else if(k===7){
   for(let i of [-1,1]){
    contact(i*29,17,10,2);frame(i*29-9,10,19,8,oak)
    for(let j=0;j<9;j++)oval(i*29+j%5*3-6,7+3*(j>>2),2,2,[red[4],brass[5],p[4]][j%3])
    frame(i*29-10,13,21,4,pine)
   }
  }else if(k===8){
   contact(25,15,15,3);frame(11,5,29,11,oak)
   for(let j=0;j<60;j++)dot(13+rnd(25),4+rnd(6),brass[3+rnd(3)])
   frame(10,10,31,5,pine);for(let x of [12,36])box(x,6,2,10,oak[0])
  }else if(k===9){
   for(let x of [-41,41]){
    frame(x-6,11,13,6,sea);frame(x-5,-3,11,16,shale)
    for(let j=-4;j<=4;j++){let a=3-R(abs(j)*.7);box(x-a,4+j,2*a+1,1,sea[4]);dot(x,4+j,'bffff1')}
    frame(x-6,-6,13,5,sea)
   }
  }else if(k===10){
   for(let i=0;i<3;i++)frame(-27+i,8-i*3,11,4,cream)
   box(-22,2,2,9,red[2]);dot(-21,5,brass[4])
  }else{
   // Esquadro aberto e martelo do canteiro.
   stroke(18,6,31,14,oak[1]);stroke(18,5,31,13,pine[5]);frame(16,2,6,8,shale)
   box(-32,9,13,2,brass[4]);box(-32,1,2,10,brass[4])
  }
  if(k!=10)for(let i of [-1,1]){
   if(k==3&&i>0)continue
   for(let j=0;j<6;j++){
    let x=i*(W+24+rnd(16)),y=rnd(14)+7
    if(x>101||x< -101)continue
    sprig(x,y,5)
    if(!snow&&j%3==1)bud(x,y-5,S==2?'ffb632':k%2?'fa9ab1':'fff0ae')
   }
  }
 }
 if(phase===0)walk()
 else if(phase===1)base()
 else garden()
}
