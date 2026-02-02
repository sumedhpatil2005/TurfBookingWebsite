import { Request, Response } from 'express';
import { PrismaClient } from '@prisma/client';
import { AuthRequest } from '../middleware/auth';

const prisma = new PrismaClient();

export const createBooking = async (req: AuthRequest, res: Response) => {
    try {
        const userId = req.user?.userId;
        const { turfId, bookingDate, startTime, endTime, totalAmount } = req.body; // bookingDate: ISO string

        // Normalize date to midnight (UTC or local? Using Date object handles it relative to server)
        // Best practice: Store dates as UTC midnight
        const dateObj = new Date(bookingDate);
        dateObj.setHours(0, 0, 0, 0);

        // Basic collision check
        const existing = await prisma.booking.findFirst({
            where: {
                turfId,
                bookingDate: dateObj, // Check against normalized date
                startTime,
                status: { in: ['PENDING', 'CONFIRMED'] },
            },
        });

        if (existing) {
            return res.status(400).json({ message: 'Slot already booked' });
        }

        const booking = await prisma.booking.create({
            data: {
                userId: userId!,
                turfId,
                bookingDate: dateObj, // Store normalized date
                startTime,
                endTime,
                totalAmount: parseFloat(totalAmount),
                status: 'PENDING',
            },
        });

        return res.status(201).json(booking);
    } catch (error: any) {
        console.error('Create Booking Error:', error);
        // Returning actual error for debugging
        return res.status(500).json({ message: error.message || 'Internal server error' });
    }
};

export const getMyBookings = async (req: AuthRequest, res: Response) => {
    try {
        const userId = req.user?.userId;
        const bookings = await prisma.booking.findMany({
            where: { userId },
            include: { turf: true },
            orderBy: { createdAt: 'desc' },
        });
        return res.json(bookings);
    } catch (error) {
        return res.status(500).json({ message: 'Internal server error' });
    }
};

// Public: Get bookings for a turf on a specific date to show availability
export const getTurfBookings = async (req: Request, res: Response) => {
    try {
        const { turfId } = req.params;
        const { date } = req.query; // YYYY-MM-DD

        if (!date) {
            return res.status(400).json({ message: 'Date is required' });
        }

        const startOfDay = new Date(date as string);
        const endOfDay = new Date(date as string);
        endOfDay.setDate(endOfDay.getDate() + 1);

        const bookings = await prisma.booking.findMany({
            where: {
                turfId,
                bookingDate: {
                    gte: startOfDay,
                    lt: endOfDay,
                },
                status: { in: ['CONFIRMED', 'PENDING'] },
            },
            select: { startTime: true, endTime: true, status: true },
        });

        return res.json(bookings);
    } catch (error) {
        return res.status(500).json({ message: 'Internal server error' });
    }
};

export const updateBookingStatus = async (req: AuthRequest, res: Response) => {
    try {
        const { id } = req.params;
        const { status } = req.body; // CONFIRMED, REJECTED, CANCELLED
        const userId = req.user?.userId;
        const userRole = req.user?.role;

        const booking = await prisma.booking.findUnique({
            where: { id },
            include: { turf: true }
        });

        if (!booking) {
            return res.status(404).json({ message: 'Booking not found' });
        }

        // Authorization logic
        let isAuthorized = false;

        if (userRole === 'SUPER_ADMIN') {
            isAuthorized = true;
        } else if (userRole === 'TURF_OWNER') {
            if (booking.turf.ownerId === userId) {
                isAuthorized = true;
            }
        } else if (userRole === 'PLAYER') {
            if (booking.userId === userId && status === 'CANCELLED' && booking.status === 'PENDING') {
                isAuthorized = true;
            }
        }

        if (!isAuthorized) {
            return res.status(403).json({ message: 'Not authorized to update this booking' });
        }

        const updatedBooking = await prisma.booking.update({
            where: { id },
            data: { status },
        });

        return res.json(updatedBooking);
    } catch (error) {
        return res.status(500).json({ message: 'Internal server error' });
    }
};
