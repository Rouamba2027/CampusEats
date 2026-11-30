import bcrypt from "bcrypt";
import Order from "../models/order.models.js";
import TimeSlot from "../models/timeSlot.models.js";
import User from "../models/user.models.js";
import { publicUser } from "../modules/auth/auth.service.js";
import { parsePagination, buildMeta } from "../utils/pagination.js";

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
        const pagination = parsePagination(req.query);
        const filter = { role: { $in: ["staff", "admin"] } };
        const [staff, total] = await Promise.all([
            User.find(filter).sort({ role: 1, lastName: 1 }).skip(pagination.skip).limit(pagination.limit),
            User.countDocuments(filter)
        ]);
        res.json({
            success: true,
            data: staff.map(publicUser),
            meta: buildMeta(pagination, total)
        });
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
