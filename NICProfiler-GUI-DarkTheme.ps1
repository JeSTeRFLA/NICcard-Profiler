# ===================================================================
# Script: NICProfiler-GUI-DarkTheme.ps1
# Purpose: GUI-based tool to set network profile (Private/Public) with Dark/Light Theme toggle
# Author: Jester [Jester@Jester.Life]
# Date: 2026-12-02
# Reference: https://github.com/JeSTeRFLA/NICcard-Profiler/
# Requires: PowerShell + .NET Framework (Windows 7+)
# ===================================================================

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# Registry path for theme persistence
$RegistryPath = "HKCU:\Software\NICProfiler"
$ThemeKey = "DarkThemeEnabled"

# Function to check if running as Admin
function Test-Administrator {
    $user = [Security.Principal.WindowsIdentity]::GetCurrent()
    $role = [Security.Principal.WindowsPrincipal] $user
    return $role.IsInRole([Security.Principal.WindowsBuiltinRole]::Administrator)
}

# Function to get saved theme preference
function Get-ThemePreference {
    if (Test-Path $RegistryPath) {
        $value = Get-ItemProperty -Path $RegistryPath -Name $ThemeKey -ErrorAction SilentlyContinue
        if ($value) { return $value.$ThemeKey -eq 1 }
    }
    return $false  # Default to light
}

# Function to save theme preference
function Set-ThemePreference {
    param([bool]$IsDark)
    if (-not (Test-Path $RegistryPath)) {
        New-Item -Path $RegistryPath -Force | Out-Null
    }
    New-ItemProperty -Path $RegistryPath -Name $ThemeKey -Value ([int]$IsDark) -PropertyType DWORD -Force | Out-Null
}

# Main GUI Form
$Form = New-Object System.Windows.Forms.Form
$Form.Text = "Network Profile Manager"
$Form.Size = New-Object System.Drawing.Size(620, 560)
$Form.StartPosition = "CenterScreen"
$Form.FormBorderStyle = "FixedSingle"
$Form.MaximizeBox = $false
$Form.MinimizeBox = $false
$Form.BackColor = "#F0F0F0"  # Default: Light
$Form.ForeColor = "#000000"

# Theme Toggle Button
$ThemeToggleBtn = New-Object System.Windows.Forms.Button
$ThemeToggleBtn.Text = "🌙 Dark Mode"
$ThemeToggleBtn.Location = New-Object System.Drawing.Point(10, 10)
$ThemeToggleBtn.Size = New-Object System.Drawing.Size(120, 30)
$ThemeToggleBtn.Font = New-Object System.Drawing.Font("Segoe UI", 8, [System.Drawing.FontStyle]::Regular)
$Form.Controls.Add($ThemeToggleBtn)

# Label
$Label = New-Object System.Windows.Forms.Label
$Label.Text = "Select network adapters and choose profile:"
$Label.Location = New-Object System.Drawing.Point(10, 50)
$Label.AutoSize = $true
$Form.Controls.Add($Label)

# ListBox for NICs (with checkboxes)
$ListBox = New-Object System.Windows.Forms.ListBox
$ListBox.Location = New-Object System.Drawing.Point(10, 80)
$ListBox.Size = New-Object System.Drawing.Size(580, 180)
$ListBox.SelectionMode = "MultiExtended"
$ListBox.Font = New-Object System.Drawing.Font("Consolas", 9)
$ListBox.BackColor = "#FFFFFF"
$ListBox.ForeColor = "#000000"
$Form.Controls.Add($ListBox)

# Buttons
$ApplyPrivateBtn = New-Object System.Windows.Forms.Button
$ApplyPrivateBtn.Text = "Set Selected to Private"
$ApplyPrivateBtn.Location = New-Object System.Drawing.Point(10, 280)
$ApplyPrivateBtn.Size = New-Object System.Drawing.Size(250, 40)
$ApplyPrivateBtn.Font = New-Object System.Drawing.Font("Segoe UI", 9, [System.Drawing.FontStyle]::Bold)
$Form.Controls.Add($ApplyPrivateBtn)

$ApplyPublicBtn = New-Object System.Windows.Forms.Button
$ApplyPublicBtn.Text = "Set Selected to Public"
$ApplyPublicBtn.Location = New-Object System.Drawing.Point(270, 280)
$ApplyPublicBtn.Size = New-Object System.Drawing.Size(250, 40)
$ApplyPublicBtn.Font = New-Object System.Drawing.Font("Segoe UI", 9, [System.Drawing.FontStyle]::Bold)
$Form.Controls.Add($ApplyPublicBtn)

