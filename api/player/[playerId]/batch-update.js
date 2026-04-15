const { getCollection } = require('../../_lib/db');
const { sendJson, methodNotAllowed } = require('../../_lib/response');

module.exports = async (req, res) => {
  if (req.method !== 'POST') return methodNotAllowed(res);

  try {
    const { playerId } = req.query || {};
    const updates = req.body || {};

    if (!playerId) {
      return sendJson(res, 400, {
        success: false,
        error: '缺少必要参数: playerId',
      });
    }

    const playersCollection = await getCollection('players');

    updates.updatedAt = new Date();

    const result = await playersCollection.updateOne(
      { playerId },
      { $set: updates },
      { upsert: true }
    );

    return sendJson(res, 200, {
      success: true,
      message: '批量更新成功',
      data: {
        playerId,
        modified: result.modifiedCount,
        upserted: result.upsertedCount,
      },
    });
  } catch (error) {
    return sendJson(res, 500, {
      success: false,
      error: '批量更新失败',
      message: error.message,
    });
  }
};
