const express = require('express');
const router = express.Router();
const achievementController = require('../controllers/achievementController');

// 获取玩家所有成就
router.get('/:playerId', achievementController.getPlayerAchievements);

// 更新成就进度
router.post('/:playerId/progress', achievementController.updateAchievementProgress);

// 领取成就奖励
router.post('/:playerId/claim', achievementController.claimAchievementReward);

// 检查成就完成状态
router.post('/:playerId/check', achievementController.checkAchievements);

module.exports = router;
