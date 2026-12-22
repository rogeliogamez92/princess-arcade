param(
    [string]$TargetDrive = ''
)

$ErrorActionPreference = 'Stop'
$rootDir = Split-Path $PSScriptRoot -Parent
$srcDir = Join-Path $rootDir 'src'

function Find-EasyRomsDrive {
    param([string]$Preferred)
    if ($Preferred) {
        $d = $Preferred.TrimEnd('\', ':') + ':'
        if (Test-Path "$d\love2d") { return $d }
        throw "Drive $d does not have a 'love2d' folder."
    }
    foreach ($letter in @('J', 'I', 'E', 'F', 'G', 'H', 'K', 'L', 'D')) {
        $d = "${letter}:"
        if (Test-Path "$d\love2d") { return $d }
    }
    throw "R36H EASYROMS SD card not found (no drive with a 'love2d' folder)."
}

function Get-GameTitle {
    param([string]$Folder)
    $confPath = Join-Path $Folder 'conf.lua'
    if (Test-Path $confPath) {
        $content = Get-Content -Path $confPath -Raw -Encoding UTF8
        if ($content -match 't\.window\.title\s*=\s*["'']([^"'']+)["'']') {
            $title = $Matches[1] -replace '\s*\(R36H\)\s*$', ''
            $title = $title.Trim()
            if ($title) { return $title }
        }
    }
    return (Split-Path $Folder -Leaf)
}

function Upsert-GameListEntry {
    param(
        [string]$GameListPath,
        [string]$LoveFileName,
        [string]$Title,
        [string]$ImageRelPath
    )

    [xml]$xml = $null
    if (Test-Path $GameListPath) {
        try {
            $xml = [xml](Get-Content -Path $GameListPath -Raw -Encoding UTF8)
        } catch {
            $xml = $null
        }
    }
    if (-not $xml -or -not $xml.gameList) {
        $xml = [xml]'<?xml version="1.0"?><gameList></gameList>'
    }

    $relPath = "./$LoveFileName"
    $existing = $null
    foreach ($g in @($xml.gameList.game)) {
        if ($g -and $g.path -eq $relPath) {
            $existing = $g
            break
        }
    }

    if (-not $existing) {
        $existing = $xml.CreateElement('game')
        $null = $xml.DocumentElement.AppendChild($existing)
    }

    $setField = {
        param($node, $fieldName, $val)
        $child = $node.SelectSingleNode($fieldName)
        if (-not $child) {
            $child = $xml.CreateElement($fieldName)
            $null = $node.AppendChild($child)
        }
        $child.InnerText = $val
    }

    & $setField $existing 'path' $relPath
    & $setField $existing 'name' $Title
    if ($ImageRelPath) {
        & $setField $existing 'image' $ImageRelPath
    }
    if (-not $existing.SelectSingleNode('players')) {
        & $setField $existing 'players' '1'
    }

    $settings = New-Object System.Xml.XmlWriterSettings
    $settings.Indent = $true
    $settings.IndentChars = '  '
    $settings.Encoding = New-Object System.Text.UTF8Encoding($false)
    $writer = [System.Xml.XmlWriter]::Create($GameListPath, $settings)
    try {
        $xml.Save($writer)
    } finally {
        $writer.Close()
    }
}

function Get-ReferencedSharedAssets {
    param(
        [string]$GameFolder,
        [string]$SrcRoot
    )
    $found = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
    $luaFiles = Get-ChildItem -Path $GameFolder -Filter '*.lua' -Recurse -File
    foreach ($file in $luaFiles) {
        $text = Get-Content -Path $file.FullName -Raw -Encoding UTF8
        $matches = [regex]::Matches($text, '[''"](assets/[a-zA-Z0-9_./-]+)[''"]')
        foreach ($m in $matches) {
            $rel = $m.Groups[1].Value -replace '/', '\'
            $localPath = Join-Path $GameFolder $rel
            $sharedPath = Join-Path $SrcRoot $rel
            if ((-not (Test-Path $localPath)) -and (Test-Path $sharedPath -PathType Leaf)) {
                $null = $found.Add($rel)
            }
        }
        $sharedModMatches = [regex]::Matches($text, '[''"]shared[./]([a-zA-Z0-9_./-]+)[''"]')
        foreach ($sm in $sharedModMatches) {
            $modRel = 'shared\' + (($sm.Groups[1].Value -replace '[./]', '\') -replace '\\lua$', '') + '.lua'
            if (Test-Path (Join-Path $SrcRoot $modRel) -PathType Leaf) {
                $null = $found.Add($modRel)
            }
        }
        if ($text -match '(?:shared|assets[./]audio)[./]audio(?:_library)?') {
            $libRel = 'shared\audio.lua'
            if (Test-Path (Join-Path $SrcRoot $libRel) -PathType Leaf) {
                $null = $found.Add($libRel)
            }
            $bankMatches = [regex]::Matches($text, '\.(?:load|play|playClip)\s*\(\s*[''"](girl|fat|snake)[''"]')
            foreach ($bm in $bankMatches) {
                $bank = $bm.Groups[1].Value
                $bankDir = Join-Path $SrcRoot "assets\audio\$bank"
                if (Test-Path $bankDir -PathType Container) {
                    Get-ChildItem -Path $bankDir -Filter '*.wav' -File | ForEach-Object {
                        $null = $found.Add("assets\audio\$bank\$($_.Name)")
                    }
                }
            }
        }
    }
    return @($found)
}

function Sync-ArcadeGames {
    param([string]$ArcadeFolder)
    $gamesOut = Join-Path $ArcadeFolder 'games'
    if (Test-Path $gamesOut) {
        Remove-Item -Path $gamesOut -Recurse -Force
    }
    New-Item -ItemType Directory -Path $gamesOut -Force | Out-Null

    $arcadeFull = (Resolve-Path $ArcadeFolder).Path
    $gamesDir = Join-Path $srcDir 'games'
    $siblings = Get-ChildItem -Path $gamesDir -Directory |
        Where-Object {
            $_.FullName -ne $arcadeFull -and
            (Test-Path (Join-Path $_.FullName 'main.lua'))
        } |
        Sort-Object Name

    $manifestEntries = @()
    foreach ($g in $siblings) {
        $slug = $g.Name
        $title = Get-GameTitle -Folder $g.FullName
        $dest = Join-Path $gamesOut $slug
        New-Item -ItemType Directory -Path $dest -Force | Out-Null

        Get-ChildItem -Path $g.FullName -Force | Where-Object {
            $_.Name -notin @('.git', '.gitignore', 'plan.md') -and
            $_.Extension -notin @('.love', '.zip', '.md')
        } | ForEach-Object {
            Copy-Item -Path $_.FullName -Destination (Join-Path $dest $_.Name) -Recurse -Force
        }

        $manifestEntries += [PSCustomObject]@{ Slug = $slug; Title = $title }
    }
    $manifestLines = @('return {')
    foreach ($entry in ($manifestEntries | Sort-Object Title, Slug)) {
        $escapedTitle = $entry.Title.Replace('\', '\\').Replace('"', '\"')
        $manifestLines += "  { slug = `"$($entry.Slug)`", title = `"$escapedTitle`" },"
    }
    $manifestLines += '}'
    $manifestPath = Join-Path $gamesOut 'manifest.lua'
    [System.IO.File]::WriteAllLines($manifestPath, $manifestLines, (New-Object System.Text.UTF8Encoding($false)))
}

function Export-GameToR36H {
    param(
        [string]$Folder,
        [string]$Drive
    )

    $fullFolder = (Resolve-Path $Folder).Path
    if (-not (Test-Path (Join-Path $fullFolder 'main.lua'))) {
        throw "No main.lua found in $fullFolder"
    }

    if ((Split-Path $fullFolder -Leaf) -eq 'princess-arcade') {
        Sync-ArcadeGames -ArcadeFolder $fullFolder
    }

    $title = Get-GameTitle -Folder $fullFolder
    $safeName = ($title -replace '[\\/:*?"<>|]', '').Trim()
    if (-not $safeName) { $safeName = Split-Path $fullFolder -Leaf }

    $loveDir = "$Drive\love2d"
    $imagesDir = "$loveDir\images"
    $loveFileName = "$safeName.love"
    $destLove = Join-Path $loveDir $loveFileName

    $items = Get-ChildItem -Path $fullFolder -Force | Where-Object {
        $_.Name -notin @('cover.png', 'cover.jpg', '.git', '.gitignore') -and
        $_.Extension -notin @('.love', '.zip')
    }
    if ($items.Count -eq 0) {
        throw "No game files found in $fullFolder"
    }

    $sharedAssets = Get-ReferencedSharedAssets -GameFolder $fullFolder -SrcRoot $srcDir
    $runId = [Guid]::NewGuid().ToString('N')
    $tmpStage = Join-Path $env:TEMP ("r36h_stage_" + $runId)
    $tmpZip = Join-Path $env:TEMP ("r36h_port_" + $runId + '.zip')
    try {
        New-Item -ItemType Directory -Path $tmpStage -Force | Out-Null
        foreach ($item in $items) {
            Copy-Item -Path $item.FullName -Destination $tmpStage -Recurse -Force
        }
        foreach ($rel in $sharedAssets) {
            $src = Join-Path $srcDir $rel
            $dst = Join-Path $tmpStage $rel
            $dstDir = Split-Path $dst -Parent
            if (-not (Test-Path $dstDir)) {
                New-Item -ItemType Directory -Path $dstDir -Force | Out-Null
            }
            Copy-Item -Path $src -Destination $dst -Force
        }

        $stageItems = Get-ChildItem -Path $tmpStage -Force
        Compress-Archive -Path ($stageItems | ForEach-Object { $_.FullName }) -DestinationPath $tmpZip -Force
        Copy-Item -Path $tmpZip -Destination $destLove -Force
    } finally {
        if (Test-Path $tmpStage) { Remove-Item -Path $tmpStage -Recurse -Force }
        if (Test-Path $tmpZip) { Remove-Item -Path $tmpZip -Force }
    }

    $imageRelPath = ''
    $coverPng = Join-Path $fullFolder 'cover.png'
    $coverJpg = Join-Path $fullFolder 'cover.jpg'
    $coverSrc = if (Test-Path $coverPng) { $coverPng } elseif (Test-Path $coverJpg) { $coverJpg } else { $null }

    if ($coverSrc) {
        if (-not (Test-Path $imagesDir)) {
            New-Item -ItemType Directory -Path $imagesDir -Force | Out-Null
        }
        $ext = [System.IO.Path]::GetExtension($coverSrc).ToLower()
        $imgFileName = "$safeName-image$ext"
        Copy-Item -Path $coverSrc -Destination (Join-Path $imagesDir $imgFileName) -Force
        $imageRelPath = "./images/$imgFileName"
    }

    $gameListPath = Join-Path $loveDir 'gamelist.xml'
    Upsert-GameListEntry -GameListPath $gameListPath -LoveFileName $loveFileName -Title $title -ImageRelPath $imageRelPath

    Write-Output "Ported '$title' -> $destLove$(if ($imageRelPath) { ' (+ cover art)' })"
}

$drive = Find-EasyRomsDrive -Preferred $TargetDrive
$arcadeDir = Join-Path (Join-Path $srcDir 'games') 'princess-arcade'
if (-not (Test-Path (Join-Path $arcadeDir 'main.lua'))) {
    throw "Princess Arcade not found at $arcadeDir"
}
Export-GameToR36H -Folder $arcadeDir -Drive $drive
