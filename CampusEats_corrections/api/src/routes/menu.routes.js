import {Router} from "express";
import {create, list, published} from "../controllers/menu.controllers.js";
import {protect, allowRoles, optionalAuth} from "../middlewares/auth.middlewares.js";

const router = Router();

router.get("/", optionalAuth, list);
router.post("/", protect, allowRoles("admin"), create);
router.patch("/:id/publish", protect, allowRoles("admin"), published);

export default router;