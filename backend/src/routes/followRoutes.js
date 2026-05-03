const router = require('express').Router();
const auth = require('../middleware/authMiddleware');
const followController = require('../controllers/followController');

router.post('/:id', auth, followController.followUser);
router.delete('/:id', auth, followController.unfollowUser);
router.get('/followers/:id', followController.getFollowers);
router.get('/following/:id', followController.getFollowing);

module.exports = router;