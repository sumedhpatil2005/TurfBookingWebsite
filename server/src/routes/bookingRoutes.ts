import express from 'express';
import { createBooking, getMyBookings, getTurfBookings, updateBookingStatus } from '../controllers/bookingController';
import { authenticate } from '../middleware/auth';

const router = express.Router();

// Public availability check
router.get('/:turfId/slots', getTurfBookings);

router.post('/', authenticate, createBooking);
router.get('/my', authenticate, getMyBookings);
router.patch('/:id/status', authenticate, updateBookingStatus);

export default router;
