const { pool } = require('../config/db');

// follow user
exports.followUser = (followerId, followingId) => {
  return pool.query(
    `INSERT INTO followers (follower_id, following_id)
     VALUES ($1, $2)
     ON CONFLICT DO NOTHING`,
    [followerId, followingId]
  );
};

// unfollow user
exports.unfollowUser = (followerId, followingId) => {
  return pool.query(
    `DELETE FROM followers
     WHERE follower_id=$1 AND following_id=$2`,
    [followerId, followingId]
  );
};

// followers list
exports.getFollowers = (userId) => {
  return pool.query(
    `SELECT users.id, users.email, users.username, users.profile_pic
     FROM followers
     JOIN users ON users.id = followers.follower_id
     WHERE followers.following_id=$1`,
    [userId]
  );
};

// following list
exports.getFollowing = (userId) => {
  return pool.query(
    `SELECT users.id, users.email, users.username, users.profile_pic
     FROM followers
     JOIN users ON users.id = followers.following_id
     WHERE followers.follower_id=$1`,
    [userId]
  );
};