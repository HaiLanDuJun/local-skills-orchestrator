[CmdletBinding()]
param(
    [string[]]$Roots = @(),
    [string]$Workspace = (Get-Location).Path,
    [switch]$Json,
    [switch]$IncludeAll
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "SilentlyContinue"

function Add-UniquePath {
    param([System.Collections.Generic.List[string]]$List, [string]$Path)
    if ([string]::IsNullOrWhiteSpace($Path)) { return }
    try { $resolved = (Resolve-Path -LiteralPath $Path -ErrorAction Stop).Path } catch { return }
    if (-not ($List | Where-Object { $_.Equals($resolved, [System.StringComparison]::OrdinalIgnoreCase) })) {
        $List.Add($resolved)
    }
}

function Test-SkippedDirectory {
    param([string]$Path)
    return $Path -match '\\(node_modules|\.git|AppData\\Local\\Temp|\.cache|target|dist|build|__pycache__)(\\|$)'
}

function Get-SkillRootsSafe {
    param([string]$Root, [int]$MaxDepth = 6)
    if (-not (Test-Path -LiteralPath $Root)) { return }
    $pending = [System.Collections.Generic.Stack[object]]::new()
    $pending.Push([PSCustomObject]@{ Path = (Resolve-Path -LiteralPath $Root).Path; Depth = 0 })
    while ($pending.Count -gt 0) {
        $current = $pending.Pop()
        if (Test-SkippedDirectory $current.Path) { continue }
        foreach ($entry in (Get-ChildItem -LiteralPath $current.Path -Directory -Force)) {
            if (($entry.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -ne 0) { continue }
            if (Test-SkippedDirectory $entry.FullName) { continue }
            if ($entry.Name -ieq "skills") {
                $entry.FullName
                continue
            }
            if ($current.Depth -lt $MaxDepth) {
                $pending.Push([PSCustomObject]@{ Path = $entry.FullName; Depth = $current.Depth + 1 })
            }
        }
    }
}

function Get-SkillFilesSafe {
    param([string]$Root)
    if (-not (Test-Path -LiteralPath $Root)) { return }
    $pending = [System.Collections.Generic.Stack[string]]::new()
    $pending.Push((Resolve-Path -LiteralPath $Root).Path)
    while ($pending.Count -gt 0) {
        $current = $pending.Pop()
        if (Test-SkippedDirectory $current) { continue }
        foreach ($entry in (Get-ChildItem -LiteralPath $current -Force)) {
            if ($entry.PSIsContainer) {
                if (($entry.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -ne 0) { continue }
                if (-not (Test-SkippedDirectory $entry.FullName)) { $pending.Push($entry.FullName) }
            } elseif ($entry.Name -eq "SKILL.md") {
                $entry
            }
        }
    }
}

function Get-Scalar {
    param([string]$Value)
    if ($null -eq $Value) { return "" }
    $value = $Value.Trim()
    if (($value.StartsWith('"') -and $value.EndsWith('"')) -or ($value.StartsWith("'") -and $value.EndsWith("'"))) {
        return $value.Substring(1, $value.Length - 2)
    }
    return $value
}

function Read-SkillMetadata {
    param([System.IO.FileInfo]$File)
    $content = [System.IO.File]::ReadAllText($File.FullName)
    $frontmatter = [regex]::Match($content, '(?s)\A---\s*(.*?)\s*---')
    if (-not $frontmatter.Success) {
        return [PSCustomObject]@{ Valid = $false; Name = $File.Directory.Name; Description = ""; Body = $content }
    }
    $header = $frontmatter.Groups[1].Value
    $nameMatch = [regex]::Match($header, '(?m)^name:\s*(.+?)\s*$')
    $descriptionMatch = [regex]::Match($header, '(?m)^description:\s*(.+?)\s*$')
    [PSCustomObject]@{
        Valid = $nameMatch.Success -and $descriptionMatch.Success
        Name = if ($nameMatch.Success) { Get-Scalar $nameMatch.Groups[1].Value } else { $File.Directory.Name }
        Description = if ($descriptionMatch.Success) { Get-Scalar $descriptionMatch.Groups[1].Value } else { "" }
        Body = $content.Substring($frontmatter.Length)
    }
}

function Get-TermScore {
    param([string]$Text, [hashtable]$Terms, [System.Collections.Generic.List[string]]$Signals)
    $score = 0
    foreach ($term in $Terms.Keys) {
        $count = [regex]::Matches($Text, [regex]::Escape($term), [System.Text.RegularExpressions.RegexOptions]::IgnoreCase).Count
        if ($count -gt 0) {
            $score += $Terms[$term] * [Math]::Min($count, 2)
            if ($null -ne $Signals) { $Signals.Add($term) }
        }
    }
    return $score
}

$domainTerms = [ordered]@{
    frontend = @("frontend", "front-end", "website", "web", "ui", "ux", "css", "html", "astro", "react", "vue", "svelte", "responsive", "accessibility", "animation", "gsap", "layout", "typography")
    backend = @("backend", "back-end", "server", "spring boot", "node api", "controller", "service layer", "gateway", "authentication", "jwt")
    database = @("database", "sql", "schema", "migration", "mysql", "postgresql", "orm", "mybatis", "index", "data model")
    api = @("api", "rest", "graphql", "openapi", "request", "response", "webhook", "integration")
    testing = @("test", "testing", "unit", "integration", "e2e", "playwright", "coverage", "regression")
    devops = @("devops", "ci/cd", "docker", "deployment", "infrastructure", "nginx", "cdn", "monitoring")
    seo = @("seo", "json-ld", "structured data", "sitemap", "hreflang", "search visibility", "geo")
    documentation = @("documentation", "readme", "manual", "api docs", "requirements", "changelog", "handoff")
    security = @("security", "auth", "permission", "secret", "vulnerability", "threat", "compliance")
    data = @("analytics", "events", "dashboard", "reporting", "etl", "metrics", "data")
    product = @("product", "conversion", "content", "onboarding", "pricing", "user flow", "customer experience")
    research = @("research", "look up", "search", "comparison", "sources", "current information")
}

$positiveTerms = @{
    "frontend" = 6; "front-end" = 6; "backend" = 6; "back-end" = 6; "database" = 5; "api" = 4
    "testing" = 5; "devops" = 5; "documentation" = 4; "security" = 5; "seo" = 4; "data" = 3
    "product" = 3; "research" = 3; "spring boot" = 5; "mybatis" = 5; "docker" = 4; "playwright" = 4
}

$searchRoots = [System.Collections.Generic.List[string]]::new()
foreach ($root in @(
    (Join-Path $HOME ".claude\skills"), (Join-Path $HOME ".codex\skills"), (Join-Path $HOME ".agents\skills"),
    (Join-Path $HOME ".kiro\skills"), (Join-Path $Workspace ".claude\skills"), (Join-Path $Workspace ".codex\skills"),
    (Join-Path $Workspace ".agents\skills"), (Join-Path $Workspace "skills")
) + $Roots) {
    Add-UniquePath -List $searchRoots -Path $root
}
foreach ($discoveryRoot in @($HOME, $Workspace)) {
    foreach ($skillRoot in (Get-SkillRootsSafe -Root $discoveryRoot)) {
        Add-UniquePath -List $searchRoots -Path $skillRoot
    }
}

$files = [System.Collections.Generic.List[System.IO.FileInfo]]::new()
foreach ($root in $searchRoots) { Get-SkillFilesSafe -Root $root | ForEach-Object { $files.Add($_) } }

$byName = @{}
$invalidFiles = [System.Collections.Generic.List[string]]::new()
foreach ($file in ($files | Sort-Object FullName -Unique)) {
    $metadata = Read-SkillMetadata -File $file
    if (-not $metadata.Valid) { $invalidFiles.Add($file.FullName) }
    $headerText = "$($metadata.Name) $($metadata.Description)"
    $bodyText = "$headerText $($metadata.Body)"
    $signals = [System.Collections.Generic.List[string]]::new()
    $score = (Get-TermScore -Text $headerText -Terms $positiveTerms -Signals $signals) * 2
    $score += Get-TermScore -Text $metadata.Body -Terms $positiveTerms
    $domains = [System.Collections.Generic.List[string]]::new()
    foreach ($domain in $domainTerms.Keys) {
        foreach ($term in $domainTerms[$domain]) {
            if ($bodyText -match [regex]::Escape($term)) {
                if (-not $domains.Contains($domain)) { $domains.Add($domain) }
                break
            }
        }
    }
    if (-not $byName.ContainsKey($metadata.Name)) {
        $byName[$metadata.Name] = [PSCustomObject]@{
            Name = $metadata.Name; Description = $metadata.Description; Score = $score
            Domains = [System.Collections.Generic.List[string]]::new()
            Signals = [System.Collections.Generic.List[string]]::new()
            Paths = [System.Collections.Generic.List[string]]::new(); Valid = $metadata.Valid
        }
    }
    $entry = $byName[$metadata.Name]
    $entry.Paths.Add($file.FullName)
    if ($score -gt $entry.Score) { $entry.Score = $score; $entry.Description = $metadata.Description }
    $entry.Valid = $entry.Valid -and $metadata.Valid
    foreach ($domain in $domains) { if (-not $entry.Domains.Contains($domain)) { $entry.Domains.Add($domain) } }
    foreach ($signal in $signals) { if (-not $entry.Signals.Contains($signal)) { $entry.Signals.Add($signal) } }
}

$allSkills = @($byName.Values | Sort-Object Name | ForEach-Object {
    [PSCustomObject]@{
        Name = $_.Name; Description = $_.Description; Score = $_.Score
        Domains = @($_.Domains | Sort-Object); Signals = @($_.Signals | Sort-Object)
        Paths = @($_.Paths | Sort-Object); Valid = $_.Valid
    }
})
$result = [PSCustomObject]@{
    ScannedAt = (Get-Date).ToUniversalTime().ToString("o")
    SearchRoots = @($searchRoots); SkillFileCount = @($files | Sort-Object FullName -Unique).Count
    UniqueSkillCount = $allSkills.Count; InvalidSkillFileCount = $invalidFiles.Count
    InvalidSkillFiles = @($invalidFiles | Sort-Object -Unique)
    Skills = if ($IncludeAll) { $allSkills } else { @($allSkills | Where-Object { $_.Score -gt 0 }) }
}

if ($Json) { $result | ConvertTo-Json -Depth 8 }
else {
    $result | Select-Object ScannedAt, SkillFileCount, UniqueSkillCount, InvalidSkillFileCount | Format-List
    $result.Skills | Select-Object Name, Score, Domains, Signals, Description | Format-Table -Wrap -AutoSize
}
