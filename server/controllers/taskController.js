const { getCollection } = require('../config/database');

/**
 * 获取玩家所有任务
 */
async function getPlayerTasks(req, res) {
  try {
    const { playerId } = req.params;
    
    const tasksCollection = getCollection('player_tasks');
    const playerTasks = await tasksCollection.findOne({ playerId });
    
    if (!playerTasks) {
      // 如果没有任务数据，返回空数组
      return res.json({
        success: true,
        data: {
          playerId,
          tasks: [],
          lastUpdated: new Date().toISOString(),
        }
      });
    }
    
    res.json({
      success: true,
      data: playerTasks
    });
  } catch (error) {
    console.error('❌ 获取任务失败:', error);
    res.status(500).json({
      success: false,
      error: '获取任务失败',
      message: error.message
    });
  }
}

/**
 * 更新任务进度
 */
async function updateTaskProgress(req, res) {
  try {
    const { playerId } = req.params;
    const { tasks } = req.body; // tasks 是完整的任务列表
    
    console.log('📝 更新任务进度:');
    console.log('  - 玩家ID:', playerId);
    console.log('  - 任务数量:', tasks?.length || 0);
    console.log('  - 任务数据:', JSON.stringify(tasks).substring(0, 200));
    
    const tasksCollection = getCollection('player_tasks');
    
    const result = await tasksCollection.updateOne(
      { playerId },
      {
        $set: {
          tasks,
          lastUpdated: new Date().toISOString()
        }
      },
      { upsert: true }
    );
    
    console.log('✅ 任务更新结果:');
    console.log('  - 修改数量:', result.modifiedCount);
    console.log('  - 插入数量:', result.upsertedCount);
    console.log('  - 匹配数量:', result.matchedCount);
    
    res.json({
      success: true,
      message: '任务进度已更新',
      data: {
        playerId,
        modified: result.modifiedCount,
        upserted: result.upsertedCount
      }
    });
  } catch (error) {
    console.error('❌ 更新任务进度失败:', error);
    res.status(500).json({
      success: false,
      error: '更新任务进度失败',
      message: error.message
    });
  }
}

/**
 * 领取任务奖励
 */
async function claimTaskReward(req, res) {
  try {
    const { playerId } = req.params;
    const { taskId } = req.body;
    
    const tasksCollection = getCollection('player_tasks');
    const playerTasks = await tasksCollection.findOne({ playerId });
    
    if (!playerTasks) {
      return res.status(404).json({
        success: false,
        error: '未找到玩家任务数据'
      });
    }
    
    // 查找任务并更新状态
    const taskIndex = playerTasks.tasks.findIndex(t => t.taskId === taskId);
    if (taskIndex === -1) {
      return res.status(404).json({
        success: false,
        error: '未找到该任务'
      });
    }
    
    playerTasks.tasks[taskIndex].status = 'claimed';
    playerTasks.tasks[taskIndex].claimedAt = new Date().toISOString();
    
    await tasksCollection.updateOne(
      { playerId },
      {
        $set: {
          tasks: playerTasks.tasks,
          lastUpdated: new Date().toISOString()
        }
      }
    );
    
    res.json({
      success: true,
      message: '任务奖励已领取',
      data: {
        taskId,
        status: 'claimed'
      }
    });
  } catch (error) {
    console.error('❌ 领取任务奖励失败:', error);
    res.status(500).json({
      success: false,
      error: '领取任务奖励失败',
      message: error.message
    });
  }
}

/**
 * 激活任务
 */
async function activateTask(req, res) {
  try {
    const { playerId } = req.params;
    const { taskId, taskData } = req.body;
    
    const tasksCollection = getCollection('player_tasks');
    
    const result = await tasksCollection.updateOne(
      { playerId },
      {
        $push: {
          tasks: {
            taskId,
            ...taskData,
            activatedAt: new Date().toISOString()
          }
        },
        $set: {
          lastUpdated: new Date().toISOString()
        }
      },
      { upsert: true }
    );
    
    res.json({
      success: true,
      message: '任务已激活',
      data: {
        taskId,
        modified: result.modifiedCount
      }
    });
  } catch (error) {
    console.error('❌ 激活任务失败:', error);
    res.status(500).json({
      success: false,
      error: '激活任务失败',
      message: error.message
    });
  }
}

/**
 * 刷新日常/周常任务
 */
async function refreshTasks(req, res) {
  try {
    const { playerId } = req.params;
    const { taskType } = req.body; // 'daily' 或 'weekly'
    
    const tasksCollection = getCollection('player_tasks');
    const playerTasks = await tasksCollection.findOne({ playerId });
    
    if (!playerTasks) {
      return res.json({
        success: true,
        message: '没有需要刷新的任务'
      });
    }
    
    // 移除指定类型的已完成任务
    const filteredTasks = playerTasks.tasks.filter(task => {
      return !(task.type === taskType && task.status === 'claimed');
    });
    
    await tasksCollection.updateOne(
      { playerId },
      {
        $set: {
          tasks: filteredTasks,
          lastUpdated: new Date().toISOString()
        }
      }
    );
    
    res.json({
      success: true,
      message: `${taskType === 'daily' ? '日常' : '周常'}任务已刷新`,
      data: {
        removed: playerTasks.tasks.length - filteredTasks.length
      }
    });
  } catch (error) {
    console.error('❌ 刷新任务失败:', error);
    res.status(500).json({
      success: false,
      error: '刷新任务失败',
      message: error.message
    });
  }
}

module.exports = {
  getPlayerTasks,
  updateTaskProgress,
  claimTaskReward,
  activateTask,
  refreshTasks
};
