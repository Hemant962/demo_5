import express from 'express'; import {protect,adminOnly} from '../middleware/authMiddleware.js'; import Alert from '../models/Alert.js';
const r=express.Router();
r.get('/',protect,adminOnly,async(req,res)=>{try{res.json(await Alert.find().populate('userId','name email').sort({createdAt:-1}).limit(50));}catch(e){res.status(500).json({error:e.message});}});
r.get('/my',protect,async(req,res)=>{try{res.json(await Alert.find({userId:req.user._id}).sort({createdAt:-1}).limit(20));}catch(e){res.status(500).json({error:e.message});}});
export default r;
