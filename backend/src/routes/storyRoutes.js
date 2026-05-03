const express = require('express');
const router = express.Router();
const auth = require('../middleware/authMiddleware');
const upload = require('../utils/upload');
const storyController = require('../controllers/storyController');

router.post('/', auth, upload.single('media'), storyController.createStory);
router.get('/', auth, storyController.getStories);

module.exports = router;
