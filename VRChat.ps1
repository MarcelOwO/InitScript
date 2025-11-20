$logFile = "D:\VRChatLogs\VRCLogs.txt"
$steamVRUrl = "steam://rungameid/250820"
$srRuntimePath = "C:\Program Files\VIVE\SRanipal\sr_runtime.exe"
$faceTrackingPath = "steam://rungameid/3329480"
$vrChatUrl = "steam://rungameid/438100"
$backgroudServicePath = ""
$defaultDelay = 2  # seconds

function Ensure-Elevated {
    $currentUser = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
    if (-not $currentUser.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        Write-Host "Script not running as administrator. Relaunching..."
        Start-Process powershell -Verb RunAs -ArgumentList "-File `"$PSCommandPath`""
        exit
    }
}


function Log-Message {
    param([string]$message)
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $entry = "$timestamp - $message"
    Add-Content -Path $logFile -Value $entry
    Write-Host $entry
}


function Start-App {
[CmdletBinding()]
    param(
        [Parameter(Mandatory,Position = 0)][String] $processName,
        [Parameter(ValueFromRemainingArguments = $true)] $Args
    )

    try {
        $realArgs = $Args | Where-Object { $_ -and $_.Trim() -ne "" }


        $process = Get-Process -Name $processName -ErrorAction SilentlyContinue 

        if ($process) {
            Log-Message "$processName is already running."
        }
        else {
            Log-Message "Launching $processName ..."

             if ($realArgs.Count -gt 0) {
            Start-Process -FilePath $processName -ArgumentList $realArgs
        } else {
            Start-Process -FilePath $processName
        }
        }
    }
    catch {
        Log-Message "Error launching $processName : $_"
    }
    finally {

        Start-Sleep -Seconds $defaultDelay
    }
}

function Start-Voicemeter {
    try {
        Log-Message "Connecting to VoiceMeter..."
        $vmr = Connect-Voicemeeter -Kind "potato"
    
        Log-Message "Adjusting Voicemeeter settings: muting HeadsetMic, enabling VR Mic."
        $vmr.strip[0].mute = $true
        $vmr.strip[0].gain = -60 
        $vmr.strip[1].mute = $false
        $vmr.strip[1].gain = 0

        $vmr.strip[5].gain = 0
        $vmr.strip[6].gain = 0
        $vmr.strip[7].gain = 0

        Log-Message "Setting audio bus gains..."
        $vmr.bus[0].gain = -60
        $vmr.bus[1].gain = 0 
        $vmr.bus[2].gain = -60

    }
    catch {
        Log-Message "Error adjusting Voicemeeter settings: $_"
    }
    finally {
        Disconnect-Voicemeeter
        Log-Message "Disconnected from Voicemeeter."
    }
}


Ensure-Elevated

Start-App  $steamVRUrl -ErrorAction Stop

Start-App  $srRuntimePath -Verb RunAs -ErrorAction Stop

Start-App $faceTrackingPath -ErrorAction Stop

Start-App $vrChatUrl -ErrorAction Stop

#Start-App $backgroudServicePath -ErrorAction Stop

Start-Voicemeter