$ApplyAllPrivateBtn = New-Object System.Windows.Forms.Button
$ApplyAllPrivateBtn.Text = "Apply to ALL → Private"
$ApplyAllPrivateBtn.Location = New-Object System.Drawing.Point(10, 340)
$ApplyAllPrivateBtn.Size = New-Object System.Drawing.Size(250, 40)
$ApplyAllPrivateBtn.Font = New-Object System.Drawing.Font("Segoe UI", 9, [System.Drawing.FontStyle]::Bold)
$Form.Controls.Add($ApplyAllPrivateBtn)

$ApplyAllPublicBtn = New-Object System.Windows.Forms.Button
$ApplyAllPublicBtn.Text = "Apply to ALL → Public"
$ApplyAllPublicBtn.Location = New-Object System.Drawing.Point(270, 340)
$ApplyAllPublicBtn.Size = New-Object System.Drawing.Size(250, 40)
$ApplyAllPublicBtn.Font = New-Object System.Drawing.Font("Segoe UI", 9, [System.Drawing.FontStyle]::Bold)
$Form.Controls.Add($ApplyAllPublicBtn)

# Status Label
$StatusLabel = New-Object System.Windows.Forms.Label
$StatusLabel.Text = "Ready."
$StatusLabel.Location = New-Object System.Drawing.Point(10, 410)
$StatusLabel.AutoSize = $true
$StatusLabel.ForeColor = "#666666"
$Form.Controls.Add($StatusLabel)

# Refresh Button
$RefreshBtn = New-Object System.Windows.Forms.Button
$RefreshBtn.Text = "Refresh List"
$RefreshBtn.Location = New-Object System.Drawing.Point(10, 440)
$RefreshBtn.Size = New-Object System.Drawing.Size(100, 30)
$Form.Controls.Add($RefreshBtn)

# Apply theme
function Apply-Theme {
    param([bool]$IsDark)

    if ($IsDark) {
        # Dark Theme
        $Form.BackColor = "#2D2D2D"
        $Form.ForeColor = "#E0E0E0"
        $ThemeToggleBtn.Text = "☀️ Light Mode"
        $Label.ForeColor = "#E0E0E0"
        $ListBox.BackColor = "#333333"
        $ListBox.ForeColor = "#E0E0E0"
        $ApplyPrivateBtn.BackColor = "#4A4A4A"
        $ApplyPrivateBtn.ForeColor = "#FFFFFF"
        $ApplyPublicBtn.BackColor = "#4A4A4A"
        $ApplyPublicBtn.ForeColor = "#FFFFFF"
        $ApplyAllPrivateBtn.BackColor = "#5A5A5A"
        $ApplyAllPrivateBtn.ForeColor = "#FFFFFF"
        $ApplyAllPublicBtn.BackColor = "#5A5A5A"
        $ApplyAllPublicBtn.ForeColor = "#FFFFFF"
        $StatusLabel.ForeColor = "#AAAAAA"
        $RefreshBtn.BackColor = "#444444"
        $RefreshBtn.ForeColor = "#E0E0E0"
    } else {
        # Light Theme
        $Form.BackColor = "#F0F0F0"
        $Form.ForeColor = "#000000"
        $ThemeToggleBtn.Text = "🌙 Dark Mode"
        $Label.ForeColor = "#000000"
        $ListBox.BackColor = "#FFFFFF"
        $ListBox.ForeColor = "#000000"
        $ApplyPrivateBtn.BackColor = "#008000"
        $ApplyPrivateBtn.ForeColor = "#FFFFFF"
        $ApplyPublicBtn.BackColor = "#000080"
        $ApplyPublicBtn.ForeColor = "#FFFFFF"
        $ApplyAllPrivateBtn.BackColor = "#006400"
        $ApplyAllPrivateBtn.ForeColor = "#FFFFFF"
        $ApplyAllPublicBtn.BackColor = "#000064"
        $ApplyAllPublicBtn.ForeColor = "#FFFFFF"
        $StatusLabel.ForeColor = "#666666"
        $RefreshBtn.BackColor = "#CCCCCC"
        $RefreshBtn.ForeColor = "#000000"
    }
}

# Populate NIC List
function Populate-NICList {
    $ListBox.Items.Clear()
    $nics = Get-NetConnectionProfile | Select-Object InterfaceAlias, NetworkCategory, InterfaceIndex
    if (-not $nics) {
        $ListBox.Items.Add("No network adapters found.")
        return
    }

    foreach ($nic in $nics) {
        $item = "$($nic.InterfaceAlias) - $($nic.NetworkCategory)"
        $ListBox.Items.Add($item)
    }
}

