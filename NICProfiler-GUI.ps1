# ===================================================================
# Script: NICProfiler-GUI.ps1
# Purpose: GUI-based tool to set network profile (Private/Public) for NICs
# Author: Jester [Jester@Jester.Life]
# Date: 2026-12-02
# Reference: https://github.com/JeSTeRFLA/NICcard-Profiler/
# Requires: PowerShell with .NET Framework (Windows 7+)
# ===================================================================

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# Function to check if running as Admin
function Test-Administrator {
    $user = [Security.Principal.WindowsIdentity]::GetCurrent()
    $role = [Security.Principal.WindowsPrincipal] $user
    return $role.IsInRole([Security.Principal.WindowsBuiltinRole]::Administrator)
}

# Main GUI Form
$Form = New-Object System.Windows.Forms.Form
$Form.Text = "Network Profile Manager"
$Form.Size = New-Object System.Drawing.Size(600, 500)
$Form.StartPosition = "CenterScreen"
$Form.FormBorderStyle = "FixedSingle"
$Form.MaximizeBox = $false
$Form.MinimizeBox = $false

# Label
$Label = New-Object System.Windows.Forms.Label
$Label.Text = "Select network adapters and choose profile:"
$Label.Location = New-Object System.Drawing.Point(10, 10)
$Label.AutoSize = $true
$Form.Controls.Add($Label)

# ListBox for NICs (with checkboxes)
$ListBox = New-Object System.Windows.Forms.ListBox
$ListBox.Location = New-Object System.Drawing.Point(10, 40)
$ListBox.Size = New-Object System.Drawing.Size(560, 200)
$ListBox.SelectionMode = "MultiExtended"  # Allow multiple selection
$ListBox.Font = New-Object System.Drawing.Font("Consolas", 9)
$Form.Controls.Add($ListBox)

# Buttons
$ApplyPrivateBtn = New-Object System.Windows.Forms.Button
$ApplyPrivateBtn.Text = "Set Selected to Private"
$ApplyPrivateBtn.Location = New-Object System.Drawing.Point(10, 260)
$ApplyPrivateBtn.Size = New-Object System.Drawing.Size(250, 40)
$ApplyPrivateBtn.BackColor = "DarkGreen"
$ApplyPrivateBtn.ForeColor = "White"
$Form.Controls.Add($ApplyPrivateBtn)

$ApplyPublicBtn = New-Object System.Windows.Forms.Button
$ApplyPublicBtn.Text = "Set Selected to Public"
$ApplyPublicBtn.Location = New-Object System.Drawing.Point(270, 260)
$ApplyPublicBtn.Size = New-Object System.Drawing.Size(250, 40)
$ApplyPublicBtn.BackColor = "DarkBlue"
$ApplyPublicBtn.ForeColor = "White"
$Form.Controls.Add($ApplyPublicBtn)

$ApplyAllPrivateBtn = New-Object System.Windows.Forms.Button
$ApplyAllPrivateBtn.Text = "Apply to ALL NICs → Private"
$ApplyAllPrivateBtn.Location = New-Object System.Drawing.Point(10, 320)
$ApplyAllPrivateBtn.Size = New-Object System.Drawing.Size(250, 40)
$ApplyAllPrivateBtn.BackColor = "Green"
$ApplyAllPrivateBtn.ForeColor = "White"
$Form.Controls.Add($ApplyAllPrivateBtn)

$ApplyAllPublicBtn = New-Object System.Windows.Forms.Button
$ApplyAllPublicBtn.Text = "Apply to ALL NICs → Public"
$ApplyAllPublicBtn.Location = New-Object System.Drawing.Point(270, 320)
$ApplyAllPublicBtn.Size = New-Object System.Drawing.Size(250, 40)
$ApplyAllPublicBtn.BackColor = "Blue"
$ApplyAllPublicBtn.ForeColor = "White"
$Form.Controls.Add($ApplyAllPublicBtn)

# Status Label
$StatusLabel = New-Object System.Windows.Forms.Label
$StatusLabel.Text = "Ready."
$StatusLabel.Location = New-Object System.Drawing.Point(10, 380)
$StatusLabel.AutoSize = $true
$StatusLabel.ForeColor = "Gray"
$Form.Controls.Add($StatusLabel)

# Function to populate NIC list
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

# Refresh button (optional)
$RefreshBtn = New-Object System.Windows.Forms.Button
$RefreshBtn.Text = "Refresh List"
$RefreshBtn.Location = New-Object System.Drawing.Point(10, 430)
$RefreshBtn.Size = New-Object System.Drawing.Size(100, 30)
$Form.Controls.Add($RefreshBtn)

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

    Populate-NICList  # Update display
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

    Populate-NICList  # Update display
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

# Load initial data
Populate-NICList

# Show the form
$Form.ShowDialog()
