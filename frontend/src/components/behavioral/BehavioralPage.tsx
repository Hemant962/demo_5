import { useState } from 'react';
import { mockDB, saveDB } from '../../mockDB';
const DEFAULT={sleepHours:7,screenTime:4,exercise:false,meditation:false,journaled:false,socialInteractions:3,moodRating:6,routineAdherence:70,waterIntake:6};
export function BehavioralPage({user}:{user:any}) {
  const [form,setForm]=useState<any>(DEFAULT); const [saved,setSaved]=useState(false);
  const history=mockDB.behavioralData.filter((b:any)=>b.userId===user.id).slice(-7).reverse();
  const submit=()=>{const sleepScore=Math.min(1,form.sleepHours/9);const routineScore=form.routineAdherence/100;const record={userId:user.id,...form,sleepScore,routineScore,timestamp:new Date().toISOString()};mockDB.behavioralData.push(record);saveDB();setSaved(true);setTimeout(()=>setSaved(false),3000);};
  const Slider=({k,label,min,max,unit=''}:{k:string,label:string,min:number,max:number,unit?:string})=>(<div><div className='flex justify-between text-sm mb-1'><label className='font-medium text-gray-700'>{label}</label><span className='text-purple-600 font-semibold'>{form[k]}{unit}</span></div><input type='range' min={min} max={max} value={form[k]} onChange={e=>setForm((f:any)=>({...f,[k]:+e.target.value}))} className='w-full accent-purple-600 h-2'/></div>);
  return (<div className='p-4 md:p-6 max-w-5xl mx-auto'><div className='flex items-center space-x-3 mb-6'><span className='text-3xl'>📱</span><div><h1 className='text-2xl font-bold text-gray-800'>Behavioral Monitoring</h1><p className='text-gray-500 text-sm'>Track sleep, lifestyle & daily routine patterns</p></div></div>
    <div className='grid grid-cols-1 lg:grid-cols-2 gap-5'>
      <div className='glass-card rounded-2xl p-5 space-y-5'><h3 className='font-semibold text-gray-700'>Today\'s Log</h3>
        <Slider k='sleepHours' label='Sleep Hours' min={2} max={12} unit='h'/>
        <Slider k='screenTime' label='Screen Time' min={0} max={16} unit='h'/>
        <Slider k='moodRating' label='Mood Rating' min={1} max={10} unit='/10'/>
        <Slider k='socialInteractions' label='Social Interactions' min={0} max={15} unit=''/>
        <Slider k='routineAdherence' label='Routine Adherence' min={0} max={100} unit='%'/>
        <Slider k='waterIntake' label='Water Intake' min={0} max={12} unit=' glasses'/>
        <div className='grid grid-cols-3 gap-3'>{[['exercise','🏃 Exercise'],['meditation','🧘 Meditation'],['journaled','📓 Journaled']].map(([k,l])=>(<button key={k} onClick={()=>setForm((f:any)=>({...f,[k]:!f[k]}))} className={`py-2 rounded-xl text-xs font-semibold transition ${form[k]?'gradient-bg text-white':'bg-gray-100 text-gray-600 hover:bg-gray-200'}`}>{l}</button>))}</div>
        <button onClick={submit} className='w-full py-3 gradient-bg text-white rounded-xl font-semibold hover:opacity-90 text-sm'>{saved?'✅ Saved!':'💾 Save Today\'s Log'}</button>
      </div>
      <div className='glass-card rounded-2xl p-5'><h3 className='font-semibold text-gray-700 mb-4'>Recent History</h3>
        {history.length>0?(<div className='space-y-3'>{history.map((b:any,i:number)=>(<div key={i} className='p-3 bg-gray-50 rounded-xl'><div className='flex justify-between text-xs text-gray-500 mb-2'><span>{new Date(b.timestamp).toLocaleDateString()}</span><span className='font-semibold'>Mood: {b.moodRating}/10</span></div><div className='grid grid-cols-3 gap-1 text-xs'><span>😴 {b.sleepHours}h</span><span>📱 {b.screenTime}h</span><span>💧 {b.waterIntake} cups</span></div></div>))}</div>):(<div className='text-center py-12 text-gray-400'><p className='text-4xl mb-2'>📊</p><p className='text-sm'>No logs yet — start tracking today!</p></div>)}
      </div>
    </div>
  </div>);
}
