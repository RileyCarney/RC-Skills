<#
.SYNOPSIS
    Search offline BoxLite documentation under ../docs/.
.DESCRIPTION
    Searches extracted BoxLite .md files (excluding llms-full.txt by default) for a keyword or regex pattern.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true, Position = 0)]
    [string]$Query,
    [int]$MaxResults = 25,
    [string]$DocsDir = (Join-Path (Split-Path -Parent $PSScriptRoot) "docs")
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path $DocsDir)) {
    throw "Docs directory not found: $DocsDir. Run sync_docs.ps1 first."
}

$resolvedDocsDir = (Resolve-Path -Path $DocsDir).Path
$files = Get-ChildItem -Path $resolvedDocsDir -Recurse -Filter "*.md"
$hits = @()

foreach ($file in $files) {
    $matches = Select-String -Path $file.FullName -Pattern $Query -AllMatches
    if ($matches) {
        $rel = [System.IO.Path]::GetRelativePath($resolvedDocsDir, $file.FullName) -replace '\\', '/'
        $first = $matches[0]
        $hits += [PSCustomObject]@{
            File       = $rel
            MatchCount = $matches.Count
            FirstLine  = $first.LineNumber
            Preview    = $first.Line.Trim()
        }
    }
}

$hits | Sort-Object -Property MatchCount -Descending | Select-Object -First $MaxResults | Format-Table -AutoSize
