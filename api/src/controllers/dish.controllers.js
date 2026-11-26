import * as service from "../modules/dishes/dish.service.js";
export async function create(req,res,next){
    try{
        const dish = await service.createDish(req.body);
        res.status(201).json({ success:true, data: dish});
    }
    catch(error){
        next(error);
    }
}

export async function list(req, res, next){
    try{
        const dishes =  await service.listAvailableDishes();
        res.status(201).json({success:true, data: dishes})
    }catch(error){
        next(error);
    }
}

export async function update(req, res, next){
    try{
        const dish =await service.updateDish(req.params.id, req.body);
        res.status(200).json({success: true, data: dish})
    }
    catch(error){
        next(error);
    }
}