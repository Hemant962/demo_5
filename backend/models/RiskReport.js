import mongoose from 'mongoose';
const s=new mongoose.Schema({userId:{type:mongoose.Schema.Types.ObjectId,ref:'User',required:true},fusedScore:Number,mentalHealthScore:Number,riskLevel:{type:String,enum:['LOW','MEDIUM','HIGH','CRITICAL']},modalityScores:{facial:Number,audio:Number,text:Number,behavioral:Number},reasons:[String],recommendation:String,interventions:[String],patterns:{sadFor5Days:Boolean,irregularSleep:Boolean,lowSpeechEnergy:Boolean,highNightUsage:Boolean,socialWithdrawal:Boolean}},{timestamps:true});
export default mongoose.model('RiskReport',s);
