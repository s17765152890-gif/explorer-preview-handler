<#
.SYNOPSIS
  Surveys Windows Explorer preview-pane registration state for file extensions.

.DESCRIPTION
  For each extension reports: its ProgID, PerceivedType value, and whether a
  preview handler is registered at extension level or ProgID level
  (shellex\{8895b1c6-b41f-4c1c-a562-0d564250836f}).
  Useful to find out why a file type does (or does not) preview natively.

.PARAMETER Extensions
  Extensions to inspect. Defaults to a broad list of common text formats.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File .\Survey-PreviewState.ps1
.EXAMPLE
  .\Survey-PreviewState.ps1 -Extensions '.md','.scss','.ts'
#>
param(
  [string[]]$Extensions = @('.txt','.md','.markdown','.scss','.sass','.less','.css','.log','.ini','.cfg','.conf','.config','.properties','.toml','.yaml','.yml','.csv','.tsv','.xml','.json','.html','.htm','.svg','.js','.mjs','.cjs','.jsx','.ts','.tsx','.vue','.py','.java','.c','.h','.cpp','.cs','.go','.rs','.rb','.php','.sql','.sh','.bat','.cmd','.ps1','.vbs','.diff','.patch','.gitignore','.gitattributes','.env','.editorconfig','.scala','.kt','.swift','.lua','.gradle','.text')
)

$handlerGuid = '{8895b1c6-b41f-4c1c-a562-0d564250836f}'
$Extensions = $Extensions | Where-Object { $_ } | ForEach-Object { $_ -split ',' } | Where-Object { $_ } | ForEach-Object {
  $_ = $_.Trim()
  if ($_.StartsWith('.')) { $_.ToLower() } else { ('.' + $_).ToLower() }
} | Select-Object -Unique

Write-Output 'EXT | ProgID | PerceivedType | extShellexHandler | progShellexHandler'
Write-Output '----|--------|---------------|-------------------|-------------------'
foreach ($e in $Extensions) {
  $k = Get-Item ('Registry::HKEY_CLASSES_ROOT\' + $e) -ErrorAction SilentlyContinue
  if (-not $k) { Write-Output ($e + ' | [no HKCR key] | - | - | -'); continue }
  $p = $k.GetValue('PerceivedType')
  if ($null -eq $p) { $p = '-' }
  $prog = $k.GetValue('')
  if ([string]::IsNullOrEmpty($prog)) { $prog = '-' }
  $extHandler = Test-Path ('Registry::HKEY_CLASSES_ROOT\' + $e + '\shellex\' + $handlerGuid)
  $progHandler = $false
  if ($prog -ne '-') { $progHandler = Test-Path ('Registry::HKEY_CLASSES_ROOT\' + $prog + '\shellex\' + $handlerGuid) }
  Write-Output ($e + ' | ' + $prog + ' | ' + $p + ' | ' + $extHandler + ' | ' + $progHandler)
}
Write-Output ''
Write-Output 'Legend: extShellexHandler/progShellexHandler = a preview handler CLSID is registered at that level.'
Write-Output '        PerceivedType=text without handlers => built-in TXT previewer applies.'
