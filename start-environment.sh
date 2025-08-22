#!/bin/bash

echo "🚀 Inicializando ambiente Blue-Green com infraestrutura separada..."

# Cria rede externa se não existir
echo "📡 Criando rede compartilhada..."
docker network create blue-green-net 2>/dev/null || echo "   ℹ️  Rede já existe"

echo ""
echo "🏗️  Iniciando infraestrutura (Traefik + Frontend)..."
docker compose up -d

echo ""
echo "🔵 Iniciando ambiente BLUE (v1.0) - ATIVO por padrão..."
docker compose -f docker-compose-blue.yml up -d

echo ""
echo "🟢 Preparando ambiente GREEN (v2.0) - EM STANDBY..."
docker compose -f docker-compose-green.yml up -d

echo ""
echo "⏳ Aguardando serviços ficarem prontos..."
sleep 5

echo ""
echo "🎉 Ambiente Blue-Green inicializado com sucesso!"
echo ""
echo "📊 Status dos serviços:"
echo "🌐 Frontend: http://localhost:8000"
echo "🔌 API: http://localhost:3000/api"
echo "📈 Traefik Dashboard: http://localhost:8080"
echo ""
echo "📋 Containers rodando:"
docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}" | grep -E "(traefik|frontend|api-)"

echo ""
echo "✅ API ativa atual:"
curl -s http://localhost:3000/api/health | jq '.' 2>/dev/null || curl -s http://localhost:3000/api/health
