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
  $work = & (Join-Path $src 'hooks\make-workfolder.ps1') -PassThru | Select-Object -Last 1
  if (-not $work) { throw '작업 폴더를 만들지 못했습니다.' }
  $ver = (Get-Content (Join-Path $src '.claude-plugin\plugin.json') -Raw -Encoding UTF8 | ConvertFrom-Json).version
  Write-Host ""
  Write-Host "설치 완료 (판 $ver)" -ForegroundColor Green
  $done | ForEach-Object { Write-Host "  스킬: $_" }
  Write-Host "  작업 폴더: $work"
  Write-Host ""
  Write-Host "AI 도구(Claude · Codex · Antigravity 등)에서 위 작업 폴더를 열고"
  Write-Host "「견적 현황판 세팅해 줘」라고 요청하세요. 도구가 열려 있었다면 새 대화를 시작하세요."
  if (-not $env:QB_HOME) { Start-Process explorer.exe $work }
} catch {
  Write-Host ""
  Write-Host "설치 실패: $($_.Exception.Message)" -ForegroundColor Red
  exit 1
}