# Theme Toggle Logic
$ThemeToggleBtn.Add_Click({
    $isDark = (Get-ThemePreference)
    $newState = -not $isDark
    Set-ThemePreference -IsDark $newState
    Apply-Theme -IsDark $newState
    $StatusLabel.Text = "Theme switched to $(if ($newState) { 'Dark' } else { 'Light' })."
})

# Refresh List
$RefreshBtn.Add_Click({
    Populate-NICList
    $StatusLabel.Text = "List refreshed."
})

# Apply Private (Selected)
$ApplyPrivateBtn.Add_Click({
    if (-not (Test-Administrator)) {
        [System.Windows.Forms.MessageBox]::Show("This script must run as Administrator.", "Error", "OK", "Error")
        return
    }

    $selected = $ListBox.SelectedItems
    if ($selected.Count -eq 0) {
        [System.Windows.Forms.MessageBox]::Show("Please select at least one NIC.", "No Selection", "OK", "Warning")
        return
    }

    $changed = 0
    foreach ($item in $selected) {
        $parts = $item -split " - "
        $alias = $parts[0]
        $current = $parts[1]

        $nic = Get-NetConnectionProfile | Where-Object { $_.InterfaceAlias -eq $alias }
        if ($nic -and $current -ne "Private") {
            Set-NetConnectionProfile -InterfaceIndex $nic.InterfaceIndex -NetworkCategory Private
            $changed++
        }
    }

    if ($changed -gt 0) {
        $StatusLabel.Text = "$changed NIC(s) set to Private."
    } else {
        $StatusLabel.Text = "No changes needed. All selected are already Private."
    }

    Populate-NICList
})

# Apply Public (Selected)
$ApplyPublicBtn.Add_Click({
    if (-not (Test-Administrator)) {
        [System.Windows.Forms.MessageBox]::Show("This script must run as Administrator.", "Error", "OK", "Error")
        return
    }

    $selected = $ListBox.SelectedItems
    if ($selected.Count -eq 0) {
        [System.Windows.Forms.MessageBox]::Show("Please select at least one NIC.", "No Selection", "OK", "Warning")
        return
    }

    $changed = 0
    foreach ($item in $selected) {
        $parts = $item -split " - "
        $alias = $parts[0]
        $current = $parts[1]

        $nic = Get-NetConnectionProfile | Where-Object { $_.InterfaceAlias -eq $alias }
        if ($nic -and $current -ne "Public") {
            Set-NetConnectionProfile -InterfaceIndex $nic.InterfaceIndex -NetworkCategory Public
            $changed++
        }
    }

    if ($changed -gt 0) {
        $StatusLabel.Text = "$changed NIC(s) set to Public."
    } else {
        $StatusLabel.Text = "No changes needed. All selected are already Public."
    }

    Populate-NICList
})

# Apply to All → Private
$ApplyAllPrivateBtn.Add_Click({
    if (-not (Test-Administrator)) {
        [System.Windows.Forms.MessageBox]::Show("This script must run as Administrator.", "Error", "OK", "Error")
        return
    }

    $nics = Get-NetConnectionProfile -NetworkCategory Public
    if ($nics.Count -eq 0) {
        $StatusLabel.Text = "All NICs are already Private."
        return
    }

    $changed = 0
    foreach ($nic in $nics) {
        Set-NetConnectionProfile -InterfaceIndex $nic.InterfaceIndex -NetworkCategory Private
        $changed++
    }

    $StatusLabel.Text = "$changed NIC(s) set to Private."
    Populate-NICList
})

# Apply to All → Public
$ApplyAllPublicBtn.Add_Click({
    if (-not (Test-Administrator)) {
        [System.Windows.Forms.MessageBox]::Show("This script must run as Administrator.", "Error", "OK", "Error")
        return
    }

    $nics = Get-NetConnectionProfile -NetworkCategory Private
    if ($nics.Count -eq 0) {
        $StatusLabel.Text = "All NICs are already Public."
        return
    }

    $changed = 0
    foreach ($nic in $nics) {
        Set-NetConnectionProfile -InterfaceIndex $nic.InterfaceIndex -NetworkCategory Public
        $changed++
    }

    $StatusLabel.Text = "$changed NIC(s) set to Public."
    Populate-NICList
})

# Form Closing
$Form.Add_FormClosing({
    if ($Form.DialogResult -eq "Cancel") {
        $Form.Close()
    }
})

# Load Theme & Initial State
$darkTheme = Get-ThemePreference
Apply-Theme -IsDark $darkTheme
Populate-NICList

# Show the form
$Form.ShowDialog()
