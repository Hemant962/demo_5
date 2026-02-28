import { useState } from 'react';
const RC:Record<string,string>={LOW:'text-green-600',MODERATE:'text-yellow-600',HIGH:'text-orange-600',CRITICAL:'text-red-700'};
const RB:Record<string,string>={LOW:'bg-green-50 border-green-200',MODERATE:'bg-yellow-50 border-yellow-200',HIGH:'bg-orange-50 border-orange-200',CRITICAL:'bg-red-50 border-red-200'};
const DEF={totalScreenTime:240,unlockFrequency:55,lateNightUsage:20,idleTime:120,longestInactivityPeriod:480,inferredSleepDuration:430,socialAppMinutes:90,entertainmentMinutes:80,productivityMinutes:50,otherAppMinutes:20};
function computeScore(data:any){
  const h=data.totalScreenTime/60;
  const screen=h<0.5?0.2:h<=6?1.0:h<=10?0.4:0.1;
  const sh=data.inferredSleepDuration/60;
  const sleep=sh<5?0.3:sh<=9?1.0:0.6;
  const lateH=data.lateNightUsage/60;
  const sleepAdj=lateH>2?sleep*0.6:lateH>1?sleep*0.8:sleep;
  const routine=data.unlockFrequency<5?0.2:data.unlockFrequency<=80?1.0:0.3;
  const activity=data.idleTime/60>8?0.4:0.9;
  const composite=screen*0.25+sleepAdj*0.30+routine*0.25+activity*0.20;
  const score=Math.round(composite*100);
  const flags={excessiveScreenTime:h>10,socialWithdrawal:h<0.5||data.unlockFrequency<5,reducedSleepDuration:sh<5,highNightActivity:data.lateNightUsage>90,irregularTrend:data.unlockFrequency>150||data.unlockFrequency<3};
  const fc=Object.values(flags).filter(Boolean).length;
  return {behavioralHealthScore:score,mobileRiskLevel:fc>=4?'CRITICAL':fc>=3?'HIGH':fc>=1?'MODERATE':'LOW',screenTimeBalanceScore:screen,sleepQualityScore:sleepAdj,routineStabilityScore:routine,activityConsistency:activity,flags};
}
export function MobileBehavioralPage({user}:{user:any}) {
  const [consent,setConsent]=useState(false); const [form,setForm]=useState({...DEF}); const [result,setResult]=useState<any>(null); const [loading,setLoading]=useState(false);
  const set=(k:string,v:number)=>setForm(f=>({...f,[k]:v}));
  const analyze=async()=>{if(!consent)return;setLoading(true);setTimeout(()=>{setResult(computeScore(form));setLoading(false);},600);};
  const Bar=({label,value}:{label:string,value:number})=>(<div><div className='flex justify-between text-xs mb-1'><span className='text-gray-600'>{label}</span><span className='font-semibold text-purple-700'>{Math.round(value*100)}%</span></div><div className='h-2.5 bg-gray-200 rounded-full overflow-hidden'><div className='h-2.5 bg-gradient-to-r from-purple-500 to-indigo-500 rounded-full transition-all duration-700' style={{width:`${Math.round(value*100)}%`}}/></div></div>);
  const Sl=({k,label,min,max,unit=''}:{k:string,label:string,min:number,max:number,unit?:string})=>(<div><div className='flex justify-between text-sm mb-1'><label className='font-medium text-gray-700'>{label}</label><span className='text-purple-600 font-semibold'>{(form as any)[k]}{unit}</span></div><input type='range' min={min} max={max} value={(form as any)[k]} onChange={e=>set(k,+e.target.value)} className='w-full accent-purple-600 h-2'/></div>);
  return (<div className='p-4 md:p-6 max-w-5xl mx-auto'><div className='flex items-center space-x-3 mb-5'><span className='text-3xl'>📲</span><div><h1 className='text-2xl font-bold text-gray-800'>Mobile Behavioral Analysis</h1><p className='text-gray-500 text-sm'>Auto-collect mobile usage patterns to assess behavioral mental health</p></div></div>
    {!consent&&(<div className='glass-card border-2 border-yellow-300 bg-yellow-50 rounded-2xl p-5 mb-5'><h3 className='font-bold text-yellow-800 mb-2'>📋 Data Collection Consent Required</h3><p className='text-sm text-yellow-700 mb-3'>MHMS will analyze: <strong>screen time, app usage duration, screen unlock frequency, late-night activity, idle time,</strong> and <strong>sleep–wake patterns</strong> inferred from inactivity periods.</p><ul className='text-xs text-yellow-700 space-y-1 mb-4'><li>✅ Data used only for your personal mental health assessment</li><li>✅ No data sold or shared without explicit permission</li><li>✅ You can delete your data anytime from Privacy Settings</li></ul><button onClick={()=>setConsent(true)} className='px-6 py-2.5 gradient-bg text-white rounded-xl font-semibold text-sm hover:opacity-90'>✅ I Consent — Enable Mobile Analysis</button></div>)}
    <div className='grid grid-cols-1 lg:grid-cols-2 gap-5'>
      <div className='glass-card rounded-2xl p-5 space-y-4'><h3 className='font-semibold text-gray-700'>📊 Today\'s Mobile Usage</h3>
        <Sl k='totalScreenTime' label='Total Screen Time' min={0} max={960} unit=' min'/>
        <Sl k='unlockFrequency' label='Screen Unlocks/Day' min={0} max={300}/>
        <Sl k='lateNightUsage' label='Late-Night Usage (22–6)' min={0} max={360} unit=' min'/>
        <Sl k='idleTime' label='Idle / No-Activity Time' min={0} max={720} unit=' min'/>
        <Sl k='longestInactivityPeriod' label='Longest Inactivity Period' min={60} max={720} unit=' min'/>
        <Sl k='inferredSleepDuration' label='Inferred Sleep Duration' min={60} max={720} unit=' min'/>
        <div className='pt-2'><p className='text-sm font-semibold text-gray-700 mb-2'>App Usage Breakdown</p><div className='grid grid-cols-2 gap-3'>{[['socialAppMinutes','📱 Social'],['entertainmentMinutes','🎬 Entertainment'],['productivityMinutes','💼 Productivity'],['otherAppMinutes','📦 Other']].map(([k,l])=>(<div key={k}><div className='flex justify-between text-xs mb-1'><span>{l}</span><span className='font-semibold text-purple-600'>{(form as any)[k]} min</span></div><input type='range' min={0} max={480} value={(form as any)[k]} onChange={e=>set(k,+e.target.value)} className='w-full accent-purple-600 h-1.5'/></div>))}</div></div>
        <button onClick={analyze} disabled={loading||!consent} className='w-full py-3 gradient-bg text-white rounded-xl font-semibold hover:opacity-90 disabled:opacity-40 text-sm'>{loading?'⏳ Analyzing...':'📲 Analyze Behavioral Health'}</button>
        {!consent&&<p className='text-xs text-yellow-600 text-center'>Grant consent above to enable analysis</p>}
      </div>
      <div>{result?(<div className='space-y-4 animate-fade'>
        <div className={`glass-card border-2 rounded-2xl p-5 ${RB[result.mobileRiskLevel]}`}><div className='text-center mb-4'><div className='text-5xl mb-1'>{result.mobileRiskLevel==='LOW'?'✅':result.mobileRiskLevel==='MODERATE'?'⚠️':result.mobileRiskLevel==='HIGH'?'🔴':'🚨'}</div><p className={`text-2xl font-bold ${RC[result.mobileRiskLevel]}`}>{result.mobileRiskLevel} RISK</p><p className='text-4xl font-black text-purple-700 mt-1'>{result.behavioralHealthScore}<span className='text-lg'>/100</span></p><p className='text-xs text-gray-500 mt-1'>Behavioral Health Score</p></div>
          <div className='space-y-3'><Bar label='📱 Screen Time Balance' value={result.screenTimeBalanceScore||0}/><Bar label='😴 Sleep Quality' value={result.sleepQualityScore||0}/><Bar label='🔁 Routine Stability' value={result.routineStabilityScore||0}/><Bar label='⚡ Activity Consistency' value={result.activityConsistency||0}/></div></div>
        {result.flags&&Object.entries(result.flags).some(([,v])=>v)&&(<div className='glass-card rounded-2xl p-4'><h4 className='font-semibold text-gray-700 mb-3'>⚠️ Risk Patterns Detected</h4><div className='space-y-2'>
          {result.flags.excessiveScreenTime&&<p className='text-sm text-orange-700 bg-orange-50 px-3 py-2 rounded-xl'>📱 Excessive screen time (&gt;10 h/day)</p>}
          {result.flags.socialWithdrawal&&<p className='text-sm text-blue-700 bg-blue-50 px-3 py-2 rounded-xl'>🧍 Potential social withdrawal (very low mobile activity)</p>}
          {result.flags.reducedSleepDuration&&<p className='text-sm text-red-700 bg-red-50 px-3 py-2 rounded-xl'>😴 Reduced sleep duration (&lt;5 h inferred)</p>}
          {result.flags.highNightActivity&&<p className='text-sm text-purple-700 bg-purple-50 px-3 py-2 rounded-xl'>🌙 High late-night activity (sleep disruption risk)</p>}
        </div></div>)}
        <div className='glass-card rounded-2xl p-4'><h4 className='font-semibold text-gray-700 mb-2'>ℹ️ How is this scored?</h4><p className='text-xs text-gray-500 leading-relaxed'>Behavioral Health Score (0–100) weights four dimensions: <strong>Screen-Time Balance (25%)</strong>, <strong>Sleep Quality (30%)</strong>, <strong>Routine Stability (25%)</strong>, and <strong>Activity Consistency (20%)</strong>. Abnormal patterns increase risk index and integrate with facial, audio, and text in the Fusion Engine.</p></div>
      </div>):(<div className='glass-card rounded-2xl p-8 flex flex-col items-center justify-center text-gray-400 min-h-64'><p className='text-5xl mb-3'>📲</p><p className='text-sm font-medium'>Enter your mobile usage data and click Analyze</p><p className='text-xs mt-2 text-center'>Data is processed privately on your device</p></div>)}</div>
    </div>
    <p className='text-center text-xs text-gray-400 mt-6'>⚠️ MHMS Behavioral Analysis is a research/monitoring tool — not a substitute for professional care.</p>
  </div>);
}
