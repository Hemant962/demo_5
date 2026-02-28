import mongoose from 'mongoose';
const s=new mongoose.Schema({userId:{type:mongoose.Schema.Types.ObjectId,ref:'User',required:true},type:{type:String,enum:['HIGH_RISK','CRITICAL','PATTERN','CRISIS'],required:true},message:String,riskLevel:String,resolved:{type:Boolean,default:false},sentEmail:{type:Boolean,default:false},reportId:{type:mongoose.Schema.Types.ObjectId,ref:'RiskReport'}},{timestamps:true});
export default mongoose.model('Alert',s);
