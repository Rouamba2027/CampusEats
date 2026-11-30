import * as service from "../modules/orders/order.service.js"
import { parsePagination, buildMeta } from "../utils/pagination.js";


export async function create(req, res, next){
    try{
        const order = await service.createOrder(req.user.id, req.body);
        res.status(201).json({success: true, data:  order});
    }
    catch(error){
        next(error)
    }
}

export async function mine(req, res, next){
    try{
        const pagination = parsePagination(req.query);
        const { items, total } = await service.listMyOrders(req.user.id, pagination);
        res.json({success:true, data: items, meta: buildMeta(pagination, total)});

    }
    catch(error){
        next(error)
    }
}

export async function staffList(req, res, next ){
    try{
        const pagination = parsePagination(req.query);
        const { items, total } = await service.listStaffOrders({
            status: req.query.status,
            timeSlotId: req.query.timeSlotId,
            skip: pagination.skip,
            limit: pagination.limit
        });
        res.json({success:true, data: items, meta: buildMeta(pagination, total)});
    }
    catch(error){
        next(error)
    }
}

export async function updateStatus(req, res, next){
    try{
        const order = await service.updateOrderStatus(req.params.id, req.body?.status);
        res.json({success: true , data: order})
    }
    catch(error){
       next(error)
    }
}

export async function cancel(req, res, next){
    try{
        const order = await service.cancelStudentOrder(req.user.id, req.params.id);
        res.json({success: true, data: order});
    }
    catch(error){
        next(error);
    }
}