import {Router} from "express";
import {create, list, published} from "../controllers/menu.controllers.js";
import {protect, allowRoles} from "../middlewares/auth.middlewares.js";

const router = Router();

router.get("/", list);
router.post("/", protect, allowRoles("admin"), create);
router.patch("/:id/publish", protect, allowRoles("admin"), published);

export default router;