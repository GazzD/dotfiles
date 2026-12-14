# 1. UTF-8 Encoding (Silent and robust)
try {
    [Console]::InputEncoding  = [System.Text.Encoding]::UTF8
    [Console]::OutputEncoding = [System.Text.Encoding]::UTF8
    $OutputEncoding = [System.Text.UTF8Encoding]::new($false)
    $null = chcp 65001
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

# Initialize Starship Prompt
if (Get-Command starship -CommandType Application -ErrorAction SilentlyContinue) {
    Invoke-Expression (&starship init powershell)
}
