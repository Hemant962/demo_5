import random
EMOTIONS=['happy','sad','angry','fearful','disgusted','surprised','neutral','anxious']
def analyze_facial(data:dict)->dict:
    emotion=data.get('emotion',random.choice(EMOTIONS));confidence=float(data.get('confidence',0.6+random.random()*0.35))
    scores={e:random.uniform(0.02,0.15) for e in EMOTIONS};scores[emotion]=confidence
    total=sum(scores.values());scores={k:round(v/total,3) for k,v in scores.items()}
    neg=['sad','angry','fearful','disgusted','anxious'];is_neg=emotion in neg
    micro={'subtleSadness':round(random.uniform(0.1,0.5) if emotion=='sad' else random.uniform(0,0.2),3),'suppressedEmotion':round(random.uniform(0.05,0.35) if not is_neg else random.uniform(0,0.1),3),'stressMicro':round(random.uniform(0.2,0.6) if is_neg else random.uniform(0,0.15),3),'microCount':random.randint(0,5) if is_neg else random.randint(0,2)}
    return{'emotion':emotion,'confidence':round(confidence,3),'emotionScores':scores,'microExpressions':micro,'gazeStability':round(0.5+random.random()*0.5,3),'blinkRate':round(12+random.random()*15,1),'modelVersion':'facial_v3.0'}
