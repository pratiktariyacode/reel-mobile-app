const express = require('express');
const router = express.Router();
const auth = require('../middleware/authMiddleware');
const messageController = require('../controllers/messageController');

router.post('/', auth, messageController.sendMessage);
router.get('/list', auth, messageController.getChatList);
router.get('/:partnerId', auth, messageController.getMessages);
router.delete('/:messageId', auth, messageController.deleteMessage);

module.exports = router;
