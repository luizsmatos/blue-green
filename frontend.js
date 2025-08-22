// Configuração da API
const API_BASE = 'http://localhost:3000/api';
let currentVersion = null;
let isConnected = false;
let checkoutTesting = false;

// Elementos do DOM
const elements = {
  timestamp: document.getElementById('timestamp'),
  apiVersion: document.getElementById('api-version'),
  versionAlert: document.getElementById('version-alert'),
  versionMessage: document.getElementById('version-message'),
  usersOnline: document.getElementById('users-online'),
  salesToday: document.getElementById('sales-today'),
  ordersToday: document.getElementById('orders-today'),
  conversionRate: document.getElementById('conversion-rate'),
  responseTime: document.getElementById('response-time'),
  uptime: document.getElementById('uptime'),
  productsGrid: document.getElementById('products-grid'),
  featuresList: document.getElementById('features-list'),
  checkoutResult: document.getElementById('checkout-result'),
  statusIndicator: document.getElementById('status-indicator'),
  statusText: document.getElementById('status-text')
};

// Utilitários
function formatNumber(num) {
  return new Intl.NumberFormat('pt-BR').format(num);
}

function formatCurrency(value) {
  return new Intl.NumberFormat('pt-BR', {
    style: 'currency',
    currency: 'BRL'
  }).format(value);
}

function updateTimestamp() {
  elements.timestamp.textContent =
    'Atualizado: ' + new Date().toLocaleTimeString('pt-BR');
}

// API Calls
async function apiCall(endpoint) {
  try {
    const response = await fetch(`${API_BASE}${endpoint}`);
    if (!response.ok) throw new Error(`HTTP ${response.status}`);
    return await response.json();
  } catch (error) {
    console.error(`Erro na API ${endpoint}:`, error);
    throw error;
  }
}

// Atualização do status da conexão
function updateConnectionStatus(connected, message = '') {
  isConnected = connected;
  elements.statusIndicator.className = `status-indicator ${connected ? 'connected' : 'disconnected'}`;
  elements.statusText.textContent = message || (connected ? 'Conectado à API' : 'Desconectado');
}

// Verificação de saúde da API
async function checkApiHealth() {
  try {
    const health = await apiCall('/health');

    // Detecta mudança de versão
    if (currentVersion && currentVersion !== health.version) {
      showVersionAlert(currentVersion, health.version);
    }

    currentVersion = health.version;

    // Atualiza badge da versão
    elements.apiVersion.innerHTML = `
            <span>API ${health.color.toUpperCase()} v${health.version}</span>
        `;
    elements.apiVersion.className = `version-badge ${health.color}`;

    updateConnectionStatus(true, `Conectado - API ${health.color.toUpperCase()} v${health.version}`);
    return true;
  } catch (error) {
    updateConnectionStatus(false, 'Erro na conexão com API');
    return false;
  }
}

// Alerta de mudança de versão
function showVersionAlert(oldVersion, newVersion) {
  elements.versionMessage.textContent =
    `Versão ${oldVersion} → ${newVersion} (Deploy Blue-Green detectado!)`;
  elements.versionAlert.style.display = 'block';

  setTimeout(() => {
    elements.versionAlert.style.display = 'none';
  }, 5000);
}

// Carrega estatísticas
async function loadStats() {
  try {
    const response = await apiCall('/stats');
    const stats = response.data;

    elements.usersOnline.textContent = formatNumber(stats.users_online);
    elements.salesToday.textContent = formatCurrency(stats.sales_today);
    elements.ordersToday.textContent = formatNumber(stats.orders_today);
    elements.conversionRate.textContent = stats.conversion_rate + '%';
    elements.responseTime.textContent = stats.avg_response_time + 'ms';
    elements.uptime.textContent = stats.uptime + '%';
  } catch (error) {
    console.error('Erro ao carregar stats:', error);
  }
}

// Carrega produtos
async function loadProducts() {
  try {
    const response = await apiCall('/products');
    const products = response.data;

    elements.productsGrid.innerHTML = products.map(product => `
            <div class="product-card">
                <div class="product-name">${product.name}</div>
                <div class="product-price">
                    ${formatCurrency(product.price)}
                    ${product.discount > 0 ? `<span class="product-discount">-${product.discount}%</span>` : ''}
                </div>
                <div style="margin-top: 8px; opacity: 0.8; font-size: 14px;">
                    Categoria: ${product.category}
                </div>
            </div>
        `).join('');
  } catch (error) {
    elements.productsGrid.innerHTML = `
            <div class="product-card">
                <div class="product-name">❌ Erro ao carregar produtos</div>
                <div class="product-price">API indisponível</div>
            </div>
        `;
  }
}

// Carrega funcionalidades
async function loadFeatures() {
  try {
    const response = await apiCall('/features');
    const features = response.features;

    elements.featuresList.innerHTML = features.map((feature, index) => {
      const isNew = feature.includes('🆕') || feature.includes('🚀') && currentVersion === '2.0';
      return `
                <div class="feature-item ${isNew ? 'new' : ''}">
                    ${feature}
                </div>
            `;
    }).join('');
  } catch (error) {
    elements.featuresList.innerHTML = `
            <div class="feature-item">
                ❌ Erro ao carregar funcionalidades
            </div>
        `;
  }
}

// Teste de checkout
async function testCheckout() {
  if (checkoutTesting) return;

  checkoutTesting = true;
  elements.checkoutResult.innerHTML = 'Testando checkout...';
  elements.checkoutResult.className = 'checkout-result';

  try {
    const response = await apiCall('/checkout');
    elements.checkoutResult.innerHTML = `
            <div>✅ ${response.message}</div>
            <div style="margin-top: 8px; font-size: 14px;">
                Opções: ${response.options.join(', ')}<br>
                Tempo: ${response.processing_time} | API v${response.version}
            </div>
        `;
    elements.checkoutResult.className = 'checkout-result success';
  } catch (error) {
    elements.checkoutResult.innerHTML = `❌ Falha no checkout: ${error.message}`;
    elements.checkoutResult.className = 'checkout-result error';
  }

  setTimeout(() => {
    checkoutTesting = false;
  }, 2000);
}

// Atualização completa dos dados
async function updateData() {
  const isHealthy = await checkApiHealth();
  if (isHealthy) {
    await Promise.all([
      loadStats(),
      loadProducts(),
      loadFeatures()
    ]);
  }
  updateTimestamp();
}

// Inicialização
async function init() {
  console.log('🚀 Frontend E-commerce iniciando...');

  // Primeira carga
  await updateData();

  // Updates periódicos
  setInterval(updateData, 3000);      // Dados gerais a cada 3s
  setInterval(loadStats, 2000);       // Stats a cada 2s
  setInterval(updateTimestamp, 1000); // Timestamp a cada 1s

  console.log('✅ Frontend carregado e monitorando APIs');
}

// Torna a função global para uso no HTML
window.testCheckout = testCheckout;

// Inicia quando o DOM estiver pronto
if (document.readyState === 'loading') {
  document.addEventListener('DOMContentLoaded', init);
} else {
  init();
}
