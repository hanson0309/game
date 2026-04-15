const { getCollection } = require('../../_lib/db');
const { sendJson, methodNotAllowed } = require('../../_lib/response');

module.exports = async (req, res) => {
  if (req.method !== 'POST') return methodNotAllowed(res);

  try {
    const { guildId } = req.query || {};
    const { playerId, amount } = req.body || {};

    if (!guildId || !playerId) {
      return sendJson(res, 400, { success: false, error: '缺少必要参数' });
    }

    if (!amount || amount <= 0) {
      return sendJson(res, 400, { success: false, error: '捐献数量必须大于0' });
    }

    const guildsCollection = await getCollection('guilds');

    const guild = await guildsCollection.findOne({ guildId });
    if (!guild) return sendJson(res, 404, { success: false, error: '工会不存在' });

    await guildsCollection.updateOne(
      { guildId, 'members.playerId': playerId },
      {
        $inc: { 'treasury.spiritStones': amount, 'members.$.contribution': amount },
        $set: { updatedAt: new Date() },
      }
    );

    return sendJson(res, 200, { success: true, message: '捐献成功', contribution: amount });
  } catch (error) {
    return sendJson(res, 500, { success: false, error: '捐献失败', message: error.message });
  }
};
