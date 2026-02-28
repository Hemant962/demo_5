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
