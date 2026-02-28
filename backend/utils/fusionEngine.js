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
