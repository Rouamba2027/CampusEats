import mongoose from "mongoose";
import Menu from "../../models/menu.models.js";
import { pick, badRequest } from "../../utils/validation.js";


//creation de memu
export async function createMenu(data){
    const input = pick(data, ["title", "date", "description", "dishes", "isPublished"]);
    if (typeof input.title !== "string" || !input.title.trim()) {
        throw badRequest("Le titre du menu est requis.");
    }
    if (Number.isNaN(new Date(input.date).getTime())) {
        throw badRequest("Date de menu invalide.");
    }
    if (input.dishes !== undefined && (!Array.isArray(input.dishes) || !input.dishes.every((id) => mongoose.Types.ObjectId.isValid(id)))) {
        throw badRequest("Liste de plats invalide.");
    }
    return Menu.create(input)
}

export async function listMenus(from, to, showAll = false, { skip = 0, limit = 50 } = {}){
    const filter = showAll ? {} : {isPublished: true};
    if(from || to){
        filter.date = {};
        if(from) filter.date.$gte = new Date(from);
        if(to) filter.date.$lte = new Date(to);
    }
    const [items, total] = await Promise.all([
        Menu.find(filter).populate("dishes").sort({date: 1}).skip(skip).limit(limit),
        Menu.countDocuments(filter)
    ]);
    return { items, total };
}

export async function publishedMenu(id){
    const menu = await Menu.findById(id).populate("dishes");
    if (!menu){
        const error = new Error("Menu introuvable.");
        error.statusCode = 404;
        throw error;
    }
    menu.isPublished = !menu.isPublished;
    await menu.save();
    return menu;
}