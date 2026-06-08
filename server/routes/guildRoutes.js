const express = require('express');
const router = express.Router();
const guildController = require('../controllers/guildController');

// 工会基础路由
router.post('/create', guildController.createGuild);
router.get('/search', guildController.searchGuilds);
router.get('/ranking', guildController.getGuildRanking);
router.get('/:guildId', guildController.getGuildInfo);

// 工会成员管理
router.post('/:guildId/join', guildController.joinGuild);
router.post('/:guildId/leave', guildController.leaveGuild);
router.post('/:guildId/kick', guildController.kickMember);
router.post('/:guildId/promote', guildController.promoteMember);
router.post('/:guildId/demote', guildController.demoteMember);
router.post('/:guildId/transfer-leader', guildController.transferLeader);

// 工会设置
router.put('/:guildId/announcement', guildController.updateAnnouncement);

// 工会仓库
router.post('/:guildId/donate', guildController.donateToGuild);
router.get('/:guildId/treasury', guildController.getGuildTreasury);

// 工会聊天
router.post('/:guildId/chat/send', guildController.sendChatMessage);
router.get('/:guildId/chat/messages', guildController.getChatMessages);

// 排行榜
router.get('/:guildId/contribution-ranking', guildController.getContributionRanking);

module.exports = router;
