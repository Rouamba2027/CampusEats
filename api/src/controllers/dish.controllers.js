import * as service from "../modules/dishes/dish.service.js";
import mongoose from "mongoose";
import User from "../models/user.models.js";
import Dish from "../models/dish.models.js";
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
        res.json({success:true, data: dishes})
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
        const user = await User.findById(req.user.id).select("favorites");
        res.json({ success: true, data: (user?.favorites || []).map(id => id.toString()) });
    } catch (error) {
        next(error);
    }
}

export async function setFavorite(req, res, next) {
    try {
        if (!mongoose.Types.ObjectId.isValid(req.params.id)) {
            const error = new Error("Identifiant de plat invalide.");
            error.statusCode = 400;
            throw error;
        }
        if (!await Dish.exists({ _id: req.params.id })) {
            const error = new Error("Plat introuvable.");
            error.statusCode = 404;
            throw error;
        }
        await User.findByIdAndUpdate(req.user.id, { $addToSet: { favorites: req.params.id } });
        res.json({ success: true, data: { dishId: req.params.id, isFavorite: true } });
    } catch (error) {
        next(error);
    }
}

export async function removeFavorite(req, res, next) {
    try {
        await User.findByIdAndUpdate(req.user.id, { $pull: { favorites: req.params.id } });
        res.json({ success: true, data: { dishId: req.params.id, isFavorite: false } });
    } catch (error) {
        next(error);
    }
}
