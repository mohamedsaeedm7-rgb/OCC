export default () => ({
  node_env: process.env.NODE_ENV || 'development',
  port: parseInt(process.env.PORT, 10) || 3001,

  // Database
  database: {
    url: process.env.DATABASE_URL,
    poolMin: parseInt(process.env.DATABASE_POOL_MIN, 10) || 2,
    poolMax: parseInt(process.env.DATABASE_POOL_MAX, 10) || 10,
  },

  // Redis
  redis: {
    url: process.env.REDIS_URL || 'redis://localhost:6379',
    host: process.env.REDIS_HOST || 'localhost',
    port: parseInt(process.env.REDIS_PORT, 10) || 6379,
  },

  // JWT
  jwt: {
    secret: process.env.JWT_SECRET || 'change-me-in-production',
    expiresIn: process.env.JWT_EXPIRY || '24h',
    refreshExpiresIn: process.env.JWT_REFRESH_EXPIRY || '7d',
  },

  // CORS
  cors: {
    origin: process.env.CORS_ORIGIN || '*',
  },

  // External APIs
  integrations: {
    aodb: {
      url: process.env.AODB_API_URL,
      apiKey: process.env.AODB_API_KEY,
    },
    acars: {
      url: process.env.ACARS_FEED_URL,
      apiKey: process.env.ACARS_API_KEY,
    },
    flightaware: {
      apiKey: process.env.FLIGHTAWARE_API_KEY,
    },
    dcs: {
      url: process.env.DCS_API_URL,
      apiKey: process.env.DCS_API_KEY,
    },
    brs: {
      url: process.env.BRS_API_URL,
      apiKey: process.env.BRS_API_KEY,
    },
  },

  // Notifications
  smtp: {
    host: process.env.SMTP_HOST,
    port: parseInt(process.env.SMTP_PORT, 10) || 587,
    secure: process.env.SMTP_SECURE === 'true',
    user: process.env.SMTP_USER,
    password: process.env.SMTP_PASSWORD,
    from: process.env.SMTP_FROM || 'noreply@airline.com',
  },

  sms: {
    provider: process.env.SMS_PROVIDER || 'twilio',
    accountSid: process.env.TWILIO_ACCOUNT_SID,
    authToken: process.env.TWILIO_AUTH_TOKEN,
    fromNumber: process.env.TWILIO_FROM_NUMBER,
  },

  push: {
    serverKey: process.env.PUSH_NOTIFICATION_KEY,
  },

  // Monitoring
  sentry: {
    dsn: process.env.SENTRY_DSN,
  },

  // Feature flags
  features: {
    frms: process.env.ENABLE_FRMS === 'true',
    autoRecovery: process.env.ENABLE_AUTO_RECOVERY === 'true',
    pairingOptimization: process.env.ENABLE_PAIRING_OPTIMIZATION === 'true',
  },

  // Logging
  logging: {
    level: process.env.LOG_LEVEL || 'info',
  },
});
