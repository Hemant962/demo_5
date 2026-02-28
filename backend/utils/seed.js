import mongoose from 'mongoose'; import dotenv from 'dotenv'; import User from '../models/User.js';
dotenv.config();
async function seed(){await mongoose.connect(process.env.MONGO_URI||'mongodb://localhost:27017/mhms');const e=await User.findOne({email:'admin@mhms.com'});if(!e){await User.create({name:'Admin User',email:'admin@mhms.com',password:'Admin@123',role:'admin',consent:true});await User.create({name:'Demo User',email:'user@mhms.com',password:'User@123',role:'user',consent:true});console.log('✅ Seed users created');}else console.log('ℹ️  Users already exist');await mongoose.disconnect();}
seed().catch(console.error);
