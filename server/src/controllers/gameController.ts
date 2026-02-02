import { Request, Response } from 'express';
import { PrismaClient } from '@prisma/client';
import { AuthRequest } from '../middleware/auth';

const prisma = new PrismaClient();

// Host a Game
export const createGame = async (req: AuthRequest, res: Response) => {
    try {
        const userId = req.user?.userId;
        const { turfId, date, startTime, endTime, neededPlayers } = req.body;

        const game = await prisma.game.create({
            data: {
                hostId: userId!,
                turfId,
                date: new Date(date), // Ensure ISO string
                startTime,
                endTime,
                neededPlayers: parseInt(neededPlayers),
                joinedPlayersCount: 1, // Host is first player
                players: {
                    create: { userId: userId! }
                }
            },
            include: {
                host: { select: { name: true } },
                turf: { select: { name: true, location: true } }
            }
        });

        return res.status(201).json(game);
    } catch (error) {
        console.error(error);
        return res.status(500).json({ message: 'Internal server error' });
    }
};

// Join a Game
export const joinGame = async (req: AuthRequest, res: Response) => {
    try {
        const userId = req.user?.userId;
        const { gameId } = req.params;

        const game = await prisma.game.findUnique({ where: { id: gameId } });
        if (!game) return res.status(404).json({ message: 'Game not found' });

        if (game.joinedPlayersCount >= game.neededPlayers) {
            return res.status(400).json({ message: 'Game is full' });
        }

        const existing = await prisma.gamePlayer.findFirst({
            where: { gameId, userId }
        });
        if (existing) {
            return res.status(400).json({ message: 'Already joined' });
        }

        // Transaction to ensure count consistency
        const result = await prisma.$transaction(async (tx) => {
            await tx.gamePlayer.create({
                data: { gameId, userId: userId! }
            });
            const updatedGame = await tx.game.update({
                where: { id: gameId },
                data: { joinedPlayersCount: { increment: 1 } },
                include: {
                    host: { select: { name: true } },
                    turf: { select: { name: true, location: true } }
                }
            });
            return updatedGame;
        });

        return res.json(result);
    } catch (error) {
        return res.status(500).json({ message: 'Internal server error' });
    }
};

// Get Available Games
export const getGames = async (_req: Request, res: Response) => {
    try {
        const games = await prisma.game.findMany({
            where: {
                date: { gte: new Date() }, // Future games only
            },
            include: {
                host: { select: { name: true } },
                turf: { select: { name: true, location: true } }
            },
            orderBy: { date: 'asc' }
        });
        return res.json(games);
    } catch (error) {
        return res.status(500).json({ message: 'Internal server error' });
    }
};

// Get Games Hosted by Current User
export const getMyHostedGames = async (req: AuthRequest, res: Response) => {
    try {
        const userId = req.user?.userId;

        const games = await prisma.game.findMany({
            where: {
                hostId: userId
            },
            include: {
                host: { select: { name: true, email: true } },
                turf: { select: { name: true, location: true } },
                players: {
                    include: {
                        user: { select: { name: true, email: true } }
                    }
                }
            },
            orderBy: { date: 'desc' }
        });

        return res.json(games);
    } catch (error) {
        console.error('Get My Hosted Games Error:', error);
        return res.status(500).json({ message: 'Internal server error' });
    }
};
