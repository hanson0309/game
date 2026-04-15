const { getCollection } = require('../../../_lib/db');
const { sendJson, methodNotAllowed } = require('../../../_lib/response');

module.exports = async (req, res) => {
  if (req.method !== 'GET') return methodNotAllowed(res);

  try {
    const { guildId, limit = 50 } = req.query || {};

    if (!guildId) {
      return sendJson(res, 400, { success: false, error: '缺少必要参数: guildId' });
    }

    const guildsCollection = await getCollection('guilds');

    const guild = await guildsCollection.findOne({ guildId });
    if (!guild) return sendJson(res, 404, { success: false, error: '工会不存在' });

    const messages = (guild.chatMessages || []).slice(-parseInt(limit, 10));

    return sendJson(res, 200, { success: true, messages });
  } catch (error) {
    return sendJson(res, 500, { success: false, error: '获取失败', message: error.message });
  }
};
