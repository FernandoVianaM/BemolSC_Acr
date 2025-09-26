# Guia de Uso - Create Service Connection ACR

Guia detalhado para uso do script Create_Sc_Acr.ps1 em diferentes ambientes.

## 🎯 Cenários de Uso

### 1. Desenvolvimento/Teste
- Desenvolvedor precisa criar Service Connection para ACR
- Automatizar criação de conexões federadas

### 2. Ambientes Suportados
- **Azure Cloud Shell** (Recomendado)
- **PowerShell local** (Windows/Linux/Mac)
- **WSL2** (Windows Subsystem for Linux)
- **Docker Container**
- **GitHub Codespaces**

## 🚀 Execução Passo a Passo

### Azure Cloud Shell (Recomendado)

#### Passo 1: Acessar Cloud Shell
```
1. Acesse: https://portal.azure.com
2. Clique no ícone ">_" (Cloud Shell) na barra superior
3. Escolha "PowerShell" (não Bash)
4. Aguarde a inicialização
```

#### Passo 2: Upload do Script
```
# Opção 1: Upload via portal
1. Clique no ícone de upload (⬆️) no Cloud Shell
2. Selecione o arquivo Create_Sc_Acr.ps1
3. Aguarde o upload

# Opção 2: Criar diretamente
1. Clique em "New File" no Cloud Shell
2. Cole o conteúdo do script
3. Salve como "Create_Sc_Acr.ps1"
```

#### Passo 3: Executar Script
```bash
# Verificar se o arquivo foi criado:
ls -la Create_Sc_Acr.ps1

# Dar permissão de execução:
chmod +x Create_Sc_Acr.ps1

# Executar:
pwsh ./Create_Sc_Acr.ps1
```

### Terminal Local

#### Passo 1: Preparar Ambiente
```powershell
# Verificar pré-requisitos:
az --version
pwsh --version
Get-Module Az -ListAvailable

# Instalar se necessário:
Install-Module -Name Az -Force -AllowClobber
az extension add --name azure-devops
```

#### Passo 2: Autenticar
```powershell
# Autenticar com Azure:
az login
Connect-AzAccount

# Verificar subscription:
az account show
```

#### Passo 3: Executar Script
```powershell
# Executar script:
.\Create_Sc_Acr.ps1
```

## 📋 Fluxo de Execução Detalhado

### 1. Solicitações Interativas
```
Digite a URL da organização Azure DevOps (ex: https://dev.azure.com/sua-org): https://dev.azure.com/contoso
Digite o nome do projeto: MyProject
Digite o nome da subscription: Production-Subscription
```

### 2. Autenticação Automática
```
# Cloud Shell:
Executando em Azure Cloud Shell - autenticação automática...

# Local:
Executando localmente - fazendo autenticação...
```

### 3. Configuração Azure DevOps
```
Fazendo login no Azure DevOps...
To sign in, use a web browser to open the page https://microsoft.com/devicelogin and enter the code ABC123XYZ to authenticate.

# Ou com PAT:
Usando PAT fornecido para autenticação...
```

### 4. Listagem de ACRs
```
Buscando ACRs na subscription 'Production-Subscription'...

ACRs encontrados:
1) contoso-acr-prod (RG: rg-containers-prod)
2) contoso-acr-dev (RG: rg-containers-dev)
3) contoso-acr-staging (RG: rg-containers-staging)
4) shared-acr-common (RG: rg-shared-services)
```

### 5. Seleção Interativa
```
Selecione o ACR para criar a Service Connection:
Digite o número do ACR: 2
Selecionado: contoso-acr-dev (RG: rg-containers-dev)
```

### 6. Criação da Service Connection
```
Verificando se Service Connection já existe...
Obtendo informações da subscription...
Criando Service Connection federada para 'contoso-acr-dev'...
Habilitando Service Connection para todas as pipelines...

Service Connection 'contoso-acr-dev' criada com sucesso!
   Escopo: /subscriptions/12345678-1234-1234-1234-123456789012/resourceGroups/rg-containers-dev
   Tipo: Workload Identity Federation
   Status: Habilitada para todas as pipelines
```

## 🔧 Configurações Avançadas

### Execução com Parâmetros
```powershell
# Com alguns parâmetros:
.\Create_Sc_Acr.ps1 -organizationUrl "https://dev.azure.com/contoso"

# Com PAT (evita login interativo):
.\Create_Sc_Acr.ps1 -azureDevOpsPat "seu_pat_aqui"

# Com todos os parâmetros:
.\Create_Sc_Acr.ps1 `
    -organizationUrl "https://dev.azure.com/contoso" `
    -projectName "MyProject" `
    -subscriptionName "Production-Subscription" `
    -azureDevOpsPat "seu_pat_aqui"
```

### Execução com Debug
```powershell
# Logs detalhados:
pwsh ./Create_Sc_Acr.ps1 -Verbose

# Debug específico:
$VerbosePreference = "Continue"
pwsh ./Create_Sc_Acr.ps1
```

## 🚨 Troubleshooting

### Problemas Comuns

#### 1. "Read-Host não suportado"
```
# Solução:
- Verificar se está usando `pwsh` (não `powershell`)
- Verificar se está no Cloud Shell (não Runbook)
```

#### 2. "Extensão azure-devops não encontrada"
```
# Solução:
az extension add --name azure-devops
az extension list
```

#### 3. "Erro de autenticação"
```
# Solução:
- Verificar PAT do Azure DevOps
- Verificar permissões na subscription
- Verificar se ACR existe
```

#### 4. "Service Connection já existe"
```
# Comportamento esperado:
- Script para execução
- Service Connection não é recriada
- Verificar no Azure DevOps se foi criada
```

### Logs de Debug
```powershell
# Ver logs detalhados:
pwsh ./Create_Sc_Acr.ps1 -Verbose

# Ver logs do Azure CLI:
az account show
az acr list --subscription "sua-subscription"

# Ver logs do Azure DevOps:
az devops service-endpoint list --organization "sua-org" --project "seu-projeto"
```

## ✅ Verificação de Resultado

### 1. Verificar no Azure DevOps
```
1. Acesse: https://dev.azure.com/sua-org/sua-projeto
2. Project Settings > Service connections
3. Verifique se a Service Connection foi criada
4. Clique na Service Connection para ver detalhes
```

### 2. Verificar Permissões
```
1. Na Service Connection criada
2. Verifique se está habilitada para "All pipelines"
3. Verifique o escopo (Resource Group específico)
4. Verifique o tipo (Workload Identity Federation)
```

### 3. Testar Funcionamento
```
# Testar em pipeline:
- Criar pipeline simples
- Usar a Service Connection
- Verificar se funciona corretamente
```

## 📊 Métricas de Sucesso

### Indicadores de Sucesso:
- ✅ Service Connection criada no Azure DevOps
- ✅ Tipo: Workload Identity Federation
- ✅ Escopo: Resource Group do ACR
- ✅ Habilitada para todas pipelines
- ✅ Mesmo nome do ACR selecionado

### Indicadores de Falha:
- ❌ Erro de autenticação
- ❌ ACR não encontrado
- ❌ Permissões insuficientes
- ❌ Service Connection não criada



**Este guia cobre todos os cenários de uso do script Create_Sc_Acr.ps1** 🚀
