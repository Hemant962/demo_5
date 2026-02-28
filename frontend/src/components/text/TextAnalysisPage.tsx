import { useState } from 'react';
import { AIEngine } from '../../AIEngine';
import { mockDB, saveDB } from '../../mockDB';
const EMOJI:Record<string,string>={happy:'😊',sad:'😢',angry:'😠',anxious:'😰',neutral:'😐',stressed:'😤'};
const PROMPTS=['I feel overwhelmed today','I had a great day','I am worried about the future','Everything feels pointless','I am grateful for my friends'];
export function TextAnalysisPage({user}:{user:any}) {
  const [text,setText]=useState(''); const [result,setResult]=useState<any>(null); const [loading,setLoading]=useState(false);
  const analyze=()=>{if(!text.trim())return;setLoading(true);setTimeout(()=>{const r=AIEngine.analyzeText(text);mockDB.textAnalysis.push({userId:user.id,...r,text:text.substring(0,200),timestamp:new Date().toISOString()});saveDB();setResult(r);setLoading(false);},600);};
  return (<div className='p-4 md:p-6 max-w-5xl mx-auto'><div className='flex items-center space-x-3 mb-6'><span className='text-3xl'>📝</span><div><h1 className='text-2xl font-bold text-gray-800'>Text Emotion Analysis</h1><p className='text-gray-500 text-sm'>NLP-powered sentiment & cognitive distortion detection</p></div></div>
    <div className='grid grid-cols-1 lg:grid-cols-2 gap-5'>
      <div className='glass-card rounded-2xl p-5'><h3 className='font-semibold mb-3 text-gray-700'>Share Your Thoughts</h3>
        <textarea rows={6} value={text} onChange={e=>setText(e.target.value)} placeholder='Write anything — how you feel, what happened today, your worries...' className='w-full border-2 border-gray-200 rounded-xl p-4 focus:border-purple-500 outline-none resize-none text-sm text-gray-700 bg-gray-50 focus:bg-white transition'/>
        <div className='mt-3'><p className='text-xs text-gray-400 mb-2'>Quick prompts:</p><div className='flex flex-wrap gap-2'>{PROMPTS.map(p=><button key={p} onClick={()=>setText(p)} className='px-3 py-1 text-xs bg-purple-50 text-purple-700 rounded-full hover:bg-purple-100 transition'>{p.substring(0,30)}...</button>)}</div></div>
        <button onClick={analyze} disabled={!text.trim()||loading} className='mt-4 w-full py-3 gradient-bg text-white rounded-xl font-semibold hover:opacity-90 transition disabled:opacity-50 text-sm'>{loading?'⏳ Analyzing...':'🔍 Analyze Text'}</button>
      </div>
      <div className='glass-card rounded-2xl p-5'><h3 className='font-semibold mb-3 text-gray-700'>Analysis Results</h3>
        {result?(<div className='space-y-4 animate-fade'>
          <div className='text-center py-3 bg-purple-50 rounded-xl'><div className='text-5xl mb-1'>{EMOJI[result.emotion]||'😐'}</div><p className='font-bold text-lg capitalize text-gray-800'>{result.emotion}</p><p className='text-purple-600 text-sm'>{(result.confidence*100).toFixed(1)}% confidence</p></div>
          <div><div className='flex justify-between text-xs mb-1'><span className='text-gray-600'>Sentiment</span><span className={result.sentiment>0?'text-green-600':result.sentiment<0?'text-red-600':'text-gray-500'}>{result.sentiment>0?'Positive':result.sentiment<0?'Negative':'Neutral'}</span></div><div className='h-3 bg-gray-200 rounded-full overflow-hidden'><div className='h-3 rounded-full bg-gradient-to-r from-red-400 via-yellow-400 to-green-400 progress-bar' style={{width:`${((result.sentiment+1)/2)*100}%`}}/></div></div>
          {result.distortions.length>0&&<div className='p-3 bg-yellow-50 border border-yellow-200 rounded-xl'><p className='text-yellow-800 font-semibold text-xs mb-2'>⚠️ Cognitive Distortions Detected</p><div className='flex flex-wrap gap-1'>{result.distortions.map((d:string)=><span key={d} className='px-2 py-0.5 bg-yellow-100 text-yellow-700 text-xs rounded-full'>{d}</span>)}</div></div>}
          {result.riskIndicators?.suicidalIdeation&&<div className='p-3 bg-red-50 border border-red-200 rounded-xl'><p className='text-red-800 font-semibold text-xs'>🚨 Crisis support: iCall 9152987821 | 988 (USA)</p></div>}
        </div>):(<div className='text-center py-12 text-gray-400'><p className='text-5xl mb-3'>💭</p><p className='text-sm'>Enter text and click Analyze</p></div>)}
      </div>
    </div>
  </div>);
}
