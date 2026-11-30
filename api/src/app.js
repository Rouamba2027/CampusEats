import express from "express";
import cors from "cors";
import helmet from "helmet";
import morgan from "morgan";
import authRoutes from "./routes/auth.routes.js"
import menuRoutes from "./routes/menu.routes.js";
import {notFound, errorHandler} from "./middlewares/errorHandler.js"
import dishRoutes from "./routes/dish.routes.js"
import timeSlotRoutes from "./routes/timeSlot.routes.js"
import orderRoutes from "./routes/order.routes.js"
import adminRoutes from "./routes/admin.routes.js"
import { uploadsDirectory } from "./config/uploads.js";

const app= express()
app.use("/api/dishes/upload", express.raw({
  type: ["image/jpeg", "image/png", "image/webp"],
  limit: "5mb",
}));
app.use(express.json({limit:"100kb"}));
const rawClientUrl = process.env.CLIENT_URL || "*";
const allowedOrigins = rawClientUrl
  .split(",")
  .map((s) => s.trim())
  .filter(Boolean);
const isProd = process.env.NODE_ENV === "production";
const allowWildcard = allowedOrigins.includes("*") && !isProd;

app.use(
  cors({
    origin(origin, callback) {
      if (!origin) return callback(null, true);
      if (allowWildcard) return callback(null, true);
      if (allowedOrigins.includes(origin)) return callback(null, true);
      return callback(null, false);
    },
  })
);
app.use(helmet());
app.use(morgan("dev"));
app.use("/uploads", express.static(uploadsDirectory, {
  dotfiles: "deny",
  index: false,
  setHeaders(res) {
    res.setHeader("X-Content-Type-Options", "nosniff");
  },
}));
app.use("/api/auth", authRoutes);
app.use("/api/menus", menuRoutes);
app.use("/api/dishes", dishRoutes);
app.use("/api/timeSlots", timeSlotRoutes)
app.use("/api/orders", orderRoutes)
app.use("/api/admin", adminRoutes)
app.get("/health", (req , res) =>{
    res.status(200).json({
        success:true,
        message: "campusEats API operationnelle"
    });
})
app.use(notFound);
app.use(errorHandler);

export default app;
