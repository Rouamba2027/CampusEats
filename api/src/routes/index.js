import { Router } from 'express';
import authRoutes from './authRoutes.js';
import menuRoutes from './menuRoutes.js';
import orderRoutes from './orderRoutes.js';
import slotRoutes from './slotRoutes.js';

const router = Router();

router.get('/health', (req, res) => {
  res.status(200).json({ success: true, message: 'API CampusEats opérationnelle' });
});

router.use('/auth', authRoutes);
router.use('/menu', menuRoutes);
router.use('/slots', slotRoutes);
router.use('/orders', orderRoutes);

export default router;
