import  {Router} from "express";
import {create, mine, staffList, updateStatus, cancel} from "../controllers/order.controllers.js"
import {protect, allowRoles} from "../middlewares/auth.middlewares.js"

const router = Router();

router.post("/", protect, allowRoles("student"), create);
router.get("/mine", protect, allowRoles("student"), mine);
router.patch("/:id/cancel", protect, allowRoles("student"), cancel);
router.get("/staffList", protect, allowRoles("staff","admin"), staffList);
router.patch("/:id/status", protect, allowRoles("staff", "admin"), updateStatus);

export default router;
