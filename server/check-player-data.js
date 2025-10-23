// 检查玩家数据的脚本
require('dotenv').config();
const { MongoClient } = require('mongodb');

async function checkPlayerData() {
  let client;
  
  try {
    console.log('🔌 连接到 MongoDB...');
    client = new MongoClient(process.env.MONGODB_URI);
    await client.connect();
    
    const db = client.db('xiuxian_game');
    const playersCollection = db.collection('players');
    
    console.log('📊 查询所有玩家数据...\n');
    
    const players = await playersCollection.find({}).toArray();
    
    if (players.length === 0) {
      console.log('❌ 没有找到任何玩家数据');
      return;
    }
    
    console.log(`✅ 找到 ${players.length} 个玩家:\n`);
    
    players.forEach((player, index) => {
      console.log(`玩家 ${index + 1}:`);
      console.log(`  PlayerId: ${player.playerId}`);
      console.log(`  名字: ${player.name}`);
      console.log(`  DeviceId: ${player.deviceId}`);
      console.log(`  等级: ${player.level}`);
      console.log(`  境界: ${player.realm}`);
      console.log(`  战力: ${player.power}`);
      console.log(`  工会ID: ${player.guildId || '未加入'}`);
      console.log(`  创建时间: ${player.createdAt}`);
      console.log('');
    });
    
  } catch (error) {
    console.error('❌ 错误:', error);
  } finally {
    if (client) {
      await client.close();
      console.log('🔌 连接已关闭');
    }
  }
}

checkPlayerData();
