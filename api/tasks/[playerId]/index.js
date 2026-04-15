const { getCollection } = require('../../_lib/db');
const { sendJson, methodNotAllowed } = require('../../_lib/response');

module.exports = async (req, res) => {
  try {
    const { playerId } = req.query || {};

    if (!playerId) {
      return sendJson(res, 400, { success: false, error: '缺少必要参数: playerId' });
    }

    const tasksCollection = await getCollection('player_tasks');

    if (req.method === 'GET') {
      const playerTasks = await tasksCollection.findOne({ playerId });

      if (!playerTasks) {
        return sendJson(res, 200, {
          success: true,
          data: { playerId, tasks: [], lastUpdated: new Date().toISOString() },
        });
      }

      return sendJson(res, 200, { success: true, data: playerTasks });
    }

    if (req.method === 'POST') {
      const { tasks } = req.body || {};

      const result = await tasksCollection.updateOne(
        { playerId },
        { $set: { tasks, lastUpdated: new Date().toISOString() } },
        { upsert: true }
      );

      return sendJson(res, 200, {
        success: true,
        message: '任务进度已更新',
        data: { playerId, modified: result.modifiedCount, upserted: result.upsertedCount },
      });
    }

    return methodNotAllowed(res);
  } catch (error) {
    return sendJson(res, 500, { success: false, error: '任务操作失败', message: error.message });
  }
};
