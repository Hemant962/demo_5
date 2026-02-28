import express from 'express'; import {protect} from '../middleware/authMiddleware.js';
const r=express.Router();
r.get('/health',(_,res)=>res.json({ok:true,route:'facial'}));
export default r;
