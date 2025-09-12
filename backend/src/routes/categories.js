const express = require('express');
const { query } = require('../models/database');
const router = express.Router();

// GET /api/categories - Get all categories
router.get('/', async (req, res) => {
  try {
    const result = await query(`
      SELECT c.*, COUNT(r.id) as recipe_count
      FROM categories c
      LEFT JOIN recipes r ON c.id = r.category_id
      GROUP BY c.id, c.name, c.image_url, c.created_at
      ORDER BY c.name ASC
    `);
    
    res.json(result.rows);
  } catch (error) {
    console.error('Error fetching categories:', error);
    res.status(500).json({ error: 'Failed to fetch categories' });
  }
});

// GET /api/categories/:id - Get single category by ID
router.get('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const result = await query(`
      SELECT c.*, COUNT(r.id) as recipe_count
      FROM categories c
      LEFT JOIN recipes r ON c.id = r.category_id
      WHERE c.id = $1
      GROUP BY c.id, c.name, c.image_url, c.created_at
    `, [id]);
    
    if (result.rows.length === 0) {
      return res.status(404).json({ error: 'Category not found' });
    }
    
    res.json(result.rows[0]);
  } catch (error) {
    console.error('Error fetching category:', error);
    res.status(500).json({ error: 'Failed to fetch category' });
  }
});

// GET /api/categories/:id/recipes - Get recipes for a specific category
router.get('/:id/recipes', async (req, res) => {
  try {
    const { id } = req.params;
    const { page = 1, limit = 20 } = req.query;
    const offset = (page - 1) * limit;
    
    const result = await query(`
      SELECT r.*, c.name as category_name, c.image_url as category_image
      FROM recipes r
      JOIN categories c ON r.category_id = c.id
      WHERE r.category_id = $1
      ORDER BY r.created_at DESC
      LIMIT $2 OFFSET $3
    `, [id, limit, offset]);
    
    // Get total count for pagination
    const countResult = await query(
      'SELECT COUNT(*) FROM recipes WHERE category_id = $1', 
      [id]
    );
    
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
    console.error('Error fetching category recipes:', error);
    res.status(500).json({ error: 'Failed to fetch category recipes' });
  }
});

// POST /api/categories - Create new category (admin only in production)
router.post('/', async (req, res) => {
  try {
    const { name, image_url } = req.body;
    
    if (!name) {
      return res.status(400).json({ error: 'Category name is required' });
    }
    
    const result = await query(`
      INSERT INTO categories (name, image_url)
      VALUES ($1, $2)
      RETURNING *
    `, [name, image_url]);
    
    res.status(201).json(result.rows[0]);
  } catch (error) {
    if (error.code === '23505') { // Unique violation
      return res.status(409).json({ error: 'Category name already exists' });
    }
    console.error('Error creating category:', error);
    res.status(500).json({ error: 'Failed to create category' });
  }
});

// PUT /api/categories/:id - Update category
router.put('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const { name, image_url } = req.body;
    
    const result = await query(`
      UPDATE categories 
      SET name = $1, image_url = $2
      WHERE id = $3
      RETURNING *
    `, [name, image_url, id]);
    
    if (result.rows.length === 0) {
      return res.status(404).json({ error: 'Category not found' });
    }
    
    res.json(result.rows[0]);
  } catch (error) {
    console.error('Error updating category:', error);
    res.status(500).json({ error: 'Failed to update category' });
  }
});

// DELETE /api/categories/:id - Delete category
router.delete('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    
    // Check if category has recipes
    const recipeCheck = await query(
      'SELECT COUNT(*) FROM recipes WHERE category_id = $1', 
      [id]
    );
    
    if (parseInt(recipeCheck.rows[0].count) > 0) {
      return res.status(409).json({ 
        error: 'Cannot delete category with existing recipes' 
      });
    }
    
    const result = await query('DELETE FROM categories WHERE id = $1 RETURNING id', [id]);
    
    if (result.rows.length === 0) {
      return res.status(404).json({ error: 'Category not found' });
    }
    
    res.json({ message: 'Category deleted successfully' });
  } catch (error) {
    console.error('Error deleting category:', error);
    res.status(500).json({ error: 'Failed to delete category' });
  }
});

module.exports = router;