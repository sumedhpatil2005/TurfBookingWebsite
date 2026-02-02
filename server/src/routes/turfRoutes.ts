import express from 'express';
import { createTurf, getAllTurfs, getTurfById, updateTurf, getMyTurfs, getAllTurfsAdmin } from '../controllers/turfController';
import { authenticate, authorize } from '../middleware/auth';

const router = express.Router();

// Public
router.get('/', getAllTurfs);
router.get('/admin/all', authenticate, getAllTurfsAdmin); // New admin route
router.get('/my', authenticate, authorize(['TURF_OWNER']), getMyTurfs); // Specific path before :id
router.get('/:id', getTurfById);

// Protected
// Only Super Admin can create turfs (and assign owners)
router.post('/', authenticate, authorize(['SUPER_ADMIN']), createTurf);

// Owner or Admin can update
// logic inside controller verifies ownership if not admin
router.put('/:id', authenticate, authorize(['SUPER_ADMIN', 'TURF_OWNER']), updateTurf);

export default router;
