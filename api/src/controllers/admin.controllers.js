import bcrypt from "bcrypt";
import Order from "../models/order.models.js";
import TimeSlot from "../models/timeSlot.models.js";
import User from "../models/user.models.js";
import { publicUser } from "../modules/auth/auth.service.js";
import Menu from "../models/menu.models.js";
import Dish from "../models/dish.models.js";
import AdminSettings from "../models/adminSettings.models.js";

export async function getSettings(req, res, next) {
    try {
        const settings = await AdminSettings.findById("campuseats");
        res.json({ success: true, data: settings ?? (await AdminSettings.create({ _id: "campuseats" })) });
    } catch (error) { next(error); }
}

export async function updateSettings(req, res, next) {
    try {
        const allowed = ["restaurantName", "address", "phone", "openingTime", "closingTime", "notificationsEnabled", "cashPaymentEnabled"];
        const update = {};
        for (const key of allowed) if (Object.hasOwn(req.body, key)) update[key] = req.body[key];
        if (!Object.keys(update).length) {
            const error = new Error("Aucun paramètre valide à enregistrer."); error.statusCode = 400; throw error;
        }
        for (const key of ["restaurantName", "address", "phone", "openingTime", "closingTime"]) {
            if (key in update && typeof update[key] !== "string") { const error = new Error(`Valeur invalide pour ${key}.`); error.statusCode = 400; throw error; }
        }
        for (const key of ["notificationsEnabled", "cashPaymentEnabled"]) {
            if (key in update && typeof update[key] !== "boolean") { const error = new Error(`Valeur invalide pour ${key}.`); error.statusCode = 400; throw error; }
        }
        for (const key of ["openingTime", "closingTime"]) {
            if (key in update && !/^([01]\d|2[0-3]):[0-5]\d$/.test(update[key])) { const error = new Error("Format horaire invalide (HH:mm). "); error.statusCode = 400; throw error; }
        }
        if (update.restaurantName !== undefined && !update.restaurantName.trim()) { const error = new Error("Le nom de l’établissement est obligatoire."); error.statusCode = 400; throw error; }
        const settings = await AdminSettings.findByIdAndUpdate("campuseats", { $set: update }, { new: true, upsert: true, setDefaultsOnInsert: true, runValidators: true });
        res.json({ success: true, data: settings });
    } catch (error) { next(error); }
}

export async function getStats(req, res, next) {
    try {
        const startOfDay = new Date();
        startOfDay.setHours(0, 0, 0, 0);

        const endOfDay = new Date();
        endOfDay.setHours(23, 59, 59, 999);

        const todayOrders = await Order.find({
            createdAt: { $gte: startOfDay, $lte: endOfDay }
        });

        const todayOrdersCount = todayOrders.length;
        const todayRevenue = todayOrders
            .filter(o => o.status !== "cancelled")
            .reduce((sum, o) => sum + (o.total || 0), 0);

        const activeSlotsCount = await TimeSlot.countDocuments({ isOpen: true });
        const staffCount = await User.countDocuments({ role: { $in: ["staff", "admin"] } });

        res.json({
            success: true,
            data: {
                todayOrdersCount,
                todayRevenue,
                activeSlotsCount,
                staffCount
            }
        });
    } catch (error) {
        next(error);
    }
}

export async function getStaff(req, res, next) {
    try {
        const staff = await User.find({ role: { $in: ["staff", "admin"] } }).sort({ role: 1, lastName: 1 });
        res.json({
            success: true,
            data: staff.map(publicUser)
        });
    } catch (error) {
        next(error);
    }
}

export async function getUsers(req, res, next) {
    try {
        const users = await User.find().sort({ role: 1, lastName: 1, firstName: 1 });
        res.json({
            success: true,
            data: users.map(user => ({
                ...publicUser(user),
                is_active: user.is_active,
                createdAt: user.createdAt
            }))
        });
    } catch (error) {
        next(error);
    }
}

export async function setUserActive(req, res, next) {
    try {
        if (typeof req.body.is_active !== "boolean") {
            const error = new Error("État du compte invalide.");
            error.statusCode = 400;
            throw error;
        }
        const user = await User.findByIdAndUpdate(
            req.params.id,
            { is_active: req.body.is_active },
            { new: true, runValidators: true }
        );
        if (!user) {
            const error = new Error("Utilisateur introuvable.");
            error.statusCode = 404;
            throw error;
        }
        res.json({
            success: true,
            data: { ...publicUser(user), is_active: user.is_active, createdAt: user.createdAt }
        });
    } catch (error) {
        next(error);
    }
}

export async function getDishes(req, res, next) {
    try {
        const dishes = await Dish.find().sort({ category: 1, name: 1 });
        res.json({ success: true, data: dishes });
    } catch (error) {
        next(error);
    }
}

export async function getMenus(req, res, next) {
    try {
        const menus = await Menu.find().populate("dishes").sort({ date: 1 });
        res.json({ success: true, data: menus });
    } catch (error) {
        next(error);
    }
}

export async function addStaff(req, res, next) {
    try {
        const { fullName, email, identifier, password, role } = req.body;

        if (typeof identifier !== 'string' || identifier.trim().length < 3) {
            const error = new Error("Identifiant requis (3 caractères minimum).");
            error.statusCode = 400;
            throw error;
        }

        if (typeof password !== 'string' || password.length < 6) {
            const error = new Error("Le mot de passe doit comporter au moins 6 caractères.");
            error.statusCode = 400;
            throw error;
        }

        const trimmedIdentifier = identifier.trim();
        const trimmedEmail = (typeof email === 'string' && email.trim())
            ? email.trim().toLowerCase()
            : `${trimmedIdentifier.toLowerCase()}@campus.edu`;

        const existing = await User.findOne({
            $or: [
                { identifier: trimmedIdentifier },
                { email: trimmedEmail }
            ]
        });

        if (existing) {
            const error = new Error("Un utilisateur avec cet identifiant ou e-mail existe déjà.");
            error.statusCode = 409;
            throw error;
        }

        let firstName = 'Membre';
        let lastName = '';
        if (typeof fullName === 'string' && fullName.trim()) {
            const parts = fullName.trim().split(/\s+/);
            firstName = parts[0] || 'Membre';
            lastName = parts.slice(1).join(' ') || parts[0];
        }

        const hashedPassword = await bcrypt.hash(password, 12);
        const user = await User.create({
            firstName,
            lastName,
            email: trimmedEmail,
            identifier: trimmedIdentifier,
            password: hashedPassword,
            role: role === "admin" ? "admin" : "staff"
        });

        res.status(201).json({
            success: true,
            data: publicUser(user)
        });
    } catch (error) {
        next(error);
    }
}
