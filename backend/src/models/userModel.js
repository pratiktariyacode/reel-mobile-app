const { pool } = require('../config/db');

// ✅ Create user
exports.createUser = (email, password, username, profile_pic, bio) => {
  return pool.query(
    `INSERT INTO users (email, password, username, profile_pic, bio)
     VALUES ($1, $2, $3, $4, $5)
     RETURNING id, email, username, profile_pic, bio, created_at`,
    [email, password, username || email.split('@')[0], profile_pic || null, bio || ""]
  );
};

// ✅ Get user by email (login માટે)
exports.getUserByEmail = (email) => {
  return pool.query(
    `SELECT * FROM users WHERE email = $1`,
    [email]
  );
};

// ✅ Get user by ID (profile માટે)
exports.getUserById = (id) => {
  return pool.query(
    `SELECT id, email, username, profile_pic, bio, created_at FROM users WHERE id = $1`,
    [id]
  );
};

exports.updateProfile = (id, username, bio, profile_pic) => {
  return pool.query(
    `UPDATE users 
     SET username = COALESCE($2, username),
         bio = COALESCE($3, bio),
         profile_pic = COALESCE($4, profile_pic)
     WHERE id = $1
     RETURNING *`,
    [id, username, bio, profile_pic]
  );
};

exports.getStats = (id) => {
  return pool.query(
    `SELECT 
      (SELECT COUNT(*) FROM posts WHERE user_id = $1) as post_count,
      (SELECT COUNT(*) FROM followers WHERE following_id = $1) as follower_count,
      (SELECT COUNT(*) FROM followers WHERE follower_id = $1) as following_count`,
    [id]
  );
};

exports.searchUsers = (query) => {
    return pool.query(`
        SELECT id, username, profile_pic, email 
        FROM users 
        WHERE username ILIKE $1 OR email ILIKE $1
        LIMIT 20
    `, [`%${query}%`]);
};

exports.isFollowing = (followerId, followingId) => {
  return pool.query(
    `SELECT 1 FROM followers WHERE follower_id = $1 AND following_id = $2`,
    [followerId, followingId]
  );
};
