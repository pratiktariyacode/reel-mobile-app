const { pool } = require('../config/db');

exports.saveMessage = (senderId, receiverId, text) => {
  return pool.query(
    `INSERT INTO messages (sender_id, receiver_id, text)
     VALUES ($1, $2, $3)
     RETURNING *`,
    [senderId, receiverId, text]
  );
};

exports.getMessagesBetween = (user1, user2) => {
  return pool.query(
    `SELECT * FROM messages
     WHERE (sender_id = $1 AND receiver_id = $2)
        OR (sender_id = $2 AND receiver_id = $1)
     ORDER BY created_at ASC`,
    [user1, user2]
  );
};

exports.getConversations = (userId) => {
  return pool.query(
    `SELECT DISTINCT ON (partner_id) 
            partner_id, 
            u.username, 
            u.profile_pic, 
            m.text as last_message, 
            m.created_at
     FROM (
         SELECT sender_id as partner_id, id FROM messages WHERE receiver_id = $1
         UNION
         SELECT receiver_id as partner_id, id FROM messages WHERE sender_id = $1
     ) partners
     JOIN users u ON u.id = partners.partner_id
     JOIN messages m ON m.id = partners.id
     ORDER BY partner_id, m.created_at DESC`,
    [userId]
  );
};

exports.markAsRead = (receiverId, senderId) => {
    return pool.query(
        `UPDATE messages SET is_read = TRUE 
         WHERE receiver_id = $1 AND sender_id = $2 AND is_read = FALSE`,
        [receiverId, senderId]
    );
};

exports.deleteMessage = (messageId, userId) => {
    return pool.query(
        `DELETE FROM messages WHERE id = $1 AND (sender_id = $2 OR receiver_id = $2)`,
        [messageId, userId]
    );
};
