import {Router} from "express";
import {register, login, saveFcmToken, removeFcmToken} from "../controllers/auth.controllers.js";
import {protect} from "../middlewares/auth.middlewares.js";

const router =Router();

router.post("/register", register)
router.post("/login", login)
router.post("/fcm-token", protect, saveFcmToken)
router.delete("/fcm-token", protect, removeFcmToken)

export default router;