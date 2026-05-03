const jwt = require('jsonwebtoken');
const { TOKEN_EXPIRE } = require('../constants');

module.exports = (user) => {
  return jwt.sign(
    { id: user.id },
    process.env.JWT_SECRET,
    { expiresIn: TOKEN_EXPIRE }
  );
};