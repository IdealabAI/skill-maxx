<#
.SYNOPSIS
This script installs repository skills for Codex and Claude Code.
.DESCRIPTION
This script requires Windows PowerShell 5.1 or later. No administrator access is required.
.PARAMETER Skills
The selection accepts skill names as an array or a comma-separated string.
Available skills include echo, progress-reporting, and spec-maxx-refine.
The default value, all, discovers every skill folder in the repository.
.EXAMPLE
 .\scripts\install.ps1 -Skills spec-maxx-refine -ProjectPath 'C:\Code\My Project'
.EXAMPLE
 .\scripts\install.ps1 -Skills echo,progress-reporting,spec-maxx-refine -Scope global
#>
[CmdletBinding()]
param(
    [ValidateSet('codex', 'claude-code', 'both')][string]$Agent = 'both',
    [ValidateSet('project', 'global')][string]$Scope = 'project',
    [string[]]$Skills = @('all'),
    [string]$ProjectPath = (Get-Location).Path,
    [switch]$Preview,
    [switch]$Replace
)
$ErrorActionPreference = 'Stop'

function Convert-AgentString([string]$Value) {
    # After removing supported escape pairs, any remaining backslash is invalid.
    if (($Value -creplace '\\["\\]', '').Contains('\')) { throw 'Unsupported TOML string escape.' }
    return $Value -creplace '\\(["\\])', '$1'
}

function ConvertTo-AgentMarkdown([string]$Content, [string]$Skill) {
    $fields = @{}
    $required = @('name', 'description', 'developer_instructions')
    $body = New-Object Text.StringBuilder
    $multiline = $false
    foreach ($line in ($Content -split '\r?\n')) {
        if ($line -cmatch '[\x00-\x08\x0b-\x1f\x7f]') { throw 'Unexpected control character.' }
        if ($multiline) {
            if ($line -cmatch '^([ \t]*)"""[ \t]*(?:#.*)?$') {
                $fields['developer_instructions'] = $body.ToString() + $Matches[1]
                $multiline = $false
            } else {
                if ($line.Contains('"""')) { throw 'The closing triple quotes must occupy their own line.' }
                $null = $body.Append((Convert-AgentString $line)).Append("`n")
            }
            continue
        }
        if ($line -cmatch '^[ \t]*(?:#.*)?$') { continue }
        if ($line -cnotmatch '^[ \t]*([A-Za-z0-9_-]+)[ \t]*=[ \t]*(.*)$') { throw "Expected a field assignment in '$line'." }
        $key = $Matches[1]
        $value = $Matches[2]
        if ($required -cnotcontains $key) { throw "Unsupported field '$key'." }
        if ($fields.ContainsKey($key)) { throw "Duplicate field '$key'." }
        if ($key -ceq 'developer_instructions' -and $value -ceq '"""') {
            $multiline = $true
        } else {
            if ($value -cnotmatch '^"((?:[^"\\]|\\.)*)"[ \t]*(?:#.*)?$') { throw "Expected a double-quoted string for '$key'." }
            $fields[$key] = Convert-AgentString $Matches[1]
        }
    }
    if ($multiline) { throw 'Unterminated developer_instructions string.' }
    foreach ($key in $required) {
        if ([string]$fields[$key] -cnotmatch '[^ \t\n]') { throw "Missing or empty field '$key'." }
    }
    if (-not [string]::Equals($fields.name, $Skill, [StringComparison]::Ordinal)) { throw "The name must match the skill directory '$Skill'." }
    $description = $fields.description.Replace("'", "''")
    $markdown = "---`nname: '$Skill'`ndescription: '$description'`n---`n`n" + $fields.developer_instructions
    if (-not $markdown.EndsWith("`n")) { $markdown += "`n" }
    return $markdown
}

function Assert-NoLinks([string]$Path) {
    $cursor = [IO.Path]::GetFullPath($Path)
    while ($cursor) {
        $item = Get-Item -LiteralPath $cursor -Force -ErrorAction SilentlyContinue
        if ($null -ne $item) {
            if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) {
                throw "Links and junctions are not supported: $cursor"
            }
        }
        $parent = [IO.Directory]::GetParent($cursor)
        if ($null -eq $parent) { break }
        $cursor = $parent.FullName
    }
}

function Get-TreeEntries([string]$Path) {
    foreach ($item in Get-ChildItem -LiteralPath $Path -Force) {
        if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) {
            throw "Links and junctions are not supported: $($item.FullName)"
        }
        $item
        if ($item.PSIsContainer) { Get-TreeEntries $item.FullName }
    }
}

