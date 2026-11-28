import { Router } from 'express';
import { cancelOrder, createOrder, getAllOrders, getMyOrders, getOrderById, updateOrderStatus } from '../controllers/orderController.js';
import { authorize, protect } from '../middlewares/auth.js';

const router = Router();

router.use(protect);
router.post('/', authorize('student', 'admin'), createOrder);
router.get('/me', getMyOrders);
router.get('/', authorize('staff', 'admin'), getAllOrders);
router.get('/:id', getOrderById);
router.patch('/:id/cancel', cancelOrder);
router.patch('/:id/status', authorize('staff', 'admin'), updateOrderStatus);

export default router;
