import mongoose from "mongoose"

const orderSchema = new mongoose.Schema({
    student:{
        type: mongoose.Schema.Types.ObjectId,
        ref: "User",
        required: true
    },
    items:[{
        dish:{type : mongoose.Schema.Types.ObjectId, ref:"Dish", required: true},
        name:{type:String, required: true, trim:true},
        unitPrice: {type:Number, required: true, min:0},
        quantity:{type: Number, required: true, min:0}
    }],
    total:{
        type:Number,
        required: true,
        min:0
    },
    timeSlot:{
        type:mongoose.Schema.Types.ObjectId,
        ref:"TimeSlot",
        required: true
    },
    status:{
        type:String,
        enum:["received", "preparing", "ready", "collected","cancelled"],
        default:"received"
    },
    paymentMethod:{
        type:String,
        enum:["orange_money", "moov_money", "wave"],
        default:"orange_money",
        required:true
    },
    paymentStatus:{
        type:String,
        enum:["demo_paid"],
        default:"demo_paid",
        required:true
    },
    note:{
        type:String,
        maxlength: 300
    }

},{timestamps:true});

orderSchema.index({student:1, createdAt: -1});
orderSchema.index({status:1, createdAt: 1});

export default mongoose.model("Order", orderSchema);
