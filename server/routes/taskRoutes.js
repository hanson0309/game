const express = require('express');
const router = express.Router();
const taskController = require('../controllers/taskController');

// 获取玩家所有任务
router.get('/:playerId', taskController.getPlayerTasks);

// 更新任务进度
router.post('/:playerId/progress', taskController.updateTaskProgress);

// 领取任务奖励
router.post('/:playerId/claim', taskController.claimTaskReward);

// 激活任务
router.post('/:playerId/activate', taskController.activateTask);

// 重置日常/周常任务
router.post('/:playerId/refresh', taskController.refreshTasks);

module.exports = router;
