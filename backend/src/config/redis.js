const { createClient } = require('redis');

const client = createClient({
  url: process.env.REDIS_URL
});

client.on('error', (err) => {
  console.log("⚠️ Redis error:", err.message);
});

const connectRedis = async () => {
  if (!process.env.REDIS_URL) {
    console.log("⚠️ Redis URL missing - skipping Redis");
    return;
  }

  try {
    await client.connect();
    console.log("⚡ Redis connected");
  } catch (err) {
    console.log("⚠️ Redis connection failed - continue without cache:", err.message);
  }
};

module.exports = { client, connectRedis };