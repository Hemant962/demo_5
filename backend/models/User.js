import mongoose from 'mongoose'; import bcrypt from 'bcryptjs';
const s=new mongoose.Schema({name:{type:String,required:true,trim:true},email:{type:String,required:true,unique:true,lowercase:true},password:{type:String,required:true,minlength:6},role:{type:String,enum:['user','admin'],default:'user'},consent:{type:Boolean,default:false},emergencyEmail:String,profile:{age:Number,gender:String,occupation:String},settings:{emailAlerts:{type:Boolean,default:true},shareWithClinician:{type:Boolean,default:false},anonymizedResearch:{type:Boolean,default:false}},lastSeen:Date,refreshTokens:[String]},{timestamps:true});
s.pre('save',async function(next){if(this.isModified('password'))this.password=await bcrypt.hash(this.password,12);next();});
s.methods.matchPassword=function(p){return bcrypt.compare(p,this.password);};
s.methods.toSafeObject=function(){const o=this.toObject();delete o.password;delete o.refreshTokens;return o;};
export default mongoose.model('User',s);
