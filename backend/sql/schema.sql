-- Recipe App Database Schema

-- Create users table
CREATE TABLE IF NOT EXISTS users (
    id SERIAL PRIMARY KEY,
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create categories table
CREATE TABLE IF NOT EXISTS categories (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    image_url VARCHAR(500),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create recipes table
CREATE TABLE IF NOT EXISTS recipes (
    id SERIAL PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    description TEXT,
    ingredients JSON NOT NULL,
    instructions JSON NOT NULL,
    prep_time INTEGER, -- in minutes
    cook_time INTEGER, -- in minutes
    servings INTEGER,
    category_id INTEGER REFERENCES categories(id),
    image_url VARCHAR(500),
    video_url VARCHAR(500),
    difficulty_level VARCHAR(20) DEFAULT 'Medium',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create favorites table
CREATE TABLE IF NOT EXISTS favorites (
    id SERIAL PRIMARY KEY,
    user_id INTEGER REFERENCES users(id) ON DELETE CASCADE,
    recipe_id INTEGER REFERENCES recipes(id) ON DELETE CASCADE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(user_id, recipe_id)
);

-- Create indexes for better performance
CREATE INDEX IF NOT EXISTS idx_recipes_category ON recipes(category_id);
CREATE INDEX IF NOT EXISTS idx_favorites_user ON favorites(user_id);
CREATE INDEX IF NOT EXISTS idx_recipes_title ON recipes(title);

-- Insert sample categories
INSERT INTO categories (name, image_url) VALUES 
('Breakfast', 'https://example.com/breakfast.jpg'),
('Lunch', 'https://example.com/lunch.jpg'),
('Dinner', 'https://example.com/dinner.jpg'),
('Desserts', 'https://example.com/desserts.jpg'),
('Snacks', 'https://example.com/snacks.jpg'),
('Beverages', 'https://example.com/beverages.jpg')
ON CONFLICT DO NOTHING;

-- Insert sample recipes
INSERT INTO recipes (title, description, ingredients, instructions, prep_time, cook_time, servings, category_id, difficulty_level) VALUES 
(
    'Classic Pancakes',
    'Fluffy and delicious pancakes perfect for breakfast',
    '["2 cups all-purpose flour", "2 tablespoons sugar", "2 teaspoons baking powder", "1 teaspoon salt", "2 large eggs", "1 3/4 cups milk", "1/4 cup melted butter"]',
    '["Mix dry ingredients in a large bowl", "Whisk eggs, milk, and melted butter in separate bowl", "Combine wet and dry ingredients until just mixed", "Cook on hot griddle until bubbles form", "Flip and cook until golden brown"]',
    10,
    15,
    4,
    1,
    'Easy'
),
(
    'Chicken Caesar Salad',
    'Fresh and crispy salad with grilled chicken',
    '["2 chicken breasts", "1 head romaine lettuce", "1/2 cup caesar dressing", "1/4 cup parmesan cheese", "1 cup croutons", "Salt and pepper to taste"]',
    '["Season and grill chicken breasts", "Chop romaine lettuce", "Slice cooked chicken", "Toss lettuce with dressing", "Add chicken, parmesan, and croutons", "Serve immediately"]',
    15,
    20,
    2,
    2,
    'Medium'
)
ON CONFLICT DO NOTHING;