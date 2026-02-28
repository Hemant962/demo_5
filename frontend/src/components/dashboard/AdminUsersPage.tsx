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
