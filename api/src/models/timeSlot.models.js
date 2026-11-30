import mongoose from "mongoose"

const timeSlotSchema= new mongoose.Schema({
    date: {type: Date, required: true},
    startTime:{type:String, required: true},
    endTime:{type:String, required: true},
    capacity:{type:Number, required: true, min:1},
    reserved:{type:Number, default:0, min:0},
    isOpen:{type:Boolean, default: true}
},{timestamps: true});

timeSlotSchema.index({date: 1, startTime:1},{unique:true});

export default mongoose.model("TimeSlot", timeSlotSchema)