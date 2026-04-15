module.exports = async (req, res) => {
  res.statusCode = 200;
  res.setHeader('Content-Type', 'application/json; charset=utf-8');
  res.end(
    JSON.stringify({
      success: true,
      message: '修仙之路 HTTP API (Vercel) 运行中',
      version: '1.0.0',
      timestamp: new Date().toISOString(),
      endpoints: {
        account: '/api/account',
        player: '/api/player',
        guild: '/api/guild',
        tasks: '/api/tasks',
        achievements: '/api/achievements',
      },
    })
  );
};
