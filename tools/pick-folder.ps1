# 폴더 선택 창 — 고른 폴더 경로를 한 줄로 출력한다(취소하면 출력 없음). 견적 현황판 스킬이 저장 위치를 물을 때 쓴다.
Add-Type -AssemblyName System.Windows.Forms
$owner = New-Object System.Windows.Forms.Form -Property @{ TopMost = $true; ShowInTaskbar = $false; WindowState = 'Minimized' }
$d = New-Object System.Windows.Forms.FolderBrowserDialog
$d.Description = '견적 현황판을 둘 폴더를 고르세요'
$d.SelectedPath = [Environment]::GetFolderPath('Desktop')
$d.ShowNewFolderButton = $true
if ($d.ShowDialog($owner) -eq [System.Windows.Forms.DialogResult]::OK) { $d.SelectedPath }
$owner.Dispose()
