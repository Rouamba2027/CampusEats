import mongoose from "mongoose";
import Dish from "../../models/dish.models.js"
import User from "../../models/user.models.js";

//fonction de creations des plats
export async function createDish(data){
    return Dish.create(data)
}

export async function listAvailableDishes(){
    return Dish.find({isAvailable:true}).sort({name: 1});
}

export async function updateDish(id, data){
    const dish =await Dish.findByIdAndUpdate(id, data,{new: true, runValidators:true});
    if(!dish){
        const error = new Error("Plat introuvable");
        error.statusCode =404;
        throw error;
    };
    return dish;
}

export async function listFavoriteDishIds(userId) {
    const user = await User.findById(userId).select("favoriteDishes");
    if (!user) {
        const error = new Error("Utilisateur introuvable.");
        error.statusCode = 404;
        throw error;
    }
    return (user.favoriteDishes ?? []).map((dishId) => dishId.toString());
}

export async function addFavoriteDish(userId, dishId) {
    if (!mongoose.Types.ObjectId.isValid(dishId)) {
        const error = new Error("Identifiant de plat invalide.");
        error.statusCode = 400;
        throw error;
    }
    const dish = await Dish.findById(dishId).select("_id");
    if (!dish) {
        const error = new Error("Plat introuvable.");
        error.statusCode = 404;
        throw error;
    }
    const result = await User.updateOne(
        { _id: userId },
        { $addToSet: { favoriteDishes: dish._id } },
    );
    if (result.matchedCount === 0) {
        const error = new Error("Utilisateur introuvable.");
        error.statusCode = 404;
        throw error;
    }
    return { dishId: dish._id.toString(), isFavorite: true };
}

export async function removeFavoriteDish(userId, dishId) {
    if (!mongoose.Types.ObjectId.isValid(dishId)) {
        const error = new Error("Identifiant de plat invalide.");
        error.statusCode = 400;
        throw error;
    }
    const result = await User.updateOne(
        { _id: userId },
        { $pull: { favoriteDishes: dishId } },
    );
    if (result.matchedCount === 0) {
        const error = new Error("Utilisateur introuvable.");
        error.statusCode = 404;
        throw error;
    }
    return { dishId, isFavorite: false };
}