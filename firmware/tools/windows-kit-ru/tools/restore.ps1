# Возврат бэкапа, сделанного install.ps1, на 2,8" NanoVNA-H. Запускается из restore.bat.
# -DryRun: пробный запуск, на прибор ничего не пишется.
param([int]$WaitSeconds = 0, [switch]$DryRun)
# Что бы ни случилось, окно не закрывается молча: пишем, что произошло, и ждём клавишу
trap {
  Write-Host ''
  Write-Host '  [ !! ] Неожиданная ошибка:' -ForegroundColor Red
  Write-Host "         $_" -ForegroundColor Red
  Write-Host '         Сфотографируйте это окно и напишите в Issues на GitHub.' -ForegroundColor Gray
  Write-Host ''
  Write-Host '  Нажмите любую клавишу, чтобы закрыть окно...' -ForegroundColor DarkGray
  try { [void][Console]::ReadKey($true) } catch { }
  exit 13
}
. (Join-Path $PSScriptRoot 'common.ps1')
$script:NoWrite = [bool]$DryRun
try { $Host.UI.RawUI.WindowTitle = 'DipStick Lite — вернуть бэкап' } catch { }

Banner 'DipStick Lite · возврат бэкапа' 'Прибор станет таким, каким был до установки'

if (-not (Test-Path $Dfu)) { Line ''; Bad 'Не найден tools\dfu-util.exe. Распакуйте весь архив в одну папку.'; Quit 1 }
$all = @(Get-ChildItem -Path $BackupDir, $Root -Filter 'h-backup-*.bin' -ErrorAction SilentlyContinue |
         Where-Object { $_.Length -eq 131072 } | Sort-Object LastWriteTime -Descending)
Line ''
if (-not $all.Count) { Bad 'Бэкапов нет: их делает install.bat в папку backup.'; Quit 1 }

Line '  Бэкапы (сверху — самый новый):' White
for ($k = 0; $k -lt $all.Count; $k++) {
  Line ('    {0}.  {1}   {2:dd.MM.yyyy HH:mm}' -f ($k + 1), $all[$k].Name, $all[$k].LastWriteTime) Gray
}
Line ''
$pick = 1
if ($all.Count -gt 1) {
  Write-Host '  Какой вернуть? ' -ForegroundColor White -NoNewline
  Write-Host '[Enter - 1] ' -ForegroundColor DarkGray -NoNewline
  $a = Read-Host
  if ($a -match '^\s*(\d+)\s*$') { $pick = [int]$Matches[1] }
  if ($pick -lt 1 -or $pick -gt $all.Count) { Bad 'Такого номера нет.'; Quit 1 }
}
$bak = $all[$pick - 1]
if (-not (ImageLooksValid $bak.FullName)) {
  Bad "$($bak.Name) не похож на бэкап прибора (пустой или повреждён). Записывать его нельзя."; Quit 1
}
if ($DryRun) { Note 'Пробный запуск: на прибор ничего не будет записано.' }
Line "  Верну: $($bak.Name)" White
if (-not (Ask 'Продолжить?')) { Quit 0 }

Step '1/3' 'Подключение прибора'
Box @('Выключите прибор, зажмите колёсико и включите,',
      'затем подключите USB. Экран должен остаться тёмным.')
$list = WaitDfu $WaitSeconds
if (-not $list) { Bad 'Прибор в режиме прошивки не появился.'; Quit 1 }
Ok 'Прибор найден'

Step '2/3' 'Запись бэкапа'
$res = RunDfu "-d 0483:df11 -a 0 -s 0x08000000:leave -D `"$($bak.FullName)`"" 'Записываю      '
if ($res -notmatch 'File downloaded successfully') { Bad 'Не получилось. Включите режим прошивки и попробуйте снова.'; Quit 1 }
if ($DryRun) { Line ''; Line '   ПРОБНЫЙ ЗАПУСК ЗАВЕРШЁН: на прибор ничего не записано.' Yellow; Quit 0 }
Ok 'Бэкап записан'

Step '3/3' 'Проверка'
$v = CheckBoot
if ($v) { Ok "Прибор загрузился: $v" } else { Note 'Прибор не появился в системе: выключите и включите его.' }
Line ''
Line '   ГОТОВО. Прибор возвращён в прежнее состояние.' Green
Quit 0
