// Madhav's Premium Ice Cream Shopping Portal Server
// Southeast Asia Multi-Region Deployment
// Architecture: Traffic Manager -> Front Door -> App Service

const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const compression = require('compression');
const path = require('path');

const app = express();
const port = process.env.PORT || 8000;
const region = process.env.APP_REGION || 'Southeast Asia';

// Security and performance middleware
app.use(helmet({
  contentSecurityPolicy: {
    directives: {
      defaultSrc: ["'self'"],
      styleSrc: ["'self'", "'unsafe-inline'", "https://fonts.googleapis.com"],
      scriptSrc: ["'self'", "'unsafe-inline'"],
      fontSrc: ["'self'", "https://fonts.gstatic.com"],
      imgSrc: ["'self'", "data:", "https:"],
      connectSrc: ["'self'"],
    },
  },
}));

app.use(cors({
  origin: true,
  credentials: false,
  methods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS'],
  allowedHeaders: ['Content-Type', 'Authorization', 'X-Requested-With']
}));

app.use(compression());
app.use(express.json({ limit: '10mb' }));
app.use(express.urlencoded({ extended: true, limit: '10mb' }));
app.use(express.static(__dirname));

// Madhav's Premium Ice Cream Collection
const iceCreamProducts = [
  {
    id: 1,
    name: "Madhav's Vanilla Bean Supreme",
    price: 8.99,
    originalPrice: 10.99,
    description: "Madagascar vanilla beans with real vanilla pod specks, Madhav's signature recipe",
    image: "🍦",
    category: "Premium Vanilla",
    inStock: true,
    rating: 4.9,
    reviews: 127,
    featured: true,
    calories: 280,
    ingredients: ["Madagascar vanilla beans", "Organic cream", "Natural sugar", "Vanilla pods"],
    allergens: ["Dairy"],
    origin: "Southeast Asia Premium Collection"
  },
  {
    id: 2,
    name: "Double Chocolate Fudge Delight",
    price: 9.49,
    originalPrice: 11.49,
    description: "Belgian dark chocolate with rich fudge swirls and chocolate chunks",
    image: "🍫",
    category: "Rich Chocolate",
    inStock: true,
    rating: 4.8,
    reviews: 203,
    featured: true,
    calories: 320,
    ingredients: ["Belgian dark chocolate", "Cocoa powder", "Fudge swirls", "Chocolate chunks"],
    allergens: ["Dairy", "Soy"],
    origin: "European Inspired Collection"
  },
  {
    id: 3,
    name: "Tropical Mango Passion",
    price: 7.79,
    originalPrice: 9.79,
    description: "Fresh Southeast Asian mangoes with passion fruit ribbons",
    image: "🥭",
    category: "Fresh Fruit",
    inStock: true,
    rating: 4.7,
    reviews: 156,
    featured: false,
    calories: 240,
    ingredients: ["Fresh mango puree", "Passion fruit", "Coconut cream", "Natural sugars"],
    allergens: ["Coconut"],
    origin: "Southeast Asia Tropical Collection"
  },
  {
    id: 4,
    name: "Cool Mint Chocolate Chip",
    price: 8.29,
    originalPrice: 10.29,
    description: "Refreshing peppermint with premium dark chocolate chips",
    image: "🌿",
    category: "Cool Mint",
    inStock: true,
    rating: 4.6,
    reviews: 98,
    featured: false,
    calories: 290,
    ingredients: ["Fresh peppermint", "Dark chocolate chips", "Mint leaves", "Organic cream"],
    allergens: ["Dairy"],
    origin: "Garden Fresh Collection"
  },
  {
    id: 5,
    name: "Cookie Dough Fantasy",
    price: 10.99,
    originalPrice: 12.99,
    description: "Vanilla base with edible cookie dough chunks and chocolate chips",
    image: "🍪",
    category: "Gourmet Specialties",
    inStock: true,
    rating: 4.9,
    reviews: 241,
    featured: true,
    calories: 350,
    ingredients: ["Edible cookie dough", "Chocolate chips", "Vanilla base", "Brown sugar"],
    allergens: ["Dairy", "Gluten", "Eggs"],
    origin: "Madhav's Signature Collection"
  },
  {
    id: 6,
    name: "Salted Caramel Swirl",
    price: 9.19,
    originalPrice: 11.19,
    description: "Creamy vanilla with ribbons of salted caramel and sea salt crystals",
    image: "🍮",
    category: "Gourmet Specialties",
    inStock: false,
    rating: 4.8,
    reviews: 189,
    featured: false,
    calories: 310,
    ingredients: ["Salted caramel", "Sea salt crystals", "Vanilla bean base", "Caramel ribbons"],
    allergens: ["Dairy"],
    origin: "Artisan Crafted Collection"
  },
  {
    id: 7,
    name: "Strawberry Fields Forever",
    price: 7.99,
    originalPrice: 9.99,
    description: "Fresh strawberries with strawberry pieces and natural fruit flavor",
    image: "🍓",
    category: "Fresh Fruit",
    inStock: true,
    rating: 4.5,
    reviews: 134,
    featured: false,
    calories: 260,
    ingredients: ["Fresh strawberries", "Strawberry pieces", "Natural fruit flavors", "Cream base"],
    allergens: ["Dairy"],
    origin: "Farm Fresh Collection"
  },
  {
    id: 8,
    name: "Pistachio Rose Delight",
    price: 11.49,
    originalPrice: 13.49,
    description: "Premium pistachios with delicate rose water and rose petals",
    image: "🌹",
    category: "Seasonal Delights",
    inStock: true,
    rating: 4.7,
    reviews: 67,
    featured: true,
    calories: 300,
    ingredients: ["Premium pistachios", "Rose water", "Rose petals", "Cream base"],
    allergens: ["Dairy", "Nuts"],
    origin: "Middle Eastern Inspired Collection"
  }
];

