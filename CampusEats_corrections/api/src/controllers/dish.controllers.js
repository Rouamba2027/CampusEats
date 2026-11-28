import * as service from "../modules/dishes/dish.service.js";
import { parsePagination, buildMeta } from "../utils/pagination.js";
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
        const pagination = parsePagination(req.query);
        const { items, total } = await service.listAvailableDishes({
            q: req.query.q,
            category: req.query.category,
            skip: pagination.skip,
            limit: pagination.limit
        });
        res.status(200).json({success:true, data: items, meta: buildMeta(pagination, total)})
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

export async function favorites(req, res, next) {
    try {
        const favoriteDishIds = await service.listFavoriteDishIds(req.user.id);
        res.json({ success: true, data: favoriteDishIds });
    } catch (error) {
        next(error);
    }
}

export async function addFavorite(req, res, next) {
    try {
        const result = await service.addFavoriteDish(req.user.id, req.params.id);
        res.json({ success: true, data: result });
    } catch (error) {
        next(error);
    }
}

export async function removeFavorite(req, res, next) {
    try {
        const result = await service.removeFavoriteDish(req.user.id, req.params.id);
        res.json({ success: true, data: result });
    } catch (error) {
        next(error);
    }
}