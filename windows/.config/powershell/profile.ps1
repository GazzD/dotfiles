# 1. UTF-8 Encoding (Silent and robust)
try {
    [Console]::InputEncoding  = [System.Text.Encoding]::UTF8
    [Console]::OutputEncoding = [System.Text.Encoding]::UTF8
    $OutputEncoding = [System.Text.UTF8Encoding]::new($false)
} catch {}

Clear-Host

# 2. Custom Aliases & Functions
# Enhanced 'll' (Emulates Linux detailed list, including hidden files)
function ll { Get-ChildItem -Force | Format-Table }

# Open the Zen Browser
function zen {
    Start-Process "C:\Program Files\Zen Browser\zen.exe"
}

# Edit the real profile script inside the custom .config directory dynamically
function edit-profile {
    zed "$HOME\.config\powershell\profile.ps1"
}

# Create a symbolic link from $target to $link
function make-link ($target, $link) {
    sudo pwsh -c "New-Item -Path '$link' -ItemType SymbolicLink -Value '$target'"
}

# Unix-like 'which' to find the path of a command
function which {
    param(
        [Parameter(Mandatory, ValueFromRemainingArguments)]
        [string[]]$Command
    )
    foreach ($cmd in $Command) {
        $found = Get-Command $cmd -ErrorAction SilentlyContinue
        if ($found.Path) { $found.Path } else { $found.Name }
    }
}

# Yazi integration (Moves to the current directory after exiting)
function y {
    $tmp = (New-TemporaryFile).FullName
    yazi.exe @args --cwd-file="$tmp"
    if (Test-Path $tmp) {
        $cwd = Get-Content -Path $tmp -Raw -Encoding UTF8
        if ($cwd -and $cwd -ne $PWD.Path -and (Test-Path -LiteralPath $cwd -PathType Container)) {
            Set-Location -LiteralPath $cwd
        }
        Remove-Item -Path $tmp -Force
    }
}

# 3. Third-party CLI Initializations

# Launch Fastfetch
if (Get-Command fastfetch -CommandType Application -ErrorAction SilentlyContinue) {
    fastfetch -c "$HOME\.config\fastfetch\config.jsonc"
}

# Initialize mise (Version Manager)
if (Get-Command mise -CommandType Application -ErrorAction SilentlyContinue) {
    (& mise activate pwsh) | Out-String | Invoke-Expression
}

# Starship config is shared with Linux (linux/.config/starship.toml in the dotfiles repo).
# The repo root is resolved from the ~/.config/powershell link, so it survives moving the repo.
$dotfiles = (Get-Item "$HOME\.config\powershell" -ErrorAction SilentlyContinue).Target
if ($dotfiles) {
    $starshipConfig = Join-Path ($dotfiles -replace '[\\/]+$', '') '..\..\..\linux\.config\starship.toml'
    if (Test-Path $starshipConfig) { $env:STARSHIP_CONFIG = [IO.Path]::GetFullPath($starshipConfig) }
}
Remove-Variable dotfiles, starshipConfig -ErrorAction SilentlyContinue

# Initialize Starship Prompt
# The init script is cached and only regenerated when the starship.exe version or
# path changes (prompt config changes in starship.toml do NOT need a regeneration).
$starship = Get-Command starship -CommandType Application -ErrorAction SilentlyContinue
if ($starship) {
    $starshipInit = "$HOME\.cache\starship\init.ps1"
    $starshipTag  = "# starship $($starship.Version) $($starship.Source)"
    if (-not (Test-Path $starshipInit) -or (Get-Content $starshipInit -TotalCount 1) -ne $starshipTag) {
        $null = New-Item -ItemType Directory -Force -Path (Split-Path $starshipInit)
        @($starshipTag) + (& $starship.Source init powershell --print-full-init) | Set-Content -Path $starshipInit -Encoding utf8
    }
    . $starshipInit
}
Remove-Variable starship, starshipInit, starshipTag -ErrorAction SilentlyContinue
