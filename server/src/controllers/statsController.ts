import { Response } from 'express';
import { PrismaClient } from '@prisma/client';
import { AuthRequest } from '../middleware/auth';

const prisma = new PrismaClient();

export const getAdminStats = async (req: AuthRequest, res: Response) => {
    try {
        const userRole = req.user?.role;

        // Only super admins can access stats
        if (userRole !== 'SUPER_ADMIN') {
            return res.status(403).json({ message: 'Access denied' });
        }

        // Get total turfs count
        const totalTurfs = await prisma.turf.count();

        // Get active turfs count
        const activeTurfs = await prisma.turf.count({
            where: { isActive: true }
        });

        // Get inactive turfs count
        const inactiveTurfs = await prisma.turf.count({
            where: { isActive: false }
        });

        // Get total active players count (players who have made at least one booking or joined a game)
        const activePlayers = await prisma.user.count({
            where: {
                role: 'PLAYER',
                OR: [
                    { bookings: { some: {} } },
                    { joinedGames: { some: {} } }
                ]
            }
        });

        // Get total bookings count
        const totalBookings = await prisma.booking.count();

        // Get active bookings count (pending or confirmed)
        const activeBookings = await prisma.booking.count({
            where: {
                status: { in: ['PENDING', 'CONFIRMED'] }
            }
        });

        // Get total games count
        const totalGames = await prisma.game.count();

        const stats = {
            totalTurfs,
            activeTurfs,
            inactiveTurfs,
            activePlayers,
            totalBookings,
            activeBookings,
            totalGames
        };

        return res.json(stats);
    } catch (error) {
        console.error('Get Admin Stats Error:', error);
        return res.status(500).json({ message: 'Internal server error' });
    }
};
