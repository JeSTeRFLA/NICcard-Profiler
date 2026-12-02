# ===================================================================
# Script: NICProfiler.ps1
# Purpose: Toggle network profile (Private/Public) for selected or all NICs via CLI menu
# Author: Jester [Jester@Jester.Life]
# Date: 2026-12-02
# Reference: https://github.com/JeSTeRFLA/NICcard-Profiler/
# ===================================================================

# Function to check if running as Admin
function Test-Administrator {
    $user = [Security.Principal.WindowsIdentity]::GetCurrent()
    $role = [Security.Principal.WindowsPrincipal] $user
    return $role.IsInRole([Security.Principal.WindowsBuiltinRole]::Administrator)
}

# Function to display menu and get user choice
function Show-Menu {
    Write-Host "`n=============================================" -ForegroundColor Cyan
    Write-Host "        NETWORK PROFILE TOGGLE MENU" -ForegroundColor Cyan
    Write-Host "=============================================" -ForegroundColor Cyan
    Write-Host "1. Set selected NIC to Private" -ForegroundColor Yellow
    Write-Host "2. Set selected NIC to Public" -ForegroundColor Yellow
    Write-Host "3. Set ALL NICs to Private" -ForegroundColor Yellow
    Write-Host "4. Set ALL NICs to Public" -ForegroundColor Yellow
    Write-Host "5. Exit" -ForegroundColor Yellow
    Write-Host "=============================================" -ForegroundColor Cyan
}

# Function to list all network adapters with index
function Show-NICList {
    $nics = Get-NetConnectionProfile | Select-Object InterfaceAlias, NetworkCategory, InterfaceIndex
    if (-not $nics) {
        Write-Host "No network profiles found." -ForegroundColor Red
        return
    }

    # Store count for safe use in string
    $count = $nics.Count

    Write-Host "`nAvailable Network Adapters:" -ForegroundColor Green
    Write-Host "Index | Interface Alias | Current Category" -ForegroundColor Yellow
    Write-Host "----------------------------------------" -ForegroundColor Yellow
    $i = 1
    foreach ($nic in $nics) {
        Write-Host "$($i,10) | $($nic.InterfaceAlias,15) | $($nic.NetworkCategory)" -ForegroundColor White
        $i++
    }

    # Now we can safely use $count in prompts
    $global:MaxIndex = $count  # Export for later use
}

# Function to get NIC by index (1-based)
function Get-NICByIndex {
    param([int]$Index)
    $nics = Get-NetConnectionProfile | Select-Object InterfaceAlias, NetworkCategory, InterfaceIndex
    if ($Index -ge 1 -and $Index -le $nics.Count) {
        return $nics[$Index - 1]
    }
    return $null
}

# Main script logic
if (-not (Test-Administrator)) {
    Write-Host "`nThis script must be run as Administrator." -ForegroundColor Red
    Write-Host "Please restart PowerShell as Administrator and try again." -ForegroundColor Red
    Read-Host "Press Enter to exit..."
    exit
}

do {
    Show-Menu
    $choice = Read-Host "`nPlease select an option (1-5)"

    switch ($choice) {
        "1" {
            Write-Host "`nSetting selected NIC to Private..." -ForegroundColor Green
            Show-NICList
            $maxIndex = $global:MaxIndex
            $index = Read-Host "`nSelect NIC index (1 to $maxIndex):"
            if ($index -match '^\d+$' -and $index -ge 1) {
                $nic = Get-NICByIndex -Index ([int]$index)
                if ($nic) {
                    if ($nic.NetworkCategory -eq "Private") {
                        Write-Host "NIC '$($nic.InterfaceAlias)' is already Private." -ForegroundColor Green
                    } else {
                        Set-NetConnectionProfile -InterfaceIndex $nic.InterfaceIndex -NetworkCategory Private
                        Write-Host "Successfully set '$($nic.InterfaceAlias)' to Private." -ForegroundColor Green
                    }
                } else {
                    Write-Host "Invalid NIC index selected." -ForegroundColor Red
                }
            } else {
                Write-Host "Invalid input. Please enter a valid number between 1 and $maxIndex." -ForegroundColor Red
            }
        }

        "2" {
            Write-Host "`nSetting selected NIC to Public..." -ForegroundColor Green
            Show-NICList
            $maxIndex = $global:MaxIndex
            $index = Read-Host "`nSelect NIC index (1 to $maxIndex):"
            if ($index -match '^\d+$' -and $index -ge 1) {
                $nic = Get-NICByIndex -Index ([int]$index)
                if ($nic) {
                    if ($nic.NetworkCategory -eq "Public") {
                        Write-Host "NIC '$($nic.InterfaceAlias)' is already Public." -ForegroundColor Green
                    } else {
                        Set-NetConnectionProfile -InterfaceIndex $nic.InterfaceIndex -NetworkCategory Public
                        Write-Host "Successfully set '$($nic.InterfaceAlias)' to Public." -ForegroundColor Green
                    }
                } else {
                    Write-Host "Invalid NIC index selected." -ForegroundColor Red
                }
            } else {
                Write-Host "Invalid input. Please enter a valid number between 1 and $maxIndex." -ForegroundColor Red
            }
        }

        "3" {
            Write-Host "`nSetting ALL NICs to Private..." -ForegroundColor Green
            $profiles = Get-NetConnectionProfile -NetworkCategory Public
            if ($profiles) {
                foreach ($profile in $profiles) {
                    Set-NetConnectionProfile -InterfaceIndex $profile.InterfaceIndex -NetworkCategory Private
                    Write-Host "Set $($profile.InterfaceAlias) to Private" -ForegroundColor Green
                }
            } else {
                Write-Host "All NICs are already Private." -ForegroundColor Green
            }
        }

        "4" {
            Write-Host "`nSetting ALL NICs to Public..." -ForegroundColor Green
            $profiles = Get-NetConnectionProfile -NetworkCategory Private
            if ($profiles) {
                foreach ($profile in $profiles) {
                    Set-NetConnectionProfile -InterfaceIndex $profile.InterfaceIndex -NetworkCategory Public
                    Write-Host "Set $($profile.InterfaceAlias) to Public" -ForegroundColor Green
                }
            } else {
                Write-Host "All NICs are already Public." -ForegroundColor Green
            }
        }

        "5" {
            Write-Host "`nExiting script. Goodbye!" -ForegroundColor Yellow
        }

        default {
            Write-Host "`nInvalid option. Please select 1, 2, 3, 4, or 5." -ForegroundColor Red
        }
    }

    # Show current status after change
    if ($choice -in @("1", "2", "3", "4")) {
        Write-Host "`nCurrent Network Profiles:" -ForegroundColor Green
        Get-NetConnectionProfile | Format-Table InterfaceAlias, NetworkCategory -AutoSize
    }

    # Pause before menu again (unless exiting)
    if ($choice -ne "5") {
        Write-Host "`nPress any key to continue..." -NoNewline
        $null = $host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
    }

} while ($choice -ne "5")

