# Общие функции установщика DipStick Lite для Windows (install.ps1, restore.ps1).
# Сохранять в UTF-8 с BOM: иначе Windows PowerShell 5.1 прочитает кириллицу неверно.

$ErrorActionPreference = 'Stop'
try { [Console]::OutputEncoding = [Text.Encoding]::UTF8 } catch { }

$Tools     = $PSScriptRoot
$Root      = Split-Path -Parent $PSScriptRoot
$Dfu       = Join-Path $Tools 'dfu-util.exe'
$BackupDir = Join-Path $Root 'backup'
$Spin      = @('|', '/', '-', '\')

function Line([string]$t = '', [string]$c = 'Gray') { Write-Host $t -ForegroundColor $c }
function Ok([string]$t)   { Write-Host '  [ ОК ] ' -ForegroundColor Green  -NoNewline; Write-Host $t }
function Bad([string]$t)  { Write-Host '  [ !! ] ' -ForegroundColor Red    -NoNewline; Write-Host $t }
function Note([string]$t) { Write-Host '  [ -> ] ' -ForegroundColor Yellow -NoNewline; Write-Host $t }
function ClearLine        { Write-Host -NoNewline ("`r" + (' ' * 78) + "`r") }

function Step([string]$n, [string]$t) {
  Write-Host ''
  Write-Host " $n " -ForegroundColor Black -BackgroundColor Yellow -NoNewline
  Write-Host "  $t" -ForegroundColor White
}

function Banner([string]$title, [string]$sub) {
  try { Clear-Host } catch { }
  $w = 58
  Line ''
  Line ('  ╔' + ('═' * $w) + '╗') DarkYellow
  Write-Host '  ║' -ForegroundColor DarkYellow -NoNewline
  Write-Host ('  ' + $title).PadRight($w) -ForegroundColor Yellow -NoNewline
  Line '║' DarkYellow
  Write-Host '  ║' -ForegroundColor DarkYellow -NoNewline
  Write-Host ('  ' + $sub).PadRight($w) -ForegroundColor Gray -NoNewline
  Line '║' DarkYellow
  Line ('  ╚' + ('═' * $w) + '╝') DarkYellow
}

function Box([string[]]$lines, [string]$c = 'Gray') {
  $w = 58
  foreach ($l in $lines) { if ($l.Length + 3 -gt $w) { $w = $l.Length + 3 } }   # рамка по самой длинной строке
  Line ('  ┌' + ('─' * $w) + '┐') DarkGray
  foreach ($l in $lines) {
    Write-Host '  │' -ForegroundColor DarkGray -NoNewline
    Write-Host ('  ' + $l).PadRight($w) -ForegroundColor $c -NoNewline
    Line '│' DarkGray
  }
  Line ('  └' + ('─' * $w) + '┘') DarkGray
}

function WaitKey([string]$t = 'Нажмите любую клавишу, чтобы закрыть окно...') {
  Line ''
  Line "  $t" DarkGray
  try { [void][Console]::ReadKey($true) } catch { }
}

# Свои коды выхода — 0 или 10 и больше: по ним .bat отличает наш выход от сбоя самого PowerShell
function Quit([int]$code) { WaitKey; if ($code) { exit (10 + $code) } else { exit 0 } }

function Ask([string]$q) {                     # да / нет, по умолчанию да
  Write-Host "  $q " -ForegroundColor White -NoNewline
  Write-Host '[Enter - да, N - нет] ' -ForegroundColor DarkGray -NoNewline
  $a = Read-Host
  return -not ($a -match '^\s*[nNнН]')
}

# dfu-util пишет «Cannot open DFU device» в поток ошибок. В Windows PowerShell 5.1 при
# ErrorActionPreference = Stop это остановило бы скрипт, поэтому здесь его вывод — просто текст.
function DfuList {
  $old = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
  try { return ((& $Dfu -l 2>&1 | ForEach-Object { "$_" }) -join "`n") }
  catch { return '' }
  finally { $ErrorActionPreference = $old }
}

# Прибор в обычном режиме: COM-порт NanoVNA (VID 0483, PID 5740)
function NormalModePort {
  try {
    $d = Get-CimInstance Win32_PnPEntity -Filter "DeviceID LIKE 'USB\\VID_0483&PID_5740%'" -ErrorAction Stop | Select-Object -First 1
    if ($d) { if ($d.Name -match '\((COM\d+)\)') { return $Matches[1] } else { return 'USB' } }
  } catch { }
  return $null
}

# Ждёт прибор в режиме прошивки (DFU) с драйвером. $WaitSeconds = 0 — ждать сколько угодно.
# Возвращает текст dfu-util -l, или $null, если время вышло.
function WaitDfu([int]$WaitSeconds = 0) {
  $t0 = Get-Date; $i = 0; $saidNormal = $false; $saidDriver = $false; $saidSlow = $false; $lastPnp = [datetime]::MinValue
  while ($true) {
    $l = DfuList
    if ($l -match '0483:df11') {
      if ($l -notmatch 'Cannot open|LIBUSB_ERROR') { ClearLine; return $l }
      if (-not $saidDriver) {
        ClearLine
        Bad 'Прибор найден, но Windows нужен драйвер для режима прошивки.'
        Line '         Это делается один раз, программа Zadig уже лежит в наборе.' Gray
        Box @('В окне Zadig:',
              '1. Меню Options -> List All Devices (галочка).',
              '2. В списке выберите «STM32 BOOTLOADER».',
              '3. Справа от зелёной стрелки должно быть WinUSB.',
              '4. Нажмите кнопку Install Driver (или Replace Driver),',
              '   дождитесь сообщения об успехе и закройте Zadig.',
              'Установщик подождёт и продолжит сам.') White
        $z = Join-Path $Tools 'zadig.exe'
        if (Test-Path $z) {
          if (Ask 'Запустить Zadig сейчас? Windows спросит разрешение — нажмите «Да».') {
            try { Start-Process $z } catch { Bad 'Не удалось запустить Zadig.' }
          }
        } elseif (Ask 'Открыть сайт Zadig в браузере?') { Start-Process 'https://zadig.akeo.ie/' }
        $saidDriver = $true
      }
    }
    $s = [int]((Get-Date) - $t0).TotalSeconds
    if (((Get-Date) - $lastPnp).TotalSeconds -ge 3) {
      $lastPnp = Get-Date
      $port = NormalModePort
      if ($port -and -not $saidNormal) {
        ClearLine
        Note "Прибор подключён ($port), но включён в обычном режиме."
        Line '         Зайдите в Настройки -> Прошивка и нажмите два раза,' Gray
        Line '         или выключите его, зажмите колёсико и включите.' Gray
        $saidNormal = $true
      }
    }
    if ($s -ge 25 -and -not $saidSlow -and -not $saidNormal -and -not $saidDriver) {
      ClearLine
      Note 'Пока не видно. Проверьте, что экран тёмный, и попробуйте другой кабель'
      Line '         или другой порт USB: многие кабели только заряжают.' Gray
      $saidSlow = $true
    }
    if ($WaitSeconds -and $s -ge $WaitSeconds) { ClearLine; return $null }
    Write-Host -NoNewline ("`r  " + $Spin[$i++ % 4] + "  Жду прибор в режиме прошивки... $s с   ") -ForegroundColor Cyan
    Start-Sleep -Milliseconds 600
  }
}

# Пробный запуск (-DryRun у install.ps1 и restore.ps1): всё как обычно, но на прибор ничего не пишется
$script:NoWrite = $false

# Похож ли файл на прошивку 2,8" NanoVNA-H (STM32F072): в начале таблица векторов —
# указатель стека в ОЗУ 0x20000000..0x20004000 и адрес старта во флеше 0x08000000..0x08020000.
# Нули, FF и чужие файлы не проходят: записывать их на прибор нельзя.
function ImageLooksValid([string]$path, [int]$maxSize = 131072) {
  try {
    $f = Get-Item $path -ErrorAction Stop
    if ($f.Length -lt 1024 -or $f.Length -gt $maxSize) { return $false }
    $b = New-Object byte[] 8
    $s = [IO.File]::OpenRead($path); [void]$s.Read($b, 0, 8); $s.Close()
    $sp = [BitConverter]::ToUInt32($b, 0); $pc = [BitConverter]::ToUInt32($b, 4)
    return ($sp -gt 0x20000000 -and $sp -le 0x20004000 -and $pc -ge 0x08000000 -and $pc -lt 0x08020000 -and ($pc -band 1))
  } catch { return $false }
}

# Запускает dfu-util и рисует полосу прогресса по процентам из его вывода. Возвращает весь вывод.
function RunDfu([string]$arguments, [string]$label) {
  if ($script:NoWrite -and $arguments -cmatch '(^|\s)-D\s') {   # -cmatch: -D (write), not -d (device)
    Note "Пробный запуск: «$label» пропущено, на прибор ничего не записано."
    return 'File downloaded successfully (dry run)'
  }
  $out = [IO.Path]::GetTempFileName(); $err = "$out.err"
  $p = Start-Process -FilePath $Dfu -ArgumentList $arguments -NoNewWindow -PassThru `
         -RedirectStandardOutput $out -RedirectStandardError $err -WorkingDirectory $Root
  $i = 0; $pct = 0
  while (-not $p.HasExited) {
    try {
      $fs = [IO.File]::Open($out, 'Open', 'Read', 'ReadWrite'); $sr = New-Object IO.StreamReader($fs)
      $txt = $sr.ReadToEnd(); $sr.Close()
      $m = [regex]::Matches($txt, '(\d+)%')
      if ($m.Count) { $pct = [int]$m[$m.Count - 1].Groups[1].Value }
    } catch { }
    $n = [int]($pct * 30 / 100)
    Write-Host -NoNewline ("`r  " + $Spin[$i++ % 4] + "  $label  ") -ForegroundColor Cyan
    Write-Host -NoNewline ('█' * $n) -ForegroundColor Green
    Write-Host -NoNewline ('░' * (30 - $n)) -ForegroundColor DarkGray
    Write-Host -NoNewline (' {0,3}%  ' -f $pct)
    Start-Sleep -Milliseconds 150
  }
  $p.WaitForExit()
  ClearLine
  $text = (Get-Content $out -Raw -ErrorAction SilentlyContinue) + (Get-Content $err -Raw -ErrorAction SilentlyContinue)
  Remove-Item $out, $err -ErrorAction SilentlyContinue
  return $text
}

