param(
    [Parameter(Mandatory=$false)]
    [string]$organizationUrl,
    [Parameter(Mandatory=$false)]
    [string]$projectName,
    [Parameter(Mandatory=$false)]
    [string]$subscriptionName,
    [Parameter(Mandatory=$false)]
    [string]$azureDevOpsPat
)

# Detecta se está rodando em Cloud Shell
$isCloudShell = $env:AZUREPS_HOST_ENVIRONMENT -eq "cloud-shell/1.0"

try {
    # Solicita informações interativamente se não fornecidas
    if ([string]::IsNullOrEmpty($organizationUrl)) {
        $organizationUrl = Read-Host "Digite a URL da organização Azure DevOps (ex: https://dev.azure.com/sua-org)"
    }
    
    if ([string]::IsNullOrEmpty($projectName)) {
        $projectName = Read-Host "Digite o nome do projeto"
    }
    
    if ([string]::IsNullOrEmpty($subscriptionName)) {
        $subscriptionName = Read-Host "Digite o nome da subscription"
    }

    # Autenticação otimizada para Cloud Shell
    if ($isCloudShell) {
        Write-Host "Executando em Azure Cloud Shell - autenticação automática..." -ForegroundColor Green
        # Em Cloud Shell, já está autenticado
        Set-AzContext -Subscription $subscriptionName
    } else {
        Write-Host "Executando localmente - fazendo autenticação..." -ForegroundColor Yellow
        Connect-AzAccount
        Set-AzContext -Subscription $subscriptionName
    }

    # Configura Azure DevOps CLI
    if ([string]::IsNullOrEmpty($azureDevOpsPat)) {
        Write-Host "Fazendo login no Azure DevOps..." -ForegroundColor Cyan
        az devops login --organization $organizationUrl
    } else {
        Write-Host "Usando PAT fornecido para autenticação..." -ForegroundColor Cyan
        $env:AZURE_DEVOPS_EXT_PAT = $azureDevOpsPat
    }

    # Instala extensão azure-devops se não estiver instalada
    $extensions = az extension list --query "[?name=='azure-devops']" -o tsv
    if ([string]::IsNullOrEmpty($extensions)) {
        Write-Host "Instalando extensão azure-devops..." -ForegroundColor Yellow
        az extension add --name azure-devops
    }

    # Configura organização padrão
    az devops configure --defaults organization=$organizationUrl project=$projectName

    # Lista todos os ACRs
    Write-Host "Buscando ACRs na subscription '$subscriptionName'..." -ForegroundColor Cyan
    $acrs = az acr list --subscription $subscriptionName -o json | ConvertFrom-Json
    if ($acrs.Count -eq 0) { throw "Nenhum ACR encontrado." }

    Write-Host "`nACRs encontrados:" -ForegroundColor Green
    $i = 1
    foreach ($acr in $acrs) { 
        Write-Host "$i) $($acr.name) (RG: $($acr.resourceGroup))" -ForegroundColor White
        $i++ 
    }

    # Seleção interativa
    Write-Host "`nSelecione o ACR para criar a Service Connection:" -ForegroundColor Yellow
    $selection = Read-Host "Digite o número do ACR"
    if ($selection -lt 1 -or $selection -gt $acrs.Count) { throw "Seleção inválida." }

    $selectedAcr = $acrs[$selection - 1]
    $acrName = $selectedAcr.name
    $resourceGroup = $selectedAcr.resourceGroup

    Write-Host "Selecionado: $acrName (RG: $resourceGroup)" -ForegroundColor Green

    # Verifica se SC já existe
    Write-Host "Verificando se Service Connection já existe..." -ForegroundColor Cyan
    $scExists = az devops service-endpoint list `
        --organization $organizationUrl `
        --project $projectName `
        --query "[?name=='$acrName']" -o tsv

    if ($null -ne $scExists -and $scExists.Length -gt 0) {
        Write-Host "Service Connection '$acrName' já existe." -ForegroundColor Yellow
        return
    }

    # Cria SC federada
    Write-Host "Obtendo informações da subscription..." -ForegroundColor Cyan
    $subscriptionId = az account show --subscription $subscriptionName --query id -o tsv
    $tenantId = az account show --subscription $subscriptionName --query tenantId -o tsv

    Write-Host "Criando Service Connection federada para '$acrName'..." -ForegroundColor Green
    az devops service-endpoint azurerm create `
        --organization $organizationUrl `
        --project $projectName `
        --name $acrName `
        --azure-rm-subscription-name $subscriptionName `
        --azure-rm-subscription-id $subscriptionId `
        --azure-rm-tenant-id $tenantId `
        --scope /subscriptions/$subscriptionId/resourceGroups/$resourceGroup `
        --authorization-scheme WorkloadIdentityFederation

    # Habilita SC para todas pipelines
    Write-Host "Habilitando Service Connection para todas as pipelines..." -ForegroundColor Cyan
    $scId = az devops service-endpoint list `
        --organization $organizationUrl `
        --project $projectName `
        --query "[?name=='$acrName'].id" -o tsv

    if ($null -ne $scId -and $scId.Length -gt 0) {
        az devops service-endpoint update --id $scId --organization $organizationUrl --project $projectName --enable-for-all true
    }

    Write-Host "`nService Connection '$acrName' criada com sucesso!" -ForegroundColor Green
    Write-Host "   Escopo: /subscriptions/$subscriptionId/resourceGroups/$resourceGroup" -ForegroundColor Gray
    Write-Host "   Tipo: Workload Identity Federation" -ForegroundColor Gray
    Write-Host "   Status: Habilitada para todas as pipelines" -ForegroundColor Gray

} catch {
    Write-Error "Erro: $_"
    throw $_
}