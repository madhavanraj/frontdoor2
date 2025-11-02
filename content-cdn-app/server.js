const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const compression = require('compression');
const rateLimit = require('express-rate-limit');
const path = require('path');

const app = express();
const PORT = process.env.PORT || 8080;

// Security and performance middleware
app.use(helmet({
    contentSecurityPolicy: {
        directives: {
            defaultSrc: ["'self'"],
            styleSrc: ["'self'", "'unsafe-inline'", "fonts.googleapis.com"],
            fontSrc: ["'self'", "fonts.gstatic.com"],
            imgSrc: ["'self'", "data:", "https:"],
            scriptSrc: ["'self'", "'unsafe-inline'"],
        },
    },
}));

app.use(cors({
    origin: '*',
    methods: ['GET', 'POST', 'OPTIONS'],
    credentials: false
}));

app.use(compression());
app.use(express.json({ limit: '10mb' }));
app.use(express.urlencoded({ extended: true, limit: '10mb' }));

// Rate limiting for API endpoints
const apiLimiter = rateLimit({
    windowMs: 15 * 60 * 1000, // 15 minutes
    max: 1000, // Limit each IP to 1000 requests per windowMs
    message: {
        success: false,
        message: 'Too many requests from this IP, please try again later.',
    },
});
app.use('/api/', apiLimiter);

// Serve static files
app.use(express.static(path.join(__dirname, 'public')));

// Content gallery data - Premium ice cream multimedia content
const contentGallery = {
    "featured": [
        {
            "id": 1,
            "title": "Madhav's Vanilla Bean Supreme - Behind the Scenes",
            "type": "video",
            "description": "Watch our master craftsmen create the signature Vanilla Bean Supreme with Madagascar vanilla pods",
            "thumbnail": "🎬",
            "duration": "3:42",
            "category": "Behind the Scenes",
            "region": "Southeast Asia Production",
            "tags": ["vanilla", "craftsmanship", "premium", "madagascar"],
            "featured": true,
            "views": 15420,
            "rating": 4.9,
            "uploaded": "2024-12-15"
        },
        {
            "id": 2,
            "title": "Premium Ice Cream Gallery - High Resolution Collection",
            "type": "gallery",
            "description": "Professional photography showcasing our entire premium collection in 4K resolution",
            "thumbnail": "📸",
            "images": 48,
            "category": "Product Gallery",
            "region": "East Asia Studio",
            "tags": ["photography", "4k", "collection", "premium"],
            "featured": true,
            "views": 23150,
            "rating": 4.8,
            "uploaded": "2024-12-10"
        },
        {
            "id": 3,
            "title": "Double Chocolate Fudge Recipe & Tutorial",
            "type": "recipe",
            "description": "Complete recipe and step-by-step tutorial for creating our famous Double Chocolate Fudge at home",
            "thumbnail": "🍫",
            "difficulty": "Intermediate",
            "prepTime": "45 minutes",
            "servings": 8,
            "category": "DIY Recipes",
            "region": "Global Kitchen",
            "tags": ["chocolate", "recipe", "tutorial", "homemade"],
            "featured": true,
            "views": 8940,
            "rating": 4.7,
            "uploaded": "2024-12-08"
        }
    ],
    "categories": [
        {
            "name": "Behind the Scenes",
            "count": 12,
            "description": "Exclusive access to our ice cream creation process",
            "icon": "🎬"
        },
        {
            "name": "Product Gallery",
            "count": 8,
            "description": "High-resolution images of our premium collection",
            "icon": "📸"
        },
        {
            "name": "DIY Recipes",
            "count": 15,
            "description": "Create Madhav's flavors in your own kitchen",
            "icon": "👨‍🍳"
        },
        {
            "name": "Ingredient Stories",
            "count": 10,
            "description": "Journey from farm to freezer",
            "icon": "🌱"
        },
        {
            "name": "Customer Showcase",
            "count": 25,
            "description": "Real customers sharing their Madhav moments",
            "icon": "⭐"
        },
        {
            "name": "Nutritional Guides",
            "count": 6,
            "description": "Health and wellness information",
            "icon": "💪"
        }
    ],
    "articles": [
        {
            "id": 101,
            "title": "The Art of Ice Cream: From Southeast Asia to the World",
            "summary": "Discover how Madhav's premium ice cream journey began in Southeast Asia and conquered global palates",
            "author": "Madhav Kumar",
            "readTime": "5 min read",
            "category": "Company Story",
            "tags": ["history", "southeast-asia", "global", "journey"],
            "publishDate": "2024-12-12",
            "featured": true,
            "views": 3420
        },
        {
            "id": 102,
            "title": "Madagascar Vanilla: The Crown Jewel of Our Collection",
            "summary": "Explore the sourcing journey of our premium Madagascar vanilla beans and their impact on flavor",
            "author": "Chef Maria Santos",
            "readTime": "4 min read",
            "category": "Ingredient Spotlight",
            "tags": ["vanilla", "madagascar", "premium", "sourcing"],
            "publishDate": "2024-12-09",
            "featured": false,
            "views": 2180
        },
        {
            "id": 103,
            "title": "Seasonal Flavors: Capturing Asia's Tropical Essence",
            "summary": "How we incorporate Southeast Asian tropical fruits into limited seasonal offerings",
            "author": "Flavor Master Lin Wei",
            "readTime": "6 min read",  
            "category": "Seasonal Collection",
            "tags": ["tropical", "seasonal", "asia", "fruits"],
            "publishDate": "2024-12-05",
            "featured": true,
            "views": 4650
        }
    ],
    "recipes": [
        {
            "id": 201,
            "name": "Homemade Vanilla Bean Supreme",
            "difficulty": "Intermediate",
            "prepTime": "30 minutes",
            "chillTime": "4 hours",
            "servings": 6,
            "category": "Premium Classics",
            "ingredients": [
                "2 cups heavy cream",
                "1 cup whole milk",
                "3/4 cup granulated sugar",
                "6 large egg yolks",
                "2 Madagascar vanilla bean pods",
                "1 tsp pure vanilla extract",
                "Pinch of sea salt"
            ],
            "instructions": [
                "Split vanilla beans and scrape seeds into cream mixture",
                "Heat cream, milk, and vanilla in saucepan until steaming",
                "Whisk egg yolks with sugar until pale and thick",
                "Temper egg mixture with warm cream gradually",
                "Cook custard to 170°F, stirring constantly",
                "Strain through fine-mesh sieve",
                "Chill completely before churning",
                "Churn in ice cream maker according to manufacturer's instructions"
            ],
            "tips": [
                "Use high-quality Madagascar vanilla for best flavor",
                "Don't skip the tempering step to avoid scrambled eggs",
                "Chill base thoroughly for smooth texture"
            ],
            "nutrition": {
                "calories": 285,
                "fat": "18g",
                "carbs": "26g",
                "protein": "6g"
            }
        }
    ]
};

