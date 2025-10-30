const express = require('express');
const router = express.Router();
const {
  getCurrentBoss,
  getBossHistory,
} = require('../controllers/worldBossController');

/**
 * 世界BOSS路由
 */

// 获取当前BOSS状态
router.get('/current', getCurrentBoss);

// 获取BOSS战斗历史
router.get('/history', getBossHistory);

module.exports = router;
