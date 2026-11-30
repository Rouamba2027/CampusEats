import * as service from "../modules/menus/menu.service.js";
import { parsePagination, buildMeta } from "../utils/pagination.js";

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
        // Les menus non publiés ne sont visibles que par le personnel et l'administrateur.
        const showAll = req.query.all === "true" && ["staff", "admin"].includes(req.user?.role);
        const pagination = parsePagination(req.query);
        const { items, total } = await service.listMenus(req.query.from, req.query.to, showAll, pagination);
        res.json({success: true, data: items, meta: buildMeta(pagination, total)})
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