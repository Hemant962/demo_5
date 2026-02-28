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
