const express = require('express');
const router = express.Router();

const authController = require('../controllers/authController');
const upload = require('../utils/upload');

router.post('/register', upload.single('profile_pic'), authController.register);
router.post('/login', authController.login);

module.exports = router;