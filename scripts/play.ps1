param(
    [Parameter(Position = 0)]
    [string]$Game
)

$ErrorActionPreference = 'Stop'
$loveExe = 'C:\Program Files\LOVE\love.exe'
$rootDir = Split-Path $PSScriptRoot -Parent
$srcDir = Join-Path $rootDir 'src'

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

function Invoke-LoveGame {
    param(
        [string]$LoveExe,
        [string]$GameFolder,
        [string]$SrcRoot
    )
    $sharedAssets = Get-ReferencedSharedAssets -GameFolder $GameFolder -SrcRoot $SrcRoot
    if ($sharedAssets.Count -eq 0) {
        Start-Process -FilePath $LoveExe -ArgumentList "`"$GameFolder`"" -Wait -WindowStyle Normal
        return
    }

    $tmpStage = Join-Path $env:TEMP ("r36h_play_" + [Guid]::NewGuid().ToString('N'))
    try {
        New-Item -ItemType Directory -Path $tmpStage -Force | Out-Null
        $items = Get-ChildItem -Path $GameFolder -Force | Where-Object {
            $_.Name -notin @('cover.png', 'cover.jpg', '.git', '.gitignore') -and
            $_.Extension -notin @('.love', '.zip')
        }
        foreach ($item in $items) {
            Copy-Item -Path $item.FullName -Destination $tmpStage -Recurse -Force
        }
        foreach ($rel in $sharedAssets) {
            $src = Join-Path $SrcRoot $rel
            $dst = Join-Path $tmpStage $rel
            $dstDir = Split-Path $dst -Parent
            if (-not (Test-Path $dstDir)) {
                New-Item -ItemType Directory -Path $dstDir -Force | Out-Null
            }
            Copy-Item -Path $src -Destination $dst -Force
        }
        Start-Process -FilePath $LoveExe -ArgumentList "`"$tmpStage`"" -Wait -WindowStyle Normal
    } finally {
        if (Test-Path $tmpStage) { Remove-Item -Path $tmpStage -Recurse -Force }
    }
}

function Get-Games {
    $gamesDir = Join-Path $srcDir 'games'
    if (-not (Test-Path $gamesDir)) { return @() }
    Get-ChildItem -Path $gamesDir -Directory |
        Where-Object { Test-Path (Join-Path $_.FullName 'main.lua') } |
        Sort-Object Name
}

function Sync-PrincessArcade {
    param(
        [System.IO.DirectoryInfo]$ArcadeGame,
        [array]$AllGames
    )
    $gamesOut = Join-Path $ArcadeGame.FullName 'games'
    if (Test-Path $gamesOut) { Remove-Item -Path $gamesOut -Recurse -Force }
    New-Item -ItemType Directory -Path $gamesOut -Force | Out-Null
    $manifestEntries = @()
    foreach ($sib in ($AllGames | Where-Object { $_.Name -ne 'princess-arcade' })) {
        $dest = Join-Path $gamesOut $sib.Name
        New-Item -ItemType Directory -Path $dest -Force | Out-Null
        Get-ChildItem -Path $sib.FullName -Force | Where-Object {
            $_.Name -notin @('.git', '.gitignore', 'plan.md') -and
            $_.Extension -notin @('.love', '.zip', '.md')
        } | ForEach-Object {
            Copy-Item -Path $_.FullName -Destination (Join-Path $dest $_.Name) -Recurse -Force
        }
        $title = $sib.Name
        $confPath = Join-Path $sib.FullName 'conf.lua'
        if (Test-Path $confPath) {
            $c = Get-Content -Path $confPath -Raw -Encoding UTF8
            if ($c -match 't\.window\.title\s*=\s*["'']([^"'']+)["'']') {
                $title = ($Matches[1] -replace '\s*\(R36H\)\s*$', '').Trim()
            }
        }
        $manifestEntries += [PSCustomObject]@{ Slug = $sib.Name; Title = $title }
    }
    $manifestLines = @('return {')
    foreach ($entry in ($manifestEntries | Sort-Object Title, Slug)) {
        $escapedTitle = $entry.Title.Replace('\', '\\').Replace('"', '\"')
        $manifestLines += "  { slug = `"$($entry.Slug)`", title = `"$escapedTitle`" },"
    }
    $manifestLines += '}'
    [System.IO.File]::WriteAllLines((Join-Path $gamesOut 'manifest.lua'), $manifestLines, (New-Object System.Text.UTF8Encoding($false)))
}

