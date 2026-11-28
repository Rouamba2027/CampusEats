import express from "express";
import cors from "cors";
import helmet from "helmet";
import morgan from "morgan";
import { authRateLimiter } from "./middlewares/auth-rate-limiter.js";
import authRoutes from "./routes/auth.routes.js";
import menuRoutes from "./routes/menu.routes.js";
import {notFound, errorHandler} from "./middlewares/errorHandler.js";
import {protect} from "./middlewares/auth.middlewares.js";
import dishRoutes from "./routes/dish.routes.js";
import timeSlotRoutes from "./routes/timeSlot.routes.js";
import orderRoutes from "./routes/order.routes.js";
import adminRoutes from "./routes/admin.routes.js";
import User from "./models/user.models.js";
import {publicUser} from "./modules/auth/auth.service.js";

const app = express();
app.use(cors({origin: process.env.CLIENT_URL || "*"}));
app.use(helmet());
app.use(morgan("dev"));

app.use("/api/auth/login", authRateLimiter);
app.use("/api/auth/register", authRateLimiter);
app.use("/api/auth/refresh", authRateLimiter);

app.use(express.json({limit:"100kb"}));
app.use("/api/auth", authRoutes);
app.use("/api/menus", menuRoutes);
app.use("/api/dishes", dishRoutes);
app.use("/api/timeSlots", timeSlotRoutes);
app.use("/api/orders", orderRoutes);
app.use("/api/admin", adminRoutes);

app.get("/api/auth/me", protect, async (req, res, next) => {
    try {
        const user = await User.findById(req.user.id);
        if (!user) {
            return res.status(404).json({success: false, message: "Utilisateur introuvable."});
        }
        res.json({success: true, data: publicUser(user)});
    } catch(error) {
        next(error);
    }
});

app.get("/health", (req, res) => {
    res.status(200).json({
        success: true,
        message: "campusEats API operationnelle"
    });
});

app.use(notFound);
app.use(errorHandler);

export default app;