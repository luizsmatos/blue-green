#!/bin/bash

echo "🔵 Iniciando rollback ZERO-DOWNTIME para BLUE (v1.0)..."
echo "📊 Status atual:"
docker ps --format "table {{.Names}}\t{{.Status}}" | grep -E "(api-blue|api-green)"

echo ""
echo "⚡ FASE 1: Verificando saúde da API atual..."
current_api=$(curl -s http://localhost:3000/api/health | grep -o '"color":"[^"]*"' | cut -d'"' -f4)
if [ "$current_api" = "green" ]; then
    echo "✅ API GREEN ativa e saudável"
elif [ "$current_api" = "blue" ]; then
    echo "⚠️  API BLUE já está ativa!"
    exit 0
else
    echo "❌ Nenhuma API respondendo - abortando rollback"
    exit 1
fi

echo ""
echo "⚡ FASE 2: Preparando API BLUE..."
echo "🔄 Garantindo que BLUE está rodando mas inativo..."
docker compose -f docker-compose-blue.yml up -d

echo "⏳ Aguardando BLUE ficar saudável..."
for i in {1..30}; do
    if docker exec api-blue wget -q -O- http://localhost:3001/api/health 2>/dev/null | grep -q "healthy"; then
        echo "✅ BLUE está saudável!"
        break
    fi
    if [ $i -eq 30 ]; then
        echo "❌ BLUE não respondeu a tempo - abortando"
        exit 1
    fi
    sleep 1
    echo -n "."
done

echo ""
echo "⚡ FASE 3: TRANSIÇÃO ZERO-DOWNTIME - Ativando BLUE primeiro!"
echo "🔄 Garantindo que BLUE está ativo no Traefik ANTES de parar GREEN..."

# PRIMEIRO: Ativa BLUE (garantindo que está enable=true)
docker compose -f docker-compose-blue.yml down
sed -i 's/traefik.enable=false/traefik.enable=true/' docker-compose-blue.yml
docker compose -f docker-compose-blue.yml up -d

echo "⏳ Aguardando BLUE ficar ativo no load balancer (5s)..."
sleep 5

echo "✅ BLUE ativo! Agora parando GREEN com segurança..."
echo "🔄 Parando GREEN (BLUE já está recebendo tráfego)..."
docker compose -f docker-compose-green.yml stop

# Desativa GREEN no arquivo para próximas execuções
sed -i 's/traefik.enable=true/traefik.enable=false/' docker-compose-green.yml

echo "⏳ Aguardando propagação final do Traefik (3s)..."
sleep 3

echo ""
echo "⚡ FASE 4: Validando rollback..."
for i in {1..10}; do
    response=$(curl -s http://localhost:3000/api/health)
    if echo "$response" | grep -q '"color":"blue"'; then
        echo "✅ ROLLBACK CONFIRMADO - BLUE ATIVO!"
        break
    fi
    if [ $i -eq 10 ]; then
        echo "⚠️  Ainda não mudou - pode precisar de mais tempo"
    fi
    sleep 1
done

echo ""
echo "🎉 ROLLBACK BLUE CONCLUÍDO!"
echo "📊 API ativa:"
curl -s http://localhost:3000/api/health | jq '.' 2>/dev/null || curl -s http://localhost:3000/api/health
echo ""
echo "🌐 Acesse: http://localhost:8000 (Frontend sempre ativo)"
echo "🔌 API: http://localhost:3000/api"
