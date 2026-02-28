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
