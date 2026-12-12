[CmdletBinding()]
param(
    [string] $OutputDirectory = [IO.Path]::GetTempPath()
)

$ErrorActionPreference = 'Stop'
$modDirectory = Split-Path -Parent $PSScriptRoot
$manifest = Get-Content -Raw -LiteralPath (Join-Path $modDirectory 'info.json') | ConvertFrom-Json
if ($manifest.name -notmatch '\A[A-Za-z0-9_-]{4,49}\z') {
    throw 'info.json must have a valid Mod Portal ID.'
}
if ($manifest.version -notmatch '\A[0-9]+\.[0-9]+\.[0-9]+\z') {
    throw 'info.json must have a numeric three-part version.'
}

$archiveName = '{0}_{1}' -f $manifest.name, $manifest.version
$packageFiles = @(
    foreach ($name in @('info.json', 'control.lua', 'data-updates.lua', 'settings.lua', 'changelog.txt',
            'thumbnail.png', 'README.md', 'LICENSE')) {
        Get-Item -LiteralPath (Join-Path $modDirectory $name)
    }
    Get-ChildItem -LiteralPath (Join-Path $modDirectory 'locale') -File -Recurse | Sort-Object FullName
)

$destination = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutputDirectory)
$null = [IO.Directory]::CreateDirectory($destination)
$archivePath = Join-Path $destination "$archiveName.zip"
$temporaryPath = Join-Path $destination ([IO.Path]::GetRandomFileName())
try {
    $archive = [IO.Compression.ZipFile]::Open($temporaryPath, [IO.Compression.ZipArchiveMode]::Create)
    try {
        foreach ($file in $packageFiles) {
            $relativePath = [IO.Path]::GetRelativePath($modDirectory, $file.FullName).Replace('\', '/')
            $null = [IO.Compression.ZipFileExtensions]::CreateEntryFromFile(
                $archive, $file.FullName, "$archiveName/$relativePath"
            )
        }
    } finally {
        $archive.Dispose()
    }

    [IO.File]::Move($temporaryPath, $archivePath, $true)
    $archivePath
} finally {
    [IO.File]::Delete($temporaryPath)
}
