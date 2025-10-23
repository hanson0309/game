const { getCollection } = require('../config/database');

/**
 * 获取玩家所有成就
 */
async function getPlayerAchievements(req, res) {
  try {
    const { playerId } = req.params;
    
    const achievementsCollection = getCollection('player_achievements');
    const playerAchievements = await achievementsCollection.findOne({ playerId });
    
    if (!playerAchievements) {
      // 如果没有成就数据，返回空数组
      return res.json({
        success: true,
        data: {
          playerId,
          achievements: [],
          lastUpdated: new Date().toISOString(),
        }
      });
    }
    
    res.json({
      success: true,
      data: playerAchievements
    });
  } catch (error) {
    console.error('❌ 获取成就失败:', error);
    res.status(500).json({
      success: false,
      error: '获取成就失败',
      message: error.message
    });
  }
}

/**
 * 更新成就进度
 */
async function updateAchievementProgress(req, res) {
  try {
    const { playerId } = req.params;
    const { achievements } = req.body;
    
    console.log('🏆 更新成就进度:');
    console.log('  - 玩家ID:', playerId);
    console.log('  - 成就数量:', achievements?.length || 0);
    console.log('  - 成就数据:', JSON.stringify(achievements).substring(0, 200));
    
    const achievementsCollection = getCollection('player_achievements');
    
    const result = await achievementsCollection.updateOne(
      { playerId },
      {
        $set: {
          achievements,
          lastUpdated: new Date().toISOString()
        }
      },
      { upsert: true }
    );
    
    console.log('✅ 成就更新结果:');
    console.log('  - 修改数量:', result.modifiedCount);
    console.log('  - 插入数量:', result.upsertedCount);
    console.log('  - 匹配数量:', result.matchedCount);
    
    res.json({
      success: true,
      message: '成就进度已更新',
      data: {
        playerId,
        modified: result.modifiedCount,
        upserted: result.upsertedCount
      }
    });
  } catch (error) {
    console.error('❌ 更新成就进度失败:', error);
    res.status(500).json({
      success: false,
      error: '更新成就进度失败',
      message: error.message
    });
  }
}

/**
 * 领取成就奖励
 */
async function claimAchievementReward(req, res) {
  try {
    const { playerId } = req.params;
    const { achievementId } = req.body;
    
    const achievementsCollection = getCollection('player_achievements');
    const playerAchievements = await achievementsCollection.findOne({ playerId });
    
    if (!playerAchievements) {
      return res.status(404).json({
        success: false,
        error: '未找到玩家成就数据'
      });
    }
    
    // 查找成就并更新状态
    const achievementIndex = playerAchievements.achievements.findIndex(a => a.id === achievementId);
    if (achievementIndex === -1) {
      return res.status(404).json({
        success: false,
        error: '未找到该成就'
      });
    }
    
    playerAchievements.achievements[achievementIndex].claimed = true;
    playerAchievements.achievements[achievementIndex].claimedAt = new Date().toISOString();
    
    await achievementsCollection.updateOne(
      { playerId },
      {
        $set: {
          achievements: playerAchievements.achievements,
          lastUpdated: new Date().toISOString()
        }
      }
    );
    
    res.json({
      success: true,
      message: '成就奖励已领取',
      data: {
        achievementId,
        claimed: true
      }
    });
  } catch (error) {
    console.error('❌ 领取成就奖励失败:', error);
    res.status(500).json({
      success: false,
      error: '领取成就奖励失败',
      message: error.message
    });
  }
}

/**
 * 检查成就完成状态
 */
async function checkAchievements(req, res) {
  try {
    const { playerId } = req.params;
    const { playerStats } = req.body; // 玩家当前统计数据
    
    const achievementsCollection = getCollection('player_achievements');
    const playerAchievements = await achievementsCollection.findOne({ playerId });
    
    if (!playerAchievements) {
      return res.json({
        success: true,
        data: {
          newlyCompleted: []
        }
      });
    }
    
    // 这里可以添加检查逻辑，判断哪些成就新完成
    const newlyCompleted = [];
    
    res.json({
      success: true,
      data: {
        newlyCompleted
      }
    });
  } catch (error) {
    console.error('❌ 检查成就失败:', error);
    res.status(500).json({
      success: false,
      error: '检查成就失败',
      message: error.message
    });
  }
}

module.exports = {
  getPlayerAchievements,
  updateAchievementProgress,
  claimAchievementReward,
  checkAchievements
};
