#!/bin/bash

echo "🔍 Status do Ambiente Blue-Green (Arquitetura Separada)"
echo "======================================================"
echo ""

echo "🏗️  ARQUITETURA:"
echo "   📡 Traefik (Load Balancer) + 🌐 Frontend (sempre ativo)"
echo "   🔵 API Blue v1.0 (Independente)"
echo "   🟢 API Green v2.0 (Independente)"
echo "   🔗 Rede: blue-green-net (compartilhada)"
echo ""

echo "📊 STATUS DOS CONTAINERS:"
docker ps -a --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}" | grep -E "(api-blue|api-green|traefik|frontend)" || echo "Nenhum container Blue-Green encontrado"
echo ""

echo "🌐 CONFIGURAÇÃO DO TRAEFIK:"
echo "Verificando qual API está ativa E rodando..."

# Verifica se API BLUE está rodando E ativa no Traefik
blue_running=$(docker ps --filter "name=api-blue" --filter "status=running" --format "{{.Names}}" | wc -l)
if [ "$blue_running" -gt 0 ]; then
    if docker inspect api-blue 2>/dev/null | grep -q '"traefik.enable": "true"'; then
        echo "✅ API BLUE está RODANDO e ATIVA (recebendo tráfego)"
    else
        echo "🟡 API BLUE está RODANDO mas INATIVA (não recebe tráfego)"
    fi
else
    echo "⭕ API BLUE está PARADA"
fi

# Verifica se API GREEN está rodando E ativa no Traefik
green_running=$(docker ps --filter "name=api-green" --filter "status=running" --format "{{.Names}}" | wc -l)
if [ "$green_running" -gt 0 ]; then
    if docker inspect api-green 2>/dev/null | grep -q '"traefik.enable": "true"'; then
        echo "✅ API GREEN está RODANDO e ATIVA (recebendo tráfego)"
    else
        echo "🟡 API GREEN está RODANDO mas INATIVA (não recebe tráfego)"
    fi
else
    echo "⭕ API GREEN está PARADA"
fi

echo ""
echo "🔗 ENDPOINTS:"
echo "   Frontend: http://localhost:8000 (sempre ativo)"
echo "   API: http://localhost:3000/api"
echo "   Dashboard Traefik: http://localhost:8080"
echo ""

echo "🧪 TESTE DE CONECTIVIDADE:"
# Testa Frontend
frontend_response=$(curl -s -w "%{http_code}" http://localhost:8000 2>/dev/null)
frontend_code=$(echo "$frontend_response" | tail -c 4)

if [[ $frontend_code == "200" ]]; then
    echo "✅ Frontend respondendo normalmente"
else
    echo "❌ Frontend não está respondendo (HTTP $frontend_code)"
fi

# Testa API
api_response=$(curl -s http://localhost:3000/api/health 2>/dev/null)
if echo "$api_response" | grep -q '"status":"healthy"'; then
    version=$(echo "$api_response" | grep -o '"version":"[^"]*' | cut -d'"' -f4)
    color=$(echo "$api_response" | grep -o '"color":"[^"]*' | cut -d'"' -f4)
    echo "✅ API respondendo - ${color^^} v${version} ativa"
else
    echo "❌ API não está respondendo"
fi

echo ""
echo "📋 COMANDOS DISPONÍVEIS:"
echo "   ./start-environment.sh   - Inicia ambiente completo (Traefik + Frontend + APIs)"
echo "   ./switch-to-green.sh     - Deploy ZERO-DOWNTIME para GREEN v2.0"
echo "   ./switch-to-blue.sh      - Rollback ZERO-DOWNTIME para BLUE v1.0"
echo "   ./simulate-traffic.sh    - Simula requisições contínuas na API"
echo "   ./cleanup.sh             - Limpa todo o ambiente"
echo "   ./status.sh              - Mostra este status detalhado"
echo ""
echo "📁 ARQUIVOS DE CONFIGURAÇÃO:"
echo "   docker-compose-infra.yml - Traefik + Frontend (sempre ativo)"
echo "   docker-compose-blue.yml  - API Blue v1.0"
echo "   docker-compose-green.yml - API Green v2.0"
