import mongoose from 'mongoose';
export async function connectDB() {
  try { await mongoose.connect(process.env.MONGO_URI||'mongodb://localhost:27017/mhms'); console.log('✅ MongoDB connected'); }
  catch(err) { console.error('❌ MongoDB error:',err.message); process.exit(1); }
}
