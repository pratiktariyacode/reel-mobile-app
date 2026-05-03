const postService = require('../services/postService');
const uploadMedia = require('../utils/uploadToCloud');

// ✅ Create Post (Cloudinary)
exports.createPost = async (req, res) => {
  try {
    const mediaFile = req.files?.media?.[0];
    const thumbnailFile = req.files?.thumbnail?.[0];

    if (!mediaFile) {
      return res.status(400).json({ msg: "Media file required" });
    }

    // ☁️ upload media
    const mediaResult = await uploadMedia(mediaFile.buffer);
    const mediaUrl = mediaResult.secure_url;
    const mediaType = mediaFile.mimetype.startsWith('video') ? 'video' : 'image';

    // ☁️ upload thumbnail if exists
    let thumbnailUrl = null;
    if (thumbnailFile) {
        const thumbResult = await uploadMedia(thumbnailFile.buffer);
        thumbnailUrl = thumbResult.secure_url;
    }

    const post = await postService.createPostService(
      req.user.id,
      mediaUrl,
      req.body.caption,
      thumbnailUrl,
      mediaType
    );

    res.status(201).json(post);
  } catch (err) {
    res.status(500).json({ msg: err.message });
  }
};

// 📥 GET POSTS
exports.getPosts = async (req, res) => {
  try {
    const posts = await postService.getPostsService(req.user.id);
    res.json(posts);
  } catch (err) {
    res.status(500).json({ msg: err.message });
  }
};


exports.getFeed = async (req, res) => {
  try {
    const page = parseInt(req.query.page) || 1;
    const limit = parseInt(req.query.limit) || 10;

    const feed = await postService.getFeedService(
      req.user.id,
      page,
      limit
    );

    res.json({
      page,
      limit,
      data: feed
    });

  } catch (err) {
    res.status(500).json({ msg: err.message });
  }
};

exports.deletePost = async (req, res) => {
  try {
    await postService.deletePostService(req.params.id, req.user.id);
    res.json({ msg: "Post deleted" });
  } catch (err) { res.status(400).json({ msg: err.message }); }
};

exports.updatePost = async (req, res) => {
  try {
    const post = await postService.updatePostService(req.params.id, req.user.id, req.body.caption);
    res.json(post);
  } catch (err) { res.status(400).json({ msg: err.message }); }
};