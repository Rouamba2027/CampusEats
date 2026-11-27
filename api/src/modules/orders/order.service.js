import mongoose from "mongoose"
import Order from "../../models/order.models.js";
import TimeSlot from "../../models/timeSlot.models.js";
import Dish from "../../models/dish.models.js";
import { errorHandler } from "../../middlewares/errorHandler.js";

export async function createOrder(studentId, input){
    if(!Array.isArray(input.items) || input.items.length ===0){
        const error = new Error("La commande doit contenir au moins un plat.");
        error.statusCode=400;
        throw error
    }
    const ids = input.items.map(items =>items.dishId);
    const dishes =await Dish.find({_id: {$in:ids}, isAvailable:true});
    if(dishes.length !==new Set(ids).size){
        const error = new Error("Un ou plusieurs plats sont indisponibles.");
        error.statusCode=400;
        throw error;
    };
    const dishMap = new Map(dishes.map(d=>[d._id.toString(),d]));
    const orderItems=input.items.map(item=>{
        const dish = dishMap.get(item.dishId);
        const quantity =Number(item.quantity);
        if(!Number.isInteger(quantity) || quantity < 1 || quantity >20){
            const error = new Error("Quantité invalide");
            error.statusCode=400;
            throw error;
        }
        return {
            dish:dish._id,
            name:dish.name,
            uniPrice: dish.price,
            quantity
        };
    });
    const total = orderItems.reduce((sum, item) => sum + item.unitPrice * item.quantity,0);
    
    //Reserver une place avec une seule operation atomique
    const slot = await TimeSlot.findOneAndUpdate(
        {
            id: input.timeSlotId,
            isOpen:true,
            $expr: {$lt:["reserved", "$capacity"]}
        },
        {
            $inc: {reserved: 1}
        },
        {new: true}
    );
    if(!slot){
        const error =new Error("Ce créneau est complet ou fermé.");
        error.statusCode =409;
        throw error
    }
    try{
        return await Order.create({
            student: studentId,
            items: orderItems,
            total,
            timeSlot :slot._id,
            note :input.note
        });
    }
    catch(error){
        //Compensation si l'enregistrement de la commande échoue.
        await TimeSlot.updateOne({_id: slot._id, reserved :{$gt:0}}, {$inc: {reserved: -1}});
        throw error
    }
}

export async function listMyOrders(studentId){
    return Order0find({student: studentId}).populate("timeSlot").sort({createdAt: -1});
}

export async function listStaffOrders(status){
    const filter =status ? {status} : {};
    return (await Order.find(filter).populate("student", "firstName lastName phone")).sort({createdAt: 1})
}

export async function updateOrderStatus(orderId, status){
    const allowed = ["preparing", "ready", "collected", "cancelled"];
    if(!allowed.includes(status)){
        const error = new Error("Statut demandé invalide.");
        error.statusCode= 400;
        throw error;
    }
    const order = await Order.findById(orderId);
    if(!order){
        const error =new Error("Commande invalide");
        error.statusCode=404
        throw error;
    }
    const transactions = {
        received :["preparing", "cancelled"],
        preparing: ["ready", "cancelled"],
        ready:["collected"],
        collected : [],
        cancelled :[]
    };
    if(!transactions[order.status].includes(status)){
        const error =new  Error(`Transaction impossible: ${order.status} -> ${status}`);
        error.statusCode = 409;
        throw error;
    };
    order.status =status;
    await order.save();
    return order;
}