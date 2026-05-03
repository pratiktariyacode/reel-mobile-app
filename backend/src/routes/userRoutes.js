const express = require('express');
const router = express.Router();

const auth = require('../middleware/authMiddleware');
const userController = require('../controllers/userController');
const upload = require('../utils/upload');
const uploadMedia = require('../utils/uploadToCloud');

router.post('/upload-pic', upload.single('profile_pic'), async (req, res) => {
    console.log("📸 Profile pic upload attempt...");
    try {
        if (!req.file) return res.status(400).json({ msg: "No file uploaded" });
        const result = await uploadMedia(req.file.buffer);
        res.json({ url: result.secure_url });
    } catch (e) {
        res.status(500).json({ msg: e.message });
    }
});

// ✅ Get profile
router.get('/me', auth, userController.getProfile);
router.put('/me', auth, userController.updateProfile);
router.get('/search', auth, userController.searchUsers);
router.get('/:id', auth, userController.getProfile);


module.exports = router;