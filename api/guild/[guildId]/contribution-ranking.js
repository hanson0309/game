const { getCollection } = require('../../_lib/db');
const { sendJson, methodNotAllowed } = require('../../_lib/response');

module.exports = async (req, res) => {
  if (req.method !== 'GET') return methodNotAllowed(res);

  try {
    const { guildId } = req.query || {};

    if (!guildId) {
      return sendJson(res, 400, { success: false, error: '缺少必要参数: guildId' });
    }

    const guildsCollection = await getCollection('guilds');

    const guild = await guildsCollection.findOne({ guildId });
    if (!guild) return sendJson(res, 404, { success: false, error: '工会不存在' });

    const ranking = (guild.members || [])
      .slice()
      .sort((a, b) => (b.contribution || 0) - (a.contribution || 0))
      .map((member, index) => ({
        rank: index + 1,
        playerId: member.playerId,
        name: member.playerName || member.name,
        role: member.role,
        contribution: member.contribution || 0,
      }));

    return sendJson(res, 200, { success: true, ranking });
  } catch (error) {
    return sendJson(res, 500, { success: false, error: '获取失败', message: error.message });
  }
};
