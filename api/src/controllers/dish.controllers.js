import * as service from "../modules/dishes/dish.service.js";
import mongoose from "mongoose";
import { randomUUID } from "node:crypto";
import { mkdir, writeFile } from "node:fs/promises";
import { join } from "node:path";
import { uploadsDirectory } from "../config/uploads.js";
import User from "../models/user.models.js";
import Dish from "../models/dish.models.js";

const imageFormats = {
    "image/jpeg": { extension: "jpg", signature: (buffer) => buffer.length >= 3 && buffer[0] === 0xff && buffer[1] === 0xd8 && buffer[2] === 0xff },
    "image/png": { extension: "png", signature: (buffer) => buffer.length >= 8 && buffer.subarray(0, 8).equals(Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a])) },
    "image/webp": { extension: "webp", signature: (buffer) => buffer.length >= 12 && buffer.toString("ascii", 0, 4) === "RIFF" && buffer.toString("ascii", 8, 12) === "WEBP" },
};

export async function uploadImage(req, res, next) {
    try {
        const format = imageFormats[req.get("content-type")?.split(";")[0]];
        const image = req.body;
        if (!format || !Buffer.isBuffer(image) || image.length === 0 || !format.signature(image)) {
            const error = new Error("Image invalide. Choisissez un fichier JPG, PNG ou WebP.");
            error.statusCode = 400;
            throw error;
        }

        await mkdir(uploadsDirectory, { recursive: true });
        const fileName = `${randomUUID()}.${format.extension}`;
        await writeFile(join(uploadsDirectory, fileName), image, { flag: "wx" });
        res.status(201).json({ success: true, data: { imageUrl: `/uploads/${fileName}` } });
    } catch (error) {
        next(error);
    }
}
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
