import { mockDB } from '../../mockDB';
const EMOJI:Record<string,string>={happy:'😊',sad:'😢',angry:'😠',anxious:'😰',fearful:'😨',surprised:'😲',disgusted:'🤢',neutral:'😐',stressed:'😤',calm:'😌'};
const RC:Record<string,string>={LOW:'text-green-600',MEDIUM:'text-yellow-600',HIGH:'text-orange-600',CRITICAL:'text-red-700'};
export function UserDashboard({user}:{user:any}) {
  const emotions=mockDB.emotionAnalysis.filter((e:any)=>e.userId===user.id);
  const fusions=mockDB.fusionScores.filter((f:any)=>f.userId===user.id);
  const lastFusion=fusions[fusions.length-1];
  const eCounts=emotions.reduce((acc:any,e:any)=>{acc[e.emotion]=(acc[e.emotion]||0)+1;return acc;},{});
  const topEmotion=Object.entries(eCounts).sort((a:any,b:any)=>b[1]-a[1])[0];
  return (<div className='p-4 md:p-6 space-y-6 max-w-6xl mx-auto'>
    <div className='gradient-bg rounded-2xl p-6 text-white animate-fade'><div className='flex items-center justify-between flex-wrap gap-3'><div><h1 className='text-2xl font-bold'>Hello, {user.name.split(' ')[0]} 👋</h1><p className='text-white/70 mt-1 text-sm'>{new Date().toLocaleDateString('en-US',{weekday:'long',month:'long',day:'numeric'})}</p></div>{lastFusion&&<div className='text-center'><div className={`inline-block px-4 py-2 rounded-full text-sm font-bold risk-${lastFusion.riskLevel}`}>{lastFusion.riskLevel} Risk</div><p className='text-white/60 text-xs mt-1'>Latest Fusion Score</p></div>}</div></div>
    <div className='grid grid-cols-2 lg:grid-cols-4 gap-3'>
      {[{icon:'🎭',label:'Analyses',value:emotions.length,color:'purple'},{icon:'🧮',label:'Fusion Score',value:lastFusion?((lastFusion.fusedScore||0)*100).toFixed(0)+'%':'—',color:'indigo'},{icon:'😊',label:'Top Emotion',value:topEmotion?EMOJI[topEmotion[0]]||topEmotion[0]:'—',color:'pink'},{icon:'🔥',label:'Sessions',value:fusions.length,color:'orange'}].map(s=>(<div key={s.label} className='glass-card rounded-2xl p-5 card-hover'><div className='flex items-start justify-between'><div><p className='text-gray-500 text-xs font-semibold uppercase tracking-wide'>{s.label}</p><p className={`text-2xl font-bold mt-1 text-${s.color}-600`}>{s.value}</p></div><span className='text-2xl'>{s.icon}</span></div></div>))}
    </div>
    <div className='grid grid-cols-1 lg:grid-cols-2 gap-4'>
      <div className='glass-card rounded-2xl p-5'><h3 className='font-bold text-gray-800 mb-4'>Recent Emotions</h3>{emotions.length>0?(<div className='space-y-3'>{emotions.slice(-5).reverse().map((e:any,i:number)=>(<div key={i} className='flex items-center justify-between p-2 bg-gray-50 rounded-xl'><div className='flex items-center space-x-3'><span className='text-xl'>{EMOJI[e.emotion]||'😐'}</span><div><p className='text-sm font-semibold capitalize'>{e.emotion}</p><p className='text-xs text-gray-400'>{new Date(e.timestamp).toLocaleDateString()}</p></div></div><span className='text-xs text-purple-600 font-semibold'>{((e.confidence||0)*100).toFixed(0)}%</span></div>))}</div>):(<div className='text-center py-8 text-gray-400'><p className='text-4xl mb-2'>📊</p><p className='text-sm'>Start your first analysis</p></div>)}
      </div>
      <div className='glass-card rounded-2xl p-5'><h3 className='font-bold text-gray-800 mb-4'>Quick Actions</h3><div className='grid grid-cols-2 gap-3'>{[{emoji:'🎭',label:'Facial Analysis'},{emoji:'📝',label:'Text Check'},{emoji:'🎙️',label:'Voice Scan'},{emoji:'🧮',label:'Fusion Score'}].map(a=>(<div key={a.label} className='bg-gradient-to-br from-purple-50 to-indigo-50 border border-purple-100 rounded-xl p-4 text-center card-hover cursor-pointer'><p className='text-2xl mb-1'>{a.emoji}</p><p className='text-xs font-semibold text-gray-700'>{a.label}</p></div>))}</div></div>
    </div>
    <p className='text-center text-xs text-gray-400'>⚠️ MHMS is a research/monitoring tool — not a substitute for professional medical advice.</p>
  </div>);
}
