// node tools/vale.js (requires @napi-rs/canvas) from the project root
const {createCanvas}=require('@napi-rs/canvas'),fs=require('fs')
let c=createCanvas(1280,640),d=c.getContext('2d'),X=0,Y=0,seed=88123
let r=n=>Math.floor((seed=seed*16807%2147483647)/2147483647*n),pick=p=>p[r(p.length)]
let box=(x,y,w,h,col)=>{d.fillStyle='#'+col;d.fillRect(Math.floor(X+x),Math.floor(Y+y),Math.floor(w),Math.floor(h))}
let dot=(x,y,col)=>box(x,y,1,1,col)
let oval=(x,y,w,h,col)=>{for(let j=-h;j<=h;j++){let n=Math.round(w*Math.sqrt(1-(j/h)**2));box(x-n,y+j,2*n+1,1,col)}}
let ink='30233a',dark='57354a',oak='995041',amber='cf814f',sun='ffda80',glass='3e6578',light='fff3c1'
// Crossings, collision, soil and artwork share a single world coordinate system.
const ST=[[30,24],[15,29],[69,20],[43,41],[21,49],[72,45],[38,22],[57,24],[16,18],[66,11],[32,33]],gate=[[3,32],[80,26]]
const data={GRID:[],DECOR:[],FISH:[],GLINT:[]}
let {sin,cos,floor,abs,min,max,sqrt,hypot}=Math
let clamp=t=>min(1,max(0,t)),rgb=h=>parseInt(h,16),mix=(a,b,k)=>{k=clamp(k);let v=1-k;return (((a>>16)*v+(b>>16)*k)<<16)|((((a>>8&255)*v+(b>>8&255)*k)|0)<<8)|((a&255)*v+(b&255)*k)}
let noise=Array.from({length:65536},()=>r(1000)/1000),hash=(x,y)=>noise[(x+251*y)&65535]
function smooth(x,y){let i=floor(x),j=floor(y);x-=i;y-=j;return (hash(i,j)*(1-x)+hash(i+1,j)*x)*(1-y)+(hash(i,j+1)*(1-x)+hash(i+1,j+1)*x)*y}
const river=y=>55+sin(y*.135)*4+cos(y*.26)*1.7
for(let f=0;f<2;f++){
 let W=f?84:88,H=68,w=W*16,h=H*16
 c=createCanvas(w,h);d=c.getContext('2d')
 const roads=f?[[[85,26],[57,26],[48,26],[40,24],[38,24]],[[57,26],[61,20],[66,14]],[[38,24],[30,22],[16,21]]]:[[[-1,32],[16,32],[26,32],[31,33],[42,32],[46,25],[47,24],[69,24],[80,24]],[[30,26],[30,39],[23,45],[21,52],[10,56]],[[16,32],[14,23],[20,15],[35,15],[42,21],[47,24]],[[30,38],[38,43],[43,44],[45,48],[72,48],[75,39],[70,32],[69,24]],[[23,51],[38,53],[45,48]],[[43,44],[42,32]]]
 const A=new Float32Array(w*h).fill(20)
 for(let path of roads)for(let j=1;j<path.length;j++){
  let [a,b]=path[j-1],[u,v]=path[j],dx=u-a,dy=v-b
  for(let y=max(0,(min(b,v)-4)*16);y<min(h,(max(b,v)+5)*16);y++)for(let x=max(0,(min(a,u)-4)*16);x<min(w,(max(a,u)+5)*16);x++){
   let m=x/16-.5-a,n=y/16-.5-b,t=clamp((dx*m+dy*n)/(dx*dx+dy*dy))
   A[y*w+x]=min(A[y*w+x],hypot(m-t*dx,n-t*dy))
  }
 }
 const sites=ST.filter((_,i)=>+(i>=6&&i<=9)==f)
 const depth=(x,y)=>(f?max(7-hypot((x-24)*.7,y-52),5-hypot((x-65)*.86,(y-40)*1.1)):4.4+.7*sin(y*.35)-abs(x-river(y)))+.36*sin(x*1.24+y*.85)+.14*cos(y*3-x*2)
 const bridge=(x,y)=>!f&&x>=44&&x<66&&[24,48].some(k=>abs(y-k)<=1)
 const inside=(x,y)=>!f&&max(abs(x-30)*.76,abs(y-31))<5.9
 let meadow=new Uint8Array(w*h)
 let raw=d.getImageData(0,0,w,h),pix=raw.data,foam=[],fish=[],lightmap=[],orn=[]
 for(let y=0;y<h;y++)for(let x=0;x<w;x++){
  let i=w*y+x,tx=x/16,ty=y/16,D=depth(tx,ty)+.052*sin(y*.87+x*.4)+.023*sin(y*2),a=smooth(x/38,y/34),b=smooth(x/7,y/8),n=r(100)/100,t=(a*.52+b*.28+n*.2),p=A[i]+.38*(b-.5)+.2*(n-.5),col
  if(D>0){
   let u=smooth(x/32,y/20),v=smooth(x/8,y/4),c0=clamp((D+.32*(u-.5))/4)
   col=mix(0x4dcbb2,0x25639d,c0*2);col=mix(col,0x152f67,(c0-.45)*1.6)
   col=mix(col,0x071b45,(D<.38?.45:0)+.2*max(0,1-D)+.24*(1-u))
   let k=abs(sin(x*.14+sin(y*.22)*1.25+u*7)+cos(y*.42+v*1.7+sin(x*.13)))
   col=mix(col,0xafffe1,(k<.125?.118:.0)+.075*v+.03*n+.06*sin(x*.09+y*.25+u*4))
   if(n<.006&&D<1.7)foam.push([x,y])
   if(n>.9976&&D>.36&&!bridge(floor(tx),floor(ty)))lightmap.push([x,y])
   if(!f&&[24,48].some(k=>abs(ty-k-.5)<2.3))col=mix(col,0x101932,.58)
   if(D<.08)col=mix(0x8df1db,0xc7fff3,t)
  }else if(D>-.39){
   col=D>-.115?0x46374a:D>-.23?mix(0x7e4340,0xad6251,b):mix(0xaa6541,0xe49657,b)
   if(D<-.34)col=0xfac87a
  }else if(inside(tx-.5,ty-.5)){
   let rr=hypot(tx-30.5,ty-31.5)
   col=mix(0xa5755c,0xe9be85,.36+.25*hash(floor((x+floor(y/6)%2*6)/12),floor(y/6))+.21*n)
   if(y%6==0||(x+floor(y/6)%2*6)%12==0)col=0x9b735d
   if(abs(rr-3.7)<.22||abs(rr-3.4)<.061||abs(rr-1.2)<.13)col=0x854855
   if(abs(rr-3.7)<.08||abs(rr-1.41)<.06)col=0xffd897
  }else{
   let land=f&&a+.18*b>.37&&ty>6&&ty<62&&tx>5&&tx<W-6
   if(p<1.68||land||D>-.78){
    col=mix(0xd58c4b,0xffdb83,t)
    if(p<1.58)col=mix(col,f?0xb17548:0xffd783,f?.55:.33)
    if(f&&p<1.68&&p>1.56)col=0x9f703f
    if(f&&p<1.54&&p>1.42)col=0xe9b05b
    if(n<.008)col=0xc1814a
    if(n>.997)orn.push([x,y,0])
   }else{
    meadow[i]=1;col=mix(0x337b48,0x92c54c,t);if(p<1.79)col=0x9c843c
    if(n>.99)orn.push([x,y,1+ +(n>.9993)])
   }
  }
  pix[i*4]=col>>16;pix[i*4+1]=(col>>8)&255;pix[i*4+2]=col&255;pix[i*4+3]=255
 }
 d.putImageData(raw,0,0)
 for(let [x,y,k] of orn){
  if(!k){box(x,y,2+r(3),1,'c28a4c');box(x+1,y-1,2,1,'ffe398');continue}
  box(x-1,y,3,1,'448143');box(x,y-2,1,2,'95c950');dot(x-2,y-1,'bfdb66')
  if(k==2){box(x-1,y-3,3,1,pick(['ffd75b','ff9368','fff4c5']));dot(x,y-4,'fff5d7');dot(x,y-2,'df7938')}
 }
 for(let [x,y] of foam){oval(x,y,2,1,'20486880');box(x-1,y-1,2,1,'96fcd57a')}
 if(!f)for(let y of [24,48]){
  let a=44*16,b=66*16,t=(y-1)*16
  box(a,t+4,b-a,49,'143146a0')
  for(let x=a;x<b;x+=8){
   box(x,t,8,48,'64383a');box(x+1,t+1,7,46,pick(['bf7946','c88950','d69758']));box(x+1,t,1,47,'fbc47a')
   for(let j=0;j<3;j++)box(x+3+r(4),t+6+r(26),1,4+r(9),'ac633f')
   for(let j of [5,41])box(x+3,t+j,2,2,ink)
  }
  for(let k of [t,t+46]){
   box(a,k-6,b-a,5,dark);box(a,k-6,b-a,2,amber)
   for(let x=a;x<=b;x+=32){box(x-4,k-12,8,15,ink);box(x-3,k-10,6,12,oak);box(x-3,k-12,6,5,sun);box(x-2,k-11,4,3,amber)}
  }
 }
 let grid=[],dec=[]
 for(let y=0;y<H;y++){
  let row=[]
  for(let x=0;x<W;x++){
   let i=(y*16+8)*w+x*16+8,D=depth(x+.5,y+.5),road=A[i]<1.82||inside(x,y),edge=x<3||x>=W-3||y<4||y>=H-3
   let safe=sites.some(([u,v])=>abs(x-u)<5&&y>=v-6&&y<=v+4)||(f&&x>=23&&x<=36&&y>=25&&y<=34)
   let ch=edge?'#':bridge(x,y)?'=':D>-.06?'~':road||D>-.6?'=':'.'
   if(ch=='~'&&D>2.25&&r(11)==0)fish.push([16*x+8,16*y+8])
   if((f||x<42||x>66||(abs(y-24)>=6&&abs(y-48)>=6))&&!safe&&!road&&D<-.55&&!(bridge(x,y))&&(edge?r(3)==0:r(100)<(f?23:12))){
    let kind=edge||r(100)<(f?27:61)?pick([0,0,1,1,2]):pick([3,4,5,6,6,6,6])
    if(kind<=2&&dec.some(([a,b,k])=>k<=2&&abs(a-x)<2&&abs(y-b)<2))kind=6
    dec.push([x,y,kind]);if(!edge)ch=f?'b':kind<3?'#':'='
   }
   if(sites.some(([u,v])=>v!=33&&abs(x-u)<=2&&y>=v-3&&y<=v))ch='#'
   row.push(ch)
  }
  if(row.length!==W)throw Error("Invalid row "+y)
  grid.push(row)
 }
 for(let [x,y] of sites){
  if(y==33)continue
  for(let j of [-1,1]){
   for(let k=3;k<6;k++){
    let a=x+k*j,b=y+1
    if(grid[b][a]=='~')continue
    grid[b][a]='#';dec.push([a,b,k==3?7:8])
   }
  }
 }
 for(let [x,y] of [[gate[f][0]+(f?-2:2),gate[f][1]-2]]){dec.push([x,y,9+f]);grid[y][x]='#'}
 const keepSeed=seed
 // Tiny clusters on the water, sedges and pond flowers sit below the animated highlights.
 for(let j=0;j<(f?52:26);j++){
  let a=r(w),b=r(h),D=depth(a/16,b/16)
  for(let i=0;i<650&&(D<.48||D>1.35||bridge(floor(a/16),floor(b/16))||(!f&&abs(b/16-24)<3));i++){
   a=r(w);b=r(h);D=depth(a/16,b/16)
  }
  if(D<.48||D>1.35)continue
  if(j%3==0){
   oval(a,b,5,3,'123e54');oval(a,b-1,5,3,'338254');oval(a-1,b-2,3,1,'8fcc5b');box(a+1,b-1,4,1,'185568')
   oval(a-7,b+2,3,2,'27604d');oval(a-7,b+1,3,1,'68b84a')
   if(j%2==0){box(a-2,b-4,5,2,'ec7391');box(a-1,b-5,3,2,'ffe8bf');dot(a,b-4,'ffaa3c')}
  }else{
   oval(a,b,4,2,'112b5266')
   for(let i=0;i<5;i++){let tx=a+r(8)-4,k=4+r(8);box(tx,b-k,2,k,'156661');box(tx,b-k,1,k-2,'75b844');box(tx-1,b-k,2,1,'a5da5a');if(r(3)==0)box(tx,b-k-4,2,4,'b66036')}
  }
 }
 if(!f){
  // Small civic gardens around the retaining walls and the shopfronts.
  for(let [a,b,n] of [[21,29,3],[37,29,3],[20,36,4],[37,36,4],[61,20,2],[76,21,3],[14,46,3],[35,40,3],[77,44,3],[8,28,2],[36,15,4]]){
   let t=a*16,v=b*16
   for(let k=0;k<n;k++){
    if(grid[b][a+k]=='~'||grid[b][a+k]=='#')continue
    let x=t+k*16
    box(x,v+10,16,5,'543542');box(x,v+10,16,3,'c1805a');box(x,v+9,16,2,'f3bd74')
    oval(x+7,v+6,9,5,'234438')
    for(let j=0;j<24;j++){
     let u=x+r(15),l=v+r(9)
     oval(u,l,2,2,pick(['247148','488835','689836','81ba42']))
     if(j%5==0){box(u-1,l-1,3,2,pick(['fe8194','fff3d4','ffb460']));dot(u,l-1,'ffdf72')}
    }
   }
  }
 }
 seed=keepSeed
 data.GRID.push(grid.map(row=>row.join('')));data.DECOR.push(dec);data.FISH.push(fish);data.GLINT.push(lightmap)
 require('./solo.js')({f,W,H,w,h,A,depth,grid,ST,d})
}
fs.writeFileSync('Terrain.gd','extends RefCounted\n# Generated with tools/vale.js\n'+Object.entries({ST,GATE:gate}).map(([k,v])=>'const '+k+'=['+v.map(([x,y])=>'Vector2i('+x+','+y+')')+']\n').join('')+Object.entries(data).map(([k,v])=>'const '+k+'='+JSON.stringify(v).replaceAll('],[','],\n[')+'\n').join(''))
// Layered oak, fir, flowering pear and field debris. Registration at (24,60).
c=createCanvas(48*15,256);d=c.getContext('2d')
for(let s=0;s<4;s++)for(let k=0;k<11;k++){
 X=k*48+24;Y=s*64+60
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
    box(x,-31-j*9+y,1,3,p[max(0,min(5,4-floor(v*.45)+r(2)-+(x>0)))])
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
   let a=x+dir*floor(n*n/(l*2.7))
   box(a-1,y-n,3,1,p[t]);dot(a,y-n,p[t+1+floor(n*2/l)])
   if(n==l-1)dot(a+dir,y-n-1,p[t+3])
  }
 }
 if(k==2||k==4)for(let j=0;j<3;j++){
  let x=j*5-5,y=-6-r(5),col=s==3?'e7faff':s==2?'ffe165':k==2?'fba6ba':'fff591'
  box(x-1,y,3,2,col);dot(x,y-1,col);dot(x,y,'fff6dd');dot(x,y+2,'c17441')
 }
}
fs.writeFileSync('arte/bosque.png',c.toBuffer('image/png'))
require('./canteiros.js')
