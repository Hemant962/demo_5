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
