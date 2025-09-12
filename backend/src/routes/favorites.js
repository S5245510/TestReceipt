const express = require('express');
const { query } = require('../models/database');
const router = express.Router();

// GET /api/favorites - Get user's favorite recipes
// Note: In production, this should be protected by authentication middleware
router.get('/', async (req, res) => {
  try {
    const { user_id } = req.query;
    
    if (!user_id) {
      return res.status(400).json({ error: 'user_id is required' });
    }
    
    const result = await query(`
      SELECT 
        f.id as favorite_id,
        f.created_at as favorited_at,
        r.*,
        c.name as category_name,
        c.image_url as category_image
      FROM favorites f
      JOIN recipes r ON f.recipe_id = r.id
      LEFT JOIN categories c ON r.category_id = c.id
      WHERE f.user_id = $1
      ORDER BY f.created_at DESC
    `, [user_id]);
    
    res.json(result.rows);
  } catch (error) {
    console.error('Error fetching favorites:', error);
    res.status(500).json({ error: 'Failed to fetch favorites' });
  }
});

// POST /api/favorites - Add recipe to favorites
router.post('/', async (req, res) => {
  try {
    const { user_id, recipe_id } = req.body;
    
    if (!user_id || !recipe_id) {
      return res.status(400).json({ 
        error: 'user_id and recipe_id are required' 
      });
    }
    
    // Check if recipe exists
    const recipeCheck = await query('SELECT id FROM recipes WHERE id = $1', [recipe_id]);
    if (recipeCheck.rows.length === 0) {
      return res.status(404).json({ error: 'Recipe not found' });
    }
    
    // Check if already favorited
    const existingFavorite = await query(
      'SELECT id FROM favorites WHERE user_id = $1 AND recipe_id = $2',
      [user_id, recipe_id]
    );
    
    if (existingFavorite.rows.length > 0) {
      return res.status(409).json({ error: 'Recipe already in favorites' });
    }
    
    const result = await query(`
      INSERT INTO favorites (user_id, recipe_id)
      VALUES ($1, $2)
      RETURNING *
    `, [user_id, recipe_id]);
    
    res.status(201).json({
      message: 'Recipe added to favorites',
      favorite: result.rows[0]
    });
  } catch (error) {
    console.error('Error adding to favorites:', error);
    res.status(500).json({ error: 'Failed to add to favorites' });
  }
});

// DELETE /api/favorites/:id - Remove from favorites by favorite ID
router.delete('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const { user_id } = req.query;
    
    if (!user_id) {
      return res.status(400).json({ error: 'user_id is required' });
    }
    
    const result = await query(
      'DELETE FROM favorites WHERE id = $1 AND user_id = $2 RETURNING *',
      [id, user_id]
    );
    
    if (result.rows.length === 0) {
      return res.status(404).json({ error: 'Favorite not found' });
    }
    
    res.json({
      message: 'Recipe removed from favorites',
      favorite: result.rows[0]
    });
  } catch (error) {
    console.error('Error removing from favorites:', error);
    res.status(500).json({ error: 'Failed to remove from favorites' });
  }
});

// DELETE /api/favorites/recipe/:recipe_id - Remove from favorites by recipe ID
router.delete('/recipe/:recipe_id', async (req, res) => {
  try {
    const { recipe_id } = req.params;
    const { user_id } = req.query;
    
    if (!user_id) {
      return res.status(400).json({ error: 'user_id is required' });
    }
    
    const result = await query(
      'DELETE FROM favorites WHERE recipe_id = $1 AND user_id = $2 RETURNING *',
      [recipe_id, user_id]
    );
    
    if (result.rows.length === 0) {
      return res.status(404).json({ error: 'Favorite not found' });
    }
    
    res.json({
      message: 'Recipe removed from favorites',
      favorite: result.rows[0]
    });
  } catch (error) {
    console.error('Error removing from favorites:', error);
    res.status(500).json({ error: 'Failed to remove from favorites' });
  }
});

// GET /api/favorites/check - Check if recipe is favorited
router.get('/check', async (req, res) => {
  try {
    const { user_id, recipe_id } = req.query;
    
    if (!user_id || !recipe_id) {
      return res.status(400).json({ 
        error: 'user_id and recipe_id are required' 
      });
    }
    
    const result = await query(
      'SELECT id FROM favorites WHERE user_id = $1 AND recipe_id = $2',
      [user_id, recipe_id]
    );
    
    res.json({
      is_favorited: result.rows.length > 0,
      favorite_id: result.rows.length > 0 ? result.rows[0].id : null
    });
  } catch (error) {
    console.error('Error checking favorite status:', error);
    res.status(500).json({ error: 'Failed to check favorite status' });
  }
});

module.exports = router;