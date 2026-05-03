const router = require('express').Router();
const auth = require('../middleware/authMiddleware');
const commentController = require('../controllers/commentController');

// ➕ add comment
router.post('/:id', auth, commentController.addComment);

// 📥 get comments
router.get('/:id', commentController.getComments);

// ❌ delete comment
router.delete('/:commentId', auth, commentController.deleteComment);

module.exports = router;