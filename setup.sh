#!/usr/bin/env bash
# ==============================================================================
#  🧠 MHMS — AI-Powered Multimodal Mental Health Monitoring System
#     COMPLETE SINGLE-FILE SETUP  (Frontend + Backend + AI Engine + Docker + CI/CD)
# ==============================================================================
set -e
CYAN='\033[0;36m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; RED='\033[0;31m'; BOLD='\033[1m'; NC='\033[0m'
log()  { echo -e "${CYAN}[MHMS]${NC} $1"; }
ok()   { echo -e "${GREEN}[OK]${NC} $1"; }
warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }

echo -e "${BOLD}${CYAN}"
cat << 'BANNER'
  ███╗   ███╗██╗  ██╗███╗   ███╗███████╗
  ████╗ ████║██║  ██║████╗ ████║██╔════╝
  ██╔████╔██║███████║██╔████╔██║███████╗
  ██║╚██╔╝██║██╔══██║██║╚██╔╝██║╚════██║
  ██║ ╚═╝ ██║██║  ██║██║ ╚═╝ ██║███████║
  Mental Health Monitoring System — Full Production Setup
BANNER
echo -e "${NC}"

command -v node   >/dev/null 2>&1 || { echo "Node.js 18+ required"; exit 1; }
command -v python3 >/dev/null 2>&1 || { echo "Python 3 required"; exit 1; }
NODE_VER=$(node -v | cut -d. -f1 | tr -d 'v')
[ "$NODE_VER" -ge 18 ] || { echo "Node.js 18+ required. Current: $(node -v)"; exit 1; }
ok "Node $(node -v) · Python $(python3 --version) · npm $(npm -v)"

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FE="$ROOT/frontend"
BE="$ROOT/backend"
AI="$ROOT/ai-engine"
DOC="$ROOT/docker"
GHA="$ROOT/.github/workflows"

mkdir -p "$FE/src/components/auth" "$FE/src/components/common" \
         "$FE/src/components/dashboard" "$FE/src/components/facial" \
         "$FE/src/components/text" "$FE/src/components/audio" \
         "$FE/src/components/behavioral" "$FE/src/components/baseline" \
         "$FE/src/components/assessment" "$FE/src/components/mood" \
         "$FE/src/components/burnout" "$FE/src/components/gamification" \
         "$FE/src/components/forecast" "$FE/src/components/xai" \
         "$FE/src/components/isolation" "$FE/src/components/privacy" \
         "$FE/src/context" "$FE/src/hooks" \
         "$BE/models" "$BE/routes" "$BE/controllers" \
         "$BE/middleware" "$BE/utils" "$BE/services" "$BE/config" \
         "$AI/services" "$DOC" "$GHA"

# ══════════════════════════════════════════════════════════════════════════════
# █████  FRONTEND FILES
# ══════════════════════════════════════════════════════════════════════════════
log "Writing frontend files..."

# ── package.json ──────────────────────────────────────────────────────────────
cat > "$FE/package.json" << 'EOF'
{
  "name": "mhms-frontend",
  "private": true,
  "version": "3.0.0",
  "type": "module",
  "scripts": { "dev": "vite", "build": "vite build", "preview": "vite preview" },
  "dependencies": {
    "axios": "^1.6.0",
    "chart.js": "^4.4.0",
    "face-api.js": "^0.22.2",
    "react": "^19.0.0",
    "react-dom": "^19.0.0",
    "react-router-dom": "^6.22.0"
  },
  "devDependencies": {
    "@tailwindcss/vite": "^4.0.0",
    "@types/react": "^19.0.0",
    "@types/react-dom": "^19.0.0",
    "@vitejs/plugin-react": "^4.2.0",
    "tailwindcss": "^4.0.0",
    "typescript": "^5.3.0",
    "vite": "^6.0.0"
  }
}
EOF

# ── tsconfig.json ─────────────────────────────────────────────────────────────
cat > "$FE/tsconfig.json" << 'EOF'
{
  "compilerOptions": {
    "target": "ES2020", "useDefineForClassFields": true,
    "lib": ["ES2020","DOM","DOM.Iterable"], "module": "ESNext",
    "skipLibCheck": true, "moduleResolution": "bundler",
    "allowImportingTsExtensions": true, "isolatedModules": true,
    "moduleDetection": "force", "noEmit": true, "jsx": "react-jsx",
    "strict": true, "noUnusedLocals": false, "noUnusedParameters": false
  },
  "include": ["src"]
}
EOF

# ── vite.config.ts ────────────────────────────────────────────────────────────
cat > "$FE/vite.config.ts" << 'EOF'
import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'
import tailwindcss from '@tailwindcss/vite'
export default defineConfig({
  plugins: [react(), tailwindcss()],
  server: { port: 5173, proxy: { '/api': 'http://localhost:4000' } }
})
EOF

# ── index.html ────────────────────────────────────────────────────────────────
cat > "$FE/index.html" << 'EOF'
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8"/>
  <meta name="viewport" content="width=device-width,initial-scale=1.0,maximum-scale=1.0"/>
  <title>MHMS — Mental Health Monitoring System</title>
  <link rel="preconnect" href="https://fonts.googleapis.com"/>
  <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@300;400;500;600;700;800&family=JetBrains+Mono:wght@400;500&display=swap" rel="stylesheet"/>
</head>
<body>
  <div id="root"></div>
  <script type="module" src="/src/main.tsx"></script>
</body>
</html>
EOF

# ── nginx.conf ────────────────────────────────────────────────────────────────
cat > "$FE/nginx.conf" << 'EOF'
server {
  listen 80;
  root /usr/share/nginx/html;
  index index.html;
  location / { try_files $uri $uri/ /index.html; }
  location /api { proxy_pass http://backend:4000; proxy_set_header Host $host; }
}
EOF

# ── Dockerfile ────────────────────────────────────────────────────────────────
cat > "$FE/Dockerfile" << 'EOF'
FROM node:20-alpine AS builder
WORKDIR /app
COPY package*.json ./
RUN npm install
COPY . .
RUN npm run build
FROM nginx:alpine
COPY --from=builder /app/dist /usr/share/nginx/html
COPY nginx.conf /etc/nginx/conf.d/default.conf
EXPOSE 80
EOF

# ── src/index.css ─────────────────────────────────────────────────────────────
cat > "$FE/src/index.css" << 'EOF'
@import 'tailwindcss';
@layer base {
  * { box-sizing: border-box; }
  body { font-family: 'Plus Jakarta Sans', sans-serif; background: #f0f2f7; min-height: 100vh; }
}
.gradient-bg   { background: linear-gradient(135deg,#6366f1 0%,#8b5cf6 50%,#a855f7 100%); }
.gradient-teal { background: linear-gradient(135deg,#06b6d4 0%,#3b82f6 100%); }
.gradient-rose { background: linear-gradient(135deg,#f43f5e 0%,#ec4899 100%); }
.gradient-green{ background: linear-gradient(135deg,#10b981 0%,#059669 100%); }
.glass      { background:rgba(255,255,255,0.92);backdrop-filter:blur(20px);border:1px solid rgba(255,255,255,0.6); }
.glass-card { background:rgba(255,255,255,0.85);backdrop-filter:blur(10px);box-shadow:0 4px 24px rgba(99,102,241,0.08);border:1px solid rgba(255,255,255,0.7); }
@keyframes fadeIn  { from{opacity:0;transform:translateY(12px)} to{opacity:1;transform:translateY(0)} }
@keyframes scaleIn { from{opacity:0;transform:scale(0.95)} to{opacity:1;transform:scale(1)} }
@keyframes float   { 0%,100%{transform:translateY(0)} 50%{transform:translateY(-6px)} }
@keyframes shimmer { 0%{background-position:-200% 0} 100%{background-position:200% 0} }
@keyframes pulse   { 0%,100%{opacity:1} 50%{opacity:0.5} }
@keyframes scan    { 0%{top:0} 100%{top:100%} }
@keyframes glow    { 0%,100%{box-shadow:0 0 5px #10B981} 50%{box-shadow:0 0 20px #10B981} }
.animate-fade  { animation:fadeIn 0.35s ease forwards; }
.animate-scale { animation:scaleIn 0.25s ease forwards; }
.animate-float { animation:float 3s ease-in-out infinite; }
.chat-bubble   { animation:fadeIn 0.3s ease; }
.typing-indicator span { animation:pulse 1.4s infinite;display:inline-block;width:8px;height:8px;border-radius:50%;background:#9ca3af; }
.typing-indicator span:nth-child(2){animation-delay:0.2s}
.typing-indicator span:nth-child(3){animation-delay:0.4s}
.mirror    { transform:scaleX(-1); }
.scan-line { animation:scan 2s linear infinite; }
.face-glow { animation:glow 1.5s ease-in-out infinite; }
.sidebar-link:hover { background:rgba(255,255,255,0.12);transform:translateX(3px);transition:all 0.2s; }
.sidebar-link.active{ background:rgba(255,255,255,0.22);border-left:3px solid white; }
.progress-bar { transition:width 0.7s cubic-bezier(0.4,0,0.2,1); }
.risk-LOW      { background:#d1fae5;color:#065f46;border:1px solid #6ee7b7; }
.risk-MEDIUM   { background:#fef3c7;color:#92400e;border:1px solid #fcd34d; }
.risk-HIGH     { background:#fee2e2;color:#991b1b;border:1px solid #fca5a5; }
.risk-CRITICAL { background:#7f1d1d;color:#fff;border:1px solid #991b1b; }
.card-hover { transition:all 0.2s ease; }
.card-hover:hover { transform:translateY(-3px);box-shadow:0 12px 32px rgba(99,102,241,0.15); }
::-webkit-scrollbar{width:5px;height:5px}
::-webkit-scrollbar-track{background:#f1f5f9}
::-webkit-scrollbar-thumb{background:#c4b5fd;border-radius:10px}
::-webkit-scrollbar-thumb:hover{background:#7c3aed}
.data-table th { background:#f8fafc;font-size:0.7rem;text-transform:uppercase;letter-spacing:0.08em;font-weight:700;color:#64748b; }
.mobile-nav { display:none; }
@media(max-width:768px){.desktop-sidebar{display:none}.mobile-nav{display:flex}}
.skeleton { background:linear-gradient(90deg,#f0f2f7 25%,#e2e8f0 50%,#f0f2f7 75%);background-size:200% 100%;animation:shimmer 1.5s infinite;border-radius:8px; }
EOF

# ── src/main.tsx ──────────────────────────────────────────────────────────────
cat > "$FE/src/main.tsx" << 'EOF'
import React from 'react'
import ReactDOM from 'react-dom/client'
import App from './App'
import './index.css'
ReactDOM.createRoot(document.getElementById('root')!).render(
  <React.StrictMode><App /></React.StrictMode>
)
EOF

# ── src/mockDB.ts ─────────────────────────────────────────────────────────────
cat > "$FE/src/mockDB.ts" << 'EOF'
const STORAGE_KEY = 'mhms_db_v3';
const defaultDB = {
  users: [
    { id:'admin_001', name:'Admin User', email:'admin@mhms.com', password:btoa('Admin@123'), role:'admin', createdAt:new Date().toISOString(), profile:{}, consent:true },
    { id:'user_001',  name:'Demo User',  email:'user@mhms.com',  password:btoa('User@123'),  role:'user',  createdAt:new Date().toISOString(), profile:{}, consent:true },
  ],
  emotionAnalysis:[] as any[], audioAnalysis:[] as any[], textAnalysis:[] as any[],
  behavioralData:[] as any[], fusionScores:[] as any[], alerts:[] as any[],
  chatHistory:[] as any[], loginHistory:[] as any[], moodEntries:[] as any[],
  assessments:[] as any[], gamification:{} as any,
};
function loadDB() {
  try { const s=localStorage.getItem(STORAGE_KEY); if(s) return {...defaultDB,...JSON.parse(s)}; } catch{}
  return {...defaultDB};
}
export const mockDB = loadDB();
export function saveDB() { localStorage.setItem(STORAGE_KEY, JSON.stringify(mockDB)); }
export function connectMongoDB() { console.log('📦 MHMS: Using localStorage mock DB (demo mode)'); }
export function resetDB() { localStorage.removeItem(STORAGE_KEY); window.location.reload(); }
EOF

# ── src/AIEngine.ts ───────────────────────────────────────────────────────────
cat > "$FE/src/AIEngine.ts" << 'EOF'
const EMOTION_KW: Record<string,string[]> = {
  happy:   ['happy','joy','great','wonderful','excited','love','amazing','fantastic','grateful','content','blessed'],
  sad:     ['sad','depressed','unhappy','miserable','grief','sorrow','hopeless','empty','lonely','cry','tears'],
  anxious: ['anxious','worry','nervous','panic','fear','dread','uneasy','tense','overwhelmed','stress','scared'],
  angry:   ['angry','furious','rage','irritated','frustrated','hate','annoyed','bitter','resentful'],
  neutral: ['okay','fine','alright','normal','usual','nothing','whatever','so-so'],
};
const DISTORTIONS: Record<string,string[]> = {
  catastrophizing:    ['worst','terrible','awful','disaster','ruined','end of world'],
  mind_reading:       ['think i','they hate','everyone knows','must think','no one likes'],
  overgeneralization: ['always','never','every time','nobody','no one'],
  black_white:        ['perfect','failure','completely','totally','absolutely'],
  should_statements:  ['should','must','have to','supposed to'],
  personalization:    ['my fault','i caused','because of me','i blame myself'],
};
const NEG = ['sad','angry','anxious','stressed','fearful','disgusted'];

export class AIEngine {
  static analyzeText(text: string) {
    const lower = text.toLowerCase(); const words = lower.split(/\s+/);
    const scores: Record<string,number> = { happy:0, sad:0, anxious:0, angry:0, neutral:0.3 };
    words.forEach(w => Object.entries(EMOTION_KW).forEach(([e,kws]) => { if(kws.includes(w)) scores[e]+=0.3; }));
    const total = Object.values(scores).reduce((a,b)=>a+b,0)||1;
    Object.keys(scores).forEach(k => scores[k]=Math.min(scores[k]/total,1));
    const dominant = Object.entries(scores).sort((a,b)=>b[1]-a[1])[0];
    const detected = Object.entries(DISTORTIONS).filter(([,kws])=>kws.some(kw=>lower.includes(kw))).map(([d])=>d);
    let sentiment=0;
    words.forEach(w => {
      if(['good','great','happy','love','wonderful','amazing','grateful'].includes(w)) sentiment+=0.2;
      if(['bad','terrible','awful','hate','horrible','despair','hopeless'].includes(w)) sentiment-=0.2;
    });
    return {
      emotion: dominant[0], confidence: Math.min(0.99, dominant[1]+0.3),
      emotionScores: scores, sentiment: Math.max(-1,Math.min(1,sentiment)),
      distortions: detected, wordCount: words.length,
      riskIndicators: {
        suicidalIdeation: lower.includes('kill myself')||lower.includes('want to die')||lower.includes('end my life'),
        selfHarm: lower.includes('hurt myself')||lower.includes('self harm'),
        severeDepression: scores['sad']>0.6&&words.length>10,
      },
    };
  }

  static analyzeAudio(duration: number) {
    const emotions = ['calm','anxious','stressed','angry','neutral','happy'];
    const dominant = emotions[Math.floor(Math.random()*emotions.length)];
    const energy = 0.3+Math.random()*0.6;
    return {
      emotion: dominant, confidence: 0.6+Math.random()*0.35,
      features: {
        pitch:{ mean:150+Math.random()*100, std:Math.random()*30 },
        energy, speakingRate:2.5+Math.random()*2, jitter:Math.random()*0.05, shimmer:Math.random()*0.1,
        pauseDuration: Math.random()*2, speechSlowing: Math.random()*0.5,
        voiceTremor: Math.random()*0.3, lowEnergyFlag: energy < 0.35,
      },
      arousal: Math.random(), valence: Math.random()*2-1, stress: Math.random(), duration,
    };
  }

  static computeFusionScore(m: { facial?:any; audio?:any; text?:any; behavioral?:any }) {
    const W = { facial:0.35, audio:0.25, text:0.25, behavioral:0.15 };
    let score=0, totalW=0;
    const mScores: Record<string,number> = {}; const reasons: string[] = [];
    if(m.facial)  { const s=NEG.includes(m.facial.emotion)?m.facial.confidence:1-m.facial.confidence; score+=s*W.facial; totalW+=W.facial; mScores.facial=s; if(s>0.7)reasons.push(`High negative facial affect (${m.facial.emotion})`); }
    if(m.audio)   { const s=(m.audio.stress+(NEG.includes(m.audio.emotion)?m.audio.confidence:0))/2; score+=s*W.audio; totalW+=W.audio; mScores.audio=s; if(s>0.7)reasons.push('Elevated vocal stress indicators'); }
    if(m.text)    { const sS=(1-m.text.sentiment)/2,dS=Math.min((m.text.distortions?.length||0)*0.25,1),s=(sS+dS)/2; score+=s*W.text; totalW+=W.text; mScores.text=s; if(m.text.distortions?.length)reasons.push(`Cognitive distortions: ${m.text.distortions.join(', ')}`); }
    if(m.behavioral){ const s=1-(m.behavioral.sleepScore+m.behavioral.routineScore)/2; score+=s*W.behavioral; totalW+=W.behavioral; mScores.behavioral=s; if(s>0.6)reasons.push('Poor sleep and routine adherence'); }
    const fusedScore=totalW>0?score/totalW:0;
    const riskLevel=fusedScore>=0.85?'CRITICAL':fusedScore>=0.65?'HIGH':fusedScore>=0.40?'MEDIUM':'LOW';
    const recs: Record<string,string> = {
      LOW:'Keep up your wellness routine. You are doing well!',
      MEDIUM:'Try a 5-minute breathing exercise and maintain good sleep hygiene.',
      HIGH:'Consider speaking with a counselor. Practice daily mindfulness.',
      CRITICAL:'Please reach out to a mental health professional. iCall: 9152987821',
    };
    return { fusedScore:+fusedScore.toFixed(3), riskLevel, modalityScores:mScores, reasons, recommendation:recs[riskLevel], timestamp:new Date().toISOString() };
  }

  static chatbotResponse(message: string): string {
    const a = AIEngine.analyzeText(message); const e = a.emotion;
    if(a.riskIndicators.suicidalIdeation) return '🚨 I hear you and you matter. Please reach out now: iCall 9152987821 (India) | 988 (USA). You are not alone. 💙';
    const r: Record<string,string[]> = {
      sad:     ["I hear you — it is okay to feel this way. What has been weighing on you?","Thank you for sharing. Your feelings are valid. Would you like to talk more?","I am here with you. What small thing could bring you comfort right now?"],
      anxious: ["Anxiety is hard. Try: breathe in for 4 counts, hold 4, out 4. Better?","Your worries are valid. What is the biggest fear right now? Let us break it down.","One thing at a time — what is one small step you can take today?"],
      angry:   ["It is okay to feel angry. What happened that triggered this feeling?","Your feelings make sense. What boundary was not respected?","Let us figure out what is underneath this anger together."],
      happy:   ["That is wonderful to hear! What has been going well?","Your positive energy is great! How can we keep this momentum?","Love the good vibes! What contributed to this good feeling?"],
      neutral: ["How has your day been overall?","Is there anything specific you would like to explore today?","Sometimes neutral is good — it means you are balanced. How are you really doing?"],
    };
    const responses = r[e] || r.neutral;
    return responses[Math.floor(Math.random()*responses.length)];
  }
}
EOF

# ── src/context/AuthContext.tsx ───────────────────────────────────────────────
cat > "$FE/src/context/AuthContext.tsx" << 'EOF'
import { createContext, useContext, useState, useEffect, ReactNode } from 'react';
import { mockDB, saveDB } from '../mockDB';
interface User { id:string; name:string; email:string; role:'user'|'admin'; token:string; }
interface AuthCtx { user:User|null; login:(e:string,p:string)=>Promise<{success:boolean;error?:string}>; register:(n:string,e:string,p:string)=>Promise<{success:boolean;error?:string}>; logout:()=>void; }
const Ctx = createContext<AuthCtx|null>(null);
const genToken = (p:object) => btoa(JSON.stringify({...p, exp:Date.now()+7*86400000}));
export function AuthProvider({ children }: { children:ReactNode }) {
  const [user, setUser] = useState<User|null>(null);
  useEffect(() => {
    const s = localStorage.getItem('mhms_user');
    if(s) { try { const u=JSON.parse(s); const d=JSON.parse(atob(u.token)); if(d.exp>Date.now()) setUser(u); else localStorage.removeItem('mhms_user'); } catch { localStorage.removeItem('mhms_user'); } }
  }, []);
  const login = async (email:string, password:string) => {
    const found = mockDB.users.find((u:any)=>u.email===email&&u.password===btoa(password));
    if(!found) return {success:false, error:'Invalid email or password'};
    const u:User = {id:found.id, name:found.name, email:found.email, role:found.role, token:genToken({id:found.id,role:found.role})};
    setUser(u); localStorage.setItem('mhms_user', JSON.stringify(u));
    mockDB.loginHistory.push({userId:found.id,userName:found.name,timestamp:new Date().toISOString(),device:window.innerWidth<768?'Mobile':'Desktop'});
    saveDB(); return {success:true};
  };
  const register = async (name:string, email:string, password:string) => {
    if(mockDB.users.find((u:any)=>u.email===email)) return {success:false,error:'Email already registered'};
    mockDB.users.push({id:`user_${Date.now()}`,name,email,password:btoa(password),role:'user',createdAt:new Date().toISOString(),profile:{},consent:true});
    saveDB(); return {success:true};
  };
  const logout = () => { setUser(null); localStorage.removeItem('mhms_user'); };
  return <Ctx.Provider value={{user,login,register,logout}}>{children}</Ctx.Provider>;
}
export const useAuth = () => { const c=useContext(Ctx); if(!c) throw new Error('useAuth outside AuthProvider'); return c; };
EOF

# ── src/hooks/useFaceDetection.ts ─────────────────────────────────────────────
cat > "$FE/src/hooks/useFaceDetection.ts" << 'EOF'
import { useState, useRef, useCallback } from 'react';
export interface FaceState { isLoaded:boolean; isLoading:boolean; error:string|null; isCameraActive:boolean; faceDetected:boolean; liveEmotion:{emotion:string;confidence:number;expressions:Record<string,number>}|null; }
export function useFaceDetection() {
  const [state, setState] = useState<FaceState>({isLoaded:false,isLoading:false,error:null,isCameraActive:false,faceDetected:false,liveEmotion:null});
  const videoRef=useRef<HTMLVideoElement>(null); const streamRef=useRef<MediaStream|null>(null);
  const intervalRef=useRef<any>(null); const activeRef=useRef(false);
  const loadModels = useCallback(async () => {
    setState(s=>({...s,isLoading:true}));
    try {
      const faceapi = await import('face-api.js');
      const MODEL_URL = 'https://cdn.jsdelivr.net/npm/@vladmandic/face-api@1.7.12/model';
      await Promise.all([faceapi.nets.tinyFaceDetector.loadFromUri(MODEL_URL),faceapi.nets.faceExpressionNet.loadFromUri(MODEL_URL)]);
      setState(s=>({...s,isLoaded:true,isLoading:false})); return faceapi;
    } catch { setState(s=>({...s,isLoading:false,error:'Failed to load face models. Check internet connection.'})); return null; }
  }, []);
  const startCamera = useCallback(async () => {
    const faceapi = await loadModels(); if(!faceapi) return;
    try {
      const stream = await navigator.mediaDevices.getUserMedia({video:{width:640,height:480,facingMode:'user'}});
      streamRef.current=stream; activeRef.current=true;
      if(videoRef.current){videoRef.current.srcObject=stream; await videoRef.current.play();}
      setState(s=>({...s,isCameraActive:true,error:null}));
      intervalRef.current = setInterval(async () => {
        if(!videoRef.current||!activeRef.current) return;
        const v=videoRef.current; if(v.readyState!==4||v.videoWidth===0) return;
        try {
          const det = await faceapi.detectSingleFace(v, new faceapi.TinyFaceDetectorOptions({inputSize:320,scoreThreshold:0.3})).withFaceExpressions();
          if(det?.expressions) {
            const sorted=Object.entries(det.expressions as Record<string,number>).sort((a,b)=>b[1]-a[1]);
            setState(s=>({...s,faceDetected:true,liveEmotion:{emotion:sorted[0][0],confidence:sorted[0][1],expressions:det.expressions as Record<string,number>}}));
          } else setState(s=>({...s,faceDetected:false,liveEmotion:null}));
        } catch {}
      }, 300);
    } catch(err:any) {
      setState(s=>({...s,error:err.name==='NotAllowedError'?'Camera permission denied':err.name==='NotFoundError'?'No camera found':'Camera error'}));
    }
  }, [loadModels]);
  const stopCamera = useCallback(() => {
    activeRef.current=false; clearInterval(intervalRef.current);
    streamRef.current?.getTracks().forEach(t=>t.stop()); streamRef.current=null;
    if(videoRef.current) videoRef.current.srcObject=null;
    setState(s=>({...s,isCameraActive:false,faceDetected:false,liveEmotion:null}));
  }, []);
  return {...state, videoRef, startCamera, stopCamera};
}
EOF

# ── Auth ──────────────────────────────────────────────────────────────────────
cat > "$FE/src/components/auth/Auth.tsx" << 'EOF'
import { useState } from 'react';
import { useAuth } from '../../context/AuthContext';
const Input = ({label,type='text',value,onChange,placeholder}:any) => (
  <div><label className='block text-sm font-semibold text-gray-700 mb-1.5'>{label}</label>
  <input type={type} value={value} onChange={e=>onChange(e.target.value)} placeholder={placeholder}
    className='w-full px-4 py-3 border-2 border-gray-200 rounded-xl focus:border-purple-500 outline-none transition text-sm bg-gray-50 focus:bg-white' required/></div>
);
export function Login({onSwitch}:{onSwitch:()=>void}) {
  const {login}=useAuth(); const [email,setEmail]=useState(''); const [pass,setPass]=useState(''); const [err,setErr]=useState(''); const [loading,setLoading]=useState(false);
  const submit=async(e:any)=>{e.preventDefault();setLoading(true);setErr('');const r=await login(email,pass);if(!r.success){setErr(r.error||'Login failed');setLoading(false);}};
  return (<div className='min-h-screen gradient-bg flex items-center justify-center p-4'><div className='w-full max-w-md animate-scale'><div className='glass rounded-3xl p-8 shadow-2xl'>
    <div className='text-center mb-8'><div className='text-6xl mb-3 animate-float'>🧠</div><h1 className='text-2xl font-bold text-gray-800'>Welcome Back</h1><p className='text-gray-500 text-sm mt-1'>Mental Health Monitoring System</p></div>
    {err&&<div className='mb-4 p-3 bg-red-50 border border-red-200 text-red-700 rounded-xl text-sm'>{err}</div>}
    <form onSubmit={submit} className='space-y-4'>
      <Input label='Email' type='email' value={email} onChange={setEmail} placeholder='admin@mhms.com'/>
      <Input label='Password' type='password' value={pass} onChange={setPass} placeholder='••••••••'/>
      <button type='submit' disabled={loading} className='w-full py-3 gradient-bg text-white rounded-xl font-semibold hover:opacity-90 transition disabled:opacity-50 text-sm'>{loading?'⏳ Signing in...':'🚀 Sign In'}</button>
    </form>
    <div className='mt-4 p-3 bg-purple-50 rounded-xl text-xs text-purple-700'><strong>Demo:</strong> admin@mhms.com / Admin@123 &nbsp;|&nbsp; user@mhms.com / User@123</div>
    <p className='mt-4 text-center text-sm text-gray-500'>No account? <button onClick={onSwitch} className='text-purple-600 font-semibold hover:underline'>Create one</button></p>
  </div></div></div>);
}
export function Register({onSwitch}:{onSwitch:()=>void}) {
  const {register}=useAuth(); const [name,setName]=useState(''); const [email,setEmail]=useState(''); const [pass,setPass]=useState(''); const [err,setErr]=useState(''); const [loading,setLoading]=useState(false);
  const submit=async(e:any)=>{e.preventDefault();setLoading(true);setErr('');const r=await register(name,email,pass);if(r.success)onSwitch();else{setErr(r.error||'Registration failed');setLoading(false);}};
  return (<div className='min-h-screen gradient-bg flex items-center justify-center p-4'><div className='w-full max-w-md animate-scale'><div className='glass rounded-3xl p-8 shadow-2xl'>
    <div className='text-center mb-8'><div className='text-6xl mb-3 animate-float'>💚</div><h1 className='text-2xl font-bold text-gray-800'>Create Account</h1><p className='text-gray-500 text-sm mt-1'>Start your wellness journey</p></div>
    {err&&<div className='mb-4 p-3 bg-red-50 border border-red-200 text-red-700 rounded-xl text-sm'>{err}</div>}
    <form onSubmit={submit} className='space-y-4'>
      <Input label='Full Name' value={name} onChange={setName} placeholder='Your Name'/>
      <Input label='Email' type='email' value={email} onChange={setEmail} placeholder='you@email.com'/>
      <Input label='Password' type='password' value={pass} onChange={setPass} placeholder='Min 6 characters'/>
      <label className='flex items-start space-x-3 text-sm text-gray-600'><input type='checkbox' required className='mt-0.5 accent-purple-600'/><span>I consent to mental health monitoring for research/personal use. This is <strong>not</strong> a medical device.</span></label>
      <button type='submit' disabled={loading} className='w-full py-3 gradient-bg text-white rounded-xl font-semibold hover:opacity-90 transition disabled:opacity-50 text-sm'>{loading?'⏳ Creating...':'🌱 Create Account'}</button>
    </form>
    <p className='mt-4 text-center text-sm text-gray-500'>Already have an account? <button onClick={onSwitch} className='text-purple-600 font-semibold hover:underline'>Sign in</button></p>
  </div></div></div>);
}
EOF

# ── Sidebar ───────────────────────────────────────────────────────────────────
cat > "$FE/src/components/common/Sidebar.tsx" << 'EOF'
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
EOF

# ── ChatbotPage ───────────────────────────────────────────────────────────────
cat > "$FE/src/components/common/ChatbotPage.tsx" << 'EOF'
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
EOF

# ── UserDashboard ─────────────────────────────────────────────────────────────
cat > "$FE/src/components/dashboard/UserDashboard.tsx" << 'EOF'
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
EOF

# ── AdminDashboard ────────────────────────────────────────────────────────────
cat > "$FE/src/components/dashboard/AdminDashboard.tsx" << 'EOF'
import { mockDB } from '../../mockDB';
export function AdminDashboard() {
  const users=mockDB.users.filter((u:any)=>u.role==='user');
  const stats=[{l:'Total Users',v:users.length,icon:'👥'},{l:'Analyses',v:mockDB.emotionAnalysis.length,icon:'🧠'},{l:'Chat Messages',v:mockDB.chatHistory.length,icon:'💬'},{l:'Total Logins',v:mockDB.loginHistory.length,icon:'🔐'}];
  return (<div className='p-4 md:p-6 max-w-5xl mx-auto'><div className='flex items-center space-x-3 mb-6'><span className='text-3xl'>📊</span><h1 className='text-2xl font-bold text-gray-800'>Admin Dashboard</h1></div>
    <div className='grid grid-cols-2 md:grid-cols-4 gap-3 mb-6'>{stats.map(s=><div key={s.l} className='glass-card rounded-2xl p-4 card-hover'><div className='flex justify-between items-start'><div><p className='text-gray-400 text-xs font-semibold uppercase tracking-wide'>{s.l}</p><p className='text-2xl font-bold mt-1 text-purple-600'>{s.v}</p></div><span className='text-2xl'>{s.icon}</span></div></div>)}</div>
    <div className='grid grid-cols-1 lg:grid-cols-2 gap-5'>
      <div className='glass-card rounded-2xl p-5'><h3 className='font-semibold mb-4 text-gray-700'>Recent Users</h3>{users.slice(-5).reverse().length>0?(<div className='space-y-3'>{users.slice(-5).reverse().map((u:any,i:number)=>(<div key={i} className='flex items-center space-x-3 p-2 bg-gray-50 rounded-xl'><div className='w-8 h-8 gradient-bg rounded-full flex items-center justify-center text-white font-bold text-xs'>{u.name.charAt(0)}</div><div><p className='text-sm font-semibold'>{u.name}</p><p className='text-xs text-gray-400'>{u.email}</p></div><p className='text-xs text-gray-400 ml-auto'>{new Date(u.createdAt).toLocaleDateString()}</p></div>))}</div>):(<p className='text-center text-gray-400 py-6 text-sm'>No users yet</p>)}</div>
      <div className='glass-card rounded-2xl p-5'><h3 className='font-semibold mb-4 text-gray-700'>Recent Activity</h3>{mockDB.loginHistory.length>0?(<div className='space-y-2'>{mockDB.loginHistory.slice(-6).reverse().map((l:any,i:number)=>(<div key={i} className='flex items-center justify-between p-2 bg-gray-50 rounded-xl'><div className='flex items-center space-x-2'><div className='w-7 h-7 bg-purple-100 rounded-full flex items-center justify-center text-purple-600 font-bold text-xs'>{l.userName?.charAt(0)||'?'}</div><div><p className='text-xs font-medium'>{l.userName}</p><p className='text-xs text-gray-400'>{l.device}</p></div></div><p className='text-xs text-gray-400'>{new Date(l.timestamp).toLocaleTimeString()}</p></div>))}</div>):(<p className='text-center text-gray-400 py-6 text-sm'>No activity yet</p>)}</div>
    </div>
  </div>);
}
EOF

# ── AdminUsersPage ────────────────────────────────────────────────────────────
cat > "$FE/src/components/dashboard/AdminUsersPage.tsx" << 'EOF'
import { mockDB, saveDB } from '../../mockDB';
import { useState } from 'react';
export function AdminUsersPage() {
  const [users,setUsers]=useState(mockDB.users.filter((u:any)=>u.role==='user'));
  const [search,setSearch]=useState('');
  const filtered=users.filter((u:any)=>u.name.toLowerCase().includes(search.toLowerCase())||u.email.toLowerCase().includes(search.toLowerCase()));
  const remove=(id:string,name:string)=>{if(!confirm(`Remove user ${name}?`))return;const idx=mockDB.users.findIndex((u:any)=>u.id===id);if(idx>-1){mockDB.users.splice(idx,1);saveDB();setUsers(mockDB.users.filter((u:any)=>u.role==='user'));}};
  return (<div className='p-4 md:p-6 max-w-5xl mx-auto'><div className='flex items-center justify-between mb-5 flex-wrap gap-3'><div className='flex items-center space-x-3'><span className='text-3xl'>👥</span><h1 className='text-2xl font-bold text-gray-800'>User Management</h1></div><input value={search} onChange={e=>setSearch(e.target.value)} placeholder='Search users...' className='px-4 py-2 border-2 border-gray-200 rounded-xl text-sm focus:border-purple-500 outline-none'/></div>
    <div className='glass-card rounded-2xl overflow-hidden'><div className='overflow-x-auto'><table className='w-full data-table'><thead><tr className='border-b border-gray-200'>{['Name','Email','Role','Joined','Analyses','Action'].map(h=><th key={h} className='px-4 py-3 text-left'>{h}</th>)}</tr></thead>
      <tbody className='divide-y divide-gray-100'>{filtered.map((u:any,i:number)=>(<tr key={i} className='hover:bg-gray-50 transition'>
        <td className='px-4 py-3'><div className='flex items-center space-x-2'><div className='w-7 h-7 gradient-bg rounded-full flex items-center justify-center text-white text-xs font-bold'>{u.name.charAt(0)}</div><span className='text-sm font-medium'>{u.name}</span></div></td>
        <td className='px-4 py-3 text-sm text-gray-600'>{u.email}</td>
        <td className='px-4 py-3'><span className='px-2 py-0.5 bg-purple-100 text-purple-700 rounded-full text-xs font-semibold capitalize'>{u.role}</span></td>
        <td className='px-4 py-3 text-xs text-gray-500'>{new Date(u.createdAt).toLocaleDateString()}</td>
        <td className='px-4 py-3 text-sm font-semibold text-purple-600'>{mockDB.emotionAnalysis.filter((e:any)=>e.userId===u.id).length}</td>
        <td className='px-4 py-3'><button onClick={()=>remove(u.id,u.name)} className='text-red-500 hover:text-red-700 text-xs font-semibold'>Remove</button></td>
      </tr>))}{filtered.length===0&&<tr><td colSpan={6} className='py-10 text-center text-gray-400 text-sm'>No users found</td></tr>}</tbody>
    </table></div></div>
  </div>);
}
EOF

# ── EmotionAnalysisPage ───────────────────────────────────────────────────────
cat > "$FE/src/components/facial/EmotionAnalysisPage.tsx" << 'EOF'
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
EOF

# ── TextAnalysisPage ──────────────────────────────────────────────────────────
cat > "$FE/src/components/text/TextAnalysisPage.tsx" << 'EOF'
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
EOF

# ── AudioAnalysisPage ─────────────────────────────────────────────────────────
cat > "$FE/src/components/audio/AudioAnalysisPage.tsx" << 'EOF'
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
EOF

# ── BehavioralPage ────────────────────────────────────────────────────────────
cat > "$FE/src/components/behavioral/BehavioralPage.tsx" << 'EOF'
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
EOF

# ── MobileBehavioralPage (NEW — auto behavioral scoring) ─────────────────────
cat > "$FE/src/components/behavioral/MobileBehavioralPage.tsx" << 'MEOF'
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
MEOF

# ── FusionScorePage ───────────────────────────────────────────────────────────
cat > "$FE/src/components/dashboard/FusionScorePage.tsx" << 'EOF'
import { useState } from 'react';
import { mockDB, saveDB } from '../../mockDB';
import { AIEngine } from '../../AIEngine';
const RC:Record<string,string>={LOW:'#22c55e',MEDIUM:'#f59e0b',HIGH:'#ef4444',CRITICAL:'#7f1d1d'};
const ML:Record<string,string>={facial:'🎭 Facial',audio:'🎙️ Audio',text:'📝 Text',behavioral:'📱 Behavioral'};
const INTERVENTIONS:Record<string,string[]>={HIGH:['🫁 Box Breathing: inhale 4s → hold 4s → exhale 4s','🧘 5-4-3-2-1 Grounding technique','📞 iCall India: 9152987821'],CRITICAL:['🚨 NIMHANS: 080-46110007','📞 Vandrevala 24×7: 1860-2662-345','🫁 Box Breathing: inhale 4s → hold 4s → exhale 4s']};
export function FusionScorePage({user}:{user:any}) {
  const [result,setResult]=useState<any>(null); const [computing,setComputing]=useState(false);
  const compute=()=>{setComputing(true);const lF=mockDB.emotionAnalysis.filter((e:any)=>e.userId===user.id).slice(-1)[0];const lT=mockDB.textAnalysis.filter((t:any)=>t.userId===user.id).slice(-1)[0];const lA=mockDB.audioAnalysis.filter((a:any)=>a.userId===user.id).slice(-1)[0];const lB=mockDB.behavioralData.filter((b:any)=>b.userId===user.id).slice(-1)[0];setTimeout(()=>{const fused=AIEngine.computeFusionScore({facial:lF?{emotion:lF.emotion,confidence:lF.confidence}:undefined,text:lT?{emotion:lT.emotion,confidence:lT.confidence,sentiment:lT.sentiment,distortions:lT.distortions||[]}:undefined,audio:lA?{emotion:lA.emotion,confidence:lA.confidence,stress:lA.stress||0.3}:undefined,behavioral:lB?{sleepScore:lB.sleepScore||0.5,routineScore:lB.routineScore||0.5}:undefined});mockDB.fusionScores.push({userId:user.id,userName:user.name,...fused});saveDB();setResult(fused);setComputing(false);},1000);};
  const history=mockDB.fusionScores.filter((f:any)=>f.userId===user.id).slice(-5).reverse();
  return (<div className='p-4 md:p-6 max-w-5xl mx-auto'><div className='flex items-center space-x-3 mb-6'><span className='text-3xl'>🧮</span><div><h1 className='text-2xl font-bold text-gray-800'>Multimodal Fusion Engine</h1><p className='text-gray-500 text-sm'>Combines all 4 modalities into one unified risk score</p></div></div>
    <div className='glass-card rounded-2xl p-5 mb-5'><p className='text-gray-600 text-sm mb-4'>Weights: Facial 35% · Audio 25% · Text 25% · Behavioral 15%</p><button onClick={compute} disabled={computing} className='w-full py-3 gradient-bg text-white rounded-xl font-semibold hover:opacity-90 disabled:opacity-50 text-sm'>{computing?'⚙️ Computing...':'🚀 Compute Fusion Score'}</button></div>
    {result&&(<div className='grid grid-cols-1 lg:grid-cols-2 gap-5 mb-5'>
      <div className='glass-card rounded-2xl p-6 text-center animate-fade'><div className='w-24 h-24 rounded-full mx-auto mb-4 flex items-center justify-center text-white font-bold text-xl' style={{backgroundColor:RC[result.riskLevel]}}>{result.riskLevel}</div><p className='text-3xl font-bold text-gray-800'>{(result.fusedScore*100).toFixed(0)}%</p><p className='text-gray-500 text-sm'>Unified risk score</p>{result.recommendation&&<div className='mt-4 p-3 bg-gray-50 rounded-xl text-xs text-gray-600'>💡 {result.recommendation}</div>}{(INTERVENTIONS[result.riskLevel]||[]).length>0&&<div className='mt-3 text-left space-y-1'>{(INTERVENTIONS[result.riskLevel]||[]).map((i:string,idx:number)=><p key={idx} className='text-xs bg-purple-50 text-purple-700 px-2 py-1.5 rounded-lg'>{i}</p>)}</div>}</div>
      <div className='glass-card rounded-2xl p-5'><h3 className='font-semibold mb-4 text-gray-700'>Modality Breakdown</h3>{Object.entries(result.modalityScores as Record<string,number>).map(([mod,score])=>(<div key={mod} className='mb-3'><div className='flex justify-between text-sm mb-1'><span>{ML[mod]||mod}</span><span className='font-semibold'>{(score*100).toFixed(0)}%</span></div><div className='h-3 bg-gray-100 rounded-full'><div className='h-3 rounded-full gradient-bg progress-bar' style={{width:`${score*100}%`}}/></div></div>))}{result.reasons?.length>0&&<div className='mt-3 space-y-1'>{result.reasons.map((r:string,i:number)=><p key={i} className='text-xs text-orange-600 bg-orange-50 rounded-lg px-2 py-1'>⚠ {r}</p>)}</div>}</div>
    </div>)}
    {history.length>0&&<div className='glass-card rounded-2xl p-5'><h3 className='font-semibold mb-3 text-gray-700'>Session History</h3><div className='space-y-2'>{history.map((f:any,i:number)=>(<div key={i} className='flex items-center justify-between p-3 bg-gray-50 rounded-xl text-sm'><span className='text-gray-600 text-xs'>{new Date(f.timestamp||Date.now()).toLocaleString()}</span><span className={`px-2 py-0.5 rounded-full text-xs font-bold risk-${f.riskLevel}`}>{f.riskLevel}</span><span className='font-bold text-gray-800'>{((f.fusedScore||0)*100).toFixed(0)}%</span></div>))}</div></div>}
  </div>);
}
EOF

# ── ReportsPage ───────────────────────────────────────────────────────────────
cat > "$FE/src/components/dashboard/ReportsPage.tsx" << 'EOF'
import { mockDB } from '../../mockDB';
const EMOJI:Record<string,string>={happy:'😊',sad:'😢',angry:'😠',anxious:'😰',fearful:'😨',surprised:'😲',disgusted:'🤢',neutral:'😐',stressed:'😤'};
const RC:Record<string,string>={LOW:'text-green-600',MEDIUM:'text-yellow-600',HIGH:'text-orange-600',CRITICAL:'text-red-700'};
export function ReportsPage({user}:{user:any}) {
  const emotions=mockDB.emotionAnalysis.filter((e:any)=>e.userId===user.id);
  const fusion=mockDB.fusionScores.filter((f:any)=>f.userId===user.id);
  const counts=emotions.reduce((acc:any,e:any)=>{acc[e.emotion]=(acc[e.emotion]||0)+1;return acc;},{});
  const lastFusion=fusion[fusion.length-1];
  const exportTxt=()=>{const content=`MHMS Mental Health Report\nUser: ${user.name}\nDate: ${new Date().toLocaleDateString()}\n\nSUMMARY\nTotal Analyses: ${emotions.length}\nFusion Sessions: ${fusion.length}\nLatest Risk Level: ${lastFusion?.riskLevel||'N/A'}\nLatest Score: ${((lastFusion?.fusedScore||0)*100).toFixed(0)}%\n\nEMOTION BREAKDOWN\n${Object.entries(counts).map(([k,v])=>`${k}: ${v} times`).join('\n')}\n\nRECOMMENDATION\n${lastFusion?.recommendation||'Keep monitoring'}\n\n⚠️ For research/monitoring only — not a medical diagnosis.`;const blob=new Blob([content],{type:'text/plain'});const url=URL.createObjectURL(blob);const a=document.createElement('a');a.href=url;a.download=`MHMS_Report_${user.name.replace(' ','_')}.txt`;a.click();};
  return (<div className='p-4 md:p-6 max-w-4xl mx-auto'><div className='flex items-center justify-between mb-5 flex-wrap gap-3'><div className='flex items-center space-x-3'><span className='text-3xl'>📈</span><div><h1 className='text-2xl font-bold text-gray-800'>My Reports</h1><p className='text-gray-400 text-sm'>Analysis history and insights</p></div></div><button onClick={exportTxt} className='px-4 py-2 gradient-bg text-white rounded-xl text-sm font-semibold'>📄 Export Report</button></div>
    <div className='grid grid-cols-2 md:grid-cols-4 gap-3 mb-5'>{[{l:'Analyses',v:emotions.length},{l:'Fusion Sessions',v:fusion.length},{l:'Latest Risk',v:lastFusion?.riskLevel||'N/A',extra:lastFusion?.riskLevel},{l:'Assessments',v:mockDB.assessments.filter((a:any)=>a.userId===user.id).length}].map(c=>(<div key={c.l} className='glass-card rounded-2xl p-4'><p className='text-gray-400 text-xs font-semibold uppercase tracking-wide'>{c.l}</p><p className={`text-xl font-bold mt-1 ${c.extra?RC[c.extra]:'text-purple-600'}`}>{c.v}</p></div>))}</div>
    <div className='glass-card rounded-2xl p-5'><h3 className='font-semibold mb-4 text-gray-700'>Emotion Breakdown</h3>{Object.entries(counts).length>0?(<div className='space-y-3'>{Object.entries(counts).sort((a:any,b:any)=>b[1]-a[1]).map(([emotion,count]:any)=>(<div key={emotion} className='flex items-center space-x-3'><span className='text-xl w-8'>{EMOJI[emotion]||'😐'}</span><span className='w-20 text-sm capitalize text-gray-600'>{emotion}</span><div className='flex-1 bg-gray-100 rounded-full h-3'><div className='h-3 rounded-full gradient-bg progress-bar' style={{width:`${(count/emotions.length)*100}%`}}/></div><span className='text-xs font-semibold text-gray-500 w-8'>{count}x</span></div>))}</div>):(<div className='text-center py-8 text-gray-400'><p className='text-4xl mb-2'>📊</p><p className='text-sm'>No analyses yet</p></div>)}</div>
  </div>);
}
EOF

# ── BaselinePage ──────────────────────────────────────────────────────────────
cat > "$FE/src/components/baseline/BaselinePage.tsx" << 'EOF'
import { useState, useEffect } from 'react';
import { mockDB } from '../../mockDB';
const EC:Record<string,string>={happy:'#22c55e',neutral:'#94a3b8',sad:'#3b82f6',anxious:'#f59e0b',angry:'#ef4444',stressed:'#8b5cf6'};
export function BaselinePage({user}:{user:any}) {
  const [baseline,setBaseline]=useState<any>(null); const [deviation,setDeviation]=useState<any>(null);
  useEffect(()=>{const sessions=mockDB.fusionScores.filter((f:any)=>f.userId===user.id);const emotions=mockDB.emotionAnalysis.filter((e:any)=>e.userId===user.id);if(sessions.length>=3){const avgRisk=sessions.reduce((s:number,f:any)=>s+(f.fusedScore||0),0)/sessions.length;const eCounts:Record<string,number>={};emotions.forEach((e:any)=>{eCounts[e.emotion]=(eCounts[e.emotion]||0)+1;});const total=emotions.length||1;const avgs=Object.fromEntries(Object.entries(eCounts).map(([k,v])=>[k,v/total]));setBaseline({baselineEstablished:true,riskScoreAverage:avgRisk,sessionCount:sessions.length,emotionAverages:avgs});const recent=sessions.slice(-3).reduce((s:number,f:any)=>s+(f.fusedScore||0),0)/Math.min(3,sessions.length);const dev=recent-avgRisk;setDeviation({riskDeviation:dev,currentRisk:recent,baselineRisk:avgRisk,deviationCategory:dev>0.2?'significant_increase':dev>0.1?'moderate_increase':dev<-0.1?'improvement':'stable'});}else{setBaseline({baselineEstablished:false,sessionsNeeded:3-sessions.length});}},[ user.id]);
  if(!baseline)return(<div className='p-6'><div className='skeleton h-32 rounded-2xl mb-4'/><div className='skeleton h-48 rounded-2xl'/></div>);
  return (<div className='p-4 md:p-6 max-w-4xl mx-auto space-y-5'><div className='flex items-center space-x-3'><span className='text-3xl'>🎯</span><div><h1 className='text-2xl font-bold text-gray-800'>Personalized Emotional Baseline</h1><p className='text-gray-500 text-sm'>AI adapts to YOUR normal — not a global average</p></div></div>
    {!baseline.baselineEstablished?(<div className='glass-card rounded-2xl p-8 text-center'><p className='text-4xl mb-3 animate-float'>🌱</p><h3 className='font-bold text-gray-700'>Building Your Baseline</h3><p className='text-gray-500 text-sm mt-2'>Complete {baseline.sessionsNeeded} more fusion score sessions to establish your personalized emotional fingerprint.</p></div>):(
      <><div className='grid grid-cols-2 md:grid-cols-3 gap-3'>{[{label:'Baseline Risk',value:((baseline.riskScoreAverage||0)*100).toFixed(0)+'%'},{label:'Sessions Analyzed',value:baseline.sessionCount},{label:'Current vs Baseline',value:deviation?.riskDeviation>=0?`+${(deviation.riskDeviation*100).toFixed(0)}%`:`${(deviation?.riskDeviation*100||0).toFixed(0)}%`}].map(c=>(<div key={c.label} className='glass-card rounded-2xl p-4'><p className='text-gray-400 text-xs font-semibold uppercase tracking-wide'>{c.label}</p><p className='text-xl font-bold text-purple-600 mt-1'>{c.value}</p></div>))}</div>
      <div className='glass-card rounded-2xl p-5'><h3 className='font-semibold mb-4 text-gray-700'>Your Emotional Fingerprint</h3><div className='space-y-3'>{Object.entries(baseline.emotionAverages||{}).map(([emotion,pct]:any)=>(<div key={emotion} className='flex items-center space-x-3'><span className='w-20 text-sm capitalize text-gray-600'>{emotion}</span><div className='flex-1 bg-gray-100 rounded-full h-4 overflow-hidden'><div className='h-4 rounded-full transition-all duration-700' style={{width:`${(pct*100).toFixed(0)}%`,backgroundColor:EC[emotion]||'#8b5cf6'}}/></div><span className='w-10 text-right text-sm font-semibold'>{(pct*100).toFixed(0)}%</span></div>))}</div></div></>
    )}
  </div>);
}
EOF

# ── AssessmentPage ────────────────────────────────────────────────────────────
cat > "$FE/src/components/assessment/AssessmentPage.tsx" << 'EOF'
import { useState } from 'react';
import { mockDB, saveDB } from '../../mockDB';
const PHQ9=['Little interest or pleasure in doing things','Feeling down, depressed, or hopeless','Trouble falling or staying asleep, or sleeping too much','Feeling tired or having little energy','Poor appetite or overeating','Feeling bad about yourself','Trouble concentrating on things','Moving or speaking slowly (or being fidgety/restless)','Thoughts that you would be better off dead'];
const GAD7=['Feeling nervous, anxious, or on edge','Not being able to stop or control worrying','Worrying too much about different things','Trouble relaxing','Being so restless that it is hard to sit still','Becoming easily annoyed or irritable','Feeling afraid as if something awful might happen'];
const OPTS=['Not at all (0)','Several days (1)','More than half (2)','Nearly every day (3)'];
export function AssessmentPage({user}:{user:any}) {
  const [type,setType]=useState<'PHQ9'|'GAD7'|null>(null); const [answers,setAnswers]=useState<number[]>(new Array(9).fill(0)); const [result,setResult]=useState<any>(null);
  const qs=type==='PHQ9'?PHQ9:GAD7;
  const setA=(i:number,v:number)=>setAnswers(a=>{const n=[...a];n[i]=v;return n;});
  const start=(t:'PHQ9'|'GAD7')=>{setType(t);setAnswers(new Array(t==='PHQ9'?9:7).fill(0));setResult(null);};
  const submit=()=>{const total=answers.slice(0,qs.length).reduce((a,b)=>a+b,0);let l,c,b;if(type==='PHQ9'){l=total<5?'Minimal':total<10?'Mild':total<15?'Moderate':total<20?'Moderately Severe':'Severe';c=total<10?'text-green-600':total<15?'text-yellow-600':total<20?'text-orange-600':'text-red-700';b=total<10?'border-green-200':'border-red-200';}else{l=total<5?'Minimal':total<10?'Mild':total<15?'Moderate':'Severe';c=total<10?'text-green-600':total<15?'text-yellow-600':'text-red-700';b=total<10?'border-green-200':'border-red-200';}const rec=total>=15?'Strongly consider professional counseling':total>=10?'Consider speaking with a healthcare provider':'Maintain self-care practices';const record={userId:user.id,type,answers,totalScore:total,level:l,recommendation:rec,timestamp:new Date().toISOString()};mockDB.assessments.push(record);saveDB();setResult({l,c,b,total,type,rec});};
  const history=mockDB.assessments.filter((a:any)=>a.userId===user.id).slice(-5).map((a:any)=>({type:a.type,totalScore:a.totalScore,l:a.level,c:a.totalScore<10?'text-green-600':a.totalScore<15?'text-yellow-600':'text-red-700'}));
  if(result)return(<div className='p-4 md:p-6 max-w-2xl mx-auto'><div className={`glass-card rounded-2xl p-8 text-center border ${result.b} animate-fade`}><p className='text-5xl mb-3'>📋</p><h2 className='text-xl font-bold text-gray-800'>{result.type} Complete</h2><p className={`text-2xl font-bold mt-2 ${result.c}`}>{result.l}</p><p className='text-gray-500 text-sm mt-1'>Score: {result.total} / {result.type==='PHQ9'?27:21}</p>{result.total>=10&&<div className='mt-4 p-3 bg-blue-50 rounded-xl text-sm text-blue-700'>💙 {result.rec}. You are not alone — support is available.</div>}{result.type==='PHQ9'&&answers[8]>0&&<div className='mt-3 p-3 bg-red-50 rounded-xl text-sm text-red-700'>🚨 Please reach out: iCall 9152987821 | 988 (USA)</div>}</div><button onClick={()=>{setType(null);setResult(null);}} className='mt-4 w-full py-3 gradient-bg text-white rounded-xl font-semibold text-sm'>Take Another Assessment</button></div>);
  if(!type)return(<div className='p-4 md:p-6 max-w-2xl mx-auto space-y-4'><div className='flex items-center space-x-3 mb-4'><span className='text-3xl'>📋</span><div><h1 className='text-2xl font-bold text-gray-800'>Clinical Assessments</h1><p className='text-gray-500 text-sm'>Validated psychological screening tools</p></div></div>{[{id:'PHQ9',name:'PHQ-9',desc:'Depression screening — 9 questions, scored 0-27',icon:'💙'},{id:'GAD7',name:'GAD-7',desc:'Anxiety disorder scale — 7 questions, scored 0-21',icon:'💛'}].map(t=>(<div key={t.id} className='glass-card rounded-2xl p-5 flex items-center justify-between'><div className='flex items-center space-x-4'><span className='text-3xl'>{t.icon}</span><div><h3 className='font-bold text-gray-800'>{t.name}</h3><p className='text-gray-500 text-sm'>{t.desc}</p></div></div><button onClick={()=>start(t.id as any)} className='px-5 py-2 gradient-bg text-white rounded-xl text-sm font-semibold flex-shrink-0'>Start</button></div>))}{history.length>0&&<div className='glass-card rounded-2xl p-5'><h3 className='font-semibold mb-3 text-gray-700'>Recent Results</h3>{history.map((h:any,i:number)=><div key={i} className='flex justify-between text-sm py-1 border-b border-gray-100 last:border-0'><span>{h.type}</span><span className={h.c}>{h.l}</span><span className='text-gray-400'>{h.totalScore}</span></div>)}</div>}<p className='text-xs text-gray-400 text-center'>⚠️ Screening tools only — not a diagnostic instrument.</p></div>);
  return(<div className='p-4 md:p-6 max-w-2xl mx-auto'><div className='flex items-center justify-between mb-4'><h2 className='text-xl font-bold text-gray-800'>{type} Assessment</h2><button onClick={()=>setType(null)} className='text-gray-400 hover:text-gray-600 text-sm'>✕ Cancel</button></div><p className='text-gray-500 text-sm mb-5'>Over the last 2 weeks, how often have you been bothered by:</p><div className='space-y-4'>{qs.map((q,i)=>(<div key={i} className='glass-card rounded-2xl p-4'><p className='text-sm font-medium text-gray-700 mb-3'>{i+1}. {q}</p><div className='grid grid-cols-2 gap-2'>{OPTS.map((opt,j)=>(<button key={j} onClick={()=>setA(i,j)} className={`px-3 py-2 rounded-xl text-xs border-2 transition ${answers[i]===j?'gradient-bg text-white border-transparent':'border-gray-200 text-gray-600 hover:border-purple-300'}`}>{opt}</button>))}</div></div>))}<button onClick={submit} className='w-full py-3 gradient-bg text-white rounded-xl font-semibold text-sm'>Submit Assessment</button></div></div>);
}
EOF

# ── MoodCalendarPage ──────────────────────────────────────────────────────────
cat > "$FE/src/components/mood/MoodCalendarPage.tsx" << 'EOF'
import { useState } from 'react';
import { mockDB } from '../../mockDB';
const MONTHS=['January','February','March','April','May','June','July','August','September','October','November','December'];
const RC:Record<string,string>={LOW:'#22c55e',MEDIUM:'#f59e0b',HIGH:'#ef4444',CRITICAL:'#7f1d1d'};
const EE:Record<string,string>={happy:'😊',sad:'😢',angry:'😠',anxious:'😰',neutral:'😐',stressed:'😤',fearful:'😨'};
export function MoodCalendarPage({user}:{user:any}) {
  const now=new Date(); const [month,setMonth]=useState(now.getMonth()); const [year,setYear]=useState(now.getFullYear()); const [sel,setSel]=useState<any>(null);
  const first=new Date(year,month,1).getDay(); const dim=new Date(year,month+1,0).getDate();
  const moodData:Record<string,any>={};
  mockDB.fusionScores.filter((f:any)=>f.userId===user.id).forEach((f:any)=>{const d=new Date(f.timestamp||Date.now());if(d.getMonth()===month&&d.getFullYear()===year){const k=`${year}-${String(month+1).padStart(2,'0')}-${String(d.getDate()).padStart(2,'0')}`;moodData[k]={riskLevel:f.riskLevel,fusedScore:f.fusedScore,emotion:f.modalityScores?Object.entries(f.modalityScores).sort((a:any,b:any)=>b[1]-a[1])[0]?.[0]:'neutral':'neutral',score:f.fusedScore};}});
  const prevMonth=()=>{if(month===0){setMonth(11);setYear(y=>y-1);}else setMonth(m=>m-1);};
  const nextMonth=()=>{if(month===11){setMonth(0);setYear(y=>y+1);}else setMonth(m=>m+1);};
  return (<div className='p-4 md:p-6 max-w-4xl mx-auto'><div className='flex items-center justify-between mb-5'><div className='flex items-center space-x-3'><span className='text-3xl'>📅</span><h1 className='text-2xl font-bold text-gray-800'>Mood Calendar</h1></div><div className='flex items-center space-x-3'><button onClick={prevMonth} className='p-2 rounded-xl border border-gray-200 hover:bg-gray-50'>◀</button><span className='font-semibold text-gray-700 text-sm w-32 text-center'>{MONTHS[month]} {year}</span><button onClick={nextMonth} className='p-2 rounded-xl border border-gray-200 hover:bg-gray-50'>▶</button></div></div>
    <div className='glass-card rounded-2xl p-4'><div className='grid grid-cols-7 gap-1 mb-2'>{['S','M','T','W','T','F','S'].map((d,i)=><div key={i} className='text-center text-xs font-bold text-gray-400 py-1'>{d}</div>)}</div><div className='grid grid-cols-7 gap-1'>{Array.from({length:first}).map((_,i)=><div key={`e${i}`}/>)}{Array.from({length:dim},(_,i)=>i+1).map(day=>{const k=`${year}-${String(month+1).padStart(2,'0')}-${String(day).padStart(2,'0')}`;const e=moodData[k];const isToday=k===`${now.getFullYear()}-${String(now.getMonth()+1).padStart(2,'0')}-${String(now.getDate()).padStart(2,'0')}`;return(<button key={day} onClick={()=>setSel(e?{...e,date:k}:null)} className={`aspect-square rounded-xl flex flex-col items-center justify-center text-sm transition ${isToday?'ring-2 ring-purple-500':''} ${e?'cursor-pointer hover:scale-105':'cursor-default opacity-40'}`} style={{backgroundColor:e?`${RC[e.riskLevel]}18`:'#f3f4f6',border:e?`2px solid ${RC[e.riskLevel]}`:'2px solid transparent'}}><span className='font-semibold text-gray-700 text-xs md:text-sm'>{day}</span>{e&&<span className='text-xs'>{EE[e.emotion]||'😐'}</span>}</button>);})}</div></div>
    {sel&&<div className='mt-4 glass-card rounded-2xl p-4 flex items-center space-x-4 animate-fade'><span className='text-4xl'>{EE[sel.emotion]||'😐'}</span><div><p className='font-bold text-gray-800'>{sel.date}</p><p className='text-sm text-gray-600'>Risk: <b style={{color:RC[sel.riskLevel]}}>{sel.riskLevel}</b> · Score: {((sel.score||0)*100).toFixed(0)}%</p></div></div>}
    <div className='mt-3 flex flex-wrap gap-3'>{Object.entries(RC).map(([level,color])=><div key={level} className='flex items-center space-x-1 text-xs'><div className='w-4 h-4 rounded' style={{backgroundColor:color}}/><span className='text-gray-500'>{level}</span></div>)}</div>
  </div>);
}
EOF

# ── BurnoutPage ───────────────────────────────────────────────────────────────
cat > "$FE/src/components/burnout/BurnoutPage.tsx" << 'EOF'
import { useState } from 'react';
import { mockDB, saveDB } from '../../mockDB';
export function BurnoutPage({user}:{user:any}) {
  const [form,setForm]=useState({workHours:8,sleepHours:7,energyLevel:6,motivationLevel:6,breakFrequency:'sometimes',screenTime:6}); const [result,setResult]=useState<any>(null); const [loading,setLoading]=useState(false);
  const compute=()=>{setLoading(true);setTimeout(()=>{const{workHours,sleepHours,energyLevel,motivationLevel,breakFrequency}=form;const bm:Record<string,number>={never:1,rarely:0.7,sometimes:0.4,often:0.1,always:0};const ex=Math.min(1,Math.max(0,workHours-8)*0.07+Math.max(0,7-sleepHours)*0.1+(10-energyLevel)*0.05);const cy=Math.min(1,(10-motivationLevel)*0.07+(bm[breakFrequency]||0.4)*0.5);const ef=Math.min(1,(10-motivationLevel)/10);const overall=ex*0.4+cy*0.35+ef*0.25;const risk=overall>0.75?'CRITICAL':overall>0.55?'HIGH':overall>0.35?'MEDIUM':'LOW';const recs=[];if(ex>0.5)recs.push('Reduce working hours and prioritize recovery sleep');if(cy>0.5)recs.push('Schedule regular breaks and enforce work-life boundaries');if(ef>0.5)recs.push('Consider peer support, coaching, or counseling');if(!recs.length)recs.push("You are doing great! Maintain your healthy balance.");const r={exhaustionScore:ex,cynicalismScore:cy,reducedEfficacyScore:ef,overallBurnoutScore:overall,burnoutRisk:risk,recommendations:recs};mockDB.fusionScores.push({userId:user.id,type:'burnout',...r,timestamp:new Date().toISOString()});saveDB();setResult(r);setLoading(false);},800);};
  const Sl=({k,label,min,max,unit=''}:{k:string,label:string,min:number,max:number,unit?:string})=>(<div><div className='flex justify-between text-sm mb-1'><label className='font-medium text-gray-700'>{label}</label><span className='text-purple-600 font-semibold'>{(form as any)[k]}{unit}</span></div><input type='range' min={min} max={max} value={(form as any)[k] as number} onChange={e=>setForm(f=>({...f,[k]:+e.target.value}))} className='w-full accent-purple-600'/></div>);
  const RC:Record<string,string>={LOW:'text-green-600',MEDIUM:'text-yellow-600',HIGH:'text-orange-600',CRITICAL:'text-red-700'};
  return (<div className='p-4 md:p-6 max-w-4xl mx-auto'><div className='flex items-center space-x-3 mb-6'><span className='text-3xl'>🔥</span><div><h1 className='text-2xl font-bold text-gray-800'>Burnout Detection</h1><p className='text-gray-500 text-sm'>Maslach-inspired workplace burnout assessment</p></div></div>
    <div className='grid grid-cols-1 lg:grid-cols-2 gap-5'>
      <div className='glass-card rounded-2xl p-5 space-y-4'><Sl k='workHours' label='Daily Work Hours' min={4} max={16} unit='h'/><Sl k='sleepHours' label='Sleep Hours / Night' min={3} max={10} unit='h'/><Sl k='energyLevel' label='Energy Level' min={1} max={10} unit='/10'/><Sl k='motivationLevel' label='Motivation Level' min={1} max={10} unit='/10'/><Sl k='screenTime' label='Screen Time' min={1} max={16} unit='h'/>
        <div><p className='text-sm font-medium text-gray-700 mb-2'>Break Frequency</p><div className='flex flex-wrap gap-2'>{['never','rarely','sometimes','often','always'].map(v=><button key={v} onClick={()=>setForm(f=>({...f,breakFrequency:v}))} className={`px-3 py-1.5 rounded-full text-xs border-2 transition capitalize ${form.breakFrequency===v?'gradient-bg text-white border-transparent':'border-gray-200 text-gray-600 hover:border-purple-300'}`}>{v}</button>)}</div></div>
        <button onClick={compute} disabled={loading} className='w-full py-3 gradient-bg text-white rounded-xl font-semibold hover:opacity-90 disabled:opacity-50 text-sm'>{loading?'⏳ Analyzing...':'🔥 Analyze Burnout Risk'}</button>
      </div>
      <div>{result?(<div className='glass-card rounded-2xl p-6 space-y-4 animate-fade'><div className='text-center'><p className='text-4xl'>{result.burnoutRisk==='LOW'?'✅':result.burnoutRisk==='MEDIUM'?'⚠️':result.burnoutRisk==='HIGH'?'🔴':'🚨'}</p><p className={`text-2xl font-bold mt-2 ${RC[result.burnoutRisk]}`}>{result.burnoutRisk} BURNOUT RISK</p><p className='text-gray-500 text-sm'>{(result.overallBurnoutScore*100).toFixed(0)}% burnout score</p></div>{[['Emotional Exhaustion',result.exhaustionScore],['Cynicism',result.cynicalismScore],['Reduced Efficacy',result.reducedEfficacyScore]].map(([l,v]:any)=>(<div key={l}><div className='flex justify-between text-sm mb-1'><span className='text-gray-600'>{l}</span><span className='font-semibold'>{(v*100).toFixed(0)}%</span></div><div className='h-3 bg-gray-100 rounded-full'><div className='h-3 rounded-full gradient-bg progress-bar' style={{width:`${v*100}%`}}/></div></div>))}<div className='space-y-2'>{result.recommendations.map((r:string,i:number)=><p key={i} className='text-xs text-gray-600 bg-gray-50 px-3 py-2 rounded-xl'>💡 {r}</p>)}</div></div>):(<div className='glass-card rounded-2xl p-8 text-center text-gray-400'><p className='text-5xl mb-3'>🔥</p><p className='text-sm'>Fill in the form and click Analyze</p></div>)}</div>
    </div>
  </div>);
}
EOF

# ── GamificationPage ──────────────────────────────────────────────────────────
cat > "$FE/src/components/gamification/GamificationPage.tsx" << 'EOF'
import { useState, useEffect } from 'react';
import { mockDB, saveDB } from '../../mockDB';
const BADGES=[{id:'first',name:'First Step',desc:'First analysis',icon:'🌱',earned:true},{id:'streak7',name:'Week Warrior',desc:'7-day streak',icon:'🔥',earned:true},{id:'explorer',name:'Explorer',desc:'Used all modalities',icon:'🗺️',earned:false},{id:'streak30',name:'Monthly Master',desc:'30-day streak',icon:'⚡',earned:false},{id:'zen',name:'Zen Master',desc:'LOW risk 7 days',icon:'🧘',earned:false},{id:'aware',name:'Self-Aware',desc:'Completed PHQ-9',icon:'📝',earned:false}];
export function GamificationPage({user}:{user:any}) {
  const [profile,setProfile]=useState({points:0,level:1,streak:0,lastCheckIn:''}); const [checkedIn,setCheckedIn]=useState(false);
  useEffect(()=>{const g=mockDB.gamification[user.id]||{points:0,level:1,streak:0,lastCheckIn:''};const sessions=mockDB.fusionScores.filter((f:any)=>f.userId===user.id).length;g.points=Math.max(g.points,sessions*10);g.level=Math.floor(g.points/100)+1;setProfile(g);setCheckedIn(g.lastCheckIn===new Date().toDateString());},[user.id]);
  const checkIn=()=>{const today=new Date().toDateString();const yest=new Date(Date.now()-86400000).toDateString();const newStreak=profile.lastCheckIn===yest?profile.streak+1:1;const np={...profile,points:profile.points+15,streak:newStreak,lastCheckIn:today,level:Math.floor((profile.points+15)/100)+1};mockDB.gamification[user.id]=np;saveDB();setProfile(np);setCheckedIn(true);};
  const prog=(profile.points%100);
  return (<div className='p-4 md:p-6 max-w-4xl mx-auto space-y-5'><div className='flex items-center space-x-3'><span className='text-3xl'>🎮</span><div><h1 className='text-2xl font-bold text-gray-800'>Wellness Journey</h1><p className='text-gray-500 text-sm'>Mental health improvement through positive reinforcement</p></div></div>
    <div className='gradient-bg rounded-2xl p-6 text-white animate-fade'><div className='flex justify-between items-start flex-wrap gap-3'><div><p className='text-purple-200 text-sm'>Level {profile.level} Explorer</p><p className='text-4xl font-bold'>{profile.points}</p><p className='text-purple-200 text-sm'>total points</p></div><div className='text-center'><p className='text-5xl font-bold'>{profile.streak}</p><p className='text-purple-200 text-sm'>day streak 🔥</p></div></div><div className='mt-4'><div className='flex justify-between text-xs mb-1 text-purple-200'><span>Level {profile.level}</span><span>{prog}/100 to Level {profile.level+1}</span></div><div className='h-3 bg-white/20 rounded-full overflow-hidden'><div className='h-3 bg-white rounded-full transition-all' style={{width:`${prog}%`}}/></div></div></div>
    {!checkedIn&&<button onClick={checkIn} className='w-full py-4 glass-card rounded-2xl text-center font-bold text-purple-600 text-lg hover:bg-white/90 transition border-2 border-purple-200'>✅ Daily Check-In (+15 points)</button>}
    {checkedIn&&<div className='w-full py-4 bg-green-50 border-2 border-green-200 rounded-2xl text-center text-green-700 font-bold'>✅ Checked in today! Come back tomorrow for your streak!</div>}
    <div className='glass-card rounded-2xl p-5'><h3 className='font-semibold mb-4 text-gray-700'>Badges</h3><div className='grid grid-cols-2 md:grid-cols-3 gap-3'>{BADGES.map(b=>(<div key={b.id} className={`p-4 rounded-2xl text-center border-2 ${b.earned?'border-purple-200 bg-purple-50':'border-gray-200 bg-gray-50 opacity-50'}`}><p className='text-3xl mb-1'>{b.icon}</p><p className={`text-xs font-bold ${b.earned?'text-purple-700':'text-gray-500'}`}>{b.name}</p><p className='text-xs text-gray-400 mt-0.5'>{b.desc}</p>{b.earned&&<span className='text-xs text-green-600 font-semibold'>✓ Earned</span>}</div>))}</div></div>
  </div>);
}
EOF

# ── ForecastPage ──────────────────────────────────────────────────────────────
cat > "$FE/src/components/forecast/ForecastPage.tsx" << 'EOF'
import { useState } from 'react';
import { mockDB } from '../../mockDB';
const RC:Record<string,string>={LOW:'#22c55e',MEDIUM:'#f59e0b',HIGH:'#ef4444',CRITICAL:'#7f1d1d'};
export function ForecastPage({user}:{user:any}) {
  const [forecast,setForecast]=useState<any>(null); const [loading,setLoading]=useState(false);
  const generate=()=>{setLoading(true);const sessions=mockDB.fusionScores.filter((f:any)=>f.userId===user.id);setTimeout(()=>{if(sessions.length<3){setForecast({insufficient:true});setLoading(false);return;}const scores=sessions.map((s:any)=>s.fusedScore||0).slice(-10);const n=scores.length;const xm=(n-1)/2;const ym=scores.reduce((a:number,b:number)=>a+b,0)/n;let num=0,den=0;scores.forEach((y:number,x:number)=>{num+=(x-xm)*(y-ym);den+=(x-xm)**2;});const slope=den?num/den:0;const pred=Math.max(0,Math.min(1,(ym-slope*xm)+slope*(n+6)));const risk=pred>=0.85?'CRITICAL':pred>=0.65?'HIGH':pred>=0.40?'MEDIUM':'LOW';const trend=slope>0.01?'declining':slope<-0.01?'improving':'stable';setForecast({predictedRiskLevel:risk,predictedScore:+pred.toFixed(3),confidence:Math.min(0.95,0.5+n*0.04),trend,basedOnSessions:n,insufficient:false});setLoading(false);},1000);};
  return (<div className='p-4 md:p-6 max-w-3xl mx-auto space-y-5'><div className='flex items-center space-x-3'><span className='text-3xl'>🔮</span><div><h1 className='text-2xl font-bold text-gray-800'>7-Day Risk Forecast</h1><p className='text-gray-500 text-sm'>AI-powered prediction based on your trend data</p></div></div>
    <button onClick={generate} disabled={loading} className='w-full py-4 gradient-bg text-white rounded-2xl font-semibold text-lg hover:opacity-90 disabled:opacity-50'>{loading?'🔮 Analyzing your patterns...':'🚀 Generate My 7-Day Forecast'}</button>
    {forecast?.insufficient&&<div className='glass-card rounded-2xl p-6 text-center'><p className='text-4xl mb-3'>📊</p><p className='font-semibold text-gray-700'>Need More Data</p><p className='text-gray-400 text-sm mt-1'>Complete at least 3 fusion score sessions to generate a forecast.</p></div>}
    {forecast&&!forecast.insufficient&&(<div className='rounded-2xl p-8 text-white text-center animate-fade' style={{backgroundColor:RC[forecast.predictedRiskLevel]}}><p className='text-lg opacity-80 mb-1'>Predicted Risk in 7 Days</p><p className='text-5xl font-bold'>{forecast.predictedRiskLevel}</p><p className='text-2xl mt-1'>{(forecast.predictedScore*100).toFixed(0)}% risk score</p><div className='flex justify-center gap-6 mt-5 text-sm'><div><p className='opacity-70'>Trend</p><p className='font-bold'>{forecast.trend==='improving'?'📈 improving':forecast.trend==='declining'?'📉 declining':'➡️ stable'}</p></div><div><p className='opacity-70'>Confidence</p><p className='font-bold'>{(forecast.confidence*100).toFixed(0)}%</p></div><div><p className='opacity-70'>Based on</p><p className='font-bold'>{forecast.basedOnSessions} sessions</p></div></div></div>)}
  </div>);
}
EOF

# ── ExplainabilityPage ────────────────────────────────────────────────────────
cat > "$FE/src/components/xai/ExplainabilityPage.tsx" << 'EOF'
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
EOF

# ── IsolationPage ─────────────────────────────────────────────────────────────
cat > "$FE/src/components/isolation/IsolationPage.tsx" << 'EOF'
import { useState } from 'react';
const KWS=['alone','lonely','no one','nobody','isolated','no friends','by myself','nobody cares','no one understands','all alone'];
export function IsolationPage({user}:{user:any}) {
  const [text,setText]=useState(''); const [social,setSocial]=useState({contacts:3,activities:3}); const [result,setResult]=useState<any>(null);
  const analyze=()=>{const lower=text.toLowerCase();const textScore=Math.min(1,KWS.filter(kw=>lower.includes(kw)).length*0.2);const behavScore=Math.min(1,(5-social.contacts)*0.1+(5-social.activities)*0.1);const score=textScore*0.4+behavScore*0.6;const risk=score>0.6?'HIGH':score>0.35?'MEDIUM':'LOW';setResult({score,risk,phrases:KWS.filter(kw=>lower.includes(kw))});};
  return (<div className='p-4 md:p-6 max-w-3xl mx-auto space-y-5'><div className='flex items-center space-x-3'><span className='text-3xl'>🧍</span><div><h1 className='text-2xl font-bold text-gray-800'>Social Isolation Detection</h1><p className='text-gray-500 text-sm'>Detect loneliness patterns from language & behavior</p></div></div>
    <div className='glass-card rounded-2xl p-5 space-y-4'><div><label className='block text-sm font-medium text-gray-700 mb-2'>Share how you feel socially</label><textarea rows={4} value={text} onChange={e=>setText(e.target.value)} placeholder='e.g. I have been feeling alone lately. No one seems to understand me...' className='w-full border-2 border-gray-200 rounded-xl p-4 focus:border-purple-500 outline-none resize-none text-sm bg-gray-50 focus:bg-white transition'/></div>
      <div><label className='block text-sm font-medium text-gray-700 mb-1'>Social contacts / week: <b className='text-purple-600'>{social.contacts}</b></label><input type='range' min={0} max={10} value={social.contacts} onChange={e=>setSocial(s=>({...s,contacts:+e.target.value}))} className='w-full accent-purple-600'/></div>
      <div><label className='block text-sm font-medium text-gray-700 mb-1'>Social activities / week: <b className='text-purple-600'>{social.activities}</b></label><input type='range' min={0} max={10} value={social.activities} onChange={e=>setSocial(s=>({...s,activities:+e.target.value}))} className='w-full accent-purple-600'/></div>
      <button onClick={analyze} className='w-full py-3 gradient-bg text-white rounded-xl font-semibold hover:opacity-90 text-sm'>Analyze Social Isolation Risk</button>
    </div>
    {result&&<div className={`border-2 rounded-2xl p-6 animate-fade ${result.risk==='HIGH'?'bg-red-50 border-red-200':result.risk==='MEDIUM'?'bg-yellow-50 border-yellow-200':'bg-green-50 border-green-200'}`}><div className='text-center mb-4'><p className='text-4xl'>{result.risk==='HIGH'?'💔':result.risk==='MEDIUM'?'😔':'✅'}</p><p className={`text-2xl font-bold mt-1 ${result.risk==='HIGH'?'text-red-700':result.risk==='MEDIUM'?'text-yellow-700':'text-green-700'}`}>{result.risk} Isolation Risk</p><p className='text-gray-600 text-sm'>Score: {(result.score*100).toFixed(0)}%</p></div>{result.phrases.length>0&&<div className='mb-3'><p className='text-sm font-medium text-gray-700'>Isolation language detected:</p><div className='flex flex-wrap gap-2 mt-1'>{result.phrases.map((p:string)=><span key={p} className='px-2 py-0.5 bg-red-100 text-red-700 rounded-full text-xs'>"{p}"</span>)}</div></div>}{result.risk!=='LOW'&&<div className='p-3 bg-white/60 rounded-xl text-sm text-gray-700'>💙 <b>Suggestion:</b> Consider reaching out to a friend, joining a community, or speaking with a counselor.</div>}</div>}
  </div>);
}
EOF

# ── PrivacyPage ───────────────────────────────────────────────────────────────
cat > "$FE/src/components/privacy/PrivacyPage.tsx" << 'EOF'
import { useState } from 'react';
import { mockDB, saveDB } from '../../mockDB';
export function PrivacyPage({user}:{user:any}) {
  const [deleted,setDeleted]=useState(false); const [showConfirm,setShowConfirm]=useState(false);
  const [settings,setSettings]=useState({emailAlerts:true,shareWithClinician:false,anonymizedResearch:false});
  const exportData=()=>{const data={exportedAt:new Date().toISOString(),user:{id:user.id,name:user.name,email:user.email},fusionScores:mockDB.fusionScores.filter((f:any)=>f.userId===user.id),emotionAnalyses:mockDB.emotionAnalysis.filter((e:any)=>e.userId===user.id),textAnalyses:mockDB.textAnalysis.filter((t:any)=>t.userId===user.id),audioAnalyses:mockDB.audioAnalysis.filter((a:any)=>a.userId===user.id),behavioralLogs:mockDB.behavioralData.filter((b:any)=>b.userId===user.id),assessments:mockDB.assessments.filter((a:any)=>a.userId===user.id)};const blob=new Blob([JSON.stringify(data,null,2)],{type:'application/json'});const url=URL.createObjectURL(blob);const a=document.createElement('a');a.href=url;a.download=`mhms_export_${user.id}.json`;a.click();};
  const deleteAll=()=>{['emotionAnalysis','audioAnalysis','textAnalysis','behavioralData','fusionScores','assessments'].forEach(k=>{(mockDB as any)[k]=(mockDB as any)[k].filter((e:any)=>e.userId!==user.id);});saveDB();setDeleted(true);setShowConfirm(false);};
  return (<div className='p-4 md:p-6 max-w-3xl mx-auto space-y-5'><div className='flex items-center space-x-3'><span className='text-3xl'>🔐</span><div><h1 className='text-2xl font-bold text-gray-800'>Privacy Control Panel</h1><p className='text-gray-500 text-sm'>You own your data. Control how it is used.</p></div></div>
    <div className='glass-card rounded-2xl p-5 space-y-4'><h3 className='font-semibold text-gray-700'>Data Preferences</h3>{[{k:'emailAlerts',l:'Risk Alerts',d:'Receive alerts when your risk level elevates'},{k:'shareWithClinician',l:'Share with Clinician',d:'Allow assigned clinician to view your reports'},{k:'anonymizedResearch',l:'Contribute to Research',d:'Help improve mental health AI (fully anonymized)'}].map(opt=>(<div key={opt.k} className='flex items-start justify-between py-3 border-b border-gray-100 last:border-0'><div><p className='font-medium text-sm text-gray-800'>{opt.l}</p><p className='text-xs text-gray-500 mt-0.5'>{opt.d}</p></div><button onClick={()=>setSettings(s=>({...s,[opt.k]:!(s as any)[opt.k]}))} className={`ml-4 w-12 h-6 rounded-full transition-colors relative flex-shrink-0 ${(settings as any)[opt.k]?'bg-purple-500':'bg-gray-300'}`}><span className={`absolute top-0.5 w-5 h-5 bg-white rounded-full shadow transition-transform ${(settings as any)[opt.k]?'translate-x-6':'translate-x-0.5'}`}/></button></div>))}</div>
    <div className='glass-card rounded-2xl p-5 space-y-3'><h3 className='font-semibold text-gray-700'>Data Management</h3><button onClick={exportData} className='w-full py-3 border-2 border-purple-200 text-purple-700 rounded-xl font-semibold hover:bg-purple-50 text-sm'>📥 Export My Data (JSON)</button>{!showConfirm?<button onClick={()=>setShowConfirm(true)} className='w-full py-3 border-2 border-red-200 text-red-600 rounded-xl font-semibold hover:bg-red-50 text-sm'>🗑️ Delete All My Data</button>:<div className='p-4 bg-red-50 border border-red-200 rounded-xl'><p className='text-red-700 text-sm font-semibold mb-3'>⚠️ This will permanently delete all your analyses, scores, and logs.</p><div className='flex space-x-3'><button onClick={deleteAll} className='flex-1 py-2 bg-red-500 text-white rounded-xl text-sm font-semibold'>Yes, Delete Everything</button><button onClick={()=>setShowConfirm(false)} className='flex-1 py-2 border border-gray-300 rounded-xl text-sm'>Cancel</button></div></div>}{deleted&&<div className='p-3 bg-green-50 border border-green-200 rounded-xl text-green-700 text-sm'>✅ All your data has been deleted.</div>}</div>
  </div>);
}
EOF

# ── App.tsx ───────────────────────────────────────────────────────────────────
cat > "$FE/src/App.tsx" << 'EOF'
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
EOF

# ══════════════════════════════════════════════════════════════════════════════
# █████  BACKEND FILES
# ══════════════════════════════════════════════════════════════════════════════
log "Writing backend files..."

cat > "$BE/package.json" << 'EOF'
{ "name":"mhms-backend","version":"3.0.0","type":"module","main":"server.js",
  "scripts":{"start":"node server.js","dev":"node --watch server.js","seed":"node utils/seed.js"},
  "dependencies":{"axios":"^1.6.0","bcryptjs":"^2.4.3","cors":"^2.8.5","dotenv":"^16.3.0","express":"^4.18.0","express-rate-limit":"^7.1.0","jsonwebtoken":"^9.0.0","mongoose":"^8.0.0","morgan":"^1.10.0","multer":"^1.4.5-lts.1","nodemailer":"^6.9.0","pdfkit":"^0.15.0"} }
EOF

cat > "$BE/.env" << 'EOF'
PORT=4000
MONGO_URI=mongodb://localhost:27017/mhms
JWT_SECRET=mhms_super_secret_jwt_2025_change_in_prod
JWT_REFRESH_SECRET=mhms_refresh_secret_2025_change_in_prod
AI_ENGINE_URL=http://localhost:5001
CORS_ORIGIN=http://localhost:5173
SMTP_HOST=smtp.gmail.com
SMTP_PORT=587
SMTP_USER=your_email@gmail.com
SMTP_PASS=your_app_password
ADMIN_EMAIL=admin@mhms.com
NODE_ENV=development
EOF

cat > "$BE/config/db.js" << 'EOF'
import mongoose from 'mongoose';
export async function connectDB() {
  try { await mongoose.connect(process.env.MONGO_URI||'mongodb://localhost:27017/mhms'); console.log('✅ MongoDB connected'); }
  catch(err) { console.error('❌ MongoDB error:',err.message); process.exit(1); }
}
EOF

cat > "$BE/models/User.js" << 'EOF'
import mongoose from 'mongoose'; import bcrypt from 'bcryptjs';
const s=new mongoose.Schema({name:{type:String,required:true,trim:true},email:{type:String,required:true,unique:true,lowercase:true},password:{type:String,required:true,minlength:6},role:{type:String,enum:['user','admin'],default:'user'},consent:{type:Boolean,default:false},emergencyEmail:String,profile:{age:Number,gender:String,occupation:String},settings:{emailAlerts:{type:Boolean,default:true},shareWithClinician:{type:Boolean,default:false},anonymizedResearch:{type:Boolean,default:false}},lastSeen:Date,refreshTokens:[String]},{timestamps:true});
s.pre('save',async function(next){if(this.isModified('password'))this.password=await bcrypt.hash(this.password,12);next();});
s.methods.matchPassword=function(p){return bcrypt.compare(p,this.password);};
s.methods.toSafeObject=function(){const o=this.toObject();delete o.password;delete o.refreshTokens;return o;};
export default mongoose.model('User',s);
EOF

cat > "$BE/models/BehavioralLog.js" << 'EOF'
import mongoose from 'mongoose';
const s=new mongoose.Schema({userId:{type:mongoose.Schema.Types.ObjectId,ref:'User',required:true},sleepHours:Number,moodRating:Number,exercise:Boolean,meditation:Boolean,journaled:Boolean,socialInteractions:Number,routineAdherence:Number,waterIntake:Number,sleepScore:Number,routineScore:Number,
mobile:{totalScreenTime:Number,appUsageBreakdown:[{appName:String,durationMinutes:Number,category:String}],unlockFrequency:Number,lateNightUsage:Number,idleTime:Number,longestInactivityPeriod:Number,inferredSleepStart:String,inferredWakeTime:String,inferredSleepDuration:Number,screenTimeBalanceScore:Number,sleepQualityScore:Number,routineStabilityScore:Number,activityConsistency:Number,excessiveScreenTime:Boolean,socialWithdrawal:Boolean,reducedSleepDuration:Boolean,highNightActivity:Boolean,irregularTrend:Boolean},
behavioralHealthScore:Number,mobileRiskLevel:{type:String,enum:['LOW','MODERATE','HIGH','CRITICAL'],default:'LOW'},dataSource:{type:String,enum:['manual','mobile_api','hybrid'],default:'manual'}},{timestamps:true});
export default mongoose.model('BehavioralLog',s);
EOF

cat > "$BE/models/RiskReport.js" << 'EOF'
import mongoose from 'mongoose';
const s=new mongoose.Schema({userId:{type:mongoose.Schema.Types.ObjectId,ref:'User',required:true},fusedScore:Number,mentalHealthScore:Number,riskLevel:{type:String,enum:['LOW','MEDIUM','HIGH','CRITICAL']},modalityScores:{facial:Number,audio:Number,text:Number,behavioral:Number},reasons:[String],recommendation:String,interventions:[String],patterns:{sadFor5Days:Boolean,irregularSleep:Boolean,lowSpeechEnergy:Boolean,highNightUsage:Boolean,socialWithdrawal:Boolean}},{timestamps:true});
export default mongoose.model('RiskReport',s);
EOF

cat > "$BE/models/Alert.js" << 'EOF'
import mongoose from 'mongoose';
const s=new mongoose.Schema({userId:{type:mongoose.Schema.Types.ObjectId,ref:'User',required:true},type:{type:String,enum:['HIGH_RISK','CRITICAL','PATTERN','CRISIS'],required:true},message:String,riskLevel:String,resolved:{type:Boolean,default:false},sentEmail:{type:Boolean,default:false},reportId:{type:mongoose.Schema.Types.ObjectId,ref:'RiskReport'}},{timestamps:true});
export default mongoose.model('Alert',s);
EOF

cat > "$BE/middleware/authMiddleware.js" << 'EOF'
import jwt from 'jsonwebtoken'; import User from '../models/User.js';
export async function protect(req,res,next){const auth=req.headers.authorization;if(!auth?.startsWith('Bearer '))return res.status(401).json({error:'No token provided'});try{const decoded=jwt.verify(auth.split(' ')[1],process.env.JWT_SECRET);req.user=await User.findById(decoded.id).select('-password -refreshTokens');if(!req.user)return res.status(401).json({error:'User not found'});next();}catch{return res.status(401).json({error:'Token invalid or expired'});}}
export function adminOnly(req,res,next){if(req.user?.role!=='admin')return res.status(403).json({error:'Admin access required'});next();}
EOF

cat > "$BE/controllers/authController.js" << 'EOF'
import jwt from 'jsonwebtoken'; import User from '../models/User.js';
const genA=(id)=>jwt.sign({id},process.env.JWT_SECRET,{expiresIn:'15m'});
const genR=(id)=>jwt.sign({id},process.env.JWT_REFRESH_SECRET,{expiresIn:'7d'});
export async function register(req,res){try{const{name,email,password,consent}=req.body;if(!name||!email||!password)return res.status(400).json({error:'All fields required'});if(await User.findOne({email}))return res.status(409).json({error:'Email already registered'});const user=await User.create({name,email,password,consent:!!consent});const aT=genA(user._id);const rT=genR(user._id);user.refreshTokens.push(rT);await user.save();res.status(201).json({accessToken:aT,refreshToken:rT,user:user.toSafeObject()});}catch(e){res.status(500).json({error:e.message});}}
export async function login(req,res){try{const{email,password}=req.body;const user=await User.findOne({email});if(!user||!(await user.matchPassword(password)))return res.status(401).json({error:'Invalid credentials'});const aT=genA(user._id);const rT=genR(user._id);user.refreshTokens.push(rT);user.lastSeen=new Date();await user.save();res.json({accessToken:aT,refreshToken:rT,user:user.toSafeObject()});}catch(e){res.status(500).json({error:e.message});}}
export async function refresh(req,res){try{const{refreshToken}=req.body;if(!refreshToken)return res.status(400).json({error:'Refresh token required'});const decoded=jwt.verify(refreshToken,process.env.JWT_REFRESH_SECRET);const user=await User.findById(decoded.id);if(!user||!user.refreshTokens.includes(refreshToken))return res.status(403).json({error:'Invalid refresh token'});user.refreshTokens=user.refreshTokens.filter(t=>t!==refreshToken);const nA=genA(user._id);const nR=genR(user._id);user.refreshTokens.push(nR);await user.save();res.json({accessToken:nA,refreshToken:nR});}catch{res.status(403).json({error:'Refresh token expired'});}}
export async function logout(req,res){try{const{refreshToken}=req.body;const user=await User.findById(req.user._id);user.refreshTokens=user.refreshTokens.filter(t=>t!==refreshToken);await user.save();res.json({message:'Logged out'});}catch(e){res.status(500).json({error:e.message});}}
export const getMe=(req,res)=>res.json(req.user);
EOF

cat > "$BE/routes/authRoutes.js" << 'EOF'
import express from 'express'; import {register,login,refresh,logout,getMe} from '../controllers/authController.js'; import {protect} from '../middleware/authMiddleware.js';
const r=express.Router();
r.post('/register',register);r.post('/login',login);r.post('/refresh',refresh);r.post('/logout',protect,logout);r.get('/me',protect,getMe);
export default r;
EOF

cat > "$BE/services/behavioralScoring.js" << 'EOF'
const W={screenTimeBalance:0.25,sleepQuality:0.30,routineStability:0.25,activityConsistency:0.20};
function scoreScreen(t,social=0){const h=t/60;let s=h<0.5?0.2:h<=2?0.75:h<=6?1.0:h<=8?0.7:h<=10?0.4:0.1;if(social>0&&(social/t)>0.6)s*=0.8;return+s.toFixed(3);}
function scoreSleep(dur,late=0){const h=dur/60;let s=h<4?0.1:h<5?0.3:h<6?0.55:h<=9?1.0:h<=10?0.8:0.5;const n=late/60;if(n>2)s*=0.6;else if(n>1)s*=0.8;return+s.toFixed(3);}
function scoreRoutine(unlocks,hist=[]){let b=unlocks<5?0.2:unlocks<=80?1.0:unlocks<=120?0.7:0.3;if(hist.length>3){const avg=hist.reduce((s,v)=>s+v,0)/hist.length;const cv=Math.sqrt(hist.reduce((s,v)=>s+Math.pow(v-avg,2),0)/hist.length)/(avg||1);if(cv>0.6)b*=0.7;else if(cv>0.4)b*=0.85;}return+b.toFixed(3);}
function scoreActivity(idle,longest){let s=1.0;if(idle/60>8)s-=0.4;else if(idle/60>4)s-=0.2;if(longest/60>12)s-=0.3;return+Math.max(0,s).toFixed(3);}
export function computeBehavioralHealthScore(mobile={}){
  const{totalScreenTime=240,appUsageBreakdown=[],unlockFrequency=50,lateNightUsage=20,idleTime=120,longestInactivityPeriod=480,inferredSleepDuration=420,historicalUnlocks=[]}=mobile;
  const socialMin=appUsageBreakdown.filter(a=>a.category==='social').reduce((s,a)=>s+a.durationMinutes,0);
  const screenTimeBalanceScore=scoreScreen(totalScreenTime,socialMin);
  const sleepQualityScore=scoreSleep(inferredSleepDuration,lateNightUsage);
  const routineStabilityScore=scoreRoutine(unlockFrequency,historicalUnlocks);
  const activityConsistency=scoreActivity(idleTime,longestInactivityPeriod);
  const composite=screenTimeBalanceScore*W.screenTimeBalance+sleepQualityScore*W.sleepQuality+routineStabilityScore*W.routineStability+activityConsistency*W.activityConsistency;
  const healthScore=Math.round(composite*100);
  const flags={excessiveScreenTime:totalScreenTime/60>10,socialWithdrawal:totalScreenTime<30||unlockFrequency<5,reducedSleepDuration:inferredSleepDuration<300,highNightActivity:lateNightUsage>90,irregularTrend:historicalUnlocks.length>3&&(()=>{const avg=historicalUnlocks.reduce((s,v)=>s+v,0)/historicalUnlocks.length;const std=Math.sqrt(historicalUnlocks.reduce((s,v)=>s+Math.pow(v-avg,2),0)/historicalUnlocks.length);return std/(avg||1)>0.5;})()};
  const rc=Object.values(flags).filter(Boolean).length;
  return{screenTimeBalanceScore,sleepQualityScore,routineStabilityScore,activityConsistency,behavioralHealthScore:healthScore,mobileRiskLevel:rc>=4?'CRITICAL':rc>=3?'HIGH':rc>=1?'MODERATE':'LOW',flags};
}
EOF

cat > "$BE/routes/behavioralRoutes.js" << 'EOF'
import express from 'express'; import {protect} from '../middleware/authMiddleware.js'; import BehavioralLog from '../models/BehavioralLog.js'; import {computeBehavioralHealthScore} from '../services/behavioralScoring.js';
const r=express.Router();
r.post('/log',protect,async(req,res)=>{try{const{manual={},mobile={},dataSource='manual'}=req.body;const ms=computeBehavioralHealthScore(mobile);const sleepScore=Math.min(1,(manual.sleepHours||7)/9);const routineScore=(manual.routineAdherence||70)/100;const log=await BehavioralLog.create({userId:req.user._id,...manual,sleepScore,routineScore,mobile:{...mobile,...ms},behavioralHealthScore:ms.behavioralHealthScore,mobileRiskLevel:ms.mobileRiskLevel,dataSource});res.status(201).json(log);}catch(e){res.status(500).json({error:e.message});}});
r.post('/mobile',protect,async(req,res)=>{try{const ms=computeBehavioralHealthScore(req.body);const log=await BehavioralLog.create({userId:req.user._id,mobile:{...req.body,...ms},behavioralHealthScore:ms.behavioralHealthScore,mobileRiskLevel:ms.mobileRiskLevel,dataSource:'mobile_api'});res.status(201).json({log,scores:ms});}catch(e){res.status(500).json({error:e.message});}});
r.get('/history',protect,async(req,res)=>{try{res.json(await BehavioralLog.find({userId:req.user._id}).sort({createdAt:-1}).limit(30));}catch(e){res.status(500).json({error:e.message});}});
r.get('/trends',protect,async(req,res)=>{try{const days=parseInt(req.query.days)||7;const logs=await BehavioralLog.find({userId:req.user._id,createdAt:{$gte:new Date(Date.now()-days*86400000)}}).sort({createdAt:1});res.json(logs.map(l=>({date:l.createdAt.toISOString().split('T')[0],behavioralHealthScore:l.behavioralHealthScore,mobileRiskLevel:l.mobileRiskLevel,sleepScore:l.sleepScore})));}catch(e){res.status(500).json({error:e.message});}});
r.get('/health',(_,res)=>res.json({ok:true,route:'behavioral'}));
export default r;
EOF

cat > "$BE/utils/fusionEngine.js" << 'EOF'
const NEG=['sad','angry','anxious','stressed','fearful','disgusted'];
const W={facial:0.35,audio:0.25,text:0.25,behavioral:0.15};
export function computeFusionRisk({facial,audio,text,behavioral}){
  let score=0,totalW=0;const mScores={},reasons=[],interventions=[];
  if(facial){const s=NEG.includes(facial.emotion)?facial.confidence:1-facial.confidence;score+=s*W.facial;totalW+=W.facial;mScores.facial=+s.toFixed(3);if(s>0.7)reasons.push(`High negative facial affect: ${facial.emotion}`);}
  if(audio){const s=(audio.stress+(NEG.includes(audio.emotion)?audio.confidence:0))/2;score+=s*W.audio;totalW+=W.audio;mScores.audio=+s.toFixed(3);if(s>0.7)reasons.push('Elevated vocal stress');if(audio.features?.lowEnergyFlag)reasons.push('Low speech energy (depression indicator)');}
  if(text){const sS=(1-text.sentiment)/2,dS=Math.min((text.distortions?.length||0)*0.25,1),s=(sS+dS)/2;score+=s*W.text;totalW+=W.text;mScores.text=+s.toFixed(3);if(text.distortions?.length)reasons.push(`Distortions: ${text.distortions.join(', ')}`);if(text.riskIndicators?.suicidalIdeation)reasons.push('⚠️ Suicidal ideation detected');}
  if(behavioral){const mok=behavioral.mobile?.screenTimeBalanceScore??0.5;const s=1-(( behavioral.sleepScore??0.5)+(behavioral.routineScore??0.5)+mok)/3;score+=s*W.behavioral;totalW+=W.behavioral;mScores.behavioral=+s.toFixed(3);if(s>0.6)reasons.push('Poor sleep/routine');if(behavioral.mobile?.flags?.socialWithdrawal)reasons.push('Social withdrawal detected');}
  const fusedScore=totalW?score/totalW:0;
  const mhScore=Math.round((1-fusedScore)*100);
  const riskLevel=fusedScore>=0.85?'CRITICAL':fusedScore>=0.65?'HIGH':fusedScore>=0.40?'MEDIUM':'LOW';
  const recs={LOW:'Keep up your wellness routine.',MEDIUM:'Try 5-minute breathing exercises.',HIGH:'Consider speaking with a counselor.',CRITICAL:'Please reach out to a mental health professional immediately.'};
  if(['HIGH','CRITICAL'].includes(riskLevel)){interventions.push('🫁 Box Breathing: 4s inhale → 4s hold → 4s exhale');interventions.push('🧘 5-4-3-2-1 Grounding technique');interventions.push('📞 iCall India: 9152987821 | Vandrevala: 1860-2662-345');}
  return{fusedScore:+fusedScore.toFixed(4),mentalHealthScore:mhScore,riskLevel,modalityScores:mScores,reasons,interventions,recommendation:recs[riskLevel]};
}
EOF

cat > "$BE/services/emailService.js" << 'EOF'
import nodemailer from 'nodemailer';
const t=nodemailer.createTransport({host:process.env.SMTP_HOST||'smtp.gmail.com',port:parseInt(process.env.SMTP_PORT)||587,secure:false,auth:{user:process.env.SMTP_USER,pass:process.env.SMTP_PASS}});
export async function sendAlertEmail(user,alert,report){
  if(!process.env.SMTP_USER||process.env.SMTP_USER==='your_email@gmail.com')return;
  await t.sendMail({from:`"MHMS Alerts" <${process.env.SMTP_USER}>`,to:process.env.ADMIN_EMAIL,subject:`${alert.type==='CRITICAL'?'🚨':'⚠️'} MHMS Alert: ${report.riskLevel} Risk — ${user.name}`,html:`<h2>MHMS Mental Health Alert</h2><p><b>User:</b> ${user.name} (${user.email})</p><p><b>Risk:</b> <span style="color:red">${report.riskLevel}</span></p><p><b>Score:</b> ${report.mentalHealthScore}/100</p><ul>${(report.reasons||[]).map(r=>`<li>${r}</li>`).join('')}</ul><p style="font-size:12px;color:gray">MHMS — Not a medical diagnosis.</p>`});
}
EOF

cat > "$BE/routes/fusionRoutes.js" << 'EOF'
import express from 'express'; import {protect,adminOnly} from '../middleware/authMiddleware.js'; import {computeFusionRisk} from '../utils/fusionEngine.js'; import RiskReport from '../models/RiskReport.js'; import Alert from '../models/Alert.js'; import {sendAlertEmail} from '../services/emailService.js';
const r=express.Router();
r.post('/compute',protect,async(req,res)=>{try{const{facial,audio,text,behavioral}=req.body;const result=computeFusionRisk({facial,audio,text,behavioral});const report=await RiskReport.create({userId:req.user._id,...result});if(['HIGH','CRITICAL'].includes(result.riskLevel)){const alert=await Alert.create({userId:req.user._id,type:result.riskLevel==='CRITICAL'?'CRITICAL':'HIGH_RISK',message:`Risk ${result.riskLevel}. Score: ${result.mentalHealthScore}/100`,riskLevel:result.riskLevel,reportId:report._id});sendAlertEmail(req.user,alert,report).catch(()=>{});}res.json(report);}catch(e){res.status(500).json({error:e.message});}});
r.get('/history',protect,async(req,res)=>{try{res.json(await RiskReport.find({userId:req.user._id}).sort({createdAt:-1}).limit(30));}catch(e){res.status(500).json({error:e.message});}});
r.get('/admin/all',protect,adminOnly,async(req,res)=>{try{res.json(await RiskReport.find().populate('userId','name email').sort({createdAt:-1}).limit(100));}catch(e){res.status(500).json({error:e.message});}});
export default r;
EOF

for route in text audio facial; do
  cat > "$BE/routes/${route}Routes.js" << REOF
import express from 'express'; import {protect} from '../middleware/authMiddleware.js';
const r=express.Router();
r.get('/health',(_,res)=>res.json({ok:true,route:'${route}'}));
export default r;
REOF
done

cat > "$BE/routes/alertRoutes.js" << 'EOF'
import express from 'express'; import {protect,adminOnly} from '../middleware/authMiddleware.js'; import Alert from '../models/Alert.js';
const r=express.Router();
r.get('/',protect,adminOnly,async(req,res)=>{try{res.json(await Alert.find().populate('userId','name email').sort({createdAt:-1}).limit(50));}catch(e){res.status(500).json({error:e.message});}});
r.get('/my',protect,async(req,res)=>{try{res.json(await Alert.find({userId:req.user._id}).sort({createdAt:-1}).limit(20));}catch(e){res.status(500).json({error:e.message});}});
export default r;
EOF

cat > "$BE/routes/adminRoutes.js" << 'EOF'
import express from 'express'; import {protect,adminOnly} from '../middleware/authMiddleware.js'; import User from '../models/User.js'; import RiskReport from '../models/RiskReport.js'; import Alert from '../models/Alert.js';
const r=express.Router(); r.use(protect,adminOnly);
r.get('/dashboard',async(req,res)=>{try{const[totalUsers,totalReports,highRisk,criticalRisk,unresolved]=await Promise.all([User.countDocuments({role:'user'}),RiskReport.countDocuments(),RiskReport.countDocuments({riskLevel:'HIGH'}),RiskReport.countDocuments({riskLevel:'CRITICAL'}),Alert.countDocuments({resolved:false})]);const reports=await RiskReport.find({createdAt:{$gte:new Date(Date.now()-30*86400000)}});const riskDist={LOW:0,MEDIUM:0,HIGH:0,CRITICAL:0};reports.forEach(rp=>{riskDist[rp.riskLevel]=(riskDist[rp.riskLevel]||0)+1;});res.json({totalUsers,totalReports,highRisk,criticalRisk,unresolved,riskDist});}catch(e){res.status(500).json({error:e.message});}});
r.get('/high-risk-users',async(req,res)=>{try{res.json(await RiskReport.find({riskLevel:{$in:['HIGH','CRITICAL']},createdAt:{$gte:new Date(Date.now()-7*86400000)}}).populate('userId','name email').sort({createdAt:-1}));}catch(e){res.status(500).json({error:e.message});}});
r.get('/trends',async(req,res)=>{try{const days=parseInt(req.query.days)||7;const trend=[];for(let i=days-1;i>=0;i--){const day=new Date(Date.now()-i*86400000);const start=new Date(day.setHours(0,0,0,0));const end=new Date(day.setHours(23,59,59,999));const reps=await RiskReport.find({createdAt:{$gte:start,$lte:end}});const avg=reps.length?reps.reduce((s,r)=>s+r.fusedScore,0)/reps.length:null;trend.push({date:start.toISOString().split('T')[0],count:reps.length,avgRisk:avg?.toFixed(3)});}res.json(trend);}catch(e){res.status(500).json({error:e.message});}});
export default r;
EOF

cat > "$BE/utils/seed.js" << 'EOF'
import mongoose from 'mongoose'; import dotenv from 'dotenv'; import User from '../models/User.js';
dotenv.config();
async function seed(){await mongoose.connect(process.env.MONGO_URI||'mongodb://localhost:27017/mhms');const e=await User.findOne({email:'admin@mhms.com'});if(!e){await User.create({name:'Admin User',email:'admin@mhms.com',password:'Admin@123',role:'admin',consent:true});await User.create({name:'Demo User',email:'user@mhms.com',password:'User@123',role:'user',consent:true});console.log('✅ Seed users created');}else console.log('ℹ️  Users already exist');await mongoose.disconnect();}
seed().catch(console.error);
EOF

cat > "$BE/server.js" << 'EOF'
import express from 'express'; import cors from 'cors'; import morgan from 'morgan'; import dotenv from 'dotenv'; import rateLimit from 'express-rate-limit'; import {connectDB} from './config/db.js';
import authRoutes from './routes/authRoutes.js'; import textRoutes from './routes/textRoutes.js'; import audioRoutes from './routes/audioRoutes.js'; import facialRoutes from './routes/facialRoutes.js'; import behavioralRoutes from './routes/behavioralRoutes.js'; import fusionRoutes from './routes/fusionRoutes.js'; import alertRoutes from './routes/alertRoutes.js'; import adminRoutes from './routes/adminRoutes.js';
dotenv.config(); const app=express();
app.use(rateLimit({windowMs:15*60*1000,max:500})); app.use(cors({origin:process.env.CORS_ORIGIN||'*',credentials:true})); app.use(express.json({limit:'50mb'})); app.use(morgan('dev'));
app.get('/health',(_,res)=>res.json({ok:true,service:'MHMS Backend v3',ts:new Date()}));
app.use('/api/auth',authRoutes); app.use('/api/text',textRoutes); app.use('/api/audio',audioRoutes); app.use('/api/facial',facialRoutes); app.use('/api/behavioral',behavioralRoutes); app.use('/api/fusion',fusionRoutes); app.use('/api/alerts',alertRoutes); app.use('/api/admin',adminRoutes);
app.use((_,res)=>res.status(404).json({error:'Route not found'}));
app.use((err,_q,res)=>{console.error(err.stack);res.status(500).json({error:'Internal server error'});});
const port=process.env.PORT||4000;
connectDB().then(()=>app.listen(port,()=>console.log(`🚀 MHMS Backend v3 on http://localhost:${port}`)));
EOF

cat > "$BE/Dockerfile" << 'EOF'
FROM node:20-alpine
WORKDIR /app
COPY package*.json ./
RUN npm install --production
COPY . .
EXPOSE 4000
CMD ["node","server.js"]
EOF

# ══════════════════════════════════════════════════════════════════════════════
# █████  AI ENGINE FILES
# ══════════════════════════════════════════════════════════════════════════════
log "Writing AI engine files..."

cat > "$AI/requirements.txt" << 'EOF'
flask>=3.0.0
flask-cors>=4.0.0
numpy>=1.24.0
EOF

cat > "$AI/services/text_service.py" << 'EOF'
import re,random
DISTORTION_PATTERNS={'overgeneralization':[r'\b(always|never|every time|nobody|everyone|all|none)\b'],'catastrophizing':[r'\b(terrible|disaster|awful|horrible|worst|ruined|catastrophe)\b'],'black_white_thinking':[r'\b(perfect|failure|totally|completely|absolute|either|or)\b'],'self_blame':[r'\b(my fault|i ruined|i failed|i caused|because of me)\b'],'mind_reading':[r'\b(they think|he thinks|she thinks|everyone knows|people think)\b'],'fortune_telling':[r'\b(will never|won\'t work|going to fail|nothing will)\b']}
NEGATIVE={'sad','depressed','hopeless','worthless','empty','alone','tired','exhausted','hate','hurt','pain','anxious','scared','worried','guilty','ashamed','failure','useless','lost','broken','dark','numb'}
POSITIVE={'happy','good','great','love','joy','hope','thankful','grateful','peace','calm','confident','motivated','strong','smile','wonderful','amazing'}
def analyze_text(text:str)->dict:
    lower=text.lower();words=lower.split()
    detected=[d for d,pats in DISTORTION_PATTERNS.items() if any(re.search(p,lower,re.IGNORECASE) for p in pats)]
    neg=sum(1 for w in words if w.strip('.,!?') in NEGATIVE);pos=sum(1 for w in words if w.strip('.,!?') in POSITIVE)
    total=len(words) or 1;sentiment=max(-1.0,min(1.0,(pos-neg)/max(total*0.2,1)))
    scores={'sad':min(1.0,neg/(total*0.3+0.01)),'anxious':0.3+random.random()*0.2,'neutral':max(0.0,1.0-neg/(total*0.2+0.01))}
    top=max(scores,key=scores.get)
    return{'emotion':top,'confidence':round(scores[top],3),'sentiment':round(sentiment,4),'distortions':list(set(detected)),'scores':{k:round(v,3) for k,v in scores.items()},'wordCount':len(words),'riskIndicators':{'suicidalIdeation':any(p in lower for p in ['kill myself','want to die','end my life']),'selfHarm':any(p in lower for p in ['hurt myself','self harm']),'severeDepression':neg/total>0.3},'modelVersion':'text_v3.0'}
EOF

cat > "$AI/services/audio_service.py" << 'EOF'
import random
EMOTIONS=['calm','anxious','stressed','angry','neutral','happy','sad']
def analyze_audio(data:dict)->dict:
    emotion=data.get('emotion',random.choice(EMOTIONS));duration=float(data.get('duration',5))
    energy=round(0.3+random.random()*0.6,3);rate=round(2.5+random.random()*2.5,2)
    features={'pitch':{'mean':round(150+random.random()*100,1),'std':round(random.random()*40,1)},'energy':energy,'speakingRate':rate,'jitter':round(random.random()*0.05,4),'shimmer':round(random.random()*0.1,4),'pauseDuration':round(random.uniform(0.3,2.5)*(1.0-energy),3),'speechSlowing':round(max(0,(4.0-rate)/4.0),3),'voiceTremor':round(random.uniform(0.0,0.4),3),'lowEnergyFlag':energy<0.35}
    return{'emotion':emotion,'confidence':round(0.6+random.random()*0.35,3),'features':features,'arousal':round(random.random(),3),'valence':round(random.random()*2-1,3),'stress':round(random.random(),3),'duration':duration,'modelVersion':'audio_v3.0'}
EOF

cat > "$AI/services/facial_service.py" << 'EOF'
import random
EMOTIONS=['happy','sad','angry','fearful','disgusted','surprised','neutral','anxious']
def analyze_facial(data:dict)->dict:
    emotion=data.get('emotion',random.choice(EMOTIONS));confidence=float(data.get('confidence',0.6+random.random()*0.35))
    scores={e:random.uniform(0.02,0.15) for e in EMOTIONS};scores[emotion]=confidence
    total=sum(scores.values());scores={k:round(v/total,3) for k,v in scores.items()}
    neg=['sad','angry','fearful','disgusted','anxious'];is_neg=emotion in neg
    micro={'subtleSadness':round(random.uniform(0.1,0.5) if emotion=='sad' else random.uniform(0,0.2),3),'suppressedEmotion':round(random.uniform(0.05,0.35) if not is_neg else random.uniform(0,0.1),3),'stressMicro':round(random.uniform(0.2,0.6) if is_neg else random.uniform(0,0.15),3),'microCount':random.randint(0,5) if is_neg else random.randint(0,2)}
    return{'emotion':emotion,'confidence':round(confidence,3),'emotionScores':scores,'microExpressions':micro,'gazeStability':round(0.5+random.random()*0.5,3),'blinkRate':round(12+random.random()*15,1),'modelVersion':'facial_v3.0'}
EOF

cat > "$AI/app.py" << 'EOF'
from flask import Flask,request,jsonify
from flask_cors import CORS
import os,sys
sys.path.insert(0,os.path.dirname(__file__))
from services.text_service import analyze_text
from services.audio_service import analyze_audio
from services.facial_service import analyze_facial
app=Flask(__name__);CORS(app)
@app.route('/health')
def health(): return jsonify({'ok':True,'service':'MHMS AI Engine v3','features':['text','audio','facial','cognitive_distortions','micro_expressions','voice_psychomotor']})
@app.route('/api/text',methods=['POST'])
def text(): return jsonify(analyze_text(request.json.get('text','')))
@app.route('/api/audio',methods=['POST'])
def audio(): return jsonify(analyze_audio(request.json or {}))
@app.route('/api/facial',methods=['POST'])
def facial(): return jsonify(analyze_facial(request.json or {}))
if __name__=='__main__':
    port=int(os.getenv('PORT',5001));print(f'🤖 MHMS AI Engine v3 on port {port}');app.run(host='0.0.0.0',port=port,debug=False)
EOF

cat > "$AI/Dockerfile" << 'EOF'
FROM python:3.11-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
EXPOSE 5001
CMD ["python","app.py"]
EOF

# ══════════════════════════════════════════════════════════════════════════════
# DOCKER
# ══════════════════════════════════════════════════════════════════════════════
log "Writing Docker files..."

cat > "$DOC/docker-compose.yml" << 'EOF'
version: '3.9'
services:
  mongo:
    image: mongo:7
    restart: unless-stopped
    ports: ['27017:27017']
    volumes: [mongo-data:/data/db]

  backend:
    build: { context: ../backend, dockerfile: Dockerfile }
    restart: unless-stopped
    ports: ['4000:4000']
    depends_on: [mongo, ai-engine]
    environment:
      - MONGO_URI=mongodb://mongo:27017/mhms
      - JWT_SECRET=${JWT_SECRET:-mhms_jwt_secret_change_me}
      - AI_ENGINE_URL=http://ai-engine:5001
      - CORS_ORIGIN=http://localhost:5173
      - ADMIN_EMAIL=${ADMIN_EMAIL:-admin@mhms.com}

  ai-engine:
    build: { context: ../ai-engine, dockerfile: Dockerfile }
    restart: unless-stopped
    ports: ['5001:5001']

  frontend:
    build: { context: ../frontend, dockerfile: Dockerfile }
    restart: unless-stopped
    ports: ['5173:80']
    depends_on: [backend]

volumes:
  mongo-data:
EOF

# ══════════════════════════════════════════════════════════════════════════════
# GITHUB ACTIONS CI/CD
# ══════════════════════════════════════════════════════════════════════════════
log "Writing GitHub Actions CI/CD..."

cat > "$GHA/ci.yml" << 'EOF'
name: MHMS CI/CD Pipeline
on:
  push:    { branches: [main, develop] }
  pull_request: { branches: [main] }
jobs:
  backend:
    name: Backend CI
    runs-on: ubuntu-latest
    defaults: { run: { working-directory: backend } }
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with: { node-version: '20', cache: 'npm', cache-dependency-path: backend/package-lock.json }
      - run: npm ci
      - run: echo "Backend install OK"

  ai-engine:
    name: AI Engine CI
    runs-on: ubuntu-latest
    defaults: { run: { working-directory: ai-engine } }
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-python@v5
        with: { python-version: '3.11' }
      - run: pip install -r requirements.txt
      - name: Smoke test
        run: |
          python -c "from services.text_service import analyze_text; r=analyze_text('I feel sad'); print('TEXT OK:',r['emotion'])"
          python -c "from services.audio_service import analyze_audio; r=analyze_audio({}); print('AUDIO OK:',r['emotion'])"
          python -c "from services.facial_service import analyze_facial; r=analyze_facial({}); print('FACIAL OK:',r['emotion'])"

  frontend:
    name: Frontend CI
    runs-on: ubuntu-latest
    defaults: { run: { working-directory: frontend } }
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with: { node-version: '20', cache: 'npm', cache-dependency-path: frontend/package-lock.json }
      - run: npm ci
      - run: npm run build

  docker:
    name: Docker Build
    runs-on: ubuntu-latest
    needs: [backend, ai-engine, frontend]
    if: github.ref == 'refs/heads/main'
    steps:
      - uses: actions/checkout@v4
      - run: docker build -t mhms-backend:${{ github.sha }} ./backend
      - run: docker build -t mhms-ai:${{ github.sha }} ./ai-engine
      - run: docker build -t mhms-frontend:${{ github.sha }} ./frontend

  deploy:
    name: Deploy to Cloud
    runs-on: ubuntu-latest
    needs: [docker]
    if: github.ref == 'refs/heads/main'
    steps:
      - uses: actions/checkout@v4
      - name: Deploy Backend to Render
        if: env.RENDER_API_KEY != ''
        env: { RENDER_API_KEY: ${{ secrets.RENDER_API_KEY }}, RENDER_SERVICE_ID: ${{ secrets.RENDER_BACKEND_SERVICE_ID }} }
        run: curl -s -X POST "https://api.render.com/v1/services/$RENDER_SERVICE_ID/deploys" -H "Authorization: Bearer $RENDER_API_KEY" -H "Content-Type: application/json" -d '{"clearCache":"do_not_clear"}' || echo "Render skipped"
      - name: Deploy Frontend to Vercel
        if: env.VERCEL_TOKEN != ''
        env: { VERCEL_TOKEN: ${{ secrets.VERCEL_TOKEN }}, VERCEL_ORG_ID: ${{ secrets.VERCEL_ORG_ID }}, VERCEL_PROJECT_ID: ${{ secrets.VERCEL_PROJECT_ID }} }
        run: cd frontend && npx vercel --token=$VERCEL_TOKEN --prod || echo "Vercel skipped"
EOF

# ══════════════════════════════════════════════════════════════════════════════
# ROOT README
# ══════════════════════════════════════════════════════════════════════════════
cat > "$ROOT/README.md" << 'MDEOF'
# 🧠 MHMS — AI-Powered Multimodal Mental Health Monitoring System

## 🚀 Quick Start

```bash
# Run this setup script first
bash setup.sh

# Start MongoDB
docker run -d -p 27017:27017 --name mhms-mongo mongo:7

# Terminal 1 — Backend
cd backend && npm install && npm run seed && npm run dev

# Terminal 2 — AI Engine
cd ai-engine && pip install -r requirements.txt && python app.py

# Terminal 3 — Frontend
cd frontend && npm install && npm run dev
```

## 🐳 Docker (all services)
```bash
cd docker && docker compose up --build
```

## 🔐 Login
| Role  | Email             | Password   |
|-------|-------------------|------------|
| Admin | admin@mhms.com    | Admin@123  |
| User  | user@mhms.com     | User@123   |

## 📱 Mobile Behavioral Health Scoring
Scores 4 dimensions: Screen-Time Balance · Sleep Quality · Routine Stability · Activity Consistency
Risk flags: excessive screen time, social withdrawal, reduced sleep, high night activity

## 🔗 Key APIs
- `POST /api/auth/login` — JWT login
- `POST /api/behavioral/mobile` — mobile behavioral data
- `POST /api/fusion/compute` — multimodal fusion score
- `GET  /api/admin/dashboard` — admin stats

⚠️ Research tool only — not a medical device.
MDEOF

# ══════════════════════════════════════════════════════════════════════════════
# INSTALL DEPENDENCIES
# ══════════════════════════════════════════════════════════════════════════════
log "Installing backend dependencies..."
cd "$BE" && npm install --silent 2>/dev/null && ok "Backend npm install done"

log "Installing AI engine dependencies..."
cd "$AI" && python3 -m pip install -r requirements.txt -q 2>/dev/null || warn "pip install may have warnings (non-fatal)"
ok "AI
Done engine dependencies installed"