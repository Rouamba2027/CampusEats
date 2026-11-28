import mongoose from "mongoose"

const timeSlotSchema= new mongoose.Schema({
    date: {type: Date, require:true},
    startTime:{type:String, require:true},
    endTime:{type:String, require:true},
    capacity:{type:Number, require:true, min:1},
    reserved:{type:Number, default:0, min:0},
    isOpen:{type:Boolean, default: true}
},{timestamps: true});

timeSlotSchema.index({date: 1, startTime:1},{unique:true});

export default mongoose.model("TimeSlot", timeSlotSchema)