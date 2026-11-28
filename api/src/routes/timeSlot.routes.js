import {Router} from "express";
import {create, close ,list} from "../controllers/timeSlot.controllers.js";
import {protect, allowRoles} from "../middlewares/auth.middlewares.js";

const router = Router();

router.get("/", list);
router.post("/", protect , allowRoles("admin"), create);
router.patch("/:id/close", protect ,allowRoles("admin"), close)


export default router;
