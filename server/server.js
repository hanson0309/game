require('dotenv').config();
const express = require('express');
const http = require('http');
const { Server } = require('socket.io');
const cors = require('cors');
const bodyParser = require('body-parser');
const { connectDB } = require('./config/database');
const { initializeSocketHandlers } = require('./socket/socketHandler');

// 导入路由
const accountRoutes = require('./routes/accountRoutes');
const playerRoutes = require('./routes/playerRoutes');
const guildRoutes = require('./routes/guildRoutes');
const taskRoutes = require('./routes/taskRoutes');
const achievementRoutes = require('./routes/achievementRoutes');
const worldBossRoutes = require('./routes/worldBossRoutes');

const app = express();
const server = http.createServer(app);
const io = new Server(server, {
  cors: {
    origin: '*',
    methods: ['GET', 'POST'],
  },
});

const PORT = process.env.PORT || 3000;

// 中间件配置
app.use(cors({
  origin: '*', // 允许所有来源（开发环境）
  methods: ['GET', 'POST', 'PUT', 'DELETE'],
  allowedHeaders: ['Content-Type', 'Authorization'],
}));

app.use(bodyParser.json());
app.use(bodyParser.urlencoded({ extended: true }));

// 请求日志中间件
app.use((req, res, next) => {
  const timestamp = new Date().toLocaleTimeString('zh-CN');
  console.log(`[${timestamp}] 📨 ${req.method} ${req.path}`);
  next();
});

// 根路由 - 健康检查
app.get('/', (req, res) => {
  res.json({
    success: true,
    message: '修仙之路游戏服务器运行中 🎮',
    version: '1.0.0',
    timestamp: new Date().toISOString(),
    endpoints: {
      account: '/api/account',
      player: '/api/player',
      guild: '/api/guild',
      tasks: '/api/tasks',
      achievements: '/api/achievements',
      worldBoss: '/api/world-boss',
    }
  });
});

// API 路由
app.use('/api/account', accountRoutes);
app.use('/api/player', playerRoutes);
app.use('/api/guild', guildRoutes);
app.use('/api/tasks', taskRoutes);
app.use('/api/achievements', achievementRoutes);
app.use('/api/world-boss', worldBossRoutes);

// 404 处理
app.use((req, res) => {
  res.status(404).json({
    success: false,
    error: '接口不存在',
    path: req.path,
  });
});

// 错误处理中间件
app.use((err, req, res, next) => {
  console.error('❌ 服务器错误:', err);
  res.status(500).json({
    success: false,
    error: '服务器内部错误',
    message: process.env.NODE_ENV === 'development' ? err.message : undefined,
  });
});

// 启动服务器
async function startServer() {
  try {
    // 检查环境变量
    if (!process.env.MONGODB_URI || process.env.MONGODB_URI.includes('your_username')) {
      console.error('❌ 请先在 .env 文件中配置正确的 MONGODB_URI');
      console.log('💡 提示: 从 MongoDB Atlas 复制连接字符串并替换 .env 中的 MONGODB_URI');
      process.exit(1);
    }

    // 连接数据库
    await connectDB(process.env.MONGODB_URI);
    
    // 初始化世界BOSS
    const { initializeWorldBoss } = require('./controllers/worldBossController');
    await initializeWorldBoss();
    
    // 初始化Socket.IO处理器
    initializeSocketHandlers(io);
    
    // 启动服务器（使用http server而不是app）
    server.listen(PORT, '0.0.0.0', () => {
      console.log('');
      console.log('🚀 ================================');
      console.log('🎮 修仙之路游戏服务器已启动！');
      console.log('🌐 本地地址: http://localhost:' + PORT);
      console.log('🌐 局域网地址: http://172.20.10.14:' + PORT);
      console.log('📦 环境: ' + process.env.NODE_ENV);
      console.log('🗄️  数据库: MongoDB Atlas');
      console.log('🔌 Socket.IO: 已启用');
      console.log('🚀 ================================');
      console.log('');
      console.log('📡 等待客户端连接...');
      console.log('');
    });
  } catch (error) {
    console.error('❌ 服务器启动失败:', error);
    process.exit(1);
  }
}

// 优雅关闭
process.on('SIGINT', async () => {
  console.log('\n⏹️  正在关闭服务器...');
  const { closeDB } = require('./config/database');
  await closeDB();
  process.exit(0);
});

// 启动
startServer();