# Обновление: последний релиз на GitHub. Если его прошивка не та, что в наборе, предлагает скачать
# только её (~100 КБ) в папку update; файл сверяется с SHA-256, которую публикует GitHub.
# Без интернета или при любой ошибке остаётся прошивка из набора. Возвращает файл прошивки.
$Repo = 'curlysasha/NanoVNA-DipStick'
function UpdateFirmware($fw) {
  $dir = Join-Path $Root 'update'
  $prev = Get-ChildItem -Path $dir -Filter 'NanoVNA-H_DipStick-Lite-*.bin' -ErrorAction SilentlyContinue | Select-Object -First 1
  if ($prev -and (ImageLooksValid $prev.FullName 98304)) { $fw = $prev }   # скачанная в прошлый раз
  try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
    $ua = @{ 'User-Agent' = 'DipStick-Lite-installer' }
    Write-Host -NoNewline '  Проверяю обновления на GitHub...' -ForegroundColor Cyan
    $r = Invoke-RestMethod "https://api.github.com/repos/$Repo/releases/latest" -Headers $ua -TimeoutSec 15
    ClearLine
    $a = $r.assets | Where-Object { $_.name -like 'NanoVNA-H_DipStick-Lite-*.bin' } | Select-Object -First 1
    if (-not $a -or "$($a.digest)" -notmatch '^sha256:([0-9a-f]{64})$') { Note 'Не удалось проверить обновления — ставлю прошивку из набора.'; return $fw }
    $want = $Matches[1]
    if ((Get-FileHash $fw.FullName -Algorithm SHA256).Hash.ToLower() -eq $want) { Ok 'Прошивка самая свежая'; return $fw }
    $date = ([datetime]$a.updated_at).ToLocalTime().ToString('d MMMM yyyy')
    Note "На GitHub есть новая версия прошивки (от $date)."
    if (-not (Ask 'Скачать и поставить её?')) { return $fw }
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
    $dst = Join-Path $dir $a.name; $tmp = "$dst.part"
    Write-Host -NoNewline '  Скачиваю...' -ForegroundColor Cyan
    Invoke-WebRequest $a.browser_download_url -OutFile $tmp -Headers $ua -UseBasicParsing -TimeoutSec 60
    ClearLine
    if ((Get-FileHash $tmp -Algorithm SHA256).Hash.ToLower() -ne $want -or -not (ImageLooksValid $tmp 98304)) {
      Remove-Item $tmp -ErrorAction SilentlyContinue
      Bad 'Скачанный файл не совпал с контрольной суммой — ставлю прошивку из набора.'
      Line '         Если релиз только что вышел, GitHub ещё обновляет файлы: попробуйте через пару минут.' Gray
      return $fw
    }
    Get-ChildItem -Path $dir -Filter '*.bin' -ErrorAction SilentlyContinue | Remove-Item -ErrorAction SilentlyContinue
    Move-Item -Force $tmp $dst
    Ok "Скачано и проверено: update\$($a.name)"
    return (Get-Item $dst)
  } catch {
    ClearLine; Note 'Нет связи с GitHub — ставлю прошивку из набора.'; return $fw
  }
}

