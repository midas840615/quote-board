# 작업 폴더 바탕화면\견적현황판 만들기 — 없을 때만 만들고 시작 파일을 넣는다(이미 있으면 아무것도 하지 않음).
# Claude 플러그인 시작 훅(hooks.json)과 스킬_설치하기.bat(install-skill.ps1)이 함께 쓴다.
param([switch]$PassThru)
$ErrorActionPreference = 'Stop'
try {
  $desk = if ($env:QB_DESKTOP) { $env:QB_DESKTOP } else { [Environment]::GetFolderPath('Desktop') }
  $work = Join-Path $desk '견적현황판'
  New-Item -ItemType Directory -Force -Path $work | Out-Null
  $start = "# 시작`r`n`r`n견적 현황판 일은 ``quote-board`` 스킬을 따른다(설치 안내: https://github.com/midas840615/quote-board).`r`n"
  foreach ($f in 'AGENTS.md','CLAUDE.md','GEMINI.md') {
    $p = Join-Path $work $f
    if (-not (Test-Path $p)) { [IO.File]::WriteAllText($p, $start, (New-Object Text.UTF8Encoding $false)) }
  }
  if ($PassThru) { $work }
} catch { }
exit 0
