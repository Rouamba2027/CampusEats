import mongoose from "mongoose"

const orderSchema = new mongoose.Schema({
    student:{
        type: mongoose.Schema.Types.ObjectId,
        ref: "User",
        require: true
    },
    items:[{
        dish:{type : mongoose.Schema.Types.ObjectId, ref:"Dish", require:true},
        name:{type:String, require:true, trim:true},
        unitPrice: {type:Number, require:true, min:0},
        quantity:{type: Number, require:true, min:0}
    }],
    total:{
        type:Number,
        require:true,
        min:0
    },
    timeSlot:{
        type:mongoose.Schema.Types.ObjectId,
        ref:"TimeSlot",
        require:true
    },
    status:{
        type:String,
        enum:["received", "preparing", "ready", "collected","cancelled"],
        default:"received"
    },
    note:{
        type:String,
        maxlength: 300
    }

},{timestamps:true});

orderSchema.index({student:1, createdAt: -1});
orderSchema.index({status:1, createdAt: 1});
orderSchema.index({timeSlot:1, createdAt: 1});

export default mongoose.model("Order", orderSchema);