const { getCollection } = require('../../_lib/db');
const { sendJson, methodNotAllowed } = require('../../_lib/response');

module.exports = async (req, res) => {
  if (req.method !== 'POST') return methodNotAllowed(res);

  try {
    const { guildId } = req.query || {};
    const { leaderId, targetPlayerId } = req.body || {};

    if (!guildId || !leaderId || !targetPlayerId) {
      return sendJson(res, 400, { success: false, error: '缺少必要参数' });
    }

    const guildsCollection = await getCollection('guilds');

    const guild = await guildsCollection.findOne({ guildId });
    if (!guild) return sendJson(res, 404, { success: false, error: '工会不存在' });

    if (guild.leaderId !== leaderId) {
      return sendJson(res, 403, { success: false, error: '只有会长可以撤销长老' });
    }

    await guildsCollection.updateOne(
      { guildId, 'members.playerId': targetPlayerId },
      { $set: { 'members.$.role': 'member', updatedAt: new Date() } }
    );

    return sendJson(res, 200, { success: true, message: '撤销成功' });
  } catch (error) {
    return sendJson(res, 500, { success: false, error: '撤销失败', message: error.message });
  }
};
