const notificationModel = require('../models/notificationModel');

exports.addNotification = async (data) => {
  const { userId, fromUserId, type, postId } = data;

  let message = "";

  if (type === "like") message = "liked your post ❤️";
  if (type === "comment") message = "commented on your post 💬";
  if (type === "follow") message = "started following you 👥";

  const result = await notificationModel.createNotification(
    userId,
    fromUserId,
    type,
    postId,
    message
  );

  return result.rows[0];
};

exports.getNotifications = async (userId) => {
  const result = await notificationModel.getNotifications(userId);
  return result.rows;
};