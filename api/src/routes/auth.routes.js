import {Router} from "express";
import {register, login, refresh, logout, me, saveFcmToken, removeFcmToken} from "../controllers/auth.controllers.js";
import {protect} from "../middlewares/auth.middlewares.js";
import {authRateLimiter} from "../middlewares/auth-rate-limiter.js";

const router = Router();

router.post("/register", authRateLimiter, register);
router.post("/login", authRateLimiter, login);
router.post("/refresh", authRateLimiter, refresh);
router.post("/logout", logout);
router.get("/me", protect, me);
router.post("/fcm-token", protect, saveFcmToken);
router.delete("/fcm-token", protect, removeFcmToken);

export default router;