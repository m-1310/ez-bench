param(
    [Parameter(Mandatory)][ValidateSet('preview', 'stable')][string] $Channel,
    [Parameter(Mandatory)][string] $ArtifactDirectory
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$version = (Get-Content -LiteralPath (Join-Path $root 'app/package.json') -Raw | ConvertFrom-Json).version
if ($version -cnotmatch '^(0|[1-9]\d*)\.(0|[1-9]\d*)\.(0|[1-9]\d*)$') { throw 'Expected a stable app version.' }
$files = foreach ($name in @("EZ-Bench-Setup-$version.exe", "EZ-Bench-$version-win-x64.zip", 'SHA256SUMS.txt')) {
    $matchesForName = @(Get-ChildItem -LiteralPath $ArtifactDirectory -Recurse -File -Filter $name)
    if ($matchesForName.Count -ne 1) { throw "Expected one release asset named $name." }
    $matchesForName[0]
}
$preview = $Channel -eq 'preview'
$tag = if ($preview) { "v$version-preview.1" } else { "v$version" }
$title = if ($preview) { "EZ Bench $version Windows preview" } else { "EZ Bench $version" }
$notes = Get-Content -LiteralPath (Join-Path $root 'CHANGELOG.md') -Raw
$section = [regex]::Match($notes, '(?ms)^## ' + [regex]::Escape($version) + '[ \t]*\r?\n(.*?)(?=^## |\z)')
if (!$section.Success -or !$section.Groups[1].Value.Trim()) { throw "Missing release notes for $version." }
$notesText = $section.Groups[1].Value.Trim()
if ($preview) {
    $notesText = "**Unsigned Windows preview.** Windows may block these binaries under your security policy. Use the [Git installation](https://github.com/m-1310/ez-bench#install-from-git-and-add-a-desktop-shortcut) on those systems.`n`n$notesText"
}
$notesText += "`n`n[Installation and SHA-256 verification](https://github.com/m-1310/ez-bench/blob/main/docs/INSTALLATION.md) · [Updates](https://github.com/m-1310/ez-bench/blob/main/docs/UPDATES.md)`n"
$notesFile = New-TemporaryFile
try {
    Set-Content -LiteralPath $notesFile.FullName -Value $notesText -Encoding utf8
    $existingTag = git ls-remote origin "refs/tags/$tag"
    if ($LASTEXITCODE -ne 0 -or $existingTag) { throw "Cannot create a new release for $tag. Check existing tags and releases." }
    $assetPaths = @($files.FullName)
    $isPrerelease = $preview.ToString().ToLowerInvariant()
    $isLatest = (!$preview).ToString().ToLowerInvariant()
    gh release create $tag @assetPaths --repo $env:GITHUB_REPOSITORY --target $env:GITHUB_SHA --draft "--prerelease=$isPrerelease" --title $title --notes-file $notesFile.FullName
    if ($LASTEXITCODE -ne 0) { throw "Could not upload draft release $tag." }
    $uploaded = gh release view $tag --repo $env:GITHUB_REPOSITORY --json assets | ConvertFrom-Json
    if ($LASTEXITCODE -ne 0 -or $uploaded.assets.Count -ne $files.Count) { throw 'GitHub did not return all uploaded release assets.' }
    foreach ($file in $files) {
        $asset = $uploaded.assets | Where-Object name -CEQ $file.Name
        $expected = 'sha256:' + (Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash.ToLowerInvariant()
        if ($asset.digest -cne $expected -or $asset.size -ne $file.Length) { throw "GitHub asset verification failed for $($file.Name)." }
    }
    gh release edit $tag --repo $env:GITHUB_REPOSITORY --draft=false "--latest=$isLatest"
    if ($LASTEXITCODE -ne 0) { throw "Could not publish verified release $tag." }
} finally {
    Remove-Item -LiteralPath $notesFile.FullName -ErrorAction SilentlyContinue
}
