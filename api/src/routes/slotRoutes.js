import { Router } from 'express';
import { createSlot, getSlots, updateSlot } from '../controllers/slotController.js';
import { authorize, protect } from '../middlewares/auth.js';

const router = Router();

router.get('/', getSlots);
router.post('/', protect, authorize('admin'), createSlot);
router.patch('/:id', protect, authorize('admin', 'staff'), updateSlot);

export default router;
