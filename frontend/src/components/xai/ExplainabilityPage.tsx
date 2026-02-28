import { useState } from 'react';
import { mockDB } from '../../mockDB';
const RC:Record<string,string>={LOW:'bg-green-500',MEDIUM:'bg-yellow-500',HIGH:'bg-orange-500',CRITICAL:'bg-red-700'};
const ML:Record<string,string>={facial:'🎭 Facial',audio:'🎙️ Audio',text:'📝 Text',behavioral:'📱 Behavioral'};
const MC:Record<string,string>={facial:'#8b5cf6',audio:'#06b6d4',text:'#10b981',behavioral:'#f59e0b'};
export function ExplainabilityPage({user}:{user:any}) {
  const fusions=mockDB.fusionScores.filter((f:any)=>f.userId===user.id);
  const [idx,setIdx]=useState(fusions.length-1);
  const sel=fusions[idx];
  if(!fusions.length)return(<div className='p-6 text-center'><p className='text-5xl mb-3'>🔍</p><p className='text-gray-500 text-sm'>Complete analyses and compute a Fusion Score first.</p></div>);
  const scores=sel?.modalityScores||{facial:0.4,audio:0.3,text:0.2,behavioral:0.1};
  const total=Object.values(scores as Record<string,number>).reduce((a,b)=>a+b,0)||1;
  const topKey=Object.entries(scores as Record<string,number>).sort(([,a],[,b])=>b-a)[0][0];
  return (<div className='p-4 md:p-6 max-w-4xl mx-auto space-y-5'><div className='flex items-center space-x-3'><span className='text-3xl'>🔍</span><div><h1 className='text-2xl font-bold text-gray-800'>Explainability Dashboard</h1><p className='text-gray-500 text-sm'>Understand WHY your risk score is what it is</p></div></div>
    <div className='glass-card rounded-2xl p-4'><label className='block text-sm font-medium text-gray-700 mb-2'>Select Session</label><select className='w-full border-2 border-gray-200 rounded-xl px-3 py-2 focus:border-purple-500 outline-none text-sm' onChange={e=>setIdx(+e.target.value)} value={idx}>{fusions.map((f:any,i:number)=><option key={i} value={i}>Session {i+1} — {f.riskLevel} — {((f.fusedScore||0)*100).toFixed(0)}% risk</option>)}</select></div>
    <div className={`rounded-2xl p-6 text-white animate-fade ${RC[sel?.riskLevel]||'bg-gray-400'}`}><p className='text-sm opacity-70'>Overall Risk Level</p><p className='text-4xl font-bold'>{sel?.riskLevel||'N/A'}</p><p className='opacity-80 mt-1'>Score: {((sel?.fusedScore||0)*100).toFixed(0)}% · Primary driver: <b>{ML[topKey]||topKey}</b></p></div>
    <div className='glass-card rounded-2xl p-5'><h3 className='font-semibold mb-4 text-gray-700'>Contribution Breakdown</h3>{Object.entries(scores as Record<string,number>).map(([mod,score])=>{const pct=((score/total)*100).toFixed(0);return(<div key={mod} className='mb-4'><div className='flex justify-between text-sm mb-1'><span className='font-medium'>{ML[mod]||mod}</span><span className='text-gray-500'>{pct}% contribution</span></div><div className='h-5 bg-gray-100 rounded-full overflow-hidden'><div className='h-5 rounded-full transition-all duration-700 flex items-center pl-2' style={{width:`${pct}%`,backgroundColor:MC[mod]||'#8b5cf6'}}>{parseInt(pct)>15&&<span className='text-white text-xs font-bold'>{pct}%</span>}</div></div></div>);})}</div>
    {sel?.reasons?.length>0&&<div className='glass-card rounded-2xl p-5'><h3 className='font-semibold mb-3 text-gray-700'>Risk Indicators</h3><ul className='space-y-2'>{sel.reasons.map((r:string,i:number)=><li key={i} className='flex items-start space-x-2 text-sm text-gray-700'><span className='text-orange-500 mt-0.5 flex-shrink-0'>⚠</span><span>{r}</span></li>)}</ul></div>}
  </div>);
}
