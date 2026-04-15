const { getCollection } = require('../_lib/db');
const { sendJson, methodNotAllowed } = require('../_lib/response');

module.exports = async (req, res) => {
  if (req.method !== 'GET') return methodNotAllowed(res);

  try {
    const { keyword, page = 1, limit = 10 } = req.query || {};
    const guildsCollection = await getCollection('guilds');

    const query = {};
    if (keyword) {
      query.name = { $regex: keyword, $options: 'i' };
    }

    const skip = (parseInt(page, 10) - 1) * parseInt(limit, 10);
    const guilds = await guildsCollection
      .find(query)
      .sort({ 'stats.totalPower': -1 })
      .skip(skip)
      .limit(parseInt(limit, 10))
      .toArray();

    const total = await guildsCollection.countDocuments(query);

    return sendJson(res, 200, {
      success: true,
      guilds,
      pagination: {
        page: parseInt(page, 10),
        limit: parseInt(limit, 10),
        total,
        totalPages: Math.ceil(total / parseInt(limit, 10)),
      },
    });
  } catch (error) {
    return sendJson(res, 500, {
      success: false,
      error: '搜索工会失败',
      message: error.message,
    });
  }
};
