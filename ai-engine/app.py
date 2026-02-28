from flask import Flask,request,jsonify
from flask_cors import CORS
import os,sys
sys.path.insert(0,os.path.dirname(__file__))
from services.text_service import analyze_text
from services.audio_service import analyze_audio
from services.facial_service import analyze_facial
app=Flask(__name__);CORS(app)
@app.route('/health')
def health(): return jsonify({'ok':True,'service':'MHMS AI Engine v3','features':['text','audio','facial','cognitive_distortions','micro_expressions','voice_psychomotor']})
@app.route('/api/text',methods=['POST'])
def text(): return jsonify(analyze_text(request.json.get('text','')))
@app.route('/api/audio',methods=['POST'])
def audio(): return jsonify(analyze_audio(request.json or {}))
@app.route('/api/facial',methods=['POST'])
def facial(): return jsonify(analyze_facial(request.json or {}))
if __name__=='__main__':
    port=int(os.getenv('PORT',5001));print(f'🤖 MHMS AI Engine v3 on port {port}');app.run(host='0.0.0.0',port=port,debug=False)
