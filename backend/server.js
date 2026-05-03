require('dotenv').config();

const http = require('http');
const { Server } = require('socket.io');

const app = require('./src/app');

const { connectRedis } = require('./src/config/redis');
const { createTables } = require('./src/config/db');

const notificationService = require('./src/services/notificationService');

const PORT = process.env.PORT || 5000;

// 🔥 HTTP SERVER (Socket required)
const server = http.createServer(app);

// ⚡ SOCKET.IO SETUP
const io = new Server(server, {
  cors: {
    origin: "*",
  },
});

// 🔥 REALTIME EVENTS
io.on("connection", (socket) => {
  console.log("⚡ User connected:", socket.id);

  // join personal room
  socket.on("join", (userId) => {
    socket.join(userId);
  });

  // ❤️ LIKE EVENT
  socket.on("like", async (data) => {
    io.emit("new-like", data);

    // 🔔 notification trigger (optional real logic)
    if (data.toUserId) {
      const notification = await notificationService.addNotification({
        userId: data.toUserId,
        fromUserId: data.fromUserId,
        type: "like",
        postId: data.postId,
      });

      io.to(data.toUserId).emit("new-notification", notification);
    }
  });

  // 💬 COMMENT EVENT
  socket.on("comment", async (data) => {
    io.emit("new-comment", data);

    if (data.toUserId) {
      const notification = await notificationService.addNotification({
        userId: data.toUserId,
        fromUserId: data.fromUserId,
        type: "comment",
        postId: data.postId,
      });

      io.to(data.toUserId).emit("new-notification", notification);
    }
  });

  // 👥 FOLLOW EVENT
  socket.on("follow", async (data) => {
    io.to(data.toUserId).emit("new-follower", data);

    const notification = await notificationService.addNotification({
      userId: data.toUserId,
      fromUserId: data.fromUserId,
      type: "follow",
    });

    io.to(data.toUserId).emit("new-notification", notification);
  });

  // 💬 DIRECT MESSAGE EVENT
  socket.on("message", (data) => {
    // data: { sender_id, receiver_id, text, created_at }
    io.to(data.receiver_id).emit("new-message", data);
  });

  socket.on("delete-message", (data) => {
    // data: { messageId, receiver_id }
    io.to(data.receiver_id).emit("message-deleted", data.messageId);
  });

  socket.on("disconnect", () => {
    console.log("❌ User disconnected:", socket.id);
  });
});

// 🚀 START SERVER
const start = async () => {
  try {
    // create DB tables
    await createTables();
    console.log("✅ PostgreSQL tables ready");

    // connect redis (non-blocking)
    connectRedis();

    // start server
    server.listen(PORT, '0.0.0.0', () => {
      console.log(`🚀 Server running on http://0.0.0.0:${PORT}`);
    });

  } catch (err) {
    console.error("❌ Server startup error:", err.message);
  }
};

start();