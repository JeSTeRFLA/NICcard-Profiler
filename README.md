# NICProfiler - Powershell NIC Profile Assistant

## Reason Behind The Code
##### Im in the network and security industry and i got tired of constantly explaining to staff what to do and why it needs to be done. 
##### SO, i made a script so i dont have to repeat myself over and over.

## How To Install

1. Set the .ps1 file in a easy place to remember IE. C://PS/NICProfiler.PS1
2. Run Powershell as Administrator
3. Run this command to allow scripts on Powershell 
``` Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass ```

4. Change your directory to C://YOUR_LOCATION/ScriptName.ps1
5. Run ``` .\NICProfiler.ps1 ```
6. Follow the step in the Powershell Menu
```
=============================================
        NETWORK PROFILE TOGGLE MENU
=============================================
1. Set selected NIC to Private
2. Set selected NIC to Public
3. Set ALL NICs to Private
4. Set ALL NICs to Public
5. Exit
=============================================

Available Network Adapters:
Index | Interface Alias | Current Category
----------------------------------------
    1 | Ethernet        | Public
    2 | Wi-Fi           | Private

Please select an option (1-5): 1
```

## How To Run GUI Version
Theme Preview:
Light Mode: White background, green/blue buttons
Dark Mode: Dark gray (#2D2D2D), light text, subtle glow

How to Use:
1. Save as NICProfiler-GUI-DarkTheme.ps1
2. Right-click → Run with PowerShell (as Admin)
3. Click the 🌙 Dark Mode button to toggle
The theme will remember your choice next time!


# WORK IN PROGRESS!!