// Shopping cart storage (in production, this would be in a database)
let shoppingCarts = new Map();

// Middleware to log requests
app.use((req, res, next) => {
  console.log(`${new Date().toISOString()} - ${req.method} ${req.path} from ${req.ip}`);
  next();
});

// Routes
app.get('/', (req, res) => {
  res.sendFile(path.join(__dirname, 'index.html'));
});

// Health check endpoint (required for Traffic Manager and Front Door)
app.get('/health', (req, res) => {
  res.status(200).json({
    status: 'healthy',
    service: 'Madhav\'s Ice Cream Shopping Portal',
    region: region,
    timestamp: new Date().toISOString(),
    version: '1.0.0',
    products_available: iceCreamProducts.filter(p => p.inStock).length,
    total_products: iceCreamProducts.length,
    featured_products: iceCreamProducts.filter(p => p.featured).length,
    uptime: process.uptime(),
    memory_usage: process.memoryUsage(),
    environment: process.env.NODE_ENV || 'production'
  });
});

// Get all ice cream products
app.get('/api/products', (req, res) => {
  const { category, featured, inStock } = req.query;
  let filteredProducts = [...iceCreamProducts];
  
  if (category) {
    filteredProducts = filteredProducts.filter(p => 
      p.category.toLowerCase().includes(category.toLowerCase())
    );
  }
  
  if (featured === 'true') {
    filteredProducts = filteredProducts.filter(p => p.featured);
  }
  
  if (inStock === 'true') {
    filteredProducts = filteredProducts.filter(p => p.inStock);
  }
  
  res.json({
    success: true,
    data: filteredProducts,
    total: filteredProducts.length,
    message: "Madhav's ice cream products retrieved successfully",
    region: region,
    server: "Shopping Cart Portal",
    filters_applied: { category, featured, inStock }
  });
});

// Get specific product by ID
app.get('/api/products/:id', (req, res) => {
  const productId = parseInt(req.params.id);
  const product = iceCreamProducts.find(p => p.id === productId);
  
  if (product) {
    res.json({
      success: true,
      data: product,
      message: "Product found",
      region: region
    });
  } else {
    res.status(404).json({
      success: false,
      message: "Ice cream product not found",
      product_id: productId
    });
  }
});

// Get product categories
app.get('/api/categories', (req, res) => {
  const categories = [...new Set(iceCreamProducts.map(p => p.category))];
  res.json({
    success: true,
    data: categories,
    total: categories.length,
    message: "Ice cream categories retrieved",
    region: region
  });
});

