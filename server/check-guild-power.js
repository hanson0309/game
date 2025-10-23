// 检查工会战力的脚本
require('dotenv').config();
const { MongoClient } = require('mongodb');

async function checkGuildPower() {
  let client;
  
  try {
    console.log('🔌 连接到 MongoDB...');
    client = new MongoClient(process.env.MONGODB_URI);
    await client.connect();
    
    const db = client.db('xiuxian_game');
    const guildsCollection = db.collection('guilds');
    const playersCollection = db.collection('players');
    
    console.log('📊 查询工会数据...\n');
    
    const guilds = await guildsCollection.find({}).toArray();
    
    if (guilds.length === 0) {
      console.log('❌ 没有找到任何工会');
      return;
    }
    
    for (const guild of guilds) {
      console.log(`\n🏰 工会: ${guild.name} (${guild.guildId})`);
      console.log(`   等级: ${guild.level}`);
      console.log(`   成员数: ${guild.members.length}`);
      console.log(`   数据库中的总战力: ${guild.stats?.totalPower || 0}`);
      
      // 获取所有成员的战力
      const memberIds = guild.members.map(m => m.playerId);
      const players = await playersCollection.find({ 
        playerId: { $in: memberIds } 
      }).toArray();
      
      console.log(`\n   成员列表:`);
      let actualTotalPower = 0;
      
      for (const member of guild.members) {
        const player = players.find(p => p.playerId === member.playerId);
        const power = player?.power || 0;
        actualTotalPower += power;
        
        console.log(`   - ${member.playerName || member.name || '未知'}`);
        console.log(`     PlayerId: ${member.playerId}`);
        console.log(`     角色: ${member.role}`);
        console.log(`     战力: ${power}`);
        console.log(`     等级: ${player?.level || '未知'}`);
        console.log(`     境界: ${player?.realm || '未知'}`);
      }
      
      console.log(`\n   ✅ 实际总战力: ${actualTotalPower}`);
      console.log(`   ${actualTotalPower === (guild.stats?.totalPower || 0) ? '✅ 战力一致' : '❌ 战力不一致，需要更新'}`);
    }
    
  } catch (error) {
    console.error('❌ 错误:', error);
  } finally {
    if (client) {
      await client.close();
      console.log('\n🔌 连接已关闭');
    }
  }
}

checkGuildPower();
