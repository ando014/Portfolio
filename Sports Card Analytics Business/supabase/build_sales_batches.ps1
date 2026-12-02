param(
  [Parameter(Mandatory)] [string] $SalesJson,
  [ValidateRange(1, 2000)] [int] $ChunkSize = 500,
  [switch] $Apply
)

$ErrorActionPreference = 'Stop'
$source = Get-Content -LiteralPath $SalesJson -Raw
if (!$source.TrimStart().StartsWith('[')) { throw 'Provide a JSON array of sales.' }
$rows = @(ConvertFrom-Json -InputObject $source | Where-Object { $_ -ne $null })
if (!$rows.Count) { throw 'The sales file is empty.' }

$seen = [System.Collections.Generic.HashSet[string]]::new()
foreach ($row in $rows) {
  if (!$row.source -or !$row.listing) { throw 'Each sale needs a source and listing or transaction ID.' }
  if (!$seen.Add((ConvertTo-Json -Compress -InputObject @($row.source, $row.listing)))) {
    throw "Duplicate source and reference in input: $($row.source) / $($row.listing)"
  }
}

$template = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'import_reviewed_sales.sql') -Raw
$template = [regex]::Replace($template, '(?m)^-- .*\r?\n', '')
$mode = if ($Apply) { 'apply' } else { 'preview' }
if ($Apply) {
  $template = $template.Replace('apply_import constant boolean := false;', 'apply_import constant boolean := true;')
}
$template = [regex]::Replace($template, '(?s)\$batch\$\s*\[\]\s*\$batch\$', '__SALE_JSON__')
if (!$template.Contains('__SALE_JSON__')) { throw 'Import template batch placeholder missing.' }

$out = Join-Path $PSScriptRoot "graded-sales-$mode"
New-Item -ItemType Directory -Path $out -Force | Out-Null
for ($offset = 0; $offset -lt $rows.Count; $offset += $ChunkSize) {
  $end = [Math]::Min($offset + $ChunkSize, $rows.Count) - 1
  $json = ConvertTo-Json -InputObject @($rows[$offset..$end]) -Depth 8 -Compress
  $encoded = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($json))
  $expression = "convert_from(decode('$encoded', 'base64'), 'UTF8')::jsonb"
  $file = Join-Path $out ('{0}-{1:D4}.sql' -f $mode, (1 + [int][Math]::Floor($offset / $ChunkSize)))
  if (Test-Path -LiteralPath $file) { throw "Output already exists: $file" }
  Set-Content -LiteralPath $file -Value $template.Replace('__SALE_JSON__', $expression) -Encoding utf8
}
Write-Output "$($rows.Count) sales prepared in $out"
