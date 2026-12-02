# NICProfiler - Powershell NIC Profile Assistant

## Reason Behind The Code
##### Im in the network and security industry and i got tired of constantly explaining to staff what to do and why it needs to be done. 
##### SO, i made a script so i dont have to repeat myself over and over.

## How To Install

1. Set the .ps1 file in a easy place to remember IE. C://PS/NICProfiler.PS1
2. Run Powershell as Administrator
3. Run this command to allow scripts on Powershell 
``` Set-ExecutionPolicy RemoteSigned -Scope CurrentUser ```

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

# WORK IN PROGRESS!!
