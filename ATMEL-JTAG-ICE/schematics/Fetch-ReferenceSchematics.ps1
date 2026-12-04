# Downloads reference schematics only. No firmware, executables or Git operations.
[CmdletBinding()]
param([string]$Destination = (Join-Path $PSScriptRoot 'local-reference'), [switch]$IncludeOtherReferences)
$ErrorActionPreference = 'Stop'
$items = @(
    @{ Name = 'emmd-usb-jtag-schematic.pdf'; Url = 'https://emmd.ro/wp-content/uploads/2013/07/usb_jtag_schematic.pdf' },
    @{ Name = 'emmd-isp-adapter.pdf'; Url = 'https://emmd.ro/wp-content/uploads/2013/07/if_update.pdf' }
)
if ($IncludeOtherReferences) {
    $items += @{ Name = 'atmel-doc2475.pdf'; Url = 'https://ww1.microchip.com/downloads/en/DeviceDoc/DOC2475.PDF' }
    $items += @{ Name = 'lcsoft-avr-jtag-rev-a.pdf'; Url = 'https://www.openimpulse.com/blog/wp-content/uploads/wpsc/downloadables/AVR-JTAG-Schematic-Diagram.pdf' }
}
New-Item -ItemType Directory -Path $Destination -Force | Out-Null
foreach ($item in $items) {
    $path = Join-Path $Destination $item.Name
    if (Test-Path -LiteralPath $path) { Write-Warning "Exists, not overwritten: $path"; continue }
    $temp = "$path.part"
    if (Test-Path -LiteralPath $temp) { throw "Temporary file already exists: $temp" }
    try {
        Invoke-WebRequest -Uri $item.Url -OutFile $temp
        $stream = [System.IO.File]::OpenRead($temp)
        try {
            $head = [byte[]]::new(5)
            if ($stream.Read($head, 0, 5) -ne 5 -or [Text.Encoding]::ASCII.GetString($head) -ne '%PDF-') { throw "Not a PDF: $($item.Url)" }
        } finally { $stream.Dispose() }
        Move-Item -LiteralPath $temp -Destination $path
        Get-FileHash -LiteralPath $path -Algorithm SHA256
    } finally { if (Test-Path -LiteralPath $temp) { Remove-Item -LiteralPath $temp } }
}
