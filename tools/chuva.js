// Efeitos originais gerados com ruído filtrado. Execute na pasta do projeto.
const {execFileSync}=require('child_process')
const rate=24000,fade=rate/2
let seed=20461
const rnd=()=> (seed=seed*16807%2147483647)/2147483647
function track(name,duration,loop){
 const n=duration*rate
 const a=new Float32Array(n+(loop?fade:0))
 let low=0,mid=0,high=0,bass=0,drop=0,freq=0,phase=0
 for(let i=0;i<a.length;i++){
  let t=i/rate,noise=2*rnd()-1
  const gust=.5+.26*Math.sin(t*1.64)+.17*Math.sin(t*2.31)+.07*Math.cos(t*5)
  high+=.63*(noise-high); mid+=.17*(high-mid)
  low+=(.019+.034*gust)*(mid-low);bass+=.013*(low-bass)
  if(name=='chuva'){
   if(rnd()<.0019){drop=.21*rnd();freq=.13+.59*rnd();phase=0}
   drop*=.987;phase+=freq;freq*=.9996
   a[i]=(.52+.14*gust)*(mid+.36*high-.8*low)+drop*Math.sin(phase)
  }else if(name=='vento'){
   a[i]=(.32+.86*gust)*(low-.59*bass+.06*mid)
  }else{
   let power=Math.min(1,t*19)*Math.exp(-t*.83)*Math.min(1,duration-t)
   let roll=.88+.24*Math.sin(t*11)+.16*Math.sin(21*t+2)+.1*Math.cos(43*t)
   a[i]=power*roll*(bass+.42*low+.26*mid*Math.exp(-t*7))
  }
 }
 if(loop)for(let i=0;i<fade;i++){
  let f=i/fade*Math.PI/2
  a[i]=a[i]*Math.sin(f)+a[i+n]*Math.cos(f)
 }
 const out=a.subarray(0,n)
 let peak=0
 for(let v of out)peak=Math.max(peak,Math.abs(v))
 for(let i=0;i<n;i++)out[i]*=.82/peak
 execFileSync('ffmpeg',['-v','error','-y','-f','f32le','-ar',String(rate),'-ac','1','-i','pipe:0','-c:a','libvorbis','-q:a','3','arte/'+name+'.ogg'],{input:Buffer.from(out.buffer,0,n*4)})
}
track('chuva',9,true);track('vento',11,true);track('trovao',4,false)
