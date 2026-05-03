const storyModel = require('../models/storyModel');
const uploadMedia = require('../utils/uploadToCloud'); // Assuming this works for images too

exports.createStory = async (req, res) => {
  try {
    if (!req.file) {
      return res.status(400).json({ msg: "Media file required" });
    }

    const result = await uploadMedia(req.file.buffer);
    const mediaUrl = result.secure_url;
    const mediaType = req.file.mimetype.startsWith('video') ? 'video' : 'image';

    const story = await storyModel.createStory(req.user.id, mediaUrl, mediaType);
    res.status(201).json(story.rows[0]);
  } catch (err) {
    res.status(500).json({ msg: err.message });
  }
};

exports.getStories = async (req, res) => {
  try {
    const stories = await storyModel.getStories();
    res.json(stories.rows);
  } catch (err) {
    res.status(500).json({ msg: err.message });
  }
};
