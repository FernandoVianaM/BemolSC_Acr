# Create Service Connection - ACR

Script para criar Service Connections federadas do Azure Container Registry (ACR) no Azure DevOps de forma interativa e automatizada.

## 🚀 Uso Rápido

### Azure Cloud Shell (Recomendado):
```bash
# 1. Acesse: https://portal.azure.com
# 2. Abra Cloud Shell (ícone >_)
# 3. Escolha PowerShell
# 4. Upload do script Create_Sc_Acr.ps1
# 5. Execute:
pwsh ./Create_Sc_Acr.ps1
```

### Terminal Local:
```bash
# 1. Clone o repositório
git clone https://dev.azure.com/sua-org/sua-projeto/_git/seu-repositorio
cd seu-repositorio/Create_ServiceConnection-ACR

# 2. Execute:
pwsh ./Create_Sc_Acr.ps1
```

## 📋 Pré-requisitos

### Para Azure Cloud Shell:
- ✅ Acesso ao portal Azure (portal.azure.com)
- ✅ Permissões na subscription do Azure
- ✅ Permissões no projeto Azure DevOps

### Para Execução Local:
- ✅ Azure CLI instalado (`az --version`)
- ✅ PowerShell 7.x (`pwsh --version`)
- ✅ Módulo Az PowerShell (`Install-Module Az`)
- ✅ Extensão azure-devops (`az extension add --name azure-devops`)

### Permissões Necessárias:
- **Azure:** Reader na subscription (para listar ACRs)
- **Azure DevOps:** Administrar service connections no projeto
- **ACR:** Reader no Resource Group do ACR selecionado

## 🎯 Funcionalidades

- ✅ **Interatividade completa** - Solicita URL, projeto e subscription
- ✅ **Listagem de ACRs** - Mostra todos os ACRs da assinatura
- ✅ **Seleção interativa** - Desenvolvedor escolhe o ACR por número
- ✅ **Service Connection federada** - Cria com Workload Identity Federation
- ✅ **Mesmo nome do ACR** - Service Connection recebe o nome do ACR selecionado
- ✅ **Permissão em todas pipelines** - Habilita automaticamente para todas as pipelines
- ✅ **Detecção de ambiente** - Adapta-se automaticamente ao Cloud Shell ou local
- ✅ **Verificação de duplicatas** - Evita criar Service Connections duplicadas

## 🎮 Fluxo de Execução

### Passo 1: Solicitações Interativas
```
Digite a URL da organização Azure DevOps (ex: https://dev.azure.com/sua-org): https://dev.azure.com/contoso
Digite o nome do projeto: MyProject
Digite o nome da subscription: Production-Subscription
```

### Passo 2: Autenticação
```
Executando em Azure Cloud Shell - autenticação automática...
Fazendo login no Azure DevOps...
To sign in, use a web browser to open the page https://microsoft.com/devicelogin and enter the code ABC123XYZ to authenticate.
```

### Passo 3: Listagem de ACRs
```
Buscando ACRs na subscription 'Production-Subscription'...

ACRs encontrados:
1) contoso-acr-prod (RG: rg-containers-prod)
2) contoso-acr-dev (RG: rg-containers-dev)
3) contoso-acr-staging (RG: rg-containers-staging)
4) shared-acr-common (RG: rg-shared-services)
```

### Passo 4: Seleção Interativa
```
Selecione o ACR para criar a Service Connection:
Digite o número do ACR: 2
Selecionado: contoso-acr-dev (RG: rg-containers-dev)
```

### Passo 5: Criação da Service Connection
```
Verificando se Service Connection já existe...
Criando Service Connection federada para 'contoso-acr-dev'...
Habilitando Service Connection para todas as pipelines...

Service Connection 'contoso-acr-dev' criada com sucesso!
   Escopo: /subscriptions/12345678-1234-1234-1234-123456789012/resourceGroups/rg-containers-dev
   Tipo: Workload Identity Federation
   Status: Habilitada para todas as pipelines
```

## 🔧 Parâmetros do Script

| Parâmetro | Tipo | Obrigatório | Descrição | Exemplo |
|-----------|------|-------------|-----------|---------|
| `organizationUrl` | string | Não | URL da organização Azure DevOps | `https://dev.azure.com/contoso` |
| `projectName` | string | Não | Nome do projeto Azure DevOps | `MyProject` |
| `subscriptionName` | string | Não | Nome da subscription Azure | `Production-Subscription` |
| `azureDevOpsPat` | string | Não | PAT do Azure DevOps (opcional) | `seu_pat_aqui` |

## 📖 Exemplos de Uso

### Execução Totalmente Interativa:
```powershell
.\Create_Sc_Acr.ps1
```

### Execução com Alguns Parâmetros:
```powershell
.\Create_Sc_Acr.ps1 -organizationUrl "https://dev.azure.com/contoso"
```

### Execução com PAT (Evita Login Interativo):
```powershell
.\Create_Sc_Acr.ps1 -azureDevOpsPat "seu_pat_aqui"
```

### Execução com Todos os Parâmetros:
```powershell
.\Create_Sc_Acr.ps1 `
    -organizationUrl "https://dev.azure.com/contoso" `
    -projectName "MyProject" `
    -subscriptionName "Production-Subscription" `
    -azureDevOpsPat "seu_pat_aqui"
```

## 🚨 Tratamento de Erros

### Erros Comuns:

1. **"Nenhum ACR encontrado"**
   - Verificar se a subscription está correta
   - Verificar permissões na subscription

2. **"Seleção inválida"**
   - Digitar um número válido da lista
   - Verificar se o número está dentro do range

3. **"Service Connection já existe"**
   - Script para execução
   - Service Connection não é recriada

4. **Erro de autenticação**
   - Verificar credenciais Azure
   - Verificar PAT do Azure DevOps
   - Verificar permissões

## 🔧 Configuração Avançada

### Workload Identity Federation:
O script cria Service Connections com **Workload Identity Federation**, que é mais seguro que Service Principal com secrets.

### Escopo da Service Connection:
- **Limitado ao Resource Group** do ACR selecionado
- **Princípio do menor privilégio**
- **Segurança aprimorada**

### Habilitação para Pipelines:
- **Todas as pipelines** podem usar a Service Connection
- **Não requer aprovação** manual
- **Configuração automática** de permissões

## 📞 Suporte

### Problemas Comuns:

1. **Script não executa em Cloud Shell:**
   - Verificar se está usando `pwsh` (PowerShell 7)
   - Verificar se o arquivo foi salvo corretamente

2. **Erro de permissões:**
   - Verificar permissões na subscription
   - Verificar permissões no Azure DevOps

3. **Extensão azure-devops não encontrada:**
   - Executar: `az extension add --name azure-devops`
   - Verificar se Azure CLI está atualizado

### Logs e Debug:
- Use `-Verbose` para logs detalhados
- Verifique os logs do Azure CLI
- Verifique os logs do Azure DevOps

## 📝 Changelog

### v1.0.0 - Create Service Connection ACR
- ✅ Detecção automática de ambiente (Cloud Shell vs Local)
- ✅ Autenticação otimizada para Cloud Shell
- ✅ Interatividade completa mantida
- ✅ Service Connection federada com Workload Identity Federation
- ✅ Habilitação automática para todas pipelines
- ✅ Tratamento de erros robusto


**Desenvolvido para facilitar a criação de Service Connections federadas do ACR no Azure DevOps** 🚀
