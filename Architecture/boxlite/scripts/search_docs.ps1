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
    [ValidateRange(0, [int]::MaxValue)]
    [int]$MaxResults = 25,
    [string]$DocsDir = (Join-Path (Split-Path -Parent $PSScriptRoot) "docs")
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path $DocsDir)) {
    throw "Docs directory not found: $DocsDir. Run sync_docs.ps1 first."
}

try {
    [void][regex]::new($Query, [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
} catch {
    [Console]::Error.WriteLine("Invalid regex '$Query': $($_.Exception.Message)")
    exit 2
}

$resolvedDocsDir = (Resolve-Path -Path $DocsDir).Path
$files = Get-ChildItem -Path $resolvedDocsDir -Recurse -Filter "*.md"

$hits = foreach ($file in $files) {
    $fileMatches = Select-String -Path $file.FullName -Pattern $Query
    if ($fileMatches) {
        $rel = [System.IO.Path]::GetRelativePath($resolvedDocsDir, $file.FullName) -replace '\\', '/'
        $first = $fileMatches[0]
        [PSCustomObject]@{
            File       = $rel
            MatchCount = $fileMatches.Count
            FirstLine  = $first.LineNumber
            Preview    = $first.Line.Trim()
        }
    }
}

$hits | Sort-Object -Property MatchCount -Descending | Select-Object -First $MaxResults | Format-Table -AutoSize
