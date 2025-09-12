const express = require('express');
const { query } = require('../models/database');
const router = express.Router();

// GET /api/recipes - Get all recipes with optional filtering
router.get('/', async (req, res) => {
  try {
    const { category, search, page = 1, limit = 20 } = req.query;
    const offset = (page - 1) * limit;
    
    let queryText = `
      SELECT r.*, c.name as category_name, c.image_url as category_image
      FROM recipes r
      LEFT JOIN categories c ON r.category_id = c.id
    `;
    
    const conditions = [];
    const params = [];
    let paramCount = 0;
    
    if (category) {
      paramCount++;
      conditions.push(`r.category_id = $${paramCount}`);
      params.push(category);
    }
    
    if (search) {
      paramCount++;
      conditions.push(`(r.title ILIKE $${paramCount} OR r.description ILIKE $${paramCount})`);
      params.push(`%${search}%`);
    }
    
    if (conditions.length > 0) {
      queryText += ' WHERE ' + conditions.join(' AND ');
    }
    
    queryText += ` ORDER BY r.created_at DESC LIMIT $${paramCount + 1} OFFSET $${paramCount + 2}`;
    params.push(limit, offset);
    
    const result = await query(queryText, params);
    
    // Get total count for pagination
    let countQuery = 'SELECT COUNT(*) FROM recipes r';
    if (conditions.length > 0) {
      countQuery += ' WHERE ' + conditions.join(' AND ');
    }
    const countResult = await query(countQuery, params.slice(0, -2)); // Remove limit and offset
    
    res.json({
      recipes: result.rows,
      pagination: {
        page: parseInt(page),
        limit: parseInt(limit),
        total: parseInt(countResult.rows[0].count),
        pages: Math.ceil(countResult.rows[0].count / limit)
      }
    });
  } catch (error) {
    console.error('Error fetching recipes:', error);
    res.status(500).json({ error: 'Failed to fetch recipes' });
  }
});

// GET /api/recipes/:id - Get single recipe by ID
router.get('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const result = await query(`
      SELECT r.*, c.name as category_name, c.image_url as category_image
      FROM recipes r
      LEFT JOIN categories c ON r.category_id = c.id
      WHERE r.id = $1
    `, [id]);
    
    if (result.rows.length === 0) {
      return res.status(404).json({ error: 'Recipe not found' });
    }
    
    res.json(result.rows[0]);
  } catch (error) {
    console.error('Error fetching recipe:', error);
    res.status(500).json({ error: 'Failed to fetch recipe' });
  }
});

// POST /api/recipes - Create new recipe (admin only in production)
router.post('/', async (req, res) => {
  try {
    const {
      title,
      description,
      ingredients,
      instructions,
      prep_time,
      cook_time,
      servings,
      category_id,
      image_url,
      video_url,
      difficulty_level = 'Medium'
    } = req.body;
    
    const result = await query(`
      INSERT INTO recipes 
      (title, description, ingredients, instructions, prep_time, cook_time, servings, category_id, image_url, video_url, difficulty_level)
      VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11)
      RETURNING *
    `, [title, description, JSON.stringify(ingredients), JSON.stringify(instructions), prep_time, cook_time, servings, category_id, image_url, video_url, difficulty_level]);
    
    res.status(201).json(result.rows[0]);
  } catch (error) {
    console.error('Error creating recipe:', error);
    res.status(500).json({ error: 'Failed to create recipe' });
  }
});

// PUT /api/recipes/:id - Update recipe
router.put('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const {
      title,
      description,
      ingredients,
      instructions,
      prep_time,
      cook_time,
      servings,
      category_id,
      image_url,
      video_url,
      difficulty_level
    } = req.body;
    
    const result = await query(`
      UPDATE recipes 
      SET title = $1, description = $2, ingredients = $3, instructions = $4, 
          prep_time = $5, cook_time = $6, servings = $7, category_id = $8, 
          image_url = $9, video_url = $10, difficulty_level = $11, updated_at = CURRENT_TIMESTAMP
      WHERE id = $12
      RETURNING *
    `, [title, description, JSON.stringify(ingredients), JSON.stringify(instructions), prep_time, cook_time, servings, category_id, image_url, video_url, difficulty_level, id]);
    
    if (result.rows.length === 0) {
      return res.status(404).json({ error: 'Recipe not found' });
    }
    
    res.json(result.rows[0]);
  } catch (error) {
    console.error('Error updating recipe:', error);
    res.status(500).json({ error: 'Failed to update recipe' });
  }
});

// DELETE /api/recipes/:id - Delete recipe
router.delete('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const result = await query('DELETE FROM recipes WHERE id = $1 RETURNING id', [id]);
    
    if (result.rows.length === 0) {
      return res.status(404).json({ error: 'Recipe not found' });
    }
    
    res.json({ message: 'Recipe deleted successfully' });
  } catch (error) {
    console.error('Error deleting recipe:', error);
    res.status(500).json({ error: 'Failed to delete recipe' });
  }
});

module.exports = router;