function Get-TreeSignature([string]$Path) {
    $root = (Get-Item -LiteralPath $Path).FullName.TrimEnd('\', '/')
    $lines = @(Get-TreeEntries $root | ForEach-Object {
        $relative = $_.FullName.Substring($root.Length + 1)
        if ($_.PSIsContainer) { "D:$relative" }
        else { "F:${relative}:$((Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash)" }
    } | Sort-Object)
    return ($lines -join "`n")
}

function Get-InstallOperation([string]$Source, [string]$Destination, [string]$TreeSignature, [byte[]]$Bytes) {
    if ($Destination.StartsWith($sourceRoot + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase) -or
        $sourceRoot.StartsWith($Destination + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase) -or
        $Destination -eq $sourceRoot) { throw 'Source and destination skill trees must not overlap.' }
    Assert-NoLinks $Destination
    $root = Split-Path -Parent $Destination
    $cursor = $root
    while ($cursor -and -not (Test-Path -LiteralPath $cursor)) { $cursor = Split-Path -Parent $cursor }
    if (-not (Test-Path -LiteralPath $cursor -PathType Container)) { throw "A destination parent is not a directory: $cursor" }
    $unchanged = $false
    if (Test-Path -LiteralPath $Destination) {
        if ($null -eq $Bytes) {
            if (-not (Test-Path -LiteralPath $Destination -PathType Container)) { throw "The destination is not a directory: $Destination" }
            $unchanged = (Get-TreeSignature $Destination) -ceq $TreeSignature
        } else {
            if (-not (Test-Path -LiteralPath $Destination -PathType Leaf)) { throw "The destination is not a file: $Destination" }
            $unchanged = [Convert]::ToBase64String([IO.File]::ReadAllBytes($Destination)) -ceq [Convert]::ToBase64String($Bytes)
        }
        if (-not $unchanged -and -not $Replace) { throw "Different content exists at $Destination. Use -Replace to replace it." }
    }
    return [pscustomobject]@{ Source = $Source; Root = $root; Destination = $Destination; Unchanged = $unchanged; Bytes = $Bytes }
}

try {
    if ($Scope -eq 'global' -and $PSBoundParameters.ContainsKey('ProjectPath')) {
        throw '-ProjectPath cannot be combined with global scope.'
    }
    $sourceRoot = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '../skills'))
    Assert-NoLinks $sourceRoot
    if (-not (Test-Path -LiteralPath $sourceRoot -PathType Container)) { throw "Missing skills directory: $sourceRoot" }
    $Skills = @($Skills | ForEach-Object { $_.Split(',') })
    if ($Skills.Count -eq 1 -and $Skills[0] -eq 'all') {
        $Skills = @(Get-ChildItem -LiteralPath $sourceRoot -Directory | Select-Object -ExpandProperty Name)
    }
    if ($Skills.Count -eq 0) { throw 'Select at least one skill.' }
    $Skills = @($Skills | Select-Object -Unique)
    $base = if ($Scope -eq 'global') { $env:USERPROFILE } else { $ProjectPath }
    if ([string]::IsNullOrWhiteSpace($base)) { throw 'The target project or USERPROFILE must be set.' }
    $base = [IO.Path]::GetFullPath($base)
    Assert-NoLinks $base
    if (-not (Test-Path -LiteralPath $base -PathType Container)) { throw "The target project or home directory must exist: $base" }
    $agents = if ($Agent -eq 'both') { @('codex', 'claude-code') } else { @($Agent) }
    $operations = @()
    $utf8 = New-Object Text.UTF8Encoding($false, $true)
    foreach ($skill in $Skills) {
        if ($skill -cnotmatch '^[a-z0-9]+(-[a-z0-9]+)*$' -or $skill.Length -gt 64) { throw "Invalid skill name: $skill" }
        $source = Join-Path $sourceRoot $skill
        Assert-NoLinks $source
        $entry = Join-Path $source 'SKILL.md'
        if (-not (Test-Path -LiteralPath $entry -PathType Leaf)) { throw "Unknown or incomplete skill: $skill" }
        $content = Get-Content -LiteralPath $entry -Raw
        # The portable header can include an indented metadata map after the description.
        $requiredFields = '\A---\r?\nname: ' + [regex]::Escape($skill) + '\r?\ndescription: [^\r\n]+\r?\n'
        $mapEntry = '[^ \t\r\n:][^\r\n]*?:[ \t]+\S[^\r\n]*\r?\n'
        $metadata = 'metadata:[ \t]*\r?\n(?<indent> +)' + $mapEntry + '(?:\k<indent>' + $mapEntry + ')*'
        if ($content -cnotmatch ($requiredFields + '(?:' + $metadata + ')?---(?:\r?\n|$)')) {
            throw "Invalid skill metadata: $entry"
        }
        $signature = Get-TreeSignature $source
        $definition = Join-Path $source 'AGENT.toml'
        $hasAgent = Test-Path -LiteralPath $definition
        if ($hasAgent) {
            try {
                $toml = [IO.File]::ReadAllBytes($definition)
                $markdown = ConvertTo-AgentMarkdown ($utf8.GetString($toml)) $skill
                $claudeBytes = $utf8.GetBytes($markdown)
            } catch { throw "Invalid agent definition at '$definition'. $($_.Exception.Message)" }
        }
        foreach ($targetAgent in $agents) {
            $relativeRoot = if ($targetAgent -eq 'codex') { '.agents/skills' } else { '.claude/skills' }
            $operations += Get-InstallOperation $source (Join-Path $base "$relativeRoot/$skill") $signature
            if ($hasAgent) {
                if ($targetAgent -eq 'codex') {
                    $operations += Get-InstallOperation $definition (Join-Path $base ".codex/agents/$skill.toml") -Bytes $toml
                } else {
                    $operations += Get-InstallOperation $definition (Join-Path $base ".claude/agents/$skill.md") -Bytes $claudeBytes
                }
            }
        }
    }
    foreach ($op in $operations) {
        if ($op.Unchanged) { Write-Output "Unchanged: $($op.Destination)"; continue }
        if ($Preview) { Write-Output "Would install: $($op.Destination)"; continue }
        Assert-NoLinks $op.Destination
        New-Item -ItemType Directory -Path $op.Root -Force | Out-Null
        $stage = Join-Path $op.Root ('.skill-stage-' + [guid]::NewGuid().ToString('N'))
        $backup = Join-Path $op.Root ('.skill-backup-' + [guid]::NewGuid().ToString('N'))
        $committed = $false
        try {
            if ($null -eq $op.Bytes) { Copy-Item -LiteralPath $op.Source -Destination $stage -Recurse -Force }
            else { [IO.File]::WriteAllBytes($stage, $op.Bytes) }
            if (Test-Path -LiteralPath $op.Destination) { Move-Item -LiteralPath $op.Destination -Destination $backup }
            try { Move-Item -LiteralPath $stage -Destination $op.Destination }
            catch {
                if (Test-Path -LiteralPath $backup) { Move-Item -LiteralPath $backup -Destination $op.Destination }
                throw
            }
            $committed = $true
            Write-Output "Installed: $($op.Destination)"
        }
        finally {
            foreach ($temporary in @($stage, $backup)) {
                # Only remove generated direct children of the validated destination root.
                if ((Split-Path -Parent ([IO.Path]::GetFullPath($temporary))) -ne $op.Root) { throw 'Unsafe cleanup path.' }
                if (Test-Path -LiteralPath $temporary) {
                    Assert-NoLinks $temporary
                    if (Test-Path -LiteralPath $temporary -PathType Container) { $null = @(Get-TreeEntries $temporary) }
                    if ($temporary -eq $backup -and -not $committed) {
                        Write-Warning "Recovery copy retained at $backup"
                    } else { Remove-Item -LiteralPath $temporary -Recurse -Force }
                }
            }
        }
    }
    exit 0
}
catch {
    [Console]::Error.WriteLine("Installation failed: $($_.Exception.Message)")
    exit 1
}
