import { useState } from 'react';
const USER_MENU=[
  {id:'dashboard',icon:'📊',label:'Dashboard',section:'main'},{id:'chatbot',icon:'💬',label:'AI Chatbot',section:'main'},
  {id:'emotion',icon:'🎭',label:'Facial Emotion',section:'analysis'},{id:'text',icon:'📝',label:'Text Analysis',section:'analysis'},
  {id:'audio',icon:'🎙️',label:'Audio Analysis',section:'analysis'},{id:'behavioral',icon:'📱',label:'Behavioral',section:'analysis'},
  {id:'mobile',icon:'📲',label:'Mobile Health',section:'analysis'},{id:'fusion',icon:'🧮',label:'Fusion Score',section:'analysis'},
  {id:'baseline',icon:'🎯',label:'My Baseline',section:'insights'},{id:'assessment',icon:'📋',label:'Assessments',section:'insights'},
  {id:'mood',icon:'📅',label:'Mood Calendar',section:'insights'},{id:'forecast',icon:'🔮',label:'7-Day Forecast',section:'insights'},
  {id:'explain',icon:'🔍',label:'Explain My Risk',section:'insights'},{id:'burnout',icon:'🔥',label:'Burnout Check',section:'wellness'},
  {id:'isolation',icon:'🧍',label:'Social Check',section:'wellness'},{id:'gamification',icon:'🎮',label:'Wellness Journey',section:'wellness'},
  {id:'reports',icon:'📈',label:'My Reports',section:'tools'},{id:'privacy',icon:'🔐',label:'Privacy',section:'tools'},
];
const ADMIN_MENU=[{id:'dashboard',icon:'📊',label:'Dashboard',section:'main'},{id:'users',icon:'👥',label:'User Management',section:'main'}];
const SECTIONS:Record<string,string>={main:'',analysis:'Analysis',insights:'Insights',wellness:'Wellness',tools:'Tools'};
interface Props{user:any;activeTab:string;setActiveTab:(t:string)=>void;onLogout:()=>void}
export function Sidebar({user,activeTab,setActiveTab,onLogout}:Props) {
  const menu=user.role==='admin'?ADMIN_MENU:USER_MENU;
  const sections=[...new Set(menu.map(m=>m.section))];
  return (
    <div className='w-64 gradient-bg min-h-screen flex flex-col flex-shrink-0 desktop-sidebar overflow-y-auto'>
      <div className='flex items-center space-x-3 p-5 pb-4'><div className='w-10 h-10 bg-white/20 rounded-xl flex items-center justify-center text-xl'>🧠</div><div><h2 className='text-white font-bold text-sm'>MHMS</h2><p className='text-white/60 text-xs'>{user.role==='admin'?'Admin Panel':'User Portal'}</p></div></div>
      <nav className='flex-1 px-3 pb-4 space-y-1'>
        {sections.map(section=>{
          const items=menu.filter(m=>m.section===section); const label=SECTIONS[section];
          return (<div key={section} className='mb-2'>{label&&<p className='text-white/40 text-xs font-bold uppercase tracking-widest px-3 py-2'>{label}</p>}
            {items.map(item=><button key={item.id} onClick={()=>setActiveTab(item.id)} className={`sidebar-link w-full flex items-center space-x-3 px-3 py-2.5 rounded-xl text-white transition text-sm ${activeTab===item.id?'active':''}`}><span className='text-base'>{item.icon}</span><span className='font-medium'>{item.label}</span></button>)}
          </div>);
        })}
      </nav>
      <div className='p-3 m-3 bg-white/10 rounded-2xl'><div className='flex items-center space-x-3 mb-3'><div className='w-9 h-9 bg-white/20 rounded-full flex items-center justify-center text-white font-bold text-sm flex-shrink-0'>{user.name.charAt(0).toUpperCase()}</div><div className='min-w-0'><p className='text-white text-sm font-semibold truncate'>{user.name}</p><p className='text-white/60 text-xs capitalize'>{user.role}</p></div></div><button onClick={onLogout} className='w-full py-2 bg-white/20 hover:bg-white/30 text-white text-xs rounded-xl transition font-medium'>🚪 Sign Out</button></div>
    </div>
  );
}
export function MobileNav({user,activeTab,setActiveTab,onLogout}:Props) {
  const [open,setOpen]=useState(false);
  const menu=user.role==='admin'?ADMIN_MENU:USER_MENU.slice(0,8);
  return (<>
    <div className='mobile-nav fixed top-0 left-0 right-0 z-50 gradient-bg px-4 py-3 items-center justify-between shadow-lg'>
      <div className='flex items-center space-x-2'><span className='text-xl'>🧠</span><span className='text-white font-bold text-sm'>MHMS</span></div>
      <button onClick={()=>setOpen(!open)} className='text-white text-xl w-8 h-8 flex items-center justify-center'>{open?'✕':'☰'}</button>
    </div>
    {open&&<div className='mobile-nav fixed inset-0 z-40 gradient-bg pt-14 overflow-y-auto'><nav className='p-4 space-y-1'>
      {menu.map(item=><button key={item.id} onClick={()=>{setActiveTab(item.id);setOpen(false);}} className={`sidebar-link w-full flex items-center space-x-3 px-4 py-3 rounded-xl text-white text-sm ${activeTab===item.id?'active':''}`}><span>{item.icon}</span><span className='font-medium'>{item.label}</span></button>)}
      <button onClick={onLogout} className='w-full py-3 bg-white/20 text-white text-sm rounded-xl mt-4'>🚪 Sign Out</button>
    </nav></div>}
  </>);
}
