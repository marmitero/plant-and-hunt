// Orientações do cinto em torno de um ponto fixo na mão. O eixo positivo
// de uma ferramenta de cabo vai do punho para o metal, em graus horários.
const fs=require('fs'),{createCanvas,loadImage}=require('@napi-rs/canvas')
;(async()=>{
 const src=await loadImage('arte/cinto.png'),ctx=createCanvas(src.width,src.height).getContext('2d')
 ctx.drawImage(src,0,0)
 const pixels=ctx.getImageData(0,0,src.width,src.height).data
 const out=createCanvas(48*48,14*48),c=out.getContext('2d'),dst=c.createImageData(out.width,out.height)
 for(let id=0;id<14;id++)for(let n=0;n<48;n++){
  const [ox,oy,k]=id<4?[6,18,.83]:id===4?[15,6,.68]:id===5?[12,3,.66]:[7,15,.6]
  const theta=n*Math.PI/24+(id<4?Math.PI/4:0),co=Math.cos(theta),sn=Math.sin(theta)
  for(let j=-24;j<24;j++)for(let i=-24;i<24;i++){
   let x=Math.round(ox+(co*i+sn*j)/k*(id===4?-1:1)),y=Math.round(oy+(co*j-sn*i)/k)
   if(x<0||y<0||x>=24||y>=24)continue
   let a=4*((142+y)*src.width+id*26+x)
   if(!pixels[a+3])continue
   let b=4*((48*id+24+j)*out.width+n*48+24+i)
   dst.data.set(pixels.subarray(a,a+4),b)
  }
 }
 c.putImageData(dst,0,0)
 fs.writeFileSync('arte/gestos.png',out.toBuffer('image/png'))
})()
