import {Router} from "express";
import {register, login, refresh, logout, me, saveFcmToken, removeFcmToken, forgotPassword, changeForgottenPassword} from "../controllers/auth.controllers.js";
import {protect} from "../middlewares/auth.middlewares.js";
import {authRateLimiter, passwordResetRateLimiter} from "../middlewares/auth-rate-limiter.js";

const router = Router();

router.post("/register", authRateLimiter, register);
router.post("/login", authRateLimiter, login);
router.post("/forgot-password", passwordResetRateLimiter, forgotPassword);
router.post("/reset-password", passwordResetRateLimiter, changeForgottenPassword);
router.post("/refresh", authRateLimiter, refresh);
router.post("/logout", logout);
router.get("/me", protect, me);
router.post("/fcm-token", protect, saveFcmToken);
router.delete("/fcm-token", protect, removeFcmToken);

export default router;
