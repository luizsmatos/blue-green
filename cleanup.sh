#!/bin/bash

echo "🧹 Limpando ambiente Blue-Green..."

echo "🔄 Parando todos os serviços..."
docker compose -f docker-compose-blue.yml down 2>/dev/null
docker compose -f docker-compose-green.yml down 2>/dev/null  
docker compose -f docker-compose-infra.yml down 2>/dev/null

# Para backward compatibility
docker compose down 2>/dev/null

echo "🗑️  Removendo containers órfãos..."
docker container rm -f traefik ecommerce-frontend api-blue api-green 2>/dev/null

echo "📡 Removendo rede..."
docker network rm blue-green-net 2>/dev/null || echo "   ℹ️  Rede não existia"

echo "🧽 Limpando containers parados e imagens não utilizadas..."
docker container prune -f 2>/dev/null
docker image prune -f 2>/dev/null

echo ""
echo "✅ Ambiente limpo!"
echo "💡 Para reiniciar: ./start-environment.sh"
