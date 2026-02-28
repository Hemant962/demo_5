import { useState } from 'react';
import { AuthProvider, useAuth } from './context/AuthContext';
import { connectMongoDB } from './mockDB';
import { Login, Register }         from './components/auth/Auth';
import { Sidebar, MobileNav }      from './components/common/Sidebar';
import { UserDashboard }           from './components/dashboard/UserDashboard';
import { AdminDashboard }          from './components/dashboard/AdminDashboard';
import { AdminUsersPage }          from './components/dashboard/AdminUsersPage';
import { EmotionAnalysisPage }     from './components/facial/EmotionAnalysisPage';
import { TextAnalysisPage }        from './components/text/TextAnalysisPage';
import { AudioAnalysisPage }       from './components/audio/AudioAnalysisPage';
import { BehavioralPage }          from './components/behavioral/BehavioralPage';
import { MobileBehavioralPage }    from './components/behavioral/MobileBehavioralPage';
import { ChatbotPage }             from './components/common/ChatbotPage';
import { FusionScorePage }         from './components/dashboard/FusionScorePage';
import { ReportsPage }             from './components/dashboard/ReportsPage';
import { BaselinePage }            from './components/baseline/BaselinePage';
import { AssessmentPage }          from './components/assessment/AssessmentPage';
import { MoodCalendarPage }        from './components/mood/MoodCalendarPage';
import { BurnoutPage }             from './components/burnout/BurnoutPage';
import { GamificationPage }        from './components/gamification/GamificationPage';
import { ForecastPage }            from './components/forecast/ForecastPage';
import { ExplainabilityPage }      from './components/xai/ExplainabilityPage';
import { IsolationPage }           from './components/isolation/IsolationPage';
import { PrivacyPage }             from './components/privacy/PrivacyPage';
connectMongoDB();
function AppInner() {
  const { user, logout } = useAuth();
  const [authView, setAuthView] = useState<'login'|'register'>('login');
  const [activeTab, setActiveTab] = useState('dashboard');
  if (!user) return authView==='login' ? <Login onSwitch={()=>setAuthView('register')}/> : <Register onSwitch={()=>setAuthView('login')}/>;
  const renderContent = () => {
    if (user.role === 'admin') { switch(activeTab) { case 'users': return <AdminUsersPage/>; default: return <AdminDashboard/>; } }
    switch(activeTab) {
      case 'chatbot':      return <ChatbotPage user={user}/>;
      case 'emotion':      return <EmotionAnalysisPage user={user}/>;
      case 'text':         return <TextAnalysisPage user={user}/>;
      case 'audio':        return <AudioAnalysisPage user={user}/>;
      case 'behavioral':   return <BehavioralPage user={user}/>;
      case 'mobile':       return <MobileBehavioralPage user={user}/>;
      case 'fusion':       return <FusionScorePage user={user}/>;
      case 'reports':      return <ReportsPage user={user}/>;
      case 'baseline':     return <BaselinePage user={user}/>;
      case 'assessment':   return <AssessmentPage user={user}/>;
      case 'mood':         return <MoodCalendarPage user={user}/>;
      case 'burnout':      return <BurnoutPage user={user}/>;
      case 'gamification': return <GamificationPage user={user}/>;
      case 'forecast':     return <ForecastPage user={user}/>;
      case 'explain':      return <ExplainabilityPage user={user}/>;
      case 'isolation':    return <IsolationPage user={user}/>;
      case 'privacy':      return <PrivacyPage user={user}/>;
      default:             return <UserDashboard user={user}/>;
    }
  };
  return (<div className='flex h-screen overflow-hidden' style={{background:'#f0f2f7'}}>
    <Sidebar user={user} activeTab={activeTab} setActiveTab={setActiveTab} onLogout={logout}/>
    <MobileNav user={user} activeTab={activeTab} setActiveTab={setActiveTab} onLogout={logout}/>
    <main className='flex-1 h-screen overflow-y-auto'><div className='pt-14 md:pt-0 min-h-full'>{renderContent()}</div></main>
  </div>);
}
export default function App() { return <AuthProvider><AppInner/></AuthProvider>; }
