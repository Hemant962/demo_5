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
