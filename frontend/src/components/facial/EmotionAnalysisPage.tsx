import { useFaceDetection } from '../../hooks/useFaceDetection';
import { mockDB, saveDB } from '../../mockDB';
import { useState } from 'react';
const EMOJI:Record<string,string>={happy:'😊',sad:'😢',angry:'😠',anxious:'😰',fearful:'😨',surprised:'😲',disgusted:'🤢',neutral:'😐'};
export function EmotionAnalysisPage({user}:{user:any}) {
  const {isLoading,error,isCameraActive,faceDetected,liveEmotion,videoRef,startCamera,stopCamera}=useFaceDetection();
  const [captured,setCaptured]=useState<any>(null);
  const history=mockDB.emotionAnalysis.filter((e:any)=>e.userId===user.id).slice(-5).reverse();
  const capture=()=>{if(!liveEmotion)return;const r={userId:user.id,userName:user.name,type:'facial',emotion:liveEmotion.emotion,confidence:liveEmotion.confidence,emotionScores:liveEmotion.expressions,timestamp:new Date().toISOString()};mockDB.emotionAnalysis.push(r);saveDB();setCaptured(r);stopCamera();};
  return (<div className='p-4 md:p-6 max-w-5xl mx-auto'><div className='flex items-center space-x-3 mb-6'><span className='text-3xl'>🎭</span><div><h1 className='text-2xl font-bold text-gray-800'>Facial Emotion Detection</h1><p className='text-gray-500 text-sm'>Real-time AI analysis of facial expressions</p></div></div>
    <div className='grid grid-cols-1 lg:grid-cols-2 gap-5'>
      <div className='glass-card rounded-2xl p-5'><h3 className='font-semibold mb-3 text-gray-700'>Live Camera</h3>
        <div className='relative aspect-video bg-gray-900 rounded-xl overflow-hidden mb-4'>
          <video ref={videoRef} autoPlay playsInline muted className='w-full h-full object-cover mirror'/>
          {!isCameraActive&&<div className='absolute inset-0 flex items-center justify-center text-gray-400'><div className='text-center'><div className='text-5xl mb-2 animate-float'>📷</div><p className='text-sm'>Camera not active</p></div></div>}
          {faceDetected&&<div className='absolute top-3 left-3 bg-green-500/80 text-white text-xs px-3 py-1 rounded-full face-glow'>✓ Face Detected</div>}
          {isCameraActive&&liveEmotion&&<div className='absolute bottom-3 left-3 right-3 bg-black/50 backdrop-blur-sm rounded-xl p-2 text-white text-center'><span className='text-2xl'>{EMOJI[liveEmotion.emotion]||'😐'}</span><span className='ml-2 text-sm font-bold capitalize'>{liveEmotion.emotion}</span><span className='ml-2 text-xs opacity-70'>{(liveEmotion.confidence*100).toFixed(0)}%</span></div>}
        </div>
        {error&&<div className='mb-3 p-3 bg-red-50 text-red-600 text-sm rounded-xl'>{error}</div>}
        {isLoading&&<div className='mb-3 p-3 bg-blue-50 text-blue-600 text-sm rounded-xl'>⏳ Loading AI models...</div>}
        <div className='flex space-x-3'><button onClick={isCameraActive?stopCamera:startCamera} className={`flex-1 py-2.5 rounded-xl font-semibold text-white text-sm transition ${isCameraActive?'bg-red-500 hover:bg-red-600':'gradient-bg hover:opacity-90'}`}>{isCameraActive?'⏹ Stop':'▶ Start Camera'}</button>{isCameraActive&&liveEmotion&&<button onClick={capture} className='flex-1 py-2.5 bg-green-500 hover:bg-green-600 text-white rounded-xl font-semibold text-sm'>📸 Capture</button>}</div>
      </div>
      <div className='glass-card rounded-2xl p-5'><h3 className='font-semibold mb-3 text-gray-700'>Results</h3>
        {(liveEmotion&&isCameraActive)||captured?(
          <div className='animate-fade space-y-3'><div className='text-center py-4 bg-purple-50 rounded-xl'><div className='text-5xl mb-1'>{EMOJI[(liveEmotion||captured)?.emotion]||'😐'}</div><p className='font-bold text-lg capitalize'>{(liveEmotion||captured)?.emotion}</p><p className='text-purple-600 text-sm'>{((liveEmotion||captured)?.confidence*100).toFixed(1)}% confidence</p></div>
          {history.length>0&&<div><h4 className='text-sm font-semibold text-gray-700 mb-2'>Recent History</h4><div className='space-y-1'>{history.map((h:any,i:number)=><div key={i} className='flex items-center justify-between text-sm p-1.5 bg-gray-50 rounded-lg'><span className='capitalize'>{EMOJI[h.emotion]} {h.emotion}</span><span className='text-xs text-gray-400'>{new Date(h.timestamp).toLocaleDateString()}</span></div>)}</div></div>}
          </div>
        ):(<div className='text-center py-12 text-gray-400'><p className='text-5xl mb-3'>🎭</p><p className='text-sm'>Start camera to begin analysis</p></div>)}
      </div>
    </div>
  </div>);
}
