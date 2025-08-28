<#
.SYNOPSIS
    A Custom Script Extensions that updates settings on an Azure Virtual Machines.
    This script is used to demonstrate the use of Azure Custom Script Extensions (CSE) to automate VM configuration tasks.

.DESCRIPTION
    This script automates the configuration of Azure VM's with Azure Custom Script Extensions (CSE).
    It sets the timezone, registered owner and organization, installs BGInfo for system information display,
    and installs Google Chrome using Chocolatey. The script logs all actions to a specified log file
    and handles errors with a try-catch block.

    Variables:
    - $logDir: Directory for log files.
    - $downloadDir: Directory for downloading files.
    - $timeZone: Desired timezone for the VM.  Use "tzutil /l" to view available time zones by name.
    - $owner: Registered owner name for the VM.
    - $organization: Registered organization name for the VM.
    - $bgInfoConfigUrl: URL to the BGInfo configuration file. This file should be publicly accessible, or use a SAS URL on a blob storage account to access the file.

.NOTES
    Author: Travis Roberts
    Date: July 27, 2025
    Version: 1.0

    Copyright (c) 2025 Travis Roberts

    Permission is hereby granted, free of charge, to any person obtaining a copy
    of this software and associated documentation files (the "Software"), to deal
    in the Software without restriction, including without limitation the rights
    to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
    copies of the Software, and to permit persons to whom the Software is
    furnished to do so, subject to the following conditions:

    The above copyright notice and this permission notice shall be included in all
    copies or substantial portions of the Software.

    THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
    IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
    FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
    AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
    LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
    OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
    SOFTWARE.
#>


#region Variables
# path to the software.zip archive file with the application binaries.  Must be publicly accessible, suggest using a SAS URL on a blob storage account.
$logDir = "c:\CSELog" # Directory for log files
$downloadDir = "c:\CSEDownloads" # Directory for downloaded files
$timeZone = "Mountain Time Zone" # Use "tzutil /l" to view available time zones by name
$owner = "Vail Health IT" # Replace with the desired owner name
$organization = "Vail Health" # Replace with the desired organization name
# $bgInfoConfigUrl = "https://github.com/tsrob50/CiraltosTools/raw/refs/heads/main/VM/bginfo.bgi" # URL to the BGInfo configuration file
#endregion


#region LogFile
# Check if the log directory exists, if not create it
if (-not (Test-Path $logDir)) {
    New-Item -ItemType Directory -Path $logDir
}
# Create the log file with the current date
$logFile = Join-Path $logDir "$(get-date -format 'yyyyMMdd')_softwareinstall.log"
function Write-Log {
    Param($message)
    Write-Output "$(get-date -format 'yyyyMMdd HH:mm:ss') $message" | Out-File -Encoding utf8 $logFile -Append
}
#endregion


#region Create the download directory
# Check if the download directory exists, if not create it
try {
    if (-not (Test-Path $downloadDir)) {
        New-Item -ErrorAction Stop -ItemType Directory -Path $downloadDir
        Write-Log "Download directory created at $downloadDir"
    }
    else {
        Write-Log "Download directory already exists at $downloadDir"
    }
}
catch {
    Write-Log "Failed to create or verify download directory: $_.Exception.Message"
}

#region set the servers timezone
try {
    set-timezone -ErrorAction Stop -id $timeZone
    Write-Log "Timezone set to $timeZone successfully."
}
catch {
    Write-Log "Failed to set timezone: $_.Exception.Message"
}
#endregion


#region set the registered owner and organization
try {
    # Ensure the registry key "RegisteredOwner" exists
    if (-not (Test-Path "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\RegisteredOwner")) {
        New-Item -ErrorAction Stop -Path "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\RegisteredOwner" -Force | Out-Null
    }
    set-itemproperty -Path "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion" -Name "RegisteredOwner" -Value $owner -Force

    # Ensure the registry key "RegisteredOrganization" exists
    if (-not (Test-Path "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\RegisteredOrganization")) {
        New-Item -ErrorAction Stop -Path "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\RegisteredOrganization" -Force | Out-Null
    }
    set-itemproperty -ErrorAction Stop -Path "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion" -Name "RegisteredOrganization" -Value $organization -Force
    Write-Log "Registered owner and organization set to '$owner' and '$organization' successfully. Use the 'WinVer' command to verify."
}
catch {
    Write-Log "Failed to set registered owner and organization: $_.Exception.Message"
}
#endregion




