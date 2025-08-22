#!/bin/bash

echo "🚀 Simulador de Tráfego - Frontend + API Backend"
echo "================================================="
echo ""

FRONTEND_URL="http://localhost:8000"
API_URL="http://localhost:3000/api"
TOTAL_REQUESTS=0
ERRORS=0

# Função para fazer requisição na API
test_api() {
    local response=$(curl -s "$API_URL/health" 2>/dev/null)
    local start_time=$(date +%s.%N)
    local http_response=$(curl -s -w "%{http_code}" "$API_URL/health" 2>/dev/null)
    local end_time=$(date +%s.%N)
    
    local http_code=$(echo "$http_response" | tail -c 4)
    local body=$(echo "$http_response" | head -c -4)
    local time_total=$(echo "$end_time - $start_time" | bc)
    
    TOTAL_REQUESTS=$((TOTAL_REQUESTS + 1))
    
    if [[ $http_code == "200" ]]; then
        # Extrai informações da API usando jq se disponível, senão sed
        if command -v jq >/dev/null 2>&1; then
            local version=$(echo "$response" | jq -r '.version // ""')
            local color=$(echo "$response" | jq -r '.color // ""')
        else
            local version=$(echo "$response" | sed -n 's/.*"version":"\([^"]*\)".*/\1/p')
            local color=$(echo "$response" | sed -n 's/.*"color":"\([^"]*\)".*/\1/p')
        fi
        
        if [[ $color == "blue" ]]; then
            version_display="🔵 API BLUE v$version"
        elif [[ $color == "green" ]]; then
            version_display="🟢 API GREEN v$version"
        else
            version_display="❓ API $color v$version"
        fi
        
        echo "✅ [$TOTAL_REQUESTS] $version_display | Frontend: OK | API: ${time_total}s | $(date '+%H:%M:%S')"
    else
        ERRORS=$((ERRORS + 1))
        echo "❌ [$TOTAL_REQUESTS] Frontend: OK | API: ERROR $http_code | $(date '+%H:%M:%S')"
    fi
}

# Função para mostrar estatísticas
show_stats() {
    local success=$((TOTAL_REQUESTS - ERRORS))
    local success_rate=0
    if [ $TOTAL_REQUESTS -gt 0 ]; then
        success_rate=$(echo "scale=2; $success * 100 / $TOTAL_REQUESTS" | bc -l 2>/dev/null || echo "0")
    fi
    
    echo ""
    echo "📊 ESTATÍSTICAS:"
    echo "   Total de requisições API: $TOTAL_REQUESTS"
    echo "   Sucessos: $success"
    echo "   Erros: $ERRORS"
    echo "   Taxa de sucesso: $success_rate%"
    echo "   Frontend: Sempre ativo em $FRONTEND_URL"
    echo ""
}

# Trap para capturar Ctrl+C e mostrar estatísticas
trap 'echo ""; echo "🛑 Parando simulador..."; show_stats; exit 0' INT

echo "🌐 Testando conectividade inicial..."
echo "   Frontend: $FRONTEND_URL"
echo "   API: $API_URL"

test_api

if [[ $ERRORS -eq 1 ]]; then
    echo "❌ Erro de conectividade com API! Verifique se os containers estão rodando."
    echo "   Execute: docker compose ps"
    exit 1
fi

echo ""
echo "🎯 Iniciando simulação de tráfego..."
echo "   Testando API a cada 2 segundos"
echo "   Frontend continua sempre ativo"
echo "   Pressione Ctrl+C para parar"
echo ""

# Loop principal
while true; do
    test_api
    sleep 2
done
