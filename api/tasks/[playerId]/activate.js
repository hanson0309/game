const { getCollection } = require('../../_lib/db');
const { sendJson, methodNotAllowed } = require('../../_lib/response');

module.exports = async (req, res) => {
  if (req.method !== 'POST') return methodNotAllowed(res);

  try {
    const { playerId } = req.query || {};
    const { taskId, taskData } = req.body || {};

    if (!playerId) {
      return sendJson(res, 400, { success: false, error: '缺少必要参数: playerId' });
    }

    const tasksCollection = await getCollection('player_tasks');

    const result = await tasksCollection.updateOne(
      { playerId },
      {
        $push: { tasks: { taskId, ...taskData, activatedAt: new Date().toISOString() } },
        $set: { lastUpdated: new Date().toISOString() },
      },
      { upsert: true }
    );

    return sendJson(res, 200, {
      success: true,
      message: '任务已激活',
      data: { taskId, modified: result.modifiedCount },
    });
  } catch (error) {
    return sendJson(res, 500, { success: false, error: '激活任务失败', message: error.message });
  }
};
