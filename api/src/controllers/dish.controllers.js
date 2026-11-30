import * as service from "../modules/dishes/dish.service.js";
import mongoose from "mongoose";
import { createHash, randomUUID } from "node:crypto";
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

function getCloudinaryCredentials() {
    let { CLOUDINARY_CLOUD_NAME: cloudName, CLOUDINARY_API_KEY: apiKey, CLOUDINARY_API_SECRET: apiSecret } = process.env;
    const configured = cloudName || apiKey || apiSecret || process.env.CLOUDINARY_URL;

    if ((!cloudName || !apiKey || !apiSecret) && process.env.CLOUDINARY_URL) {
        try {
            const url = new URL(process.env.CLOUDINARY_URL);
            if (url.protocol === "cloudinary:") {
                apiKey ||= decodeURIComponent(url.username);
                apiSecret ||= decodeURIComponent(url.password);
                cloudName ||= url.hostname;
            }
        } catch {
            // The explicit variables below will produce a clear config error.
        }
    }

    if (!configured) return null;
    if (!cloudName || !apiKey || !apiSecret) {
        const error = new Error("Configuration Cloudinary incomplète.");
        error.statusCode = 503;
        throw error;
    }
    return { cloudName, apiKey, apiSecret };
}

async function uploadToCloudinary(image, contentType, extension) {
    const { cloudName, apiKey, apiSecret } = getCloudinaryCredentials();
    const timestamp = Math.floor(Date.now() / 1000).toString();
    const folder = "campuseats/dishes";
    const signature = createHash("sha1")
        .update(`folder=${folder}&timestamp=${timestamp}${apiSecret}`)
        .digest("hex");
    const form = new FormData();
    form.append("file", new Blob([image], { type: contentType }), `${randomUUID()}.${extension}`);
    form.append("api_key", apiKey);
    form.append("timestamp", timestamp);
    form.append("folder", folder);
    form.append("signature", signature);

    const response = await fetch(`https://api.cloudinary.com/v1_1/${encodeURIComponent(cloudName)}/image/upload`, {
        method: "POST",
        body: form,
    });
    const result = await response.json();
    if (!response.ok || typeof result.secure_url !== "string") {
        const error = new Error(result.error?.message || "Échec de l’envoi vers Cloudinary.");
        error.statusCode = 502;
        throw error;
    }
    return result.secure_url;
}

export async function uploadImage(req, res, next) {
    try {
        const format = imageFormats[req.get("content-type")?.split(";")[0]];
        const image = req.body;
        if (!format || !Buffer.isBuffer(image) || image.length === 0 || !format.signature(image)) {
            const error = new Error("Image invalide. Choisissez un fichier JPG, PNG ou WebP.");
            error.statusCode = 400;
            throw error;
        }

        const contentType = req.get("content-type")?.split(";")[0];
        const credentials = getCloudinaryCredentials();
        if (credentials) {
            const imageUrl = await uploadToCloudinary(image, contentType, format.extension);
            return res.status(201).json({ success: true, data: { imageUrl } });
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

export async function getById(req, res, next) {
    try {
        if (!mongoose.Types.ObjectId.isValid(req.params.id)) {
            const error = new Error("Plat introuvable.");
            error.statusCode = 404;
            throw error;
        }
        const dish = await Dish.findById(req.params.id);
        if (!dish) {
            const error = new Error("Plat introuvable.");
            error.statusCode = 404;
            throw error;
        }
        res.json({ success: true, data: dish });
    } catch (error) {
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
