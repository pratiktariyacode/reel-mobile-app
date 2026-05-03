const notificationService = require('../services/notificationService');

exports.getNotifications = async (req, res) => {
  try {
    const data = await notificationService.getNotifications(req.user.id);
    res.json(data);
  } catch (err) {
    res.status(500).json({ msg: err.message });
  }
};