# После прошивки: ждёт, пока прибор перезагрузится, и спрашивает его версию по USB
function CheckBoot([int]$seconds = 20) {
  $t0 = Get-Date; $i = 0; $port = $null
  while (((Get-Date) - $t0).TotalSeconds -lt $seconds) {
    $port = NormalModePort
    if ($port -and $port -ne 'USB') { break }
    Write-Host -NoNewline ("`r  " + $Spin[$i++ % 4] + '  Жду, пока прибор перезагрузится...   ') -ForegroundColor Cyan
    Start-Sleep -Milliseconds 500
  }
  ClearLine
  if (-not $port -or $port -eq 'USB') { return $null }
  Start-Sleep -Seconds 4                       # заставка при включении
  try {
    $sp = New-Object IO.Ports.SerialPort $port, 115200
    $sp.ReadTimeout = 1500; $sp.Open(); Start-Sleep -Milliseconds 300; $sp.DiscardInBuffer()
    $sp.Write("info`r"); Start-Sleep -Milliseconds 800
    $txt = $sp.ReadExisting(); $sp.Close()
    $v = ($txt -split "`n" | Where-Object { $_ -match 'edition:' } | Select-Object -First 1)
    if ($v) { return ($v -replace '.*edition:\s*', '').Trim() }
    return 'на связи'
  } catch { return 'на связи' }
}
