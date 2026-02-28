import random
EMOTIONS=['calm','anxious','stressed','angry','neutral','happy','sad']
def analyze_audio(data:dict)->dict:
    emotion=data.get('emotion',random.choice(EMOTIONS));duration=float(data.get('duration',5))
    energy=round(0.3+random.random()*0.6,3);rate=round(2.5+random.random()*2.5,2)
    features={'pitch':{'mean':round(150+random.random()*100,1),'std':round(random.random()*40,1)},'energy':energy,'speakingRate':rate,'jitter':round(random.random()*0.05,4),'shimmer':round(random.random()*0.1,4),'pauseDuration':round(random.uniform(0.3,2.5)*(1.0-energy),3),'speechSlowing':round(max(0,(4.0-rate)/4.0),3),'voiceTremor':round(random.uniform(0.0,0.4),3),'lowEnergyFlag':energy<0.35}
    return{'emotion':emotion,'confidence':round(0.6+random.random()*0.35,3),'features':features,'arousal':round(random.random(),3),'valence':round(random.random()*2-1,3),'stress':round(random.random(),3),'duration':duration,'modelVersion':'audio_v3.0'}
