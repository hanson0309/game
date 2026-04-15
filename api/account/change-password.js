const bcrypt = require('bcryptjs');
const { getCollection } = require('../_lib/db');
const { sendJson, methodNotAllowed } = require('../_lib/response');

module.exports = async (req, res) => {
  if (req.method !== 'POST') return methodNotAllowed(res);

  try {
    const { username, oldPassword, newPassword } = req.body || {};

    if (!username || !oldPassword || !newPassword) {
      return sendJson(res, 400, {
        success: false,
        error: '缺少必要参数',
      });
    }

    if (newPassword.length < 6 || newPassword.length > 50) {
      return sendJson(res, 400, {
        success: false,
        error: '新密码长度必须在6-50个字符之间',
      });
    }

    const accountsCollection = await getCollection('accounts');
    const account = await accountsCollection.findOne({ username });

    if (!account) {
      return sendJson(res, 404, {
        success: false,
        error: '账号不存在',
      });
    }

    const isPasswordValid = await bcrypt.compare(oldPassword, account.password);
    if (!isPasswordValid) {
      return sendJson(res, 401, {
        success: false,
        error: '旧密码错误',
      });
    }

    const hashedPassword = await bcrypt.hash(newPassword, 10);

    await accountsCollection.updateOne(
      { accountId: account.accountId },
      { $set: { password: hashedPassword } }
    );

    return sendJson(res, 200, {
      success: true,
      message: '密码修改成功',
    });
  } catch (error) {
    return sendJson(res, 500, {
      success: false,
      error: '修改密码失败',
      message: error.message,
    });
  }
};
