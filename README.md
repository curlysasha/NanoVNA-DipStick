# DipStick Lite для NanoVNA-H 2,8" — русская сборка с зумом

Прошивка превращает маленький **NanoVNA-H (2,8", STM32F072)** в простой анализатор антенн:
выбрал диапазон — видишь КСВ и подсказку, укоротить антенну или удлинить. Эта сборка
добавляет русский язык, зум графиков и настройки под **LoRa 868**.

**[⬇ Скачать последнюю версию](https://github.com/curlysasha/NanoVNA-DipStick/releases/latest)**

<table>
  <tr>
    <td align="center"><img src="doc/ru/check.png" width="200"><br><sub>Проверка антенны</sub></td>
    <td align="center"><img src="doc/ru/chart.png" width="200"><br><sub>График КСВ с зумом</sub></td>
    <td align="center"><img src="doc/ru/smith.png" width="200"><br><sub>Диаграмма Смита</sub></td>
    <td align="center"><img src="doc/ru/menu.png" width="200"><br><sub>Меню</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="doc/ru/cable.png" width="200"><br><sub>Длина кабеля</sub></td>
    <td align="center"><img src="doc/ru/cal.png" width="200"><br><sub>Калибровка</sub></td>
    <td align="center"><img src="doc/ru/boot.png" width="200"><br><sub>Заставка при включении</sub></td>
    <td></td>
  </tr>
</table>

## Что умеет

- **Проверка антенны** — КСВ на целевой частоте крупно, лучший КСВ, импеданс и совет
  «УКОРОТИТЬ / УДЛИНИТЬ» в процентах.
- **Зум** на проверке антенны и графике КСВ: кнопки **ЗУМ−** и **ЗУМ+**, пределы подписаны
  под графиком. Шкала КСВ 1–4, 1–10 или 1–2 переключается нажатием колёсика.
- **Точный маркер**: шаг колеса не больше 0,5 МГц при любом отдалении.
- **Диаграмма Смита**, **длина кабеля** и **тест кабеля** (импеданс и коэффициент укорочения).
- **Русский язык** по умолчанию, английский — одним нажатием в меню.
- **Под LoRa**: калибровка 700–1000 МГц, диапазон LoRa 868 открывается с целью 868 МГц
  и видом 838–898 МГц.

## Установка

> Только для **2,8" NanoVNA-H**. На 4" H4 не ставить.

**Windows — проще всего:**

1. Скачайте `NanoVNA-H_DipStick-Lite-RU-Windows.zip` из
   [последнего релиза](https://github.com/curlysasha/NanoVNA-DipStick/releases/latest) и распакуйте.
2. Дважды щёлкните **`install.bat`**. Установщик сам дождётся прибора в режиме прошивки,
   проверит, что это 2,8" H, сохранит бэкап, прошьёт и покажет, какая версия загрузилась.
3. Вернуть как было — **`restore.bat`**.

Режим прошивки: **Настройки → Прошивка**, нажать два раза, или включить прибор с зажатым
колёсиком — экран станет тёмным. Если Windows нужен драйвер, установщик подскажет, что делать.

**Linux, macOS или вручную** — через [dfu-util](https://dfu-util.sourceforge.net/):

```
dfu-util -d 0483:df11 -a 0 -s 0x08000000:131072 -U backup.bin
dfu-util -d 0483:df11 -a 0 -s 0x08000000:leave -D NanoVNA-H_DipStick-Lite-0.17-smith-zoom-ru.bin
```

Первая команда сохраняет бэкап, вторая прошивает. Вернуть старую прошивку — второй
командой с `backup.bin`.

## Калибровка

**Меню → Калибровка**, выберите диапазон и по очереди накрутите на PORT 1 нагрузки
**OPEN, SHORT, LOAD**. Если антенна подключается через кабель или переходник — калибруйте
на его конце. После обновления этой прошивки калибровки сохраняются; после перехода
со стоковой прошивки нужно откалибровать заново.

## Сборка из исходников

```
cd firmware
make TARGET=F072 SMITH=1 LEAN=1 RU=1 SPLASH=1 SHOP=1
```

Компилятор `gcc-arm-none-eabi` 13.2. Тесты и скриншоты — симулятор в `firmware/tools/sim/dtl_sim.c`.

## Благодарности и лицензия

Основано на [DipStick](https://github.com/HamRadioDude/NanoVNA-DipStick) от Dude Tested,
[NanoVNA-D](https://github.com/DiSlord/NanoVNA-D) от DiSlord и оригинальном
[NanoVNA](https://github.com/ttrftech/NanoVNA) от edy555. Это неофициальная сборка.

Свободное ПО под **GPL v3**, без гарантий. Шрифты — Atkinson Hyperlegible, ParaType
и Unbounded под SIL OFL 1.1, в виде растровых копий.
