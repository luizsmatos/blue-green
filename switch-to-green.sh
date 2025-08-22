#!/bin/bash

echo "🟢 Iniciando deployment ZERO-DOWNTIME para GREEN (v2.0)..."
echo "📊 Status atual:"
docker ps --format "table {{.Names}}\t{{.Status}}" | grep -E "(api-blue|api-green)"

echo ""
echo "⚡ FASE 1: Verificando saúde da API atual..."
current_api=$(curl -s http://localhost:3000/api/health | grep -o '"color":"[^"]*"' | cut -d'"' -f4)
if [ "$current_api" = "blue" ]; then
    echo "✅ API BLUE ativa e saudável"
elif [ "$current_api" = "green" ]; then
    echo "⚠️  API GREEN já está ativa!"
    exit 0
else
    echo "❌ Nenhuma API respondendo - abortando deployment"
    exit 1
fi

echo ""
echo "⚡ FASE 2: Preparando API GREEN..."
echo "🔄 Garantindo que GREEN está rodando mas inativo..."
docker compose -f docker-compose-green.yml up -d

echo "⏳ Aguardando GREEN ficar saudável..."
for i in {1..30}; do
    if docker exec api-green wget -q -O- http://localhost:3001/api/health 2>/dev/null | grep -q "healthy"; then
        echo "✅ GREEN está saudável!"
        break
    fi
    if [ $i -eq 30 ]; then
        echo "❌ GREEN não respondeu a tempo - abortando"
        exit 1
    fi
    sleep 1
    echo -n "."
done

echo ""
echo "⚡ FASE 3: TRANSIÇÃO ZERO-DOWNTIME - Ativando GREEN primeiro!"
echo "🔄 Ativando GREEN no Traefik ANTES de parar BLUE..."

# PRIMEIRO: Ativa GREEN (garantindo enable=true)
docker compose -f docker-compose-green.yml down
sed -i 's/traefik.enable=false/traefik.enable=true/' docker-compose-green.yml
docker compose -f docker-compose-green.yml up -d

echo "⏳ Aguardando GREEN ficar ativo no load balancer (5s)..."
sleep 5

echo "✅ GREEN ativo! Agora parando BLUE com segurança..."
echo "🔄 Parando BLUE (GREEN já está recebendo tráfego)..."
docker compose -f docker-compose-blue.yml stop

# Desativa BLUE no arquivo para próximas execuções  
sed -i 's/traefik.enable=true/traefik.enable=false/' docker-compose-blue.yml

echo "⏳ Aguardando propagação final do Traefik (3s)..."
sleep 3
sleep 3

echo ""
echo "⚡ FASE 4: Validando deployment..."
for i in {1..10}; do
    response=$(curl -s http://localhost:3000/api/health)
    if echo "$response" | grep -q '"color":"green"'; then
        echo "✅ DEPLOYMENT CONFIRMADO - GREEN ATIVO!"
        break
    fi
    if [ $i -eq 10 ]; then
        echo "⚠️  Ainda não mudou - pode precisar de mais tempo"
    fi
    sleep 1
done

echo ""
echo "🎉 DEPLOYMENT GREEN CONCLUÍDO!"
echo "📊 Nova API ativa:"
curl -s http://localhost:3000/api/health | jq '.' 2>/dev/null || curl -s http://localhost:3000/api/health
echo ""
echo "🌐 Acesse: http://localhost:8000 (Frontend sempre ativo)"
echo "🔌 API: http://localhost:3000/api"
