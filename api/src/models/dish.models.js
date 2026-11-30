import mongoose from "mongoose";

const dishSchema = new mongoose.Schema({
    name: {
        type: String,
        required: true,
        trim:true
    },
    description:{
        type: String,
        required: true,
        trim:true
    },
    price:{
        type: Number,
        required: true,
        trim:true,
        min: 0
    },
    imageUrl: {
        type: String
    },
    isAvailable:{
        type:Boolean,
        default : true
    },
    category:{
        type:String ,
        trim:true
    }
},{timestamps: true});

export default mongoose.model("Dish", dishSchema);