// API Routes

// Health check endpoint for Azure Traffic Manager
app.get('/api/health', (req, res) => {
    res.status(200).json({
        success: true,
        status: 'healthy',
        service: 'Madhav Ice Cream Content Portal',
        region: 'East Asia',
        timestamp: new Date().toISOString(),
        uptime: process.uptime(),
        version: '1.0.0',
        contentTypes: ['gallery', 'videos', 'recipes', 'articles'],
        totalContent: 76
    });
});

// Get featured content
app.get('/api/content/featured', (req, res) => {
    try {
        res.json({
            success: true,
            data: contentGallery.featured,
            meta: {
                total: contentGallery.featured.length,
                region: 'East Asia',
                lastUpdated: '2024-12-15T10:30:00Z'
            }
        });
    } catch (error) {
        res.status(500).json({
            success: false,
            message: 'Error retrieving featured content',
            error: error.message
        });
    }
});

// Get content by category
app.get('/api/content/categories', (req, res) => {
    try {
        res.json({
            success: true,
            data: contentGallery.categories,
            meta: {
                total: contentGallery.categories.length,
                totalContent: contentGallery.categories.reduce((sum, cat) => sum + cat.count, 0)
            }
        });
    } catch (error) {
        res.status(500).json({
            success: false,
            message: 'Error retrieving categories',
            error: error.message
        });
    }
});

// Get content by type
app.get('/api/content/:type', (req, res) => {
    try {
        const { type } = req.params;
        const validTypes = ['articles', 'recipes', 'gallery', 'videos'];
        
        if (!validTypes.includes(type)) {
            return res.status(400).json({
                success: false,
                message: 'Invalid content type',
                validTypes: validTypes
            });
        }

        let data = [];
        if (type === 'articles') {
            data = contentGallery.articles;
        } else if (type === 'recipes') {
            data = contentGallery.recipes;
        } else if (type === 'gallery' || type === 'videos') {
            data = contentGallery.featured.filter(item => 
                item.type === (type === 'gallery' ? 'gallery' : 'video')
            );
        }

        res.json({
            success: true,
            data: data,
            meta: {
                type: type,
                count: data.length,
                region: 'East Asia'
            }
        });
    } catch (error) {
        res.status(500).json({
            success: false,
            message: `Error retrieving ${req.params.type} content`,
            error: error.message
        });
    }
});

