import { useState, useRef } from 'react';
import { AIEngine } from '../../AIEngine';
import { mockDB, saveDB } from '../../mockDB';
const EMOJI:Record<string,string>={calm:'😌',anxious:'😰',stressed:'😤',angry:'😠',neutral:'😐',happy:'😊'};
export function AudioAnalysisPage({user}:{user:any}) {
  const [recording,setRecording]=useState(false); const [result,setResult]=useState<any>(null); const [seconds,setSeconds]=useState(0); const [processing,setProcessing]=useState(false);
  const timerRef=useRef<any>(null); const startRef=useRef<number>(0);
  const start=async()=>{try{await navigator.mediaDevices.getUserMedia({audio:true});startRef.current=Date.now();setSeconds(0);setRecording(true);setResult(null);timerRef.current=setInterval(()=>setSeconds(s=>{if(s>=30){stop();return s;}return s+1;}),1000);}catch{alert('Microphone permission required');}};
  const stop=()=>{clearInterval(timerRef.current);setRecording(false);setProcessing(true);const dur=(Date.now()-startRef.current)/1000;setTimeout(()=>{const r=AIEngine.analyzeAudio(dur);mockDB.audioAnalysis.push({userId:user.id,...r,timestamp:new Date().toISOString()});saveDB();setResult(r);setProcessing(false);},1200);};
  return (<div className='p-4 md:p-6 max-w-5xl mx-auto'><div className='flex items-center space-x-3 mb-6'><span className='text-3xl'>🎙️</span><div><h1 className='text-2xl font-bold text-gray-800'>Audio Emotion Analysis</h1><p className='text-gray-500 text-sm'>Voice stress, pitch & psychomotor analysis</p></div></div>
    <div className='grid grid-cols-1 lg:grid-cols-2 gap-5'>
      <div className='glass-card rounded-2xl p-5 text-center'>
        <div className={`w-32 h-32 rounded-full mx-auto mb-6 flex items-center justify-center text-5xl transition-all duration-300 ${recording?'gradient-bg text-white shadow-lg shadow-purple-300':'bg-gray-100'}`}>{recording?'🔴':'🎙️'}</div>
        <p className='text-3xl font-mono font-bold text-gray-700 mb-2'>{String(Math.floor(seconds/60)).padStart(2,'0')}:{String(seconds%60).padStart(2,'0')}</p>
        <p className='text-gray-400 text-sm mb-6'>{recording?'Recording...':'Ready to record (max 30s)'}</p>
        <button onClick={recording?stop:start} disabled={processing} className={`px-8 py-3 rounded-xl font-semibold text-white text-sm transition ${recording?'bg-red-500 hover:bg-red-600':'gradient-bg hover:opacity-90'} disabled:opacity-50`}>{processing?'⏳ Processing...':(recording?'⏹ Stop Recording':'🎙️ Start Recording')}</button>
        <p className='mt-4 text-xs text-gray-400'>Speak naturally for 10–30 seconds for best results</p>
      </div>
      <div className='glass-card rounded-2xl p-5'><h3 className='font-semibold mb-3 text-gray-700'>Results</h3>
        {result?(<div className='space-y-4 animate-fade'>
          <div className='text-center py-4 bg-purple-50 rounded-xl'><div className='text-5xl mb-1'>{EMOJI[result.emotion]||'😐'}</div><p className='font-bold text-lg capitalize'>{result.emotion}</p><p className='text-purple-600 text-sm'>{(result.confidence*100).toFixed(1)}% confidence</p></div>
          {[['⚡ Energy',result.features?.energy],['😰 Stress',result.stress],['🔊 Arousal',result.arousal]].map(([l,v]:any)=>(<div key={l}><div className='flex justify-between text-xs mb-1'><span className='text-gray-600'>{l}</span><span className='font-semibold'>{((v||0)*100).toFixed(0)}%</span></div><div className='h-2.5 bg-gray-100 rounded-full'><div className='h-2.5 rounded-full gradient-bg progress-bar' style={{width:`${(v||0)*100}%`}}/></div></div>))}
          {result.features?.lowEnergyFlag&&<div className='p-3 bg-orange-50 border border-orange-200 rounded-xl'><p className='text-orange-700 text-xs font-semibold'>⚠️ Low speech energy detected — possible depression indicator</p></div>}
          <div className='grid grid-cols-2 gap-2 text-xs'><div className='bg-gray-50 p-2 rounded-lg'><p className='text-gray-400'>Speaking Rate</p><p className='font-bold'>{result.features?.speakingRate?.toFixed(1)} w/s</p></div><div className='bg-gray-50 p-2 rounded-lg'><p className='text-gray-400'>Duration</p><p className='font-bold'>{result.duration?.toFixed(1)}s</p></div></div>
        </div>):(<div className='text-center py-12 text-gray-400'><p className='text-5xl mb-3'>🎙️</p><p className='text-sm'>Record your voice to begin analysis</p></div>)}
      </div>
    </div>
  </div>);
}
