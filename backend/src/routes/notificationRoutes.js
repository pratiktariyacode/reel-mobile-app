const router = require('express').Router();
const auth = require('../middleware/authMiddleware');
const controller = require('../controllers/notificationController');

router.get('/', auth, controller.getNotifications);

module.exports = router;