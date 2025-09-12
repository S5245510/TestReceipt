const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
require('dotenv').config();

const recipesRouter = require('./routes/recipes');
const categoriesRouter = require('./routes/categories');
const favoritesRouter = require('./routes/favorites');
const usersRouter = require('./routes/users');

const app = express();
const PORT = process.env.PORT || 3000;

// Security middleware
app.use(helmet());
app.use(cors({
  origin: ['http://localhost:3000', 'http://10.0.2.2:3000'], // Include Android emulator
  credentials: true
}));

// Body parsing middleware
app.use(express.json({ limit: '10mb' }));
app.use(express.urlencoded({ extended: true, limit: '10mb' }));

// Health check endpoint
app.get('/health', (req, res) => {
  res.json({ 
    status: 'OK', 
    timestamp: new Date().toISOString(),
    service: 'Recipe App Backend'
  });
});

// API routes
app.use('/api/recipes', recipesRouter);
app.use('/api/categories', categoriesRouter);
app.use('/api/favorites', favoritesRouter);
app.use('/api/users', usersRouter);

// Root endpoint
app.get('/', (req, res) => {
  res.json({
    message: 'Recipe App Backend API',
    version: '1.0.0',
    endpoints: {
      health: '/health',
      recipes: '/api/recipes',
      categories: '/api/categories',
      favorites: '/api/favorites',
      users: '/api/users'
    }
  });
});

// Error handling middleware
app.use((err, req, res, next) => {
  console.error('Error:', err);
  res.status(err.status || 500).json({
    error: {
      message: err.message || 'Internal Server Error',
      status: err.status || 500
    }
  });
});

// 404 handler
app.use((req, res) => {
  res.status(404).json({
    error: {
      message: 'Endpoint not found',
      status: 404,
      path: req.path
    }
  });
});

// Start server
app.listen(PORT, () => {
  console.log(`🚀 Recipe App Backend running on port ${PORT}`);
  console.log(`📱 Health check: http://localhost:${PORT}/health`);
  console.log(`📊 API docs: http://localhost:${PORT}/`);
});

module.exports = app;