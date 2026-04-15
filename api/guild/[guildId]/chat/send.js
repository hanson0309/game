const { v4: uuidv4 } = require('uuid');
const { getCollection } = require('../../../_lib/db');
const { sendJson, methodNotAllowed } = require('../../../_lib/response');

module.exports = async (req, res) => {
  if (req.method !== 'POST') return methodNotAllowed(res);

  try {
    const { guildId } = req.query || {};
    const { playerId, playerName, message } = req.body || {};

    if (!guildId) {
      return sendJson(res, 400, { success: false, error: '缺少必要参数: guildId' });
    }

    if (!message || message.trim() === '') {
      return sendJson(res, 400, { success: false, error: '消息不能为空' });
    }

    const guildsCollection = await getCollection('guilds');

    const chatMessage = {
      messageId: uuidv4(),
      playerId,
      playerName,
      message: message.trim(),
      timestamp: new Date(),
    };

    await guildsCollection.updateOne(
      { guildId },
      {
        $push: {
          chatMessages: {
            $each: [chatMessage],
            $slice: -100,
          },
        },
      }
    );

    return sendJson(res, 200, { success: true, message: '发送成功' });
  } catch (error) {
    return sendJson(res, 500, { success: false, error: '发送失败', message: error.message });
  }
};
