import {Router} from "express";
import {register, login, refresh, logout, registerDeviceToken, unregisterDeviceToken} from "../controllers/auth.controllers.js";
import {protect} from "../middlewares/auth.middlewares.js";

const router =Router();

router.post("/register", register)
router.post("/login", login)
router.post("/refresh", refresh)
router.post("/logout", logout)
router.post("/fcm-token", protect, registerDeviceToken)
router.delete("/fcm-token", protect, unregisterDeviceToken)

export default router;
