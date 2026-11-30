import {Router} from "express";
import {create, list, update, favorites, addFavorite, removeFavorite} from "../controllers/dish.controllers.js"
import {protect ,allowRoles} from "../middlewares/auth.middlewares.js"

const router = Router();

router.get("/favorites", protect, allowRoles("student"), favorites);
router.put("/:id/favorite", protect, allowRoles("student"), addFavorite);
router.delete("/:id/favorite", protect, allowRoles("student"), removeFavorite);
router.get("/", list);
router.post("/", protect, allowRoles("admin"), create);
router.patch("/:id", protect, allowRoles("admin"), update);


export default router;