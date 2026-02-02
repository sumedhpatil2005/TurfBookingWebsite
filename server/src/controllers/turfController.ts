import { Request, Response } from 'express';
import { PrismaClient } from '@prisma/client';
import bcrypt from 'bcryptjs';
import { AuthRequest } from '../middleware/auth';

const prisma = new PrismaClient();

// Super Admin Only
export const createTurf = async (req: AuthRequest, res: Response) => {
    try {
        const { name, location, pricePerHour, description, images, ownerEmail, ownerName } = req.body;

        if (!name || !location || !pricePerHour || !ownerEmail) {
            return res.status(400).json({ message: 'Missing required fields' });
        }

        // 1. Handle Owner Assignment
        let ownerId: string;
        let owner = await prisma.user.findUnique({ where: { email: ownerEmail } });

        if (owner) {
            // User exists
            ownerId = owner.id;
            // Upgrade role if currently just a PLAYER
            if (owner.role === 'PLAYER') {
                owner = await prisma.user.update({
                    where: { id: ownerId },
                    data: { role: 'TURF_OWNER' },
                });
            }
        } else {
            // Create new User
            const tempPassword = Math.random().toString(36).slice(-8); // Simple temp password
            const hashedPassword = await bcrypt.hash(tempPassword, 10);

            owner = await prisma.user.create({
                data: {
                    email: ownerEmail,
                    name: ownerName || 'Turf Owner',
                    password: hashedPassword,
                    role: 'TURF_OWNER',
                },
            });
            ownerId = owner.id;

            // TODO: In a real app, send email with tempPassword here
            console.log(`[DEV] Created new owner ${ownerEmail} with password: ${tempPassword}`);
        }

        // 2. Create Turf
        const turf = await prisma.turf.create({
            data: {
                name,
                location,
                description,
                pricePerHour: Number(pricePerHour),
                images: images || [],
                ownerId,
                isActive: true,
            },
        });

        return res.status(201).json({ message: 'Turf created successfully', turf, owner });
    } catch (error) {
        console.error('Create Turf Error:', error);
        return res.status(500).json({ message: 'Internal server error' });
    }
};

// Public
export const getAllTurfs = async (_req: Request, res: Response) => {
    try {
        const turfs = await prisma.turf.findMany({
            where: { isActive: true },
            include: {
                owner: {
                    select: { name: true, email: true }
                }
            }
        });
        return res.json(turfs);
    } catch (error) {
        return res.status(500).json({ message: 'Internal server error' });
    }
};

// Admin Only
export const getAllTurfsAdmin = async (req: AuthRequest, res: Response) => {
    try {
        const userRole = req.user?.role;
        if (userRole !== 'SUPER_ADMIN' && userRole !== 'ADMIN') {
            return res.status(403).json({ message: 'Access denied' });
        }

        const turfs = await prisma.turf.findMany({
            include: {
                owner: {
                    select: { name: true, email: true }
                }
            },
            orderBy: { createdAt: 'desc' }
        });
        return res.json(turfs);
    } catch (error) {
        return res.status(500).json({ message: 'Internal server error' });
    }
};

// Public
export const getTurfById = async (req: Request, res: Response) => {
    try {
        const { id } = req.params;
        const turf = await prisma.turf.findUnique({
            where: { id },
            include: {
                owner: { select: { name: true, email: true } },
                slots: true,
            },
        });

        if (!turf) {
            return res.status(404).json({ message: 'Turf not found' });
        }

        return res.json(turf);
    } catch (error) {
        return res.status(500).json({ message: 'Internal server error' });
    }
};

// Owner or Admin
export const updateTurf = async (req: AuthRequest, res: Response) => {
    try {
        const { id } = req.params;
        const userId = req.user?.userId;
        const userRole = req.user?.role;

        const turf = await prisma.turf.findUnique({ where: { id } });
        if (!turf) {
            return res.status(404).json({ message: 'Turf not found' });
        }

        // Role Check: Must be Super Admin OR the Owner of this turf
        // Relaxing check to include 'ADMIN' just in case, and logging for debug
        console.log(`[DEBUG] Update Turf: UserRole=${userRole}, UserId=${userId}, OwnerId=${turf.ownerId}`);

        const isSuperAdmin = userRole === 'SUPER_ADMIN' || userRole === 'ADMIN'; // Allow ADMIN too
        const isOwner = turf.ownerId === userId;

        if (!isSuperAdmin && !isOwner) {
            return res.status(403).json({
                message: `Not authorized. Role: ${userRole}, IsOwner: ${isOwner}`
            });
        }

        const updatedTurf = await prisma.turf.update({
            where: { id },
            data: {
                ...req.body,
                // Ensure price is handled if present
                ...(req.body.pricePerHour && { pricePerHour: Number(req.body.pricePerHour) }),
            },
        });

        return res.json(updatedTurf);
    } catch (error) {
        return res.status(500).json({ message: 'Internal server error' });
    }
};

export const getMyTurfs = async (req: AuthRequest, res: Response) => {
    try {
        const userId = req.user?.userId;
        const turfs = await prisma.turf.findMany({
            where: { ownerId: userId },
            include: {
                bookings: true
            }
        });
        return res.json(turfs);
    } catch (error) {
        return res.status(500).json({ message: 'Internal server error' });
    }
};
