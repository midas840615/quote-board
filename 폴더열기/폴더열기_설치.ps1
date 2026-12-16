# pjtfolder: 링크 등록 / 해제 (이 PC, 현재 사용자만 — 관리자 권한 불필요)
# 등록: 이 파일을 실행 (또는 설치하기.bat)
# 해제: -Remove 옵션으로 실행 (또는 등록해제.bat)
# 바뀌는 곳: HKEY_CURRENT_USER\Software\Classes\pjtfolder 한 곳뿐
param([switch]$Remove)
$key = 'HKCU:\Software\Classes\pjtfolder'
$script = Join-Path $PSScriptRoot 'open-folder.js'
try {
  if ($Remove) {
    if (Test-Path $key) { Remove-Item $key -Recurse -Force; Write-Host '등록을 해제했습니다.' }
    else { Write-Host '등록되어 있지 않습니다.' }
  } else {
    if (-not (Test-Path $script)) { throw "open-folder.js 를 찾을 수 없습니다: $script" }
    # wscript(창 없는 스크립트 실행기)로 JScript를 돌린다 — PowerShell 창이 뜨지 않음
    $ws = "$env:WINDIR\System32\wscript.exe"
    $cmd = '"' + $ws + '" //B //Nologo "' + $script + '" "%1"'
    New-Item -Path $key -Force | Out-Null
    Set-ItemProperty -Path $key -Name '(default)' -Value 'URL:견적 첨부 폴더 열기'
    Set-ItemProperty -Path $key -Name 'URL Protocol' -Value ''
    New-Item -Path "$key\shell\open\command" -Force | Out-Null
    Set-ItemProperty -Path "$key\shell\open\command" -Name '(default)' -Value $cmd
    Write-Host '등록했습니다. 현황판의 폴더 이름을 누르면 탐색기가 열립니다.'
    Write-Host '처음 누를 때 브라우저가 앱을 열지 물으면 [열기]를 누르세요 (항상 허용 체크 권장).'
    Write-Host ''
    Write-Host '주의: 이 폴더(폴더열기)를 옮기면 다시 등록해야 합니다.'
  }
} catch {
  Write-Host ('오류: ' + $_.Exception.Message) -ForegroundColor Red
}
Read-Host '엔터를 누르면 창이 닫힙니다'
