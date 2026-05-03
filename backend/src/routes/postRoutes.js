const express = require('express');
const router = express.Router();

const auth = require('../middleware/authMiddleware');
const upload = require('../utils/upload');
const postController = require('../controllers/postController');

// 🔥 FILE UPLOAD HERE
router.post(
  '/',
  auth,
  upload.fields([
    { name: 'media', maxCount: 1 },
    { name: 'thumbnail', maxCount: 1 }
  ]),
  postController.createPost
);

router.get('/', auth, postController.getPosts);
router.get('/feed', auth, postController.getFeed);

router.delete('/:id', auth, postController.deletePost);
router.put('/:id', auth, postController.updatePost);

module.exports = router;