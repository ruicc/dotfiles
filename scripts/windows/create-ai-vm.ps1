#Requires -RunAsAdministrator
#Requires -Modules Hyper-V
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Iso,
    [string]$SwitchName,
    [ValidateRange(1, 64)][int]$Cpu = 4,
    [ValidateRange(4, 512)][int]$MemoryGB = 8,
    [ValidateRange(32, 2048)][int]$DiskGB = 128
)
$ErrorActionPreference = 'Stop'
$name = 'ai-vm'
$image = Get-Item -LiteralPath $Iso
if ($image.PSIsContainer -or $image.Extension -ne '.iso') { throw 'Expected a NixOS x86_64 ISO file.' }
$disk = Join-Path (Get-VMHost).VirtualHardDiskPath "$name.vhdx"
if ((Get-VM | Where-Object Name -eq $name) -or (Test-Path -LiteralPath $disk)) {
    throw "VM or disk already exists. Inspect $name and $disk before proceeding."
}
# The managed Default Switch has a localized display name.
if (!$SwitchName) {
    $SwitchName = (Get-VMSwitch -Id 'c08cb7b8-9b3c-408e-8e30-5e16a3aeb444').Name
}
$switches = @(Get-VMSwitch | Where-Object Name -eq $SwitchName)
if ($switches.Count -ne 1) { throw 'Select one virtual switch with -SwitchName.' }
$vm = New-VM -Name $name -Generation 2 -MemoryStartupBytes ($MemoryGB * 1GB) `
    -NewVHDPath $disk -NewVHDSizeBytes ($DiskGB * 1GB) -SwitchName $SwitchName
Set-VMProcessor -VM $vm -Count $Cpu
$dvd = Add-VMDvdDrive -VM $vm -Path $image.FullName -PassThru
Set-VMFirmware -VM $vm -EnableSecureBoot Off -FirstBootDevice $dvd
Start-VM -VM $vm
vmconnect.exe localhost $name
