import mongoose from "mongoose";

const userSchema = new mongoose.Schema({
    firstName:{
        type: String,
        required: true,
        trim:true,
        maxlength:60
    },
    lastName:{
        type: String,
        required: true,
        trim:true,
        maxlength: 60
    },
    email:{
        type: String,
        unique: true,
        required: true,
        trim:true,
        lowercase:true
    },
    identifier: {
        type: String,
        unique: true,
        sparse: true,
        trim: true
    },
    phone:{
        type: String,
        trim :true
    },
    password:{
        type:String,
        required: true,
        trim:true,
        select: false
    },
    tokenVersion: {
        type: Number,
        default: 0,
        select: false,
    },
    role:{
        type: String,
        enum: ["student", "staff", "admin"],
        default: "student"
    },
    favorites: [{
        type: mongoose.Schema.Types.ObjectId,
        ref: "Dish"
    }],
    fcmTokens: [{
        type: String,
        trim: true
    }],
    is_active: {
        type:Boolean,
        default: true
    }

},{timestamps :true});

export default mongoose.model("User", userSchema)
