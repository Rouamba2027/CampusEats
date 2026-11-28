import mongoose from "mongoose";
import Dish from "../../models/dish.models.js"
import User from "../../models/user.models.js";
import { escapeRegex } from "../../utils/pagination.js";
import { pick, badRequest } from "../../utils/validation.js";

//fonction de creations des plats
const DISH_FIELDS = ["name", "description", "price", "imageUrl", "isAvailable", "category"];

function validateDish(input, { partial }) {
    if (!partial || input.name !== undefined) {
        if (typeof input.name !== "string" || !input.name.trim()) throw badRequest("Le nom du plat est requis.");
    }
    if (!partial || input.price !== undefined) {
        if (typeof input.price !== "number" || !Number.isFinite(input.price) || input.price < 0) {
            throw badRequest("Le prix doit être un nombre positif.");
        }
    }
    return input;
}

export async function createDish(data){
    return Dish.create(validateDish(pick(data, DISH_FIELDS), { partial: false }));
}

export async function listAvailableDishes({ q, category, skip = 0, limit = 50 } = {}){
    const filter = {isAvailable:true};
    if (typeof q === "string" && q.trim()) {
        filter.name = { $regex: escapeRegex(q.trim()), $options: "i" };
    }
    if (typeof category === "string" && category.trim()) {
        filter.category = category.trim();
    }
    const [items, total] = await Promise.all([
        Dish.find(filter).sort({name: 1}).skip(skip).limit(limit),
        Dish.countDocuments(filter)
    ]);
    return { items, total };
}

export async function updateDish(id, data){
    const input = validateDish(pick(data, DISH_FIELDS), { partial: true });
    const dish =await Dish.findByIdAndUpdate(id, input,{new: true, runValidators:true});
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