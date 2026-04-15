const { getCollection } = require('../../_lib/db');
const { sendJson, methodNotAllowed } = require('../../_lib/response');

module.exports = async (req, res) => {
  if (req.method !== 'POST') return methodNotAllowed(res);

  try {
    const { playerId } = req.query || {};
    const { taskId } = req.body || {};

    if (!playerId) {
      return sendJson(res, 400, { success: false, error: '缺少必要参数: playerId' });
    }

    const tasksCollection = await getCollection('player_tasks');
    const playerTasks = await tasksCollection.findOne({ playerId });

    if (!playerTasks) {
      return sendJson(res, 404, { success: false, error: '未找到玩家任务数据' });
    }

    const taskIndex = (playerTasks.tasks || []).findIndex((t) => t.taskId === taskId);
    if (taskIndex === -1) {
      return sendJson(res, 404, { success: false, error: '未找到该任务' });
    }

    playerTasks.tasks[taskIndex].status = 'claimed';
    playerTasks.tasks[taskIndex].claimedAt = new Date().toISOString();

    await tasksCollection.updateOne(
      { playerId },
      { $set: { tasks: playerTasks.tasks, lastUpdated: new Date().toISOString() } }
    );

    return sendJson(res, 200, {
      success: true,
      message: '任务奖励已领取',
      data: { taskId, status: 'claimed' },
    });
  } catch (error) {
    return sendJson(res, 500, { success: false, error: '领取任务奖励失败', message: error.message });
  }
};
