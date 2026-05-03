const postModel = require('../models/postModel');
const { client } = require('../config/redis');

// ✅ Create Post
exports.createPostService = async (userId, media_url, caption, thumbnail_url, media_type) => {
  if (!media_url) {
    throw new Error("Media URL required");
  }

  const result = await postModel.createPost(userId, media_url, caption, thumbnail_url, media_type);

  return result.rows[0];
};

// ✅ Get Posts
exports.getPostsService = async (currentUserId) => {
  const result = await postModel.getPosts(currentUserId);

  return result.rows;
};



// 🔥 GET FEED WITH CACHE
exports.getFeedService = async (userId, page, limit) => {
  const cacheKey = `feed:${userId}:${page}:${limit}`;

  // 1. CHECK CACHE
  const cachedData = await client.get(cacheKey);

  if (cachedData) {
    console.log("⚡ From Redis Cache");
    return JSON.parse(cachedData);
  }

  // 2. DB QUERY
  const offset = (page - 1) * limit;

  const result = await postModel.getFeed(userId, limit, offset);

  // 3. STORE IN REDIS
  await client.setEx(cacheKey, 60, JSON.stringify(result.rows));

  console.log("🟢 From Database");

  return result.rows;
};

exports.deletePostService = async (postId, userId) => {
  const result = await postModel.deletePost(postId, userId);
  if (result.rows.length === 0) throw new Error("Not authorized or not found");
  return result.rows[0];
};

exports.updatePostService = async (postId, userId, caption) => {
  const result = await postModel.updatePost(postId, userId, caption);
  if (result.rows.length === 0) throw new Error("Not authorized or not found");
  return result.rows[0];
};