// Search content
app.get('/api/content/search', (req, res) => {
    try {
        const { q, type, category } = req.query;
        
        if (!q) {
            return res.status(400).json({
                success: false,
                message: 'Search query parameter "q" is required'
            });
        }

        let results = [];
        const searchTerm = q.toLowerCase();

        // Search featured content
        const featuredResults = contentGallery.featured.filter(item => 
            item.title.toLowerCase().includes(searchTerm) ||
            item.description.toLowerCase().includes(searchTerm) ||
            item.tags.some(tag => tag.toLowerCase().includes(searchTerm))
        );

        // Search articles
        const articleResults = contentGallery.articles.filter(item =>
            item.title.toLowerCase().includes(searchTerm) ||
            item.summary.toLowerCase().includes(searchTerm) ||
            item.tags.some(tag => tag.toLowerCase().includes(searchTerm))
        );

        // Search recipes
        const recipeResults = contentGallery.recipes.filter(item =>
            item.name.toLowerCase().includes(searchTerm) ||
            item.category.toLowerCase().includes(searchTerm) ||
            item.ingredients.some(ing => ing.toLowerCase().includes(searchTerm))
        );

        results = [...featuredResults, ...articleResults, ...recipeResults];

        // Apply filters
        if (type) {
            results = results.filter(item => item.type === type);
        }
        
        if (category) {
            results = results.filter(item => item.category === category);
        }

        res.json({
            success: true,
            data: results,
            meta: {
                query: q,
                total: results.length,
                filters: { type, category }
            }
        });
    } catch (error) {
        res.status(500).json({
            success: false,
            message: 'Error searching content',
            error: error.message
        });
    }
});

// Get content statistics
app.get('/api/stats', (req, res) => {
    try {
        const stats = {
            totalContent: contentGallery.featured.length + contentGallery.articles.length + contentGallery.recipes.length,
            categories: contentGallery.categories.length,
            featured: contentGallery.featured.length,
            articles: contentGallery.articles.length,
            recipes: contentGallery.recipes.length,
            totalViews: [
                ...contentGallery.featured,
                ...contentGallery.articles
            ].reduce((sum, item) => sum + (item.views || 0), 0),
            region: 'East Asia',
            contentTypes: ['video', 'gallery', 'recipe', 'article'],
            lastUpdated: '2024-12-15T10:30:00Z'
        };

        res.json({
            success: true,
            data: stats
        });
    } catch (error) {
        res.status(500).json({
            success: false,
            message: 'Error retrieving statistics',
            error: error.message
        });
    }
});

// Serve the main HTML page
app.get('/', (req, res) => {
    res.sendFile(path.join(__dirname, 'index.html'));
});

// 404 handler
app.use('*', (req, res) => {
    res.status(404).json({
        success: false,
        message: 'Content not found in Madhav\'s Content Portal',
        availableEndpoints: [
            '/api/health',
            '/api/content/featured',
            '/api/content/categories',
            '/api/content/articles',
            '/api/content/recipes',
            '/api/content/search',
            '/api/stats'
        ]
    });
});

// Error handler
app.use((error, req, res, next) => {
    console.error('Content Portal Error:', error);
    res.status(500).json({
        success: false,
        message: 'Internal server error in content portal',
        timestamp: new Date().toISOString()
    });
});

// Start server
app.listen(PORT, () => {
    console.log(`🍦 Madhav's Ice Cream Content Portal running on port ${PORT}`);
    console.log(`📍 Serving East Asia region with premium content delivery`);
    console.log(`🚀 Environment: ${process.env.NODE_ENV || 'development'}`);
    console.log(`⚡ Health check: http://localhost:${PORT}/api/health`);
    console.log(`🎬 Featured content: http://localhost:${PORT}/api/content/featured`);
    console.log(`📚 Articles: http://localhost:${PORT}/api/content/articles`);
    console.log(`👨‍🍳 Recipes: http://localhost:${PORT}/api/content/recipes`);
});

// Graceful shutdown
process.on('SIGTERM', () => {
    console.log('🛑 Content portal shutting down gracefully...');
    process.exit(0);
});

process.on('SIGINT', () => {
    console.log('🛑 Content portal shutting down gracefully...');
    process.exit(0);
});