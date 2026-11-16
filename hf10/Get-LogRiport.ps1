<#
.SYNOPSIS
Webszerver logok elemzése és riportálása Powershellben.
.DESCRIPTION
A parancsmag megnyitja, feldolgozza és [PSCustomObject] gyűjteményként visszaadja a kéréseket, objektumorientált stílusban, ahol az attribútumok névvel (IP, Keresek) rendelkeznek.
.EXAMPLE
.\Get-LogRiport.ps1 -Path access.log | Format-Table
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)]
    [string]$Path,
    
    [int]$Top = 10,
    [int]$Status = 0,
    [switch]$Csendes
)

try {
    $lines = Get-Content -Path $Path -ErrorAction Stop
} catch {
    Write-Error "Fájl nem található: $Path" -ErrorAction Stop
    return
}

$results = [System.Collections.Generic.List[PSCustomObject]]::new()

foreach ($line in $lines) {
    if ($line -match '^(\S+) - - \[(.+?)\] "(\S+) (\S+) HTTP/1.1" (\d{3}) (\d+) ([\d\.]+)$') {
        $statusCode = [int]$Matches[5]
        if ($Status -gt 0 -and $statusCode -ne $Status) { continue }

        $results.Add([PSCustomObject]@{
            IP = $Matches[1]
            Date = $Matches[2]
            Method = $Matches[3]
            URL = $Matches[4]
            StatusCode = $statusCode
            Size = [int]$Matches[6]
            Time = [double]$Matches[7]
        })
    }
}

if ($Csendes) {
    Write-Output [PSCustomObject]@{
        OsszesKeres = $results.Count
        EgyediIP = ($results | Select-Object -Unique IP).Count
    }
    return
}

# IP cím szerinti csoportosítás az elvárt riport formátum kiadásához (Keresek számolása)
$grouped = $results | Group-Object IP | Sort-Object Count -Descending | Select-Object -First $Top

foreach ($g in $grouped) {
    $avg = ($g.Group | Measure-Object Time -Average).Average
    $errors = ($g.Group | Where-Object { $_.StatusCode -ge 400 }).Count

    [PSCustomObject]@{
        IP = $g.Name
        Keresek = $g.Count
        Hibak = $errors
        AtlagIdo = [math]::Round($avg, 3)
    }
}
