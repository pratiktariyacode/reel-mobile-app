const { pool } = require('../config/db');

exports.toggleLike = async (req, res) => {
    const { postId } = req.params;
    const userId = req.user.id;

    try {
        // Check if already liked
        const check = await pool.query('SELECT * FROM likes WHERE user_id = $1 AND post_id = $2', [userId, postId]);
        
        if (check.rows.length > 0) {
            // Unlike
            await pool.query('DELETE FROM likes WHERE user_id = $1 AND post_id = $2', [userId, postId]);
            return res.json({ liked: false });
        } else {
            // Like
            await pool.query('INSERT INTO likes (user_id, post_id) VALUES ($1, $2)', [userId, postId]);
            return res.status(201).json({ liked: true });
        }
    } catch (err) {
        res.status(500).json({ msg: err.message });
    }
};

exports.getPostLikes = async (req, res) => {
    const { postId } = req.params;
    try {
        const result = await pool.query(`
            SELECT u.id, u.username, u.profile_pic, u.email 
            FROM likes l
            JOIN users u ON l.user_id = u.id
            WHERE l.post_id = $1
        `, [postId]);
        res.json(result.rows);
    } catch (err) {
        res.status(500).json({ msg: err.message });
    }
};