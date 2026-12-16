# Установка DipStick Lite на 2,8" NanoVNA-H: бэкап, прошивка, проверка.
# Запускается из install.bat. -WaitSeconds N: ждать прибор не дольше N секунд (0 — сколько угодно).
# -DryRun: пробный запуск, на прибор ничего не пишется. -BackupOnly: только бэкап.
param([int]$WaitSeconds = 0, [switch]$BackupOnly, [switch]$DryRun)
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
try { $Host.UI.RawUI.WindowTitle = 'DipStick Lite — установка' } catch { }

Banner 'DipStick Lite · русская сборка' 'Установка на NanoVNA-H 2,8"'

$fw = Get-ChildItem -Path $Root -Filter 'NanoVNA-H_DipStick-Lite-*.bin' -ErrorAction SilentlyContinue | Select-Object -First 1
if (-not (Test-Path $Dfu)) { Line ''; Bad 'Не найден tools\dfu-util.exe. Распакуйте весь архив в одну папку.'; Quit 1 }
if (-not $fw)              { Line ''; Bad 'В папке нет файла прошивки NanoVNA-H_DipStick-Lite-....bin.'; Quit 1 }
if (-not (ImageLooksValid $fw.FullName 98304)) { Line ''; Bad "$($fw.Name) не похож на прошивку для 2,8"" NanoVNA-H. Ничего не записано."; Quit 1 }
if ($DryRun) { Line ''; Note 'Пробный запуск: на прибор ничего не будет записано.' }

Line ''
$fw = UpdateFirmware $fw
Line ''
Line "  Прошивка:  $($fw.Name)" White
Line '  Сначала сохраню бэкап прибора, чтобы можно было вернуть всё как было.' Gray
Line '  Только для 2,8" NanoVNA-H. Свободное ПО без гарантий.' DarkGray
Line ''
if (-not (Ask 'Начать?')) { Quit 0 }

# 1. Прибор в режиме прошивки
Step '1/4' 'Подключение прибора'
Box @('1. Выключите прибор.',
      '2. Зажмите колёсико (нажмите как кнопку) и включите.',
      '   Экран останется тёмным — это режим прошивки.',
      '   Если на приборе уже DipStick, проще так:',
      '   Настройки -> Прошивка, нажать два раза.',
      '3. Подключите его к компьютеру кабелем USB.')
$list = WaitDfu $WaitSeconds
if (-not $list) { Bad 'Прибор в режиме прошивки не появился.'; Quit 1 }
if ($list -match '/0x08000000/128\*') {
  Bad 'Это 4" NanoVNA-H4, а прошивка только для 2,8" NanoVNA-H. Ничего не изменено.'; Quit 1
}
if ($list -notmatch '/0x08000000/064\*') {
  Note 'Память прибора выглядит необычно для 2,8" NanoVNA-H.'
  if (-not (Ask 'Всё равно продолжить?')) { Quit 1 }
}
Ok 'Прибор найден: NanoVNA-H 2,8", режим прошивки'

# 2. Бэкап
Step '2/4' 'Бэкап'
New-Item -ItemType Directory -Force -Path $BackupDir | Out-Null
$name = 'h-backup-' + (Get-Date -Format 'yyyyMMdd-HHmmss') + '.bin'
$bak  = Join-Path $BackupDir $name
$null = RunDfu "-d 0483:df11 -a 0 -s 0x08000000:131072 -U `"$bak`"" 'Сохраняю бэкап'
if (-not (Test-Path $bak) -or (Get-Item $bak).Length -ne 131072) {
  Bad 'Бэкап не получился, поэтому прошивка не ставилась. Прибор не изменён.'; Quit 1
}
Ok "Бэкап сохранён: backup\$name"
if ($BackupOnly) { Note 'Только бэкап (-BackupOnly): прошивка не ставилась.'; Quit 0 }

# 3. Прошивка
Step '3/4' 'Прошивка'
Line '  Не отключайте прибор, пока идёт прошивка.' DarkGray
$res = RunDfu "-d 0483:df11 -a 0 -s 0x08000000:leave -D `"$($fw.FullName)`"" 'Прошиваю       '
if ($res -notmatch 'File downloaded successfully') {
  Bad 'Прошивка не завершилась.'
  Line '         Режим прошивки встроен в чип и не стирается: включите его снова' Gray
  Line '         и запустите install.bat ещё раз.' Gray
  Quit 1
}
if ($DryRun) {
  Line ''
  Line '   ПРОБНЫЙ ЗАПУСК ЗАВЕРШЁН: бэкап сделан, прошивка не записывалась.' Yellow
  Line '   Прибор остался в режиме прошивки: выключите и включите его.' Gray
  Quit 0
}
Ok 'Прошивка записана'

# 4. Проверка
Step '4/4' 'Проверка'
$v = CheckBoot
if ($v) { Ok "Прибор загрузился: $v" }
else    { Note 'Прибор не появился в системе. Если экран тёмный — отключите USB, выключите и включите его.' }

Line ''
Line ('  ' + ('═' * 60)) Green
Line '   ГОТОВО. DipStick Lite установлен.' Green
Line ('  ' + ('═' * 60)) Green
Line ''
Line '  Дальше на приборе:' White
Line '    • Меню -> Калибровка: откалибруйте нужные диапазоны' Gray
Line '      (после перехода со стоковой прошивки — обязательно).' Gray
Line '    • Настройки -> Генератор: должен совпадать с чипом в приборе.' Gray
Line ''
Line "  Вернуть как было: restore.bat (бэкап в папке backup)." DarkGray
Quit 0
