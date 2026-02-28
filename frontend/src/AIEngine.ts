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
