#Requires -RunAsAdministrator
# CS2 Server Picker - Blocks Valve server clusters via Windows Firewall
# Run as Administrator. On exit, all rules are automatically removed.

$RULE_PREFIX = "CS2-ServerPicker"

# Valve server clusters with IP ranges
# Sources: community-maintained lists, subject to change
$ServerClusters = [ordered]@{
    "EU East (Vienna)"       = @("146.66.155.0/24", "185.25.182.0/24", "155.133.233.0/24")
    "EU West (Luxembourg)"   = @("146.66.152.0/24", "185.25.180.0/24", "155.133.240.0/24")
    "EU North (Stockholm)"   = @("185.25.181.0/24", "155.133.234.0/24", "155.133.236.0/24")
    "Turkey (Istanbul)"      = @("155.133.239.0/24", "185.25.183.0/24")
    "Russia (Moscow)"        = @("185.25.179.0/24", "155.133.235.0/24")
    "Poland (Warsaw)"        = @("155.133.237.0/24", "155.133.238.0/24")
    "Spain (Madrid)"         = @("155.133.242.0/24")
    "US East"                = @("208.78.164.0/24", "162.254.197.0/24")
    "US West"                = @("162.254.195.0/24", "162.254.199.0/24")
    "South America (Brazil)" = @("205.185.194.0/24", "209.197.25.0/24")
    "Asia (Singapore)"       = @("155.133.241.0/24", "155.133.243.0/24")
    "India (Mumbai)"         = @("155.133.244.0/24", "155.133.245.0/24")
    "Australia (Sydney)"     = @("155.133.246.0/24")
}

function Remove-AllPickerRules {
    Write-Host "`n[*] Removing all CS2 Server Picker firewall rules..." -ForegroundColor Yellow
    $rules = Get-NetFirewallRule -DisplayName "$RULE_PREFIX*" -ErrorAction SilentlyContinue
    if ($rules) {
        $rules | Remove-NetFirewallRule
        Write-Host "[+] All rules removed. Firewall is back to normal." -ForegroundColor Green
    } else {
        Write-Host "[+] No rules to remove." -ForegroundColor Green
    }
}

function Add-BlockRules {
    param([string]$ClusterName, [string[]]$IpRanges)
    foreach ($ip in $IpRanges) {
        $ruleName = "$RULE_PREFIX-$ClusterName-$($ip.Replace('/', '_'))"
        New-NetFirewallRule `
            -DisplayName $ruleName `
            -Direction Outbound `
            -Action Block `
            -RemoteAddress $ip `
            -Protocol Any `
            -Profile Any `
            -ErrorAction SilentlyContinue | Out-Null
    }
}

# Cleanup on script exit (Ctrl+C, window close, etc.)
Register-EngineEvent PowerShell.Exiting -Action { Remove-AllPickerRules } | Out-Null

# Also handle Ctrl+C
[Console]::TreatControlCAsInput = $false
trap {
    Remove-AllPickerRules
    exit
}

# --- Main ---
Clear-Host
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "       CS2 Server Picker (Firewall)     " -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Select servers to BLOCK (you will play on the rest):" -ForegroundColor White
Write-Host ""

$clusterNames = @($ServerClusters.Keys)
for ($i = 0; $i -lt $clusterNames.Count; $i++) {
    $ipCount = $ServerClusters[$clusterNames[$i]].Count
    Write-Host "  [$($i + 1)] $($clusterNames[$i]) ($ipCount ranges)" -ForegroundColor Gray
}

Write-Host ""
Write-Host "Enter numbers separated by commas (e.g. 4,5 to block Turkey and Russia)" -ForegroundColor Yellow
Write-Host "Or type 'q' to quit" -ForegroundColor Yellow
Write-Host ""
$input = Read-Host "Block"

if ($input -eq 'q') { exit }

$selections = $input -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ -match '^\d+$' }

if ($selections.Count -eq 0) {
    Write-Host "[!] No valid selections. Exiting." -ForegroundColor Red
    exit
}

# First clean any leftover rules from a previous run
Remove-AllPickerRules

Write-Host ""
foreach ($sel in $selections) {
    $idx = [int]$sel - 1
    if ($idx -ge 0 -and $idx -lt $clusterNames.Count) {
        $name = $clusterNames[$idx]
        $ranges = $ServerClusters[$name]
        Write-Host "[+] Blocking: $name ..." -ForegroundColor Red
        Add-BlockRules -ClusterName ($name -replace '[^a-zA-Z0-9]', '') -IpRanges $ranges
    }
}

$activeRules = (Get-NetFirewallRule -DisplayName "$RULE_PREFIX*" -ErrorAction SilentlyContinue | Measure-Object).Count
Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "  $activeRules firewall rules active" -ForegroundColor Green
Write-Host "  CS2 matchmaking is now filtered!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "Press ENTER to stop and remove all rules..." -ForegroundColor Yellow
Read-Host

# Cleanup
Remove-AllPickerRules
Write-Host ""
Write-Host "Done. You can close this window." -ForegroundColor Cyan
