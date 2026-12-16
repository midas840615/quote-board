# 견적 현황판 스킬 설치: 이 폴더를 AI 도구의 스킬 폴더에 넣고 바탕화면\견적현황판 작업 폴더를 만든다.
# Claude: %USERPROFILE%\.claude\skills\quote-board
# Codex · Antigravity · Gemini CLI: %USERPROFILE%\.agents\skills\quote-board
# 다시 실행하면 스킬 폴더만 새 판으로 바꾼다(작업 폴더의 현황판은 그대로).
$ErrorActionPreference = 'Stop'
$name = 'quote-board'
$src  = $PSScriptRoot
$home_ = if ($env:QB_HOME) { $env:QB_HOME } else { $env:USERPROFILE }
try {
  if (-not (Test-Path (Join-Path $src 'SKILL.md'))) { throw "SKILL.md가 없습니다. 압축을 푼 폴더에서 실행해 주세요: $src" }
  $done = @()
  foreach ($t in @((Join-Path $home_ ".claude\skills\$name"), (Join-Path $home_ ".agents\skills\$name"))) {
    New-Item -ItemType Directory -Force -Path $t | Out-Null
    robocopy $src $t /MIR /XF '스킬_설치하기.bat' 'install-skill.ps1' /XD '.git' /NFL /NDL /NJH /NJS /NP | Out-Null
    if ($LASTEXITCODE -ge 8) { throw "복사 실패($LASTEXITCODE): $t" }
    $done += $t
  }
  $desk = if ($env:QB_DESKTOP) { $env:QB_DESKTOP } else { [Environment]::GetFolderPath('Desktop') }
  $work = Join-Path $desk '견적현황판'
  New-Item -ItemType Directory -Force -Path $work | Out-Null
  $start = "# 시작`r`n`r`n견적 현황판 일은 ``quote-board`` 스킬을 따른다(설치 안내: https://github.com/midas840615/quote-board).`r`n"
  foreach ($f in 'AGENTS.md','CLAUDE.md','GEMINI.md') {
    $p = Join-Path $work $f
    if (-not (Test-Path $p)) { [IO.File]::WriteAllText($p, $start, (New-Object Text.UTF8Encoding $false)) }
  }
  $ver = (Get-Content (Join-Path $src '.claude-plugin\plugin.json') -Raw -Encoding UTF8 | ConvertFrom-Json).version
  Write-Host ""
  Write-Host "설치 완료 (판 $ver)" -ForegroundColor Green
  $done | ForEach-Object { Write-Host "  스킬: $_" }
  Write-Host "  작업 폴더: $work"
  Write-Host ""
  Write-Host "AI 도구(Claude · Codex · Antigravity 등)에서 새 대화를 열고 「견적 현황판 세팅해 줘」라고 요청하세요."
  Write-Host "평소에는 세팅한 대화에서 이어서 「견적 현황판 업데이트해 줘」라고 하면 됩니다(새 대화는 위 작업 폴더를 열고)."
  if (-not $env:QB_HOME) { Start-Process explorer.exe $work }
} catch {
  Write-Host ""
  Write-Host "설치 실패: $($_.Exception.Message)" -ForegroundColor Red
  exit 1
}
