// Máscaras em coordenadas locais. Cada coluna nasce na base e cresce em altura.
// A inclinação e o comprimento são aplicados uma vez por silhueta pelo View.gd.
const {createCanvas}=require('@napi-rs/canvas')
const {max,min,round:R,floor:F,abs,exp,sqrt}=Math
const tile=160, shadow=createCanvas(8*tile,7*tile), ao=createCanvas(224*4,64*3)
function projection(id,src,w,h,foot,mid){
 const ctx=shadow.getContext('2d'),out=ctx.createImageData(tile,tile)
 const mask=new Uint8Array(tile*tile)
 let height=1
 for(let y=0;y<h;y++)for(let x=0;x<w;x++){
  if(src[(x+y*w)*4+3]<224)continue
  let u=80+x-mid,v=max(0,foot-y)+4
  mask[v*tile+u]=1
  height=max(height,v)
 }
 // A base mantém uma borda curta. Quanto mais alto o ponto, mais larga a penumbra.
 const edge=id<12?5:2
 for(let y=1;y<height+edge+1;y++){
  let radius=min(edge,1+F(y/26))
  for(let x=max(7,80-mid-edge);x<min(tile-7,80+w-mid+edge);x++){
   let n=0,total=0
   for(let j=-radius;j<=radius;j++)for(let i=-radius;i<=radius;i++){
    let k=(radius+1-abs(i))*(radius+1-abs(j))
    n+=k*(mask[x+i+(y+j)*tile]||0);total+=k
   }
   if(!n)continue
   let a=(.13*mask[x+y*tile]+.87*n/total)*(1-.22*y/height)
   out.data.set([38,27,56,R(a*255)],(y*tile+x)*4)
  }
 }
 ctx.putImageData(out,id%8*tile,F(id/8)*tile)
}
function foundation(k,src,span,door){
 const ctx=ao.getContext('2d'),im=ctx.createImageData(224,64)
 // Oclusão por coluna da fundação, sem levar em conta a sombra oval original.
 const ground=new Float32Array(224).fill(-99)
 for(let x=0;x<144;x++)for(let y=157;y>=126;y--)if(src[(x+y*144)*4+3]>238){
  ground[x+40]=y-146;break
 }
 for(let y=-29;y<34;y++)for(let x=-110;x<110;x++){
  let nearest=999
  for(let u=max(-110,x-19);u<=min(110,x+19);u++){
   let dy=y-ground[u+112],dx=x-u
   nearest=min(nearest,dx*dx+dy*dy)
  }
  let a=.47*exp(-nearest/13)+.29*exp(-nearest/135)
  // Degraus, base das paredes laterais, postes, objetos e canteiros.
  let wall=max(0,abs(x)-span+4)
  if(k!==7&&k!==11)a+=.23*exp(-wall*wall/110-max(0,y+1)**2/66-max(0,-y-13)**2/70)
  if(k!=10){
   for(let side of [-1,1]){
    a+=.49*exp(-((x-48*side)**2/28+(y-19)**2/12))
    a+=.43*exp(-((x-71*side)**2/306+(y-16)**2/32))
   }
  }
  if(k!==7&&k!==11)a+=.24*exp(-((x-door)**2/231+(y-3)**2/13))
  im.data.set([40,23,45,R(255*min(.82,a))],4*((y+30)*224+x+112))
 }
 ctx.putImageData(im,k%4*224,F(k/4)*64)
}
function make(fac,trees,crops,span,doors){
 const buf=createCanvas(144,160).getContext('2d')
 function extract(img,x,y,w,h){
  buf.clearRect(0,0,144,160);buf.drawImage(img,x,y,w,h,0,0,w,h)
  return buf.getImageData(0,0,w,h).data
 }
 for(let k=0;k<12;k++){
  let a=extract(fac,k%4*144,F(k/4)*160,144,160)
  projection(k,a,144,160,146,72);foundation(k,a,span[k],doors[k])
 }
 for(let i=0;i<15;i++)projection(12+i,extract(trees,i*48,0,48,64),48,64,60,24)
 function stencil(id,rows){
  let w=rows[0].length,h=rows.length,src=new Uint8Array(w*h*4)
  rows.forEach((row,y)=>{if(row.length!=w)throw Error('largura da máscara');for(let x=0;x<w;x++)if(row[x]=='#')src[4*(y*w+x)+3]=255})
  projection(id,src,w,h,h-1,F(w/2))
 }
 stencil(27,['.....#######.....','...###########...','..#############..','.###############.','#################',...Array(7).fill('#################'),'.###############.','..#############..','....#########....','...###########...','..#############..',...Array(6).fill('..#############..'),'....#########....','....#########....',...Array(5).fill('....####.####....')])
 stencil(28,['......####..','......####..','.....######.','.....#######','.##########.','###########.','###########.','.#########..','..#######...','...#...#....','...#...#....'])
 for(let k=0;k<8;k++)for(let f=1;f<=3;f++)projection(29+k*3+f-1,extract(crops,800+26*k,230+30*f,25,29),25,29,25,12)
 return {sombras:shadow,contato:ao}
}
module.exports=make