// Add product to cart
app.post('/api/cart/add', (req, res) => {
  const { productId, quantity = 1, sessionId } = req.body;
  const product = iceCreamProducts.find(p => p.id === parseInt(productId));
  
  if (!product) {
    return res.status(404).json({
      success: false,
      message: "Product not found"
    });
  }
  
  if (!product.inStock) {
    return res.status(400).json({
      success: false,
      message: `${product.name} is currently out of stock`
    });
  }
  
  if (quantity <= 0 || quantity > 10) {
    return res.status(400).json({
      success: false,
      message: "Quantity must be between 1 and 10"
    });
  }
  
  const cartId = sessionId || 'default';
  if (!shoppingCarts.has(cartId)) {
    shoppingCarts.set(cartId, []);
  }
  
  const cart = shoppingCarts.get(cartId);
  const existingItem = cart.find(item => item.product.id === product.id);
  
  if (existingItem) {
    existingItem.quantity += quantity;
  } else {
    cart.push({
      product,
      quantity,
      addedAt: new Date().toISOString()
    });
  }
  
  const cartTotal = cart.reduce((sum, item) => sum + (item.product.price * item.quantity), 0);
  
  res.json({
    success: true,
    message: `Added ${quantity} ${product.name} to cart`,
    data: {
      product,
      quantity,
      cart_total_items: cart.reduce((sum, item) => sum + item.quantity, 0),
      cart_total_price: cartTotal.toFixed(2),
      region: region
    }
  });
});

// Get cart contents
app.get('/api/cart/:sessionId?', (req, res) => {
  const cartId = req.params.sessionId || 'default';
  const cart = shoppingCarts.get(cartId) || [];
  
  const cartTotal = cart.reduce((sum, item) => sum + (item.product.price * item.quantity), 0);
  const totalItems = cart.reduce((sum, item) => sum + item.quantity, 0);
  
  res.json({
    success: true,
    data: {
      items: cart,
      total_items: totalItems,
      total_price: cartTotal.toFixed(2),
      cart_id: cartId,
      region: region
    },
    message: "Cart contents retrieved"
  });
});

// Get featured products
app.get('/api/featured', (req, res) => {
  const featured = iceCreamProducts.filter(p => p.featured && p.inStock);
  res.json({
    success: true,
    data: featured,
    total: featured.length,
    message: "Featured ice cream products",
    region: region
  });
});

// Search products
app.get('/api/search', (req, res) => {
  const { q } = req.query;
  if (!q || q.length < 2) {
    return res.status(400).json({
      success: false,
      message: "Search query must be at least 2 characters"
    });
  }
  
  const searchResults = iceCreamProducts.filter(p => 
    p.name.toLowerCase().includes(q.toLowerCase()) ||
    p.description.toLowerCase().includes(q.toLowerCase()) ||
    p.category.toLowerCase().includes(q.toLowerCase())
  );
  
  res.json({
    success: true,
    data: searchResults,
    total: searchResults.length,
    query: q,
    message: `Search results for "${q}"`,
    region: region
  });
});

// Error handling middleware
app.use((err, req, res, next) => {
  console.error(`Error in Madhav's Ice Cream Portal: ${err.stack}`);
  res.status(500).json({
    success: false,
    message: "Something went wrong with our ice cream portal!",
    region: region,
    error: process.env.NODE_ENV === 'development' ? err.message : undefined
  });
});

// 404 handler
app.use((req, res) => {
  res.status(404).json({
    success: false,
    message: "Ice cream page not found! 🍦",
    region: region,
    available_endpoints: [
      "/",
      "/health",
      "/api/products",
      "/api/categories",
      "/api/featured",
      "/api/search",
      "/api/cart/add"
    ]
  });
});

// Start server
app.listen(port, () => {
  console.log('🍦 ===================================');
  console.log('🍦 Madhav\'s Ice Cream Shopping Portal');
  console.log('🍦 ===================================');
  console.log(`🌏 Region: ${region}`);
  console.log(`🚀 Server running on port: ${port}`);
  console.log(`📦 Products available: ${iceCreamProducts.length}`);
  console.log(`⭐ Featured products: ${iceCreamProducts.filter(p => p.featured).length}`);
  console.log(`📊 In stock: ${iceCreamProducts.filter(p => p.inStock).length}`);
  console.log(`⏰ Started at: ${new Date().toISOString()}`);
  console.log(`🔗 Health check: http://localhost:${port}/health`);
  console.log('🍦 ===================================');
});

// Graceful shutdown
process.on('SIGTERM', () => {
  console.log('🍦 Shutting down Madhav\'s Ice Cream Portal gracefully...');
  process.exit(0);
});

module.exports = app;