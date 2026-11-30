import mongoose from "mongoose"
import Order from "../../models/order.models.js";
import TimeSlot from "../../models/timeSlot.models.js";
import Dish from "../../models/dish.models.js";
import User from "../../models/user.models.js";
import { sendOrderReadyNotification } from "../notifications/push.service.js";
import { getCancellationDeadline } from "./cancellation-policy.js";

export async function createOrder(studentId, input){
    if(!input || !Array.isArray(input.items) || input.items.length === 0){
        const error = new Error("La commande doit contenir au moins un plat.");
        error.statusCode = 400;
        throw error;
    }

    const paymentMethods = ["orange_money", "moov_money", "wave"];
    if (!paymentMethods.includes(input.paymentMethod)) {
        const error = new Error("Mode de paiement invalide.");
        error.statusCode = 400;
        throw error;
    }

    if (!input.timeSlotId || !mongoose.Types.ObjectId.isValid(input.timeSlotId)) {
        const error = new Error("Identifiant de créneau invalide.");
        error.statusCode = 400;
        throw error;
    }

    for (const item of input.items) {
        if (!item.dishId || !mongoose.Types.ObjectId.isValid(item.dishId)) {
            const error = new Error("Identifiant de plat invalide.");
            error.statusCode = 400;
            throw error;
        }
    }

    const ids = input.items.map(item => item.dishId);
    const dishes = await Dish.find({_id: {$in: ids}, isAvailable: true});
    if(dishes.length !== new Set(ids).size){
        const error = new Error("Un ou plusieurs plats sont indisponibles.");
        error.statusCode = 400;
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
            unitPrice: dish.price,
            quantity
        };
    });
    const total = orderItems.reduce((sum, item) => sum + item.unitPrice * item.quantity, 0);

    // Reserver une place avec une seule operation atomique
    const slot = await TimeSlot.findOneAndUpdate(
        {
            _id: input.timeSlotId,
            isOpen: true,
            $expr: { $lt: ["$reserved", "$capacity"] }
        },
        {
            $inc: { reserved: 1 }
        },
        { new: true }
    );
    if(!slot){
        const error = new Error("Ce créneau est complet ou fermé.");
        error.statusCode = 409;
        throw error;
    }
    try{
        const created = await Order.create({
            student: studentId,
            items: orderItems,
            total,
            timeSlot: slot._id,
            paymentMethod: input.paymentMethod,
            paymentStatus: "demo_paid",
            note: input.note
        });
        return await Order.findById(created._id).populate("timeSlot").populate("student", "firstName lastName phone email");
    }
    catch(error){
        // Compensation si l'enregistrement de la commande échoue.
        await TimeSlot.updateOne({_id: slot._id, reserved: {$gt: 0}}, {$inc: {reserved: -1}});
        throw error;
    }
}

export async function listMyOrders(studentId){
    return Order.find({student: studentId}).populate("timeSlot").populate("items.dish").sort({createdAt: -1});
}

export async function listStaffOrders(status){
    const filter = status ? {status} : {};
    return Order.find(filter).populate("student", "firstName lastName phone email").populate("timeSlot").populate("items.dish").sort({createdAt: 1});
}

export async function updateOrderStatus(orderId, status){
    const allowed = ["preparing", "ready", "collected", "cancelled"];
    if(!allowed.includes(status)){
        const error = new Error("Statut demandé invalide.");
        error.statusCode = 400;
        throw error;
    }
    const order = await Order.findById(orderId).populate("timeSlot");
    if(!order){
        const error = new Error("Commande invalide");
        error.statusCode = 404;
        throw error;
    }
    const transactions = {
        received: ["preparing", "cancelled"],
        preparing: ["ready", "cancelled"],
        ready: ["collected"],
        collected: [],
        cancelled: []
    };
    if(!transactions[order.status].includes(status)){
        const error = new Error(`Transaction impossible: ${order.status} -> ${status}`);
        error.statusCode = 409;
        throw error;
    }

    if(status === "cancelled" && order.status !== "cancelled" && order.timeSlot){
        await TimeSlot.updateOne({_id: order.timeSlot._id || order.timeSlot, reserved: {$gt: 0}}, {$inc: {reserved: -1}});
    }

    order.status = status;
    await order.save();
    const updated = await Order.findById(order._id).populate("student", "firstName lastName phone email").populate("timeSlot");
    if (status === "ready" && updated) {
        void sendOrderReadyNotification(updated);
    }
    return updated;
}

export async function cancelStudentOrder(studentId, orderId){
    if (!mongoose.Types.ObjectId.isValid(orderId)) {
        const error = new Error("Identifiant de commande invalide.");
        error.statusCode = 400;
        throw error;
    }

    const order = await Order.findOne({_id: orderId, student: studentId}).populate("timeSlot");
    if(!order){
        const error = new Error("Commande introuvable.");
        error.statusCode = 404;
        throw error;
    }
    if(["collected", "cancelled", "ready"].includes(order.status)){
        const error = new Error("Impossible d'annuler cette commande.");
        error.statusCode = 400;
        throw error;
    }

    const deadline = getCancellationDeadline(order.timeSlot);
    if (!deadline) {
        const error = new Error("Impossible de vérifier le délai d'annulation pour ce créneau.");
        error.statusCode = 409;
        throw error;
    }
    if (Date.now() > deadline.getTime()) {
        const error = new Error("Annulation impossible à moins d'une heure du créneau.");
        error.statusCode = 400;
        throw error;
    }

    if(order.timeSlot){
        await TimeSlot.updateOne({_id: order.timeSlot._id || order.timeSlot, reserved: {$gt: 0}}, {$inc: {reserved: -1}});
    }

    order.status = "cancelled";
    await order.save();
    return order;
}