function Draw-Menu {
    param(
        [array]$Games,
        [int]$SelectedIndex,
        [string]$StatusMessage = ''
    )

    Clear-Host
    Write-Host ''
    Write-Host '  ╭──────────────────────────────────────────╮' -ForegroundColor DarkMagenta
    Write-Host '  │      ' -NoNewline -ForegroundColor DarkMagenta
    Write-Host 'R36H GAMES LAUNCHER' -NoNewline -ForegroundColor Magenta
    Write-Host '  ·  ' -NoNewline -ForegroundColor DarkGray
    Write-Host 'LÖVE2D' -NoNewline -ForegroundColor Cyan
    Write-Host '      │' -ForegroundColor DarkMagenta
    Write-Host '  ╰──────────────────────────────────────────╯' -ForegroundColor DarkMagenta
    Write-Host ''

    if ($Games.Count -eq 0) {
        Write-Host '    No games found (folders with main.lua).' -ForegroundColor Yellow
        Write-Host ''
        Write-Host '    Press any key to exit...' -ForegroundColor DarkGray
        return
    }

    for ($i = 0; $i -lt $Games.Count; $i++) {
        $num = $i + 1
        $name = $Games[$i].Name
        if ($i -eq $SelectedIndex) {
            Write-Host "  ❯ " -NoNewline -ForegroundColor Magenta
            Write-Host " $num. $name " -ForegroundColor Black -BackgroundColor Cyan
        } else {
            Write-Host "     " -NoNewline
            Write-Host "$num. " -NoNewline -ForegroundColor DarkGray
            Write-Host $name -ForegroundColor White
        }
    }

    Write-Host ''
    Write-Host '  ────────────────────────────────────────────' -ForegroundColor DarkGray
    Write-Host '   ↑/↓' -NoNewline -ForegroundColor Cyan
    Write-Host ' Move   ' -NoNewline -ForegroundColor DarkGray
    Write-Host 'Enter' -NoNewline -ForegroundColor Cyan
    Write-Host ' Play   ' -NoNewline -ForegroundColor DarkGray
    Write-Host '1-9' -NoNewline -ForegroundColor Cyan
    Write-Host ' Quick Pick' -ForegroundColor DarkGray
    Write-Host '   P' -NoNewline -ForegroundColor Green
    Write-Host ' Deploy Princess Arcade to R36H   ' -NoNewline -ForegroundColor DarkGray
    Write-Host 'Q/Esc' -NoNewline -ForegroundColor Cyan
    Write-Host ' Quit' -ForegroundColor DarkGray

    if ($StatusMessage) {
        Write-Host ''
        Write-Host "   $StatusMessage" -ForegroundColor Yellow
    }
}

if ($Game) {
    $games = @(Get-Games)
    $target = $games | Where-Object { $_.Name -ieq $Game } | Select-Object -First 1
    if (-not $target) {
        Write-Host "Game not found: $Game" -ForegroundColor Red
        if ($games.Count -gt 0) {
            Write-Host ('Available games: ' + (($games | ForEach-Object { $_.Name }) -join ', ')) -ForegroundColor Yellow
        }
        exit 1
    }
    if (-not (Test-Path $loveExe)) {
        Write-Host "LÖVE not found at: $loveExe" -ForegroundColor Red
        exit 1
    }
    if ($target.Name -eq 'princess-arcade') {
        Write-Host 'Syncing games into Princess Arcade...' -ForegroundColor Cyan
        Sync-PrincessArcade -ArcadeGame $target -AllGames $games
    }
    Write-Host "Launching $($target.Name)..." -ForegroundColor Cyan
    Invoke-LoveGame -LoveExe $loveExe -GameFolder $target.FullName -SrcRoot $srcDir
    return
}

$originalCursorVisible = $true
try {
    $originalCursorVisible = [Console]::CursorVisible
    [Console]::CursorVisible = $false
} catch {}

try {
    [Console]::OutputEncoding = [System.Text.Encoding]::UTF8
    $selected = 0
    $status = ''

    while ($true) {
        $games = @(Get-Games)
        if ($games.Count -eq 0) {
            Draw-Menu -Games $games -SelectedIndex 0
            $null = [Console]::ReadKey($true)
            break
        }
        if ($selected -ge $games.Count) {
            $selected = $games.Count - 1
        }

        Draw-Menu -Games $games -SelectedIndex $selected -StatusMessage $status
        $status = ''

        $key = [Console]::ReadKey($true)
        $launchIndex = -1
        $portAction = ''

        switch ($key.Key) {
            'UpArrow'   { $selected = ($selected - 1 + $games.Count) % $games.Count }
            'DownArrow' { $selected = ($selected + 1) % $games.Count }
            'W'         { $selected = ($selected - 1 + $games.Count) % $games.Count }
            'S'         { $selected = ($selected + 1) % $games.Count }
            'K'         { $selected = ($selected - 1 + $games.Count) % $games.Count }
            'J'         { $selected = ($selected + 1) % $games.Count }
            'Enter'     { $launchIndex = $selected }
            'Spacebar'  { $launchIndex = $selected }
            'P'         { $portAction = 'one' }
            'A'         { $portAction = 'all' }
            'Escape'    { return }
            'Q'         { return }
            default {
                $ch = $key.KeyChar
                if ($ch -ge '1' -and $ch -le '9') {
                    $idx = [int]$ch - [int][char]'1'
                    if ($idx -lt $games.Count) {
                        $selected = $idx
                        $launchIndex = $idx
                    }
                }
            }
        }

        if ($portAction) {
            $portScript = Join-Path $PSScriptRoot 'port-to-r36h.ps1'
            if (-not (Test-Path $portScript)) {
                $status = "Port script not found: $portScript"
                continue
            }
            try {
                Draw-Menu -Games $games -SelectedIndex $selected -StatusMessage 'Deploying Princess Arcade to R36H SD card...'
                $out = & $portScript
                $status = ($out -join ' ')
            } catch {
                $status = "Port failed: $($_.Exception.Message)"
            }
            continue
        }

        if ($launchIndex -ge 0) {
            $game = $games[$launchIndex]
            if (-not (Test-Path $loveExe)) {
                $status = "LÖVE not found at: $loveExe"
                continue
            }
            if ($game.Name -eq 'princess-arcade') {
                Draw-Menu -Games $games -SelectedIndex $selected -StatusMessage 'Syncing games into Princess Arcade...'
                Sync-PrincessArcade -ArcadeGame $game -AllGames $games
            }
            Draw-Menu -Games $games -SelectedIndex $selected -StatusMessage "Launching $($game.Name)..."
            Invoke-LoveGame -LoveExe $loveExe -GameFolder $game.FullName -SrcRoot $srcDir
        }
    }
} finally {
    try { [Console]::CursorVisible = $originalCursorVisible } catch {}
    Write-Host ''
}
