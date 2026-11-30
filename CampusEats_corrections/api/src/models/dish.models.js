import mongoose from "mongoose";

const dishSchema = new mongoose.Schema({
    name: {
        type: String,
        require: true,
        trim:true
    },
    description:{
        type: String,
        require: true,
        trim:true
    },
    price:{
        type: Number,
        require:true,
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

dishSchema.index({isAvailable: 1, name: 1});

export default mongoose.model("Dish", dishSchema);