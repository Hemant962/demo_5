import { useState, useRef, useCallback } from 'react';
export interface FaceState { isLoaded:boolean; isLoading:boolean; error:string|null; isCameraActive:boolean; faceDetected:boolean; liveEmotion:{emotion:string;confidence:number;expressions:Record<string,number>}|null; }
export function useFaceDetection() {
  const [state, setState] = useState<FaceState>({isLoaded:false,isLoading:false,error:null,isCameraActive:false,faceDetected:false,liveEmotion:null});
  const videoRef=useRef<HTMLVideoElement>(null); const streamRef=useRef<MediaStream|null>(null);
  const intervalRef=useRef<any>(null); const activeRef=useRef(false);
  const loadModels = useCallback(async () => {
    setState(s=>({...s,isLoading:true}));
    try {
      const faceapi = await import('face-api.js');
      const MODEL_URL = 'https://cdn.jsdelivr.net/npm/@vladmandic/face-api@1.7.12/model';
      await Promise.all([faceapi.nets.tinyFaceDetector.loadFromUri(MODEL_URL),faceapi.nets.faceExpressionNet.loadFromUri(MODEL_URL)]);
      setState(s=>({...s,isLoaded:true,isLoading:false})); return faceapi;
    } catch { setState(s=>({...s,isLoading:false,error:'Failed to load face models. Check internet connection.'})); return null; }
  }, []);
  const startCamera = useCallback(async () => {
    const faceapi = await loadModels(); if(!faceapi) return;
    try {
      const stream = await navigator.mediaDevices.getUserMedia({video:{width:640,height:480,facingMode:'user'}});
      streamRef.current=stream; activeRef.current=true;
      if(videoRef.current){videoRef.current.srcObject=stream; await videoRef.current.play();}
      setState(s=>({...s,isCameraActive:true,error:null}));
      intervalRef.current = setInterval(async () => {
        if(!videoRef.current||!activeRef.current) return;
        const v=videoRef.current; if(v.readyState!==4||v.videoWidth===0) return;
        try {
          const det = await faceapi.detectSingleFace(v, new faceapi.TinyFaceDetectorOptions({inputSize:320,scoreThreshold:0.3})).withFaceExpressions();
          if(det?.expressions) {
            const sorted=Object.entries(det.expressions as Record<string,number>).sort((a,b)=>b[1]-a[1]);
            setState(s=>({...s,faceDetected:true,liveEmotion:{emotion:sorted[0][0],confidence:sorted[0][1],expressions:det.expressions as Record<string,number>}}));
          } else setState(s=>({...s,faceDetected:false,liveEmotion:null}));
        } catch {}
      }, 300);
    } catch(err:any) {
      setState(s=>({...s,error:err.name==='NotAllowedError'?'Camera permission denied':err.name==='NotFoundError'?'No camera found':'Camera error'}));
    }
  }, [loadModels]);
  const stopCamera = useCallback(() => {
    activeRef.current=false; clearInterval(intervalRef.current);
    streamRef.current?.getTracks().forEach(t=>t.stop()); streamRef.current=null;
    if(videoRef.current) videoRef.current.srcObject=null;
    setState(s=>({...s,isCameraActive:false,faceDetected:false,liveEmotion:null}));
  }, []);
  return {...state, videoRef, startCamera, stopCamera};
}
