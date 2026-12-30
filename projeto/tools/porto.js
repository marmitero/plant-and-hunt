// node tools/porto.js (requires @napi-rs/canvas) from the project root
const {createCanvas}=require('@napi-rs/canvas'),fs=require('fs')
let c=createCanvas(1280,640),d=c.getContext('2d'),X=0,Y=0,seed=88123
let r=n=>Math.floor((seed=seed*16807%2147483647)/2147483647*n),pick=p=>p[r(p.length)]
let box=(x,y,w,h,col)=>{d.fillStyle='#'+col;d.fillRect(Math.floor(X+x),Math.floor(Y+y),Math.floor(w),Math.floor(h))}
let dot=(x,y,col)=>box(x,y,1,1,col)
let oval=(x,y,w,h,col)=>{for(let j=-h;j<=h;j++){let n=Math.round(w*Math.sqrt(1-(j/h)**2));box(x-n,y+j,2*n+1,1,col)}}
let ink='30233a',dark='57354a',oak='995041',amber='cf814f',sun='ffda80',glass='3e6578',light='fff3c1'
let roof=['203458 27547a 337694 55aaba 94d9d4','55304c 972f45 c44d44 ed774b ffa85a','283453 364776 5263a4 798ccc b1c9f4','462b42 72344b 9d4242 de644b feb253','193952 255458 338279 49ab89 abda9c','2e283e 413950 625465 836777 bf8471','522947 8d393d b75235 e67938 ffa850','482342 83394a be5554 ff9062 ffc46a','493044 81473e ad6138 d69246 f5c971','192039 293551 3f556d 687d82 93a597'].map(x=>x.split(' '))
let leaves=['224844 286248 3e864d 6ea949 99cb50 d3e875','194146 265e48 35824b 68a843 a7cb53 e3dc69','562840 8d3e34 be5131 e47632 fda640 ffdd74','293856 3d5a75 5989a0 93b8c8 bfd8e4 edfaff'].map(x=>x.split(' '))
function bunch(x,y,a,b,p){
 for(let j=0;j<4;j++)oval(x,y-j*1.6,a-j,b-j*.7,p[j])
 for(let j=0;j<55;j++){let u=r(a*2)-a,v=r(b*2)-b;if(u*u/a/a+v*v/b/b<1){let k=Math.max(1,Math.min(5,3+r(3)-Math.floor((u+v+5)/6)));box(x+u,y+v-3,r(4)+1,2,p[k]);box(x+u+1,y+v-4,2,1,p[k])}}
}
function trunk(p,b){
 for(let j=0;j<32;j++){let x=28+Math.round(Math.sin(j/6)*2);box(x,56+j,10,1,ink);box(x+1,56+j,7,1,oak);box(x+2,56+j,r(3)+1,1,amber)}
 for(let i=0;i<6;i++)box(29-i,84+i,10+i*2,1,i==5?ink:dark)
 for(let a of [[34,54],[18,49],[45,47],[32,40],[16,35],[47,33],[30,24]])bunch(a[0],a[1],14,12,p)
 for(let j=0;j<20;j++){let x=r(38)+11,y=r(27)+23;if(!b){box(x,y,3,2,'ff9eaa');dot(x+1,y-1,'fff6d1')}if(b==1){oval(x,y,2,2,'a13433');dot(x,y-1,sun)}}
}
function window(x,y){
 box(x-2,y-2,19,22,ink);box(x,y,15,17,glass)
 for(let j=0;j<2;j++)for(let t=0;t<2;t++){box(x+j*8,y+t*9,7,8,'f29048');box(x+j*8,y+t*9,7,5,sun);box(x+j*8,y+t*9,2,4,light)}
 box(x-3,y+17,21,3,dark);box(x-3,y+17,21,1,amber)
}
function post(x,y,h){box(x,y,6,h,ink);box(x+1,y,4,h-2,oak);box(x+1,y,1,h-2,amber);for(let t of [3,h-8])box(x,y+t,6,2,dark)}
function house(i){
 let p=roof[i],l= i==7?26: i==8?22:12,w=128-2*l,h=[36,43,39,32,41,38,39,63,51][i]
 box(l-3,103,w+6,12,ink)
 for(let j=0;j<w;j+=9){box(l+j,105,8,7,'735259');box(l+j,105,8,2,'ad8070')}
 for(let j=h+12;j<105;j+=5){box(l,j,w,5,oak);box(l,j,w,4,i==0?'f4cd8e':i==5?'98635a':'dfa461');for(let b=0;b<9;b++)box(l+r(w-4),j+r(4),r(4)+1,1,'b46440')}
 if(i!=7){
  for(let x of [l+2,48,75,120-l])post(x,h+10,105-h-8)
  box(52,76,24,36,ink)
  for(let j=0;j<5;j++){box(54+j*4,79,3,31,p[2]);box(54+j*4,79,1,31,p[3])}
  box(56,81,16,10,ink);box(58,83,12,6,sun);box(63,83,2,6,dark);box(68,97,3,3,sun)
  for(let j=0;j<3;j++){box(49-j*3,111+3*j,30+6*j,4,dark);box(49-j*3,111+3*j,30+6*j,2,'e4b583')}
  for(let x of [l+13,100-l]){window(x,78);box(x-4,99,23,6,dark);box(x-4,99,23,2,amber);for(let j=0;j<18;j++){let a=x-2+r(20),b=93+r(6);box(a,b,3,3,pick(leaves[1]));dot(a,b-1,pick([light,'ff7870',sun]))}}
  if(i!=8){box(88,h-17,16,32,ink);box(90,h-15,12,30,oak);for(let j=0;j<5;j++)box(90+r(6),h-11+j*5,5,3,amber);box(86,h-18,20,6,ink);box(88,h-17,16,3,'d88b60')}
 }
 if(i==7){box(l,80,w,23,ink);for(let x of [l,l+w-6])post(x,70,44);box(l,102,w,10,amber);for(let x=l+6;x<l+w-6;x+=4)oval(x,100-r(4),3,3,pick(['f37b3d','d94c46','a0c934']))}
 let end=i==7?84:68
 for(let j=h;j<=end;j++){
 let x=l+Math.floor((end-j)*.51)-7
 box(x-2,j,132-2*x,1,ink)
 for(let t=x;t<128-x;t++){
 let a=(j-h)%6,b=(t+Math.floor((j-h)/6)*4)%9
 let v=a==5?0:b==0?1:a==0?3+(r(4)==0):b==1?3:r(8)==0?1:2
 if(i==7&&Math.floor(t/9)%2==1)box(t,j,1,1,a==5?'dcab78':light)
 else dot(t,j,p[v])
 }}
 box(l-8,end+1,w+16,6,ink);box(l-7,end+2,w+14,2,p[3]);box(l+5,h-3,w-10,5,p[0]);box(l+6,h-2,w-12,2,p[4])
 if([0,3,6].includes(i)){
 for(let j=0;j<26;j++){box(63-j,35+j,2*j+3,1,ink);if(j>3)box(67-j,35+j,2*j-5,1,amber);box(63-j,35+j,2,1,p[4]);box(64+j,35+j,2,1,p[3])}
 if(i==6){
   box(55,45,19,16,dark);box(57,47,15,12,sun);box(58,48,13,9,light);box(63,46,3,14,oak);box(56,51,16,2,oak)
   for(let dx of [0,1]){let x=dx?91:3;box(x,109,34,9,dark);box(x+1,109,31,2,amber);for(let n=1;n<32;n+=7)box(x+n,105,3,12,oak)}
   box(9,53,7,12,'40783d');box(6,58,7,21,'286441')
   for(let k=0;k<12;k++){oval(7+k%3*3,54+k*2,3,2,leaves[0][2+k%3]);dot(5+k%3*3,54+k*2,'ff98b4')}
  }else if(i==3){
   box(56,48,18,12,ink);box(57,48,12,11,'bf6332');box(69,50,3,6,sun);box(59,49,2,10,sun);box(56,46,13,4,light);box(63,48,3,5,light)
  }else{oval(64,54,8,8,ink);oval(64,54,6,6,sun);box(64,49,1,6,dark);box(64,54,4,1,dark)}}
 if([1,2,4,5].includes(i))for(let x=l;x<125-l;x+=8){box(x,70,8,8,ink);box(x,69,8,6,(x-l)%16?p[3]:light);box(x+1,74,6,3,(x-l)%16?p[2]:sun)}
 for(let x of [l,124-l]){box(x,75,4,15,ink);box(x-1,80,6,8,'ff9941');box(x,81,3,6,light)}
}
for(let i=0;i<9;i++){X=i*128;house(i)}
X=1152
for(let i=0;i<29;i++){let x=14+r(99),y=98-Math.round(51*Math.sin((x-11)/106*Math.PI)*r(110)/100);oval(x,y,11,12,ink);oval(x,y-3,10,9,pick(roof[9].slice(1)));box(x-5,y-10,10,2,'879991')}
oval(64,94,28,28,ink);box(39,95,51,21,'15162c');post(36,72,45);post(85,72,45);box(32,70,64,8,ink);box(33,71,62,3,amber)
for(let j=0;j<5;j++)box(46-j*2,101+j*4,36+j*4,2,glass)
for(let y=-12;y<=12;y++){let a=Math.floor(6-Math.abs(y)/2);box(64-a,84+y,2*a+1,1,'34d6cb');box(64-a,84+y,a,1,'9ffce8')}
for(let i=0;i<4;i++){
 X=i*64;Y=128;trunk(leaves[i],i)
 X=0;Y=224+i*96
 for(let y=0;y<96;y++)for(let x=0;x<256;x++){
 let h=Math.sin(x*.23+y*.12)+Math.cos(y*.26)+r(9)*.16
 let col=['8cb752 7eaa51 97be57 a7c95a','6cab53 78af4c 84ba56 95bd4a','b59046 c3a04b d7ae56 e4bb66','a0c9d8 b8d9e4 c4e2ea dcf0ef'][i].split(' ')
 dot(x,y,col[Math.max(0,Math.min(3,1+Math.floor(h)))])
 }
 for(let j=0;j<1250;j++){let x=r(251),y=r(91)+3;box(x,y,r(3)+1,1,i==3?'e4fcff':'598839');box(x+1,y-1,1,1,i==3?light:'cbda63');if(j%19==0){box(x,y-2,3,2,pick(['ff9351','fff7ab','ffc5ca']));dot(x+1,y-3,light)}}
}
X=260;Y=225
for(let k=0;k<4;k++){for(let j=0;j<48;j++)for(let i=0;i<240;i++){
 let t=Math.sin(i*.13+j*.18+k*.8)+Math.cos(j*.5+i*.05)
 dot(i,k*48+j,['285a80','287395','2484a0','429eac','5dbab3'][Math.floor(t+2)])
}
for(let j=0;j<100;j++)box(r(232),r(48)+k*48,r(8)+1,1,pick(['a6e9cf','8bdcce','42869f']))}
for(let i=0;i<4;i++){
 X=512;Y=230+i*48
 box(0,0,256,48,['d7a466','995037','643b36','a66a47'][i])
 for(let j=0;j<700;j++)box(r(251),r(47),r(4)+1,1,pick([['c48b58','ebbe7b','f6d695'],['b7693b','753c30'],['814830','492739'],['db935a','814031']][i]))
}
for(let i=0;i<8;i++)for(let t=0;t<4;t++){
 X=800+i*26;Y=230+t*30
 let col=['95d553','f95664','ffd24b','ed4935','ff8926','d3914c','9ce5a4','fff0ca'][i]
 if(t==0){oval(12,24,4,2,dark);dot(12,23,sun);continue}
 for(let j=0;j<t*4;j++){let x=12+r(5*t)-2*t,y=23-r(5*t);box(x,y,2,25-y,'254c3b');oval(x,y,3,2,'2b563c');oval(x,y-1,2,2,pick(leaves[0].slice(2)));dot(x-1,y-2,'d9e977')}
 if(t==3)for(let j of [-5,3]){oval(12+j,17+j/2,4,5,dark);oval(12+j,16+j/2,4,4,col);box(10+j,14+j/2,3,1,light)}
}
fs.writeFileSync('arte/porto.png',c.toBuffer('image/png'))
