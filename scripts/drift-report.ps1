param(
    [Parameter(Mandatory = $false)]
    [ValidateSet("dev", "uat", "prod")]
    [string]$Environment = "dev"
)

$ErrorActionPreference = "Stop"

$tiers = @(
    @{ Tier = "Frontend"; Nodes = @("frontend-vm1", "frontend-vm2", "frontend-vm3", "frontend-vm4"); LoadBalancer = "Frontend Azure LB" },
    @{ Tier = "Backend";  Nodes = @("backend-vm1", "backend-vm2", "backend-vm3", "backend-vm4");   LoadBalancer = "Internal Load Balancer" },
    @{ Tier = "Database"; Nodes = @("postgresql-vm");                                              LoadBalancer = "None (Private Subnet)" }
)

Write-Host "=== NextOps Drift Detection Report [$Environment] ===" -ForegroundColor Cyan
foreach ($t in $tiers) {
    Write-Host ("Tier: {0,-10} | LB: {1,-22} | Expected Nodes: {2}" -f $t.Tier, $t.LoadBalancer, ($t.Nodes -join ", "))
}
Write-Host "Drift check template completed. Integrate 'terraform plan -detailed-exitcode' in live Azure runner." -ForegroundColor Green
