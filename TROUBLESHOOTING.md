# Troubleshooting - Create Service Connection ACR

Guia de resolução de problemas comuns para o script Create_Sc_Acr.ps1.

## 🚨 Problemas Comuns

### 1. Erro de Autenticação

#### Problema: "Connect-AzAccount falha"
```
Erro: Connect-AzAccount : The term 'Connect-AzAccount' is not recognized
```

**Solução:**
```powershell
# Instalar módulo Az:
Install-Module -Name Az -Force -AllowClobber

# Verificar instalação:
Get-Module Az -ListAvailable
```

#### Problema: "az login falha"
```
Erro: az: command not found
```

**Solução:**
```bash
# Instalar Azure CLI:
# Windows:
Invoke-WebRequest -Uri https://aka.ms/installazurecliwindows -OutFile .\AzureCLI.msi
Start-Process msiexec.exe -Wait -ArgumentList '/I AzureCLI.msi /quiet'

# Linux:
curl -sL https://aka.ms/InstallAzureCLIDeb | sudo bash

# Mac:
brew install azure-cli
```

#### Problema: "PAT inválido"
```
Erro: Authentication failed
```

**Solução:**
```powershell
# Verificar PAT:
1. Acesse: https://dev.azure.com/sua-org
2. User Settings > Personal Access Tokens
3. Verificar se PAT não expirou
4. Verificar permissões: Service Connections (Read & Write)
5. Gerar novo PAT se necessário
```

### 2. Erro de Permissões

#### Problema: "Nenhum ACR encontrado"
```
Erro: Nenhum ACR encontrado.
```

**Solução:**
```powershell
# Verificar subscription:
az account show

# Verificar ACRs:
az acr list --subscription "sua-subscription"

# Verificar permissões:
az role assignment list --assignee "seu-email" --scope "/subscriptions/sua-subscription"
```

#### Problema: "ACR não encontrado"
```
Erro: ACR 'nome-acr' não encontrado
```

**Solução:**
```powershell
# Listar ACRs disponíveis:
az acr list --subscription "sua-subscription" -o table

# Verificar nome exato:
az acr show --name "nome-acr" --resource-group "rg-acr"
```

#### Problema: "Permissões insuficientes"
```
Erro: Insufficient permissions
```

**Solução:**
```powershell
# Verificar permissões Azure:
az role assignment list --assignee "seu-email" --scope "/subscriptions/sua-subscription"

# Verificar permissões Azure DevOps:
1. Acesse: https://dev.azure.com/sua-org/sua-projeto
2. Project Settings > Security
3. Verificar se tem permissão para Service Connections
```

### 3. Erro de Extensão

#### Problema: "Extensão azure-devops não encontrada"
```
Erro: az extension add --name azure-devops
```

**Solução:**
```bash
# Instalar extensão:
az extension add --name azure-devops

# Verificar instalação:
az extension list

# Atualizar se necessário:
az extension update --name azure-devops
```

#### Problema: "Extensão desatualizada"
```
Erro: Extension version mismatch
```

**Solução:**
```bash
# Atualizar extensão:
az extension update --name azure-devops

# Ou reinstalar:
az extension remove --name azure-devops
az extension add --name azure-devops
```

### 4. Erro de Service Connection

#### Problema: "Service Connection já existe"
```
Aviso: Service Connection 'nome-acr' já existe.
```

**Solução:**
```powershell
# Verificar Service Connections existentes:
az devops service-endpoint list --organization "sua-org" --project "seu-projeto"

# Se necessário, deletar existente:
az devops service-endpoint delete --id "id-da-sc" --organization "sua-org" --project "seu-projeto"
```

#### Problema: "Falha ao criar Service Connection"
```
Erro: Failed to create service endpoint
```

**Solução:**
```powershell
# Verificar permissões:
1. Acesse: https://dev.azure.com/sua-org/sua-projeto
2. Project Settings > Service connections
3. Verificar se tem permissão para criar

# Verificar configuração:
az devops configure --list
```

### 5. Erro de Ambiente

#### Problema: "Read-Host não suportado"
```
Erro: Read-Host não é suportado em Runbook
```

**Solução:**
```powershell
# Verificar ambiente:
$env:AUTOMATION_JOB_ID

# Se em Runbook, usar script não-interativo
# Se local, verificar se está usando pwsh
pwsh --version
```

#### Problema: "PowerShell versão antiga"
```
Erro: PowerShell 5.1 não suportado
```

