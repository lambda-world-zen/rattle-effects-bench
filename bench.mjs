import {readFileSync} from 'node:fs'
const data=Int32Array.from(readFileSync(process.argv[2],'utf8').trim().split(/\s+/),Number)
function replay(){
 const out=new Int32Array(data.length/3), slots=new Int32Array(64)
 let phase=0,round=0,lead=0,majority=0,pending=0,done=0,decisions=0
 for(let i=0;i<data.length;i+=3){
  const op=data[i],x=data[i+1],y=data[i+2]
  if(op<20){
   switch(op){
    case 1: phase=1; pending=x;break
    case 3: phase=2;break
    case 4: phase=3;break
    case 7: decisions++;break
    case 8: pending++;break
    case 9: slots[x]=y;break
    case 10: if(slots[x]!==-1){pending--;done++;slots[x]=-1}break
    case 11: slots[x]=-2;break
    case 12: phase=4;break
   }
   out[i/3]=phase*100000000+pending*1000000+done*10000+decisions*100+slots[x]
  }else{
   switch(op){
    case 20: case 21: case 22:
     if(op===20){round=0;lead=0}
     if(op!==22)round++
     phase=y?0:1;majority=Math.floor(x/2)+1;slots.fill(0);break
    case 23: phase=1;break
    case 24: if(phase===1&&++slots[x]>=majority){lead=x;phase=2}break
    case 25: if(phase!==2)throw Error('missing election');phase=3;break
   }
   out[i/3]=round*10000+phase*100+lead
  }
 }
 return out
}
const now=process.hrtime.bigint
const run=()=>replay()
const ref=run()
console.log(ref.join(' '))
if(process.argv[3]){
 let sink=0
 function window(ns,min){
  const t=now();let n=0,dt
  do{const a=run();sink^=a[n%a.length];n++;dt=now()-t}while(n<min||dt<ns)
  return Math.floor(n*1e9/Number(dt))
 }
 window(5000000000n,10000)
 const samples=[]
 for(let i=0;i<30000;i++){
  const t=now(),a=run(),dt=now()-t
  sink^=a[i%a.length];samples.push(Number(dt))
 }
 samples.sort((a,b)=>a-b)
 console.log(samples[14999],samples[29699],samples[29999],...Array.from({length:5},()=>window(10000000000n,1)),sink)
}
