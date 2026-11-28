import * as service from "../modules/menus/menu.service.js";

export async function create(req,res ,next){
    try{
        const menu =await service.createMenu(req.body);
        res.status(201).json({success: true, data: menu});
    }
    catch(error){
        next(error)
    }
}

export async function list(req, res, next){
    try{
        const showAll = req.query.all === "true";
        const menus = await service.listMenus(req.query.from, req.query.to, showAll);
        res.json({success: true, data: menus})
    }
    catch(error){
        next(error);
    }
}

export async function published(req, res, next){
    try{
        const menu =await service.publishedMenu(req.params.id);
        res.json({success:true, data: menu});
    }
    catch(error){
        next(error)
    }
}