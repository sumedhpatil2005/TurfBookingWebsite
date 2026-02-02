import { Router } from 'express';
import { getAdminStats } from '../controllers/statsController';
import { authenticate } from '../middleware/auth';

const router = Router();

router.get('/admin', authenticate, getAdminStats);

export default router;
