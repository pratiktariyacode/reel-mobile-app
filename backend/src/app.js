const express = require('express');
const cors = require('cors');

const app = express();

// middleware
app.use(cors());
app.use(express.json());

// routes
app.use('/api/auth', require('./routes/authRoutes'));
app.use('/api/users', require('./routes/userRoutes'));
app.use('/api/posts', require('./routes/postRoutes'));
app.use('/api/follow', require('./routes/followRoutes'));
app.use('/api/comments', require('./routes/commentRoutes'));
app.use('/api/likes', require('./routes/likeRoutes'));
app.use('/api/stories', require('./routes/storyRoutes'));
app.use('/api/messages', require('./routes/messageRoutes'));

// Cleanup stories every minute
const storyModel = require('./models/storyModel');
setInterval(async () => {
    try {
        await storyModel.deleteExpiredStories();
        // console.log("🧹 Cleaned up expired stories");
    } catch (e) {
        console.error("Cleanup error:", e);
    }
}, 60000);

// health check
app.get('/', (req, res) => {
  res.send('API is running 🚀');
});

module.exports = app;