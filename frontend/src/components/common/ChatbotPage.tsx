import { useState, useRef, useEffect } from 'react';
import { AIEngine } from '../../AIEngine';
import { mockDB, saveDB } from '../../mockDB';
const EMOJI:Record<string,string>={happy:'😊',sad:'😢',angry:'😠',anxious:'😰',neutral:'😐',stressed:'😤'};
export function ChatbotPage({user}:{user:any}) {
  const [messages,setMessages]=useState<any[]>([{role:'assistant',text:"Hi there 👋 I am your MHMS wellness companion. How are you feeling today?",ts:new Date()}]);
  const [input,setInput]=useState(''); const [loading,setLoading]=useState(false); const bottomRef=useRef<any>(null);
  useEffect(()=>{bottomRef.current?.scrollIntoView({behavior:'smooth'});},[messages]);
  const send=()=>{
    if(!input.trim()||loading) return;
    const analysis=AIEngine.analyzeText(input);
    const userMsg={role:'user',text:input,emotion:analysis.emotion,ts:new Date()};
    setMessages(m=>[...m,userMsg]); setInput(''); setLoading(true);
    mockDB.chatHistory.push({userId:user.id,...userMsg}); saveDB();
    setTimeout(()=>{
      const reply=AIEngine.chatbotResponse(input);
      setMessages(m=>[...m,{role:'assistant',text:reply,ts:new Date()}]); setLoading(false);
    },800+Math.random()*400);
  };
  return (<div className='flex flex-col h-full max-h-screen p-4 md:p-6 max-w-3xl mx-auto'>
    <div className='flex items-center space-x-3 mb-4'><span className='text-3xl'>💬</span><div><h1 className='text-xl font-bold text-gray-800'>AI Wellness Companion</h1><p className='text-gray-500 text-xs'>Empathetic support powered by emotion AI</p></div></div>
    <div className='flex-1 overflow-y-auto glass-card rounded-2xl p-4 space-y-3 mb-4'>
      {messages.map((m,i)=>(<div key={i} className={`flex ${m.role==='user'?'justify-end':'justify-start'} chat-bubble`}><div className={`max-w-xs md:max-w-md px-4 py-3 rounded-2xl text-sm ${m.role==='user'?'gradient-bg text-white rounded-br-none':'bg-gray-100 text-gray-800 rounded-bl-none'}`}>{m.text}{m.emotion&&m.role==='user'&&<p className='text-xs opacity-60 mt-1'>{EMOJI[m.emotion]} {m.emotion}</p>}</div></div>))}
      {loading&&<div className='flex justify-start'><div className='bg-gray-100 px-4 py-3 rounded-2xl rounded-bl-none'><div className='typing-indicator flex space-x-1'><span/><span/><span/></div></div></div>}
      <div ref={bottomRef}/>
    </div>
    <div className='glass-card rounded-2xl p-3'><div className='flex space-x-2'>
      <input value={input} onChange={e=>setInput(e.target.value)} onKeyDown={e=>e.key==='Enter'&&!e.shiftKey&&send()} placeholder="Share how you are feeling..." className='flex-1 px-4 py-2.5 border-2 border-gray-200 rounded-xl focus:border-purple-500 outline-none text-sm bg-gray-50 focus:bg-white transition'/>
      <button onClick={send} disabled={!input.trim()||loading} className='px-5 py-2.5 gradient-bg text-white rounded-xl font-semibold hover:opacity-90 disabled:opacity-50 text-sm'>Send</button>
    </div><p className='text-xs text-gray-400 mt-2 text-center'>⚠️ Not a substitute for professional mental health care</p></div>
  </div>);
}
