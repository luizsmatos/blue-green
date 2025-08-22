const express = require('express');
const cors = require('cors');

const app = express();
const PORT = 3001;

// Configuração baseada nas variáveis de ambiente
const VERSION = process.env.VERSION || '1.0';
const COLOR = process.env.COLOR || 'blue';

app.use(cors());
app.use(express.json());

// Dados simulados diferentes para cada versão
const getProductData = () => {
  if (VERSION === '2.0') {
    return {
      products: [
        { id: 1, name: "iPhone 15 Pro", price: 6999.99, discount: 15, category: "smartphones" },
        { id: 2, name: "MacBook Pro M3", price: 12999.99, discount: 10, category: "laptops" },
        { id: 3, name: "iPad Air", price: 3999.99, discount: 5, category: "tablets" },
        { id: 4, name: "AirPods Pro", price: 1899.99, discount: 20, category: "audio" },
        { id: 5, name: "Apple Watch Series 9", price: 2499.99, discount: 8, category: "wearables" }
      ],
      features: [
        "🆕 Checkout Express em 1 clique",
        "🤖 Recomendações por IA",
        "💳 Pagamento via PIX",
        "🎯 Ofertas personalizadas",
        "📱 App mobile otimizado",
        "🚀 Entrega no mesmo dia"
      ]
    };
  } else {
    return {
      products: [
        { id: 1, name: "iPhone 14", price: 5999.99, discount: 0, category: "smartphones" },
        { id: 2, name: "MacBook Air M2", price: 9999.99, discount: 0, category: "laptops" },
        { id: 3, name: "iPad", price: 2999.99, discount: 0, category: "tablets" }
      ],
      features: [
        "🛒 Carrinho de compras",
        "💳 Pagamento por cartão",
        "📦 Entrega padrão",
        "👤 Cadastro de usuário"
      ]
    };
  }
};

const getStatsData = () => {
  const base = VERSION === '2.0' ? 1.4 : 1.0; // V2.0 tem stats melhores
  return {
    users_online: Math.floor((Math.random() * 500 + 1000) * base),
    sales_today: Math.floor((Math.random() * 20000 + 40000) * base),
    orders_today: Math.floor((Math.random() * 50 + 150) * base),
    conversion_rate: Math.round((Math.random() * 2 + (VERSION === '2.0' ? 4.5 : 2.8)) * 100) / 100,
    avg_response_time: Math.round((Math.random() * 100 + (VERSION === '2.0' ? 150 : 280))),
    uptime: VERSION === '2.0' ? 99.99 : 99.9
  };
};

// Endpoints da API
app.get('/api/health', (req, res) => {
  res.json({
    status: 'healthy',
    version: VERSION,
    color: COLOR,
    timestamp: new Date().toISOString(),
    server: `API ${COLOR.toUpperCase()} v${VERSION}`
  });
});

app.get('/api/products', (req, res) => {
  const data = getProductData();
  res.json({
    success: true,
    version: VERSION,
    data: data.products,
    total: data.products.length,
    timestamp: new Date().toISOString()
  });
});

app.get('/api/stats', (req, res) => {
  const stats = getStatsData();
  res.json({
    success: true,
    version: VERSION,
    color: COLOR,
    data: stats,
    timestamp: new Date().toISOString()
  });
});

app.get('/api/features', (req, res) => {
  const data = getProductData();
  res.json({
    success: true,
    version: VERSION,
    features: data.features,
    timestamp: new Date().toISOString()
  });
});

app.get('/api/checkout', (req, res) => {
  if (VERSION === '2.0') {
    res.json({
      success: true,
      message: "🚀 Checkout Express disponível!",
      options: ["PIX", "Cartão", "Apple Pay", "1-Click"],
      processing_time: "Instantâneo",
      version: VERSION
    });
  } else {
    res.json({
      success: true,
      message: "Checkout padrão",
      options: ["Cartão de Crédito", "Boleto"],
      processing_time: "2-3 minutos",
      version: VERSION
    });
  }
});

// Simulação de erro para testar rollback
app.get('/api/error-test', (req, res) => {
  if (VERSION === '2.0' && Math.random() > 0.7) {
    res.status(500).json({
      error: "Falha temporária na nova API v2.0",
      should_rollback: true
    });
  } else {
    res.json({ success: true, message: "API funcionando normalmente" });
  }
});

app.listen(PORT, () => {
  console.log(`🚀 API ${COLOR.toUpperCase()} v${VERSION} rodando na porta ${PORT}`);
  console.log(`📊 Stats: ${VERSION === '2.0' ? 'Melhoradas' : 'Padrão'}`);
  console.log(`🎯 Recursos: ${VERSION === '2.0' ? 'Avançados' : 'Básicos'}`);
});
