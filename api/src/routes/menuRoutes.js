import { Router } from 'express';
import { createDish, deleteDish, getDayMenu, getDishById, getWeeklyMenu, updateDish } from '../controllers/menuController.js';
import { authorize, protect } from '../middlewares/auth.js';

const router = Router();

router.get('/week', getWeeklyMenu);
router.get('/day/:day', getDayMenu);
router.get('/:id', getDishById);
router.post('/', protect, authorize('admin'), createDish);
router.patch('/:id', protect, authorize('admin'), updateDish);
router.delete('/:id', protect, authorize('admin'), deleteDish);

export default router;
