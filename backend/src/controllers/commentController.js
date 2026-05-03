const commentService = require('../services/commentService');

// ➕ Add comment
exports.addComment = async (req, res) => {
  try {
    const { comment } = req.body;

    if (!comment) {
      return res.status(400).json({ msg: "Comment required" });
    }

    const data = await commentService.add(
      req.user.id,
      req.params.id,
      comment
    );

    res.json(data);
  } catch (err) {
    res.status(500).json({ msg: err.message });
  }
};

// 📥 Get comments
exports.getComments = async (req, res) => {
  try {
    const data = await commentService.get(req.params.id);
    res.json(data);
  } catch (err) {
    res.status(500).json({ msg: err.message });
  }
};

// ❌ Delete comment
exports.deleteComment = async (req, res) => {
  try {
    const data = await commentService.remove(
      req.params.commentId,
      req.user.id
    );

    res.json(data);
  } catch (err) {
    res.status(500).json({ msg: err.message });
  }
};