const express = require('express');
const router = express.Router();
const likeController = require('../controllers/likeController');
const auth = require('../middleware/authMiddleware');

router.post('/:postId', auth, likeController.toggleLike);
router.get('/:postId', likeController.getPostLikes);

module.exports = router;