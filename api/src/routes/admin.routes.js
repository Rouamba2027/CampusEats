import { Router } from "express";
import { protect, allowRoles } from "../middlewares/auth.middlewares.js";
import { getStats, getStaff, addStaff, getMenus } from "../controllers/admin.controllers.js";

const router = Router();
router.use(protect, allowRoles("admin"));

router.get("/stats", getStats);
router.get("/menus", getMenus);
router.get("/staff", getStaff);
router.post("/staff", addStaff);

export default router;
