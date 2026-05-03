module.exports = {
  // 🔐 JWT
  TOKEN_EXPIRE: '7d',

  // 📦 Upload
  MAX_FILE_SIZE: 50 * 1024 * 1024, // 50MB
  ALLOWED_FILE_TYPES: ['video/mp4', 'video/mov', 'video/avi', 'image/jpeg', 'image/png', 'image/webp'],

  // 📄 Pagination
  DEFAULT_PAGE: 1,
  DEFAULT_LIMIT: 10,

  // ❗ Messages (optional but clean)
  MESSAGES: {
    USER_NOT_FOUND: "User not found",
    INVALID_PASSWORD: "Invalid password",
    UNAUTHORIZED: "Unauthorized access",
    VIDEO_REQUIRED: "Video is required"
  }
};