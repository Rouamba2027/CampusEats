import {Router} from "express";
import {create, list ,update} from "../controllers/dish.controllers.js"
import {protect ,allowRoles} from "../middlewares/auth.middlewares.js"

const router = Router();

router.get("/", list);
router.post("/", protect, allowRoles("admin"), create);
router.patch("/:id", protect, allowRoles("admin"), update);


export default router;