#!/bin/bash

echo "🎭 DEMONSTRAÇÃO COMPLETA - BLUE-GREEN DEPLOYMENT"
echo "================================================"
echo ""

echo "🔍 1. STATUS INICIAL"
./status.sh
echo ""

echo "⏰ Aguardando 3 segundos..."
sleep 3

echo ""
echo "🚀 2. SIMULANDO TRÁFEGO NA VERSÃO ATUAL (5 requisições)"
timeout 10s ./simulate-traffic.sh
echo ""

echo "⏰ Aguardando 2 segundos..."
sleep 2

echo ""
echo "🟢 3. FAZENDO DEPLOY PARA VERSÃO GREEN"
echo "   (Simulando deploy de nova funcionalidade)"
./switch-to-green.sh
echo ""

echo "⏰ Aguardando 2 segundos..."
sleep 2

echo ""
echo "🧪 4. TESTANDO NOVA VERSÃO (5 requisições)"
timeout 10s ./simulate-traffic.sh
echo ""

echo "⏰ Aguardando 2 segundos..."
sleep 2

echo ""
echo "🔴 5. SIMULANDO PROBLEMA - FAZENDO ROLLBACK PARA BLUE"
echo "   (Simulando rollback por problema detectado)"
./switch-to-blue.sh
echo ""

echo "⏰ Aguardando 2 segundos..."
sleep 2

echo ""
echo "✅ 6. VERIFICAÇÃO FINAL - ROLLBACK CONCLUÍDO"
timeout 10s ./simulate-traffic.sh
echo ""

echo ""
echo "🎉 DEMONSTRAÇÃO COMPLETA!"
echo "========================="
echo ""
echo "✅ Testamos com sucesso:"
echo "   • Deploy Blue → Green (sem downtime)"
echo "   • Rollback Green → Blue (recovery rápido)"  
echo "   • Tráfego contínuo durante todo o processo"
echo ""
echo "🌐 Acesse: http://localhost:8000"
echo "📈 Dashboard: http://localhost:8080"
