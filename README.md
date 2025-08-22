# Blue-Green Deployment Demo - Frontend + Backend APIs

Este projeto demonstra uma implementação **mais realística** de Blue-Green Deployment com:
- **1 Frontend único** (sempre ativo)
- **2 APIs Backend** (Blue/Green deployment nas APIs)
- **Docker Compose + Traefik** como load balancer

## 🎯 Cenário Realístico

**Frontend único**: Interface React/Vue simulada que **nunca sai do ar**
**API Blue (v1.0)**: Backend com funcionalidades básicas
**API Green (v2.0)**: Nova versão da API com melhorias e novas features

### 🔄 Como funciona
1. **Frontend sempre ativo** em http://localhost:8000
2. **APIs fazem Blue-Green** deployment independentemente
3. **Usuários nunca perdem acesso** ao site
4. **Zero downtime** - apenas a API muda, frontend continua rodando

## 🚀 Como usar

### 1. Construir e iniciar
```bash
docker compose build
docker compose up -d
```

### 2. Verificar status
```bash
./status.sh
```

### 3. Simular tráfego nas APIs
```bash
./simulate-traffic.sh
```
*Monitora requisições do frontend para as APIs*

### 4. Deploy da nova API (GREEN)
```bash
./switch-to-green.sh
```
*Frontend continua rodando! Apenas a API muda*

### 5. Rollback se necessário
```bash
./switch-to-blue.sh
```

## 🌐 Endpoints

- **Frontend**: http://localhost:8000 ✨ **SEMPRE ATIVO**
- **API Backend**: http://localhost:3000/api
- **Dashboard Traefik**: http://localhost:8080

## 🧪 Cenário de Teste Completo

1. **Navegue para o frontend** em http://localhost:8000
2. **Inicie o simulador** em outro terminal: `./simulate-traffic.sh`
3. **Observe** as chamadas API sendo feitas (API BLUE v1.0)
4. **Em outro terminal**, execute: `./switch-to-green.sh`
5. **Veja no simulador** a mudança para API GREEN v2.0
6. **Frontend nunca saiu do ar!** Você pode continuar navegando
7. **Teste rollback**: `./switch-to-blue.sh`

## 📁 Arquivos

### Frontend
- `frontend.html` - Interface única sempre ativa
- `frontend.js` - JavaScript que consome APIs
- `frontend.css` - Styles modernos

### Backend APIs
- `api-server.js` - Servidor Node.js com versões diferentes
- `Dockerfile.api` - Container da API
- `package.json` - Dependências do Node.js

### Scripts de Deploy
- `simulate-traffic.sh` - Monitora APIs em tempo real
- `switch-to-green.sh` - Deploy GREEN (mantém frontend)
- `switch-to-blue.sh` - Rollback BLUE (mantém frontend)
- `status.sh` - Status completo do ambiente

### Configuração
- `docker-compose.yml` - Orquestração dos containers

## 🏗️ Arquitetura Realística

```
Usuários → Frontend (sempre ativo) → Load Balancer → API Blue (v1.0) ✅
                                                   → API Green (v2.0) ⭕
```

**Durante o deploy:**
```
Usuários → Frontend (sempre ativo) → Load Balancer → API Blue (v1.0) ⭕
                                                   → API Green (v2.0) ✅
```

## 🔄 Fluxo Blue-Green nas APIs

1. **Estado inicial**: Frontend + API Blue ativa
2. **Deploy**: API Green fica disponível (standby)
3. **Switch**: Load balancer redireciona tráfego para API Green
4. **Validação**: Se tudo OK, API Blue fica em standby
5. **Rollback**: Se problema, volta para API Blue instantaneamente

## 💡 Vantagens desta abordagem

- ✅ **Frontend sempre disponível**: Usuários nunca perdem acesso
- ✅ **Zero downtime**: Apenas APIs fazem switch
- ✅ **Rollback instantâneo**: Problemas? Volta em segundos
- ✅ **Cenário real**: Simula arquitetura frontend/backend moderna
- ✅ **Monitoramento**: Vê exatamente qual versão da API está ativa
- ✅ **Progressive Enhancement**: APIs evoluem, frontend se adapta

## � Demo Interativa

Execute `./demo-complete.sh` para uma demonstração automatizada completa!

---

**Este é o cenário mais realístico possível**: frontend sempre no ar, APIs fazendo deploy independente - exatamente como funciona na vida real! 🚀
# blue-green
