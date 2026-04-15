const { getCollection } = require('../_lib/db');
const { sendJson, methodNotAllowed } = require('../_lib/response');

module.exports = async (req, res) => {
  if (req.method !== 'GET') return methodNotAllowed(res);

  try {
    const { type = 'power', limit = 50 } = req.query || {};

    const guildsCollection = await getCollection('guilds');

    let sortField = 'stats.totalPower';
    if (type === 'level') sortField = 'level';
    if (type === 'members') sortField = 'stats.memberCount';

    const guilds = await guildsCollection
      .find({})
      .sort({ [sortField]: -1 })
      .limit(parseInt(limit, 10))
      .toArray();

    return sendJson(res, 200, {
      success: true,
      guilds,
    });
  } catch (error) {
    return sendJson(res, 500, {
      success: false,
      error: '获取工会排行榜失败',
      message: error.message,
    });
  }
};
