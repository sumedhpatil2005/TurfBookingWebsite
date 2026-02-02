import express from 'express';
import { createGame, getGames, joinGame, getMyHostedGames } from '../controllers/gameController';
import { authenticate } from '../middleware/auth';

const router = express.Router();

router.get('/', getGames);
router.get('/my-hosted', authenticate, getMyHostedGames);
router.post('/', authenticate, createGame);
router.post('/:gameId/join', authenticate, joinGame);

export default router;
