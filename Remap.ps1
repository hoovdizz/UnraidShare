# =========================
# VARIABLES
# =========================
$DriveLetter = "E:"
$NetworkPath = "\\TOWER\emulation"

$Username = "userofunit"
$Password = "magicPassword"   # See secure version below



# =========================
# REMOVE DISCONNECTED MAPPING
# =========================

# Get all SMB mappings that are disconnected
$disconnectedDrives = Get-SmbMapping |
    Where-Object { $_.Status -eq 'Disconnected' }

foreach ($drive in $disconnectedDrives) {
    Write-Host "Removing disconnected drive $($drive.LocalPath) -> $($drive.RemotePath)"
    Remove-SmbMapping -LocalPath $drive.LocalPath -Force -ErrorAction SilentlyContinue
}



# =========================
# EXTRACT HOSTNAME FROM UNC PATH
# =========================
$Hostname = ($NetworkPath -replace "^\\\\", "").Split("\")[0]

# =========================
# PING TEST
# =========================
if (-not (Test-Connection -ComputerName $Hostname -Count 2 -Quiet)) {
    Write-Host "ERROR: Cannot reach $Hostname. Drive will not be mapped."
    exit 1
}

Write-Host "SUCCESS: $Hostname is reachable"

# =========================
# REMOVE EXISTING MAPPING
# =========================
if (Get-PSDrive -Name $DriveLetter.TrimEnd(":") -ErrorAction SilentlyContinue) {
    Remove-PSDrive -Name $DriveLetter.TrimEnd(":") -Force
}

# =========================
# CREATE CREDENTIAL OBJECT
# =========================
$SecurePassword = ConvertTo-SecureString $Password -AsPlainText -Force
$Credential = New-Object System.Management.Automation.PSCredential ($Username, $SecurePassword)

# =========================
# MAP NETWORK DRIVE
# =========================
New-PSDrive `
    -Name $DriveLetter.TrimEnd(":") `
    -PSProvider FileSystem `
    -Root $NetworkPath `
    -Credential $Credential `
    -Persist

Write-Host "Drive $DriveLetter mapped to $NetworkPath as $Username"
