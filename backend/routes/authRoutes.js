import express from 'express'; import {register,login,refresh,logout,getMe} from '../controllers/authController.js'; import {protect} from '../middleware/authMiddleware.js';
const r=express.Router();
r.post('/register',register);r.post('/login',login);r.post('/refresh',refresh);r.post('/logout',protect,logout);r.get('/me',protect,getMe);
export default r;
