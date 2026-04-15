const { getCollection } = require('../../_lib/db');
const { sendJson, methodNotAllowed } = require('../../_lib/response');

module.exports = async (req, res) => {
  if (req.method !== 'POST') return methodNotAllowed(res);

  try {
    const { playerId } = req.query || {};
    const { taskType } = req.body || {};

    if (!playerId) {
      return sendJson(res, 400, { success: false, error: '缺少必要参数: playerId' });
    }

    const tasksCollection = await getCollection('player_tasks');
    const playerTasks = await tasksCollection.findOne({ playerId });

    if (!playerTasks) {
      return sendJson(res, 200, { success: true, message: '没有需要刷新的任务' });
    }

    const filteredTasks = (playerTasks.tasks || []).filter((task) => {
      return !(task.type === taskType && task.status === 'claimed');
    });

    await tasksCollection.updateOne(
      { playerId },
      { $set: { tasks: filteredTasks, lastUpdated: new Date().toISOString() } }
    );

    return sendJson(res, 200, {
      success: true,
      message: `${taskType === 'daily' ? '日常' : '周常'}任务已刷新`,
      data: { removed: (playerTasks.tasks || []).length - filteredTasks.length },
    });
  } catch (error) {
    return sendJson(res, 500, { success: false, error: '刷新任务失败', message: error.message });
  }
};
