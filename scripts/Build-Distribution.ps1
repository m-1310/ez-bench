param([ValidateSet('artifacts', 'preview', 'stable')][string] $Channel = 'artifacts')

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$version = (Get-Content -LiteralPath (Join-Path $root 'app/package.json') -Raw | ConvertFrom-Json).version
$build = Join-Path $root "build/EZ Bench $version"
$release = Join-Path $root "releases/$version"
$setup = Join-Path $release "EZ-Bench-Setup-$version.exe"
$thumbprint = ''

if ($Channel -eq 'stable') {
    if (!$env:WIN_CSC_LINK -or !$env:WIN_CSC_KEY_PASSWORD) {
        throw 'Stable publication requires WIN_CSC_LINK and WIN_CSC_KEY_PASSWORD for Windows publisher signing.'
    }
    $sdk = Join-Path ${env:ProgramFiles(x86)} 'Windows Kits/10/bin'
    $signTool = Get-ChildItem -LiteralPath $sdk -Directory | Where-Object { $_.Name -as [version] } |
        Sort-Object { [version]$_.Name } -Descending | ForEach-Object { Join-Path $_.FullName 'x64/signtool.exe' } |
        Where-Object { Test-Path -LiteralPath $_ -PathType Leaf } | Select-Object -First 1
    if (!$signTool) { throw 'Windows SDK SignTool is required for a stable release.' }
    $env:Path = (Split-Path -Parent $signTool) + ';' + $env:Path
    $certificateFile = Join-Path ([IO.Path]::GetTempPath()) ('ez-bench-signing-' + [guid]::NewGuid() + '.pfx')
    try {
        [IO.File]::WriteAllBytes($certificateFile, [Convert]::FromBase64String($env:WIN_CSC_LINK))
        $password = ConvertTo-SecureString $env:WIN_CSC_KEY_PASSWORD -AsPlainText -Force
        $certificates = @(Import-PfxCertificate -FilePath $certificateFile -CertStoreLocation Cert:\CurrentUser\My -Password $password |
            Where-Object { $_.HasPrivateKey })
        if ($certificates.Count -ne 1) { throw 'The signing PFX must contain one publisher certificate with a private key.' }
        $thumbprint = $certificates[0].Thumbprint
    } finally {
        Remove-Item -LiteralPath $certificateFile -ErrorAction SilentlyContinue
        Remove-Item Env:WIN_CSC_LINK,Env:WIN_CSC_KEY_PASSWORD -ErrorAction SilentlyContinue
    }
    $application = Join-Path $build 'EZ Bench.exe'
    & $signTool sign /sha1 $thumbprint /fd SHA256 /tr 'http://timestamp.digicert.com' /td SHA256 $application
    if ($LASTEXITCODE -ne 0 -or (Get-AuthenticodeSignature -LiteralPath $application).Status -ne 'Valid') {
        throw 'The Windows application needs a valid, trusted publisher signature.'
    }
}

& (Join-Path $PSScriptRoot 'Package-App.ps1') -BuildDirectory $build
& (Join-Path $PSScriptRoot 'Build-Installer.ps1') -BuildDirectory $build -OutputPath $setup -SigningThumbprint $thumbprint
& (Join-Path $root 'installer/Verify-Installer.ps1') -InstallerPath $setup -BuildDirectory $build
& (Join-Path $root 'installer/Test-Installer.ps1') -InstallerPath $setup -RequireSignature:($Channel -eq 'stable')

$files = @($setup, (Join-Path $release "EZ-Bench-$version-win-x64.zip"))
$checksums = foreach ($file in $files) {
    $hash = (Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash.ToLowerInvariant()
    $hash + ' *' + [IO.Path]::GetFileName($file)
}
$checksums | Set-Content -LiteralPath (Join-Path $release 'SHA256SUMS.txt') -Encoding ascii
