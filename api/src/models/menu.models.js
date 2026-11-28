import mongoose from "mongoose";

const menuSchema =new mongoose.Schema({
    title:{
        type:String,
        required:true,
        trim:true
    },
    date:{
        type: Date, 
        required:true
    },
    description:{
        type:String,
    },
    dishes: [{
        type: mongoose.Schema.Types.ObjectId,
        ref :"Dish",
        required: true
    }],
    isPublished:{
        type: Boolean,
        default:false
    }
},{timestamps: true})


menuSchema.index({date: 1, isPublished: 1})

export default mongoose.model("Menu", menuSchema)