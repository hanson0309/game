const { getCollection } = require('../../_lib/db');
const { sendJson, methodNotAllowed } = require('../../_lib/response');

module.exports = async (req, res) => {
  if (req.method !== 'PUT') return methodNotAllowed(res);

  try {
    const { guildId } = req.query || {};
    const { playerId, announcement } = req.body || {};

    if (!guildId || !playerId || announcement === undefined) {
      return sendJson(res, 400, { success: false, error: '缺少必要参数' });
    }

    const guildsCollection = await getCollection('guilds');

    const guild = await guildsCollection.findOne({ guildId });
    if (!guild) return sendJson(res, 404, { success: false, error: '工会不存在' });

    const member = (guild.members || []).find((m) => m.playerId === playerId);
    if (!member || (member.role !== 'leader' && member.role !== 'elder')) {
      return sendJson(res, 403, { success: false, error: '没有权限' });
    }

    await guildsCollection.updateOne(
      { guildId },
      { $set: { announcement, updatedAt: new Date() } }
    );

    return sendJson(res, 200, { success: true, message: '公告更新成功' });
  } catch (error) {
    return sendJson(res, 500, { success: false, error: '更新公告失败', message: error.message });
  }
};
