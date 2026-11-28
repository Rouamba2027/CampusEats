import * as service from "../modules/orders/order.service.js"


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
        const orders = await service.listMyOrders(req.user.id);
        res.json({success:true, data: orders});

    }
    catch(error){
        next(error)
    }
}

export async function staffList(req, res, next ){
    try{
        const orders = await service.listStaffOrders(req.query.status);
        res.json({success:true, data: orders});
    }
    catch(error){
        next(error)
    }
}

export async function updateStatus(req, res, next){
    try{
        const order = await service.updateOrderStatus(req.params.id, req.body.status);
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