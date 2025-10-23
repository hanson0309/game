const express = require('express');
const router = express.Router();
const accountController = require('../controllers/accountController');

// 账号注册
router.post('/register', accountController.register);

// 账号登录
router.post('/login', accountController.login);

// 修改密码
router.post('/change-password', accountController.changePassword);

module.exports = router;
