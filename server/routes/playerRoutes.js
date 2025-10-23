const express = require('express');
const router = express.Router();
const playerController = require('../controllers/playerController');

// 玩家路由
router.post('/register', playerController.registerPlayer);
router.get('/:playerId', playerController.getPlayerInfo);
router.put('/:playerId', playerController.updatePlayerInfo);

// 批量更新玩家数据
router.post('/:playerId/batch-update', playerController.batchUpdatePlayer);

module.exports = router;
