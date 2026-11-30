import mongoose from "mongoose";

const userSchema = new mongoose.Schema({
    firstName:{
        type: String,
        require: true,
        trim:true,
        maxlength:60
    },
    lastName:{
        type: String,
        require: true,
        trim:true,
        maxlength: 60
    },
    email:{
        type: String,
        unique: true,
        require:true,
        trim:true,
        lowercase:true
    },
    phone:{
        type: String,
        trim :true
    },
    password:{
        type:String,
        require:true,
        trim:true,
        select: false
    },
    role:{
        type: String,
        enum: ["student", "staff", "admin"],
        default: "student"
    },
    identifier:{
        type: String,
        trim: true,
        sparse: true
    },
    is_active: {
        type:Boolean,
        default: true
    },
    favoriteDishes: [{
        type: mongoose.Schema.Types.ObjectId,
        ref: "Dish"
    }],
    // Jetons d'appareil Firebase Cloud Messaging (notifications push)
    fcmTokens: {
        type: [String],
        default: [],
        select: false
    }

},{timestamps :true});

export default mongoose.model("User", userSchema)