**Solução:**
```powershell
# Verificar versão:
$PSVersionTable.PSVersion

# Instalar PowerShell 7:
# Windows:
winget install Microsoft.PowerShell

# Linux:
sudo apt-get install -y wget apt-transport-https software-properties-common
wget -q https://packages.microsoft.com/config/ubuntu/20.04/packages-microsoft-prod.deb
sudo dpkg -i packages-microsoft-prod.deb
sudo apt-get update
sudo apt-get install -y powershell
```

## 🔧 Comandos de Debug

### Verificar Ambiente
```powershell
# Verificar PowerShell:
$PSVersionTable.PSVersion

# Verificar Azure CLI:
az --version

# Verificar módulos:
Get-Module Az -ListAvailable

# Verificar extensões:
az extension list
```

### Verificar Autenticação
```powershell
# Verificar Azure:
az account show

# Verificar Azure DevOps:
az devops configure --list

# Verificar PAT:
echo $env:AZURE_DEVOPS_EXT_PAT
```

### Verificar Recursos
```powershell
# Verificar ACRs:
az acr list --subscription "sua-subscription" -o table

# Verificar Service Connections:
az devops service-endpoint list --organization "sua-org" --project "seu-projeto"
```

## 📊 Logs de Debug

### Habilitar Logs Detalhados
```powershell
# Executar com verbose:
pwsh ./Create_Sc_Acr.ps1 -Verbose

# Habilitar debug:
$VerbosePreference = "Continue"
pwsh ./Create_Sc_Acr.ps1
```

### Verificar Logs do Azure CLI
```bash
# Logs detalhados:
az --debug acr list --subscription "sua-subscription"

# Logs do Azure DevOps:
az --debug devops service-endpoint list --organization "sua-org" --project "seu-projeto"
```

### Verificar Logs do PowerShell
```powershell
# Habilitar logs:
$VerbosePreference = "Continue"
$DebugPreference = "Continue"

# Executar script:
pwsh ./Create_Sc_Acr.ps1
```

## 🚨 Problemas Específicos por Ambiente

### Azure Cloud Shell

#### Problema: "Upload falha"
```
Erro: Upload failed
```

**Solução:**
```bash
# Verificar tamanho do arquivo:
ls -la Create_Sc_Acr.ps1

# Se muito grande, dividir em partes
# Ou usar git clone
```

#### Problema: "Sessão expira"
```
Erro: Session expired
```

**Solução:**
```bash
# Reabrir Cloud Shell
# Ou executar script mais rapidamente
```

### Terminal Local

#### Problema: "Permissões de execução"
```
Erro: Execution policy restricted
```

**Solução:**
```powershell
# Verificar política:
Get-ExecutionPolicy

# Alterar política:
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser

# Ou executar com bypass:
pwsh -ExecutionPolicy Bypass ./Create_Sc_Acr.ps1
```

#### Problema: "Módulo não encontrado"
```
Erro: Module Az not found
```

**Solução:**
```powershell
# Instalar módulo:
Install-Module -Name Az -Force -AllowClobber

# Verificar instalação:
Get-Module Az -ListAvailable

# Importar módulo:
Import-Module Az
```

## ✅ Verificação de Solução

### Checklist de Verificação
- [ ] Azure CLI instalado e funcionando
- [ ] PowerShell 7.x instalado
- [ ] Módulo Az instalado
- [ ] Extensão azure-devops instalada
- [ ] Autenticação Azure funcionando
- [ ] Autenticação Azure DevOps funcionando
- [ ] Permissões na subscription
- [ ] Permissões no Azure DevOps
- [ ] ACRs visíveis na subscription
- [ ] Service Connection criada com sucesso

### Teste de Funcionamento
```powershell
# Teste simples:
az account show
az acr list --subscription "sua-subscription" -o table
az devops service-endpoint list --organization "sua-org" --project "seu-projeto"
```

## 📞 Suporte Adicional

### Recursos Úteis
- [Documentação Azure CLI](https://docs.microsoft.com/en-us/cli/azure/)
- [Documentação Azure DevOps CLI](https://docs.microsoft.com/en-us/azure/devops/cli/)
- [Documentação PowerShell Az](https://docs.microsoft.com/en-us/powershell/azure/)
- [Documentação Azure Cloud Shell](https://docs.microsoft.com/en-us/azure/cloud-shell/)

### Contato
- **Issues:** Criar issue no repositório
- **Documentação:** Verificar README.md
- **Exemplos:** Verificar USAGE.md

---

**Este guia cobre os problemas mais comuns e suas soluções** 🔧
