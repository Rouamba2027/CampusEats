import {Router} from "express";
import {create, list, getById, update, favorites, setFavorite, removeFavorite, uploadImage} from "../controllers/dish.controllers.js"
import {protect ,allowRoles} from "../middlewares/auth.middlewares.js"

const router = Router();

router.get("/", list);
router.get("/favorites", protect, favorites);
router.get("/:id", getById);
router.put("/:id/favorite", protect, setFavorite);
router.delete("/:id/favorite", protect, removeFavorite);
router.post("/upload", protect, allowRoles("admin"), uploadImage);
router.post("/", protect, allowRoles("admin"), create);
router.patch("/:id", protect, allowRoles("admin"), update);


export default router;
