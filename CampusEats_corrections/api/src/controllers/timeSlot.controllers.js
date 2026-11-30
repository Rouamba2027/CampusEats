import *as service from "../modules/timeSlots/timeSlot.service.js";
import { parsePagination, buildMeta } from "../utils/pagination.js";

export async function create(req, res, next){
    try{
        const slot = await service.createSlot(req.body);
        res.status(201).json({success: true, data: slot});
    }
    catch(error){
        next(error)
    }
}

export async function list(req,res,next){
    try{
        const pagination = parsePagination(req.query);
        const { items, total } = await service.listOpenSlots(req.query.date, pagination);
        res.json({success:true, data:items, meta: buildMeta(pagination, total)});
    }
    catch(error){
        next(error)
    }
}

export async function close(req, res, next){
    try{
        const slot = await service.closeSlot(req.params.id);
        res.json({success: true, data: slot})
    }
    catch(error){
        next(error)
    }
}