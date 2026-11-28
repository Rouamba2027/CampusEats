import { Router } from 'express';
import { loginStaff, loginStudent, me, registerStudent } from '../controllers/authController.js';
import { protect } from '../middlewares/auth.js';

const router = Router();

router.post('/register', registerStudent);
router.post('/login', loginStudent);
router.post('/staff/login', loginStaff);
router.get('/me', protect, me);

export default router;
