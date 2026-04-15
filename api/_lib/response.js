function sendJson(res, status, body) {
  res.statusCode = status;
  res.setHeader('Content-Type', 'application/json; charset=utf-8');
  res.end(JSON.stringify(body));
}

function notFound(res) {
  sendJson(res, 404, {
    success: false,
    error: '接口不存在',
  });
}

function methodNotAllowed(res) {
  sendJson(res, 405, {
    success: false,
    error: 'Method Not Allowed',
  });
}

module.exports = {
  sendJson,
  notFound,
  methodNotAllowed,
};
