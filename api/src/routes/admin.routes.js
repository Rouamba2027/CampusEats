import { Router } from "express";
import { protect, allowRoles } from "../middlewares/auth.middlewares.js";
import { getStats, getStaff, addStaff, getMenus, getUsers, setUserActive, getDishes, getSettings, updateSettings } from "../controllers/admin.controllers.js";

const router = Router();
router.use(protect, allowRoles("admin"));

router.get("/stats", getStats);
router.get("/menus", getMenus);
router.get("/staff", getStaff);
router.post("/staff", addStaff);
router.get("/users", getUsers);
router.patch("/users/:id/active", setUserActive);
router.get("/dishes", getDishes);
router.get("/settings", getSettings);
router.patch("/settings", updateSettings);

export default router;
