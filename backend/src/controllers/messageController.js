const messageModel = require('../models/messageModel');

exports.sendMessage = async (req, res) => {
  try {
    const { receiverId, text } = req.body;
    const senderId = req.user.id;

    if (!text) return res.status(400).json({ msg: "Text required" });

    const result = await messageModel.saveMessage(senderId, receiverId, text);
    res.status(201).json(result.rows[0]);
  } catch (err) {
    res.status(500).json({ msg: err.message });
  }
};

exports.getMessages = async (req, res) => {
  try {
    const myId = req.user.id;
    const partnerId = req.params.partnerId;

    const result = await messageModel.getMessagesBetween(myId, partnerId);
    
    // Mark as read
    await messageModel.markAsRead(myId, partnerId);
    
    res.json(result.rows);
  } catch (err) {
    res.status(500).json({ msg: err.message });
  }
};

exports.getChatList = async (req, res) => {
  try {
    const result = await messageModel.getConversations(req.user.id);
    res.json(result.rows);
  } catch (err) {
    res.status(500).json({ msg: err.message });
  }
};

exports.deleteMessage = async (req, res) => {
    try {
        await messageModel.deleteMessage(req.params.messageId, req.user.id);
        res.json({ msg: "Message deleted" });
    } catch (err) {
        res.status(500).json({ msg: err.message });
    }
};

