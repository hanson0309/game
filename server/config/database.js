const { MongoClient } = require('mongodb');

let db = null;
let client = null;

/**
 * 连接到 MongoDB Atlas 数据库
 */
async function connectDB(uri) {
  try {
    console.log('🔌 正在连接 MongoDB Atlas...');
    console.log('📍 数据库: xiuxian_game');
    
    client = new MongoClient(uri, {
      maxPoolSize: 10,
      minPoolSize: 2,
      serverSelectionTimeoutMS: 10000,
      socketTimeoutMS: 45000,
    });

    await client.connect();
    
    // 测试连接
    await client.db().admin().ping();
    
    db = client.db('xiuxian_game');
    console.log('✅ MongoDB Atlas 连接成功！');
    console.log('📦 数据库名称:', db.databaseName);
    
    // 列出现有集合
    const collections = await db.listCollections().toArray();
    console.log('📚 现有集合:', collections.map(c => c.name).join(', '));
    
    return db;
  } catch (error) {
    console.error('❌ MongoDB 连接失败:', error.message);
    throw error;
  }
}

/**
 * 获取数据库实例
 */
function getDB() {
  if (!db) {
    throw new Error('数据库未连接！请先调用 connectDB()');
  }
  return db;
}

/**
 * 获取集合
 */
function getCollection(collectionName) {
  return getDB().collection(collectionName);
}

/**
 * 关闭数据库连接
 */
async function closeDB() {
  if (client) {
    await client.close();
    console.log('🔌 MongoDB 连接已关闭');
  }
}

module.exports = {
  connectDB,
  getDB,
  getCollection,
  closeDB,
};
