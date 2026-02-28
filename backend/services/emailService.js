import nodemailer from 'nodemailer';
const t=nodemailer.createTransport({host:process.env.SMTP_HOST||'smtp.gmail.com',port:parseInt(process.env.SMTP_PORT)||587,secure:false,auth:{user:process.env.SMTP_USER,pass:process.env.SMTP_PASS}});
export async function sendAlertEmail(user,alert,report){
  if(!process.env.SMTP_USER||process.env.SMTP_USER==='your_email@gmail.com')return;
  await t.sendMail({from:`"MHMS Alerts" <${process.env.SMTP_USER}>`,to:process.env.ADMIN_EMAIL,subject:`${alert.type==='CRITICAL'?'🚨':'⚠️'} MHMS Alert: ${report.riskLevel} Risk — ${user.name}`,html:`<h2>MHMS Mental Health Alert</h2><p><b>User:</b> ${user.name} (${user.email})</p><p><b>Risk:</b> <span style="color:red">${report.riskLevel}</span></p><p><b>Score:</b> ${report.mentalHealthScore}/100</p><ul>${(report.reasons||[]).map(r=>`<li>${r}</li>`).join('')}</ul><p style="font-size:12px;color:gray">MHMS — Not a medical diagnosis.</p>`});
}
