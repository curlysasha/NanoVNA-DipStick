#!/usr/bin/env python3
"""Russian for DipStick Lite: writes vna_modules/dtl_ru.h from the tables below.

Each pair is (English as the firmware draws it, Russian). The firmware looks a
drawn string up by its English text, so a pair must match it exactly, \\n and all.
Russian is stored one byte a letter in the code dt_fonts_ru.c draws:
0x84 + (U+0410..U+044F - 0x410), 0xC4 Ё, 0xC5 ё.

  tools/dtl_ru.py [vna_modules]
"""
import sys

# Soft keys: about 8 capitals fit a key
KEYS = [
    ('MENU', 'МЕНЮ'), ('UP', 'ВВЕРХ'), ('DOWN', 'ВНИЗ'), ('OPEN', 'ОТКРЫТЬ'), ('START', 'СТАРТ'),
    ('ZOOM-', 'ЗУМ-'), ('ZOOM+', 'ЗУМ+'), ('BANDS', 'ДИАП.'), ('CAL', 'КАЛИБР.'),
    ('BAND-', 'ДИАП-'), ('BAND+', 'ДИАП+'), ('COAX', 'КАБЕЛЬ'), ('M', 'М'), ('FT', 'ФТ'),
    ('MEASURE', 'ИЗМЕРИТЬ'), ('BACK', 'НАЗАД'), ('NEXT', 'ДАЛЕЕ'), ('AGAIN', 'СНОВА'),
    ('IGNORE', 'ПРОПУСК'), ('REDO', 'ЗАНОВО'), ('CHECK', 'АНТЕННА'), ('RESET', 'СБРОС'),
    ('kHz', 'кГц'), ('MHz', 'МГц'),
]

# Everything else. OPEN, SHORT and LOAD stay in English: the parts in the kit say so.
TEXT = [
    # Menus and lists
    ('Antenna Check', 'Проверка антенны'), ('SWR Chart', 'График КСВ'), ('Smith Chart', 'Диаграмма Смита'),
    ('Cable Check', 'Длина кабеля'), ('Coax Test', 'Тест кабеля'), ('Calibrate', 'Калибровка'),
    ('Settings', 'Настройки'), ('Language', 'Язык'), ('Generator', 'Генератор'), ('Screen', 'Экран'),
    ('Jog', 'Колесо'), ('Power on', 'При старте'), ('ITU region', 'Регион ITU'), ('PC link', 'Связь с ПК'),
    ('Touch cal', 'Калибр. экрана'), ('Firmware', 'Прошивка'), ('About', 'О программе'),
    ('turned', 'перевёрнут'), ('ports up', 'порты вверх'), ('reversed', 'обратно'), ('normal', 'обычно'),
    ('menu', 'меню'), ('last band', 'диапазон'), ('serial port', 'UART'), ('press again', 'ещё раз'),
    ('DFU mode', 'режим DFU'), ('NO CAL', 'НЕТ КАЛ.'), ('MORE ABOVE', 'ЕЩЁ ВЫШЕ'), ('MORE BELOW', 'ЕЩЁ НИЖЕ'),
    ('Region 1', 'Регион 1'), ('Region 2', 'Регион 2'), ('Region 3', 'Регион 3'),
    # Title bar
    ('ANTENNA CHECK', 'ПРОВЕРКА АНТЕННЫ'), ('SWR CHART', 'ГРАФИК КСВ'), ('SMITH CHART', 'ДИАГРАММА СМИТА'),
    ('CABLE CHECK', 'ДЛИНА КАБЕЛЯ'), ('COAX TEST', 'ТЕСТ КАБЕЛЯ'), ('CALIBRATE', 'КАЛИБРОВКА'),
    ('ABOUT', 'О ПРОГРАММЕ'), ('ENTER TARGET', 'ВВОД ЦЕЛИ'), ('ENTER FREQUENCY', 'ВВОД ЧАСТОТЫ'),
    ('SETTINGS', 'НАСТРОЙКИ'), ('BANDS', 'ДИАПАЗОНЫ'),
    # Antenna Check
    ('Measuring...', 'Измерение...'), ('No load', 'Нет нагрузки'), ('Check the coax and connector.', 'Проверьте кабель и разъём.'),
    ('HIGH', 'ПЛОХО'), ('GOOD', 'ОТЛ.'), ('OK', 'НОРМ'), ('BEST SWR', 'МИН. КСВ'), ('Z AT TARGET', 'Z НА ЦЕЛИ'),
    ('TARGET (TAP TO TYPE)', 'ЦЕЛЬ (ТАП: ВВОД)'), ('MODE (TAP OR PUSH)', 'РЕЖИМ (ТАП/КОЛЕСО)'),
    ('NOT CALIBRATED', 'НЕТ КАЛИБРОВКИ'), ('Wide calibration', 'Широкая калибровка'), ('Calibrate it: press START', 'Откалибруйте: нажмите СТАРТ'), ('SHORTEN', 'УКОРОТИТЬ'), ('LENGTHEN', 'УДЛИНИТЬ'), ('ON TARGET', 'ТОЧНО'),
    ('NO DIP', 'НЕТ ПРОВАЛА'),
    ('Dip below the calibrated range.', 'Провал ниже калибровки.'), ('Dip above the calibrated range.', 'Провал выше калибровки.'),
    ('Dip below the view: press ZOOM-.', 'Провал левее: нажмите ЗУМ-.'), ('Dip above the view: press ZOOM-.', 'Провал правее: нажмите ЗУМ-.'),
    ('Dummy load, lossy coax or broadband.', 'Нагрузка, потери в кабеле или ШПА.'),
    ('BAND', 'ДИАП.'), ('DIGITAL', 'ЦИФРА'),
    ('%.2f at %.3f', '%.2f на %.3f'), ('%.3f MHz', '%.3f МГц'),
    # SWR Chart and Smith Chart
    ('SWR %.2f', 'КСВ %.2f'), ('SWR HIGH', 'КСВ ВЫСОК.'), ('%.1f %c j%.1f ohm', '%.1f %c j%.1f Ом'),
    ('capacitive', 'ёмкость'), ('inductive', 'индукт.'),
    # Cable Check
    ('Far end open,\nthen MEASURE', 'Конец открыт,\nзатем ИЗМЕРИТЬ'), ('Too long', 'Слишком длинный'),
    ('No reading', 'Нет данных'), ('Too long to measure.', 'Слишком длинный для замера.'),
    ('Calibrate the HF range first.', 'Сначала откалибруйте HF ALL.'), ('Far end loaded', 'На конце нагрузка'),
    ('Take the antenna or load off.\nA very long or lossy cable\nreads this way too.',
     'Снимите антенну или нагрузку.\nОчень длинный кабель или с\nпотерями выглядит так же.'),
    ('ft', 'фт'), ('m', 'м'), ('OPEN END', 'КОНЕЦ ОТКРЫТ'),
    ('Should it be open? Then there\'s\na short at this distance.', 'Должен быть открыт? Значит,\nзамыкание на этом расстоянии.'),
    ('COAX (jog)', 'КАБЕЛЬ (колесо)'), ('Length uses the coax\'s VF.', 'Длина считается по VF кабеля.'),
    # Coax Test
    ('Real length of the cable (optional)', 'Реальная длина кабеля (не обяз.)'), ('Not given', 'Не задана'),
    ('STEP (TAP TO CHANGE)', 'ШАГ (ТАП: СМЕНА)'),
    ('Enter the length you measured and\nCoax Test works out its velocity\nfactor (VF). Leave it at 0 to skip:\nthe impedance (Z0) needs no length.',
     'Введите измеренную длину, и тест\nрассчитает коэфф. укорочения\n(VF). 0 - пропустить: импедансу\n(Z0) длина не нужна.'),
    ('Step %d of 2', 'Шаг %d из 2'), ('Cable on PORT 1 (CH0), far end', 'Кабель на ПОРТ 1 (CH0), конец'),
    ('Now put a SHORT on the far end', 'Теперь SHORT на дальний конец'), ('SHORTED', 'ЗАМКНУТ'),
    ('Nothing on the far end.', 'На конце ничего нет.'), ('A shorting plug, or the centre', 'Заглушка SHORT или центральную'),
    ('pin tied to the shield.', 'жилу на оплётку.'),
    ('No reading: calibrate HF ALL', 'Нет данных: калибруйте HF ALL'), ('(and VHF/UHF for short cables).', '(и VHF/UHF для коротких).'),
    ('Far end loaded: take the', 'На конце нагрузка: снимите'), ('antenna or load off.', 'антенну или нагрузку.'),
    ('The far end reads as a short.', 'Дальний конец замкнут.'), ('Open it (or a fault?) and MEASURE.', 'Откройте (или обрыв?), ИЗМЕРИТЬ.'),
    ('The far end doesn\'t read as', 'Дальний конец не похож'), ('a short. Check it and MEASURE.', 'на SHORT. Проверьте, ИЗМЕРИТЬ.'),
    ('IMPEDANCE (Z0)', 'ИМПЕДАНС (Z0)'), ('ohm', 'Ом'), ('Couldn\'t tell', 'Не удалось'),
    ('Try a longer cable, or check both ends.', 'Нужен кабель длиннее, или концы.'),
    ('VELOCITY FACTOR', 'КОЭФФ. УКОРОЧ.'), ('LENGTH (YOURS)', 'ДЛИНА (ВАША)'),
    ('That VF is unlikely: check the length.', 'Странный VF: проверьте длину.'), ('enter a length', 'введите длину'),
    ('%.1f ns', '%.1f нс'), ('DELAY (ONE WAY)', 'ЗАДЕРЖКА (1 СТОР.)'),
    ('Z0 from open and short: needs no VF.', 'Z0 по OPEN и SHORT, без VF.'), ('Most coax is 50 or 75 ohm.', 'Обычно кабель 50 или 75 Ом.'),
    # Calibration
    ('Step %d of 3', 'Шаг %d из 3'), ('Attach the', 'Подключите'),
    ('On PORT 1 (CH0), finger-tight,\nthen MEASURE.', 'к ПОРТУ 1 (CH0), от руки,\nзатем ИЗМЕРИТЬ.'),
    ('done', 'готово'), ('now', 'сейчас'),
    ('OPEN and LOAD read alike:\nredo OPEN.', 'OPEN и LOAD одинаковы:\nпереснимите OPEN.'),
    ('The OPEN step read a LOAD:\nredo OPEN.', 'На шаге OPEN была LOAD:\nпереснимите OPEN.'),
    ('That reads like %s.', 'Похоже на %s.'), ('an OPEN', 'OPEN'), ('a SHORT', 'SHORT'), ('a LOAD', 'LOAD'),
    ('Check the part.', 'Проверьте нагрузку.'), ('Not saved', 'Не сохранено'),
    ('Flash didn\'t keep the calibration.\nTry again; if it fails again,\nplease open an issue on GitHub.',
     'Калибровка не записалась.\nПопробуйте ещё раз; если снова,\nсообщите на GitHub.'),
    ('Calibrated', 'Откалибровано'), ('Every band in this range now\nuses it.', 'Все диапазоны этой области\nтеперь используют её.'),
    # Start-up show
    ('SWEEP ENGINE', 'ДВИЖОК РАЗВЁРТКИ'), ('WARMING UP TUBES', 'ПРОГРЕВ ЛАМП'), ('CLOCK GENERATOR', 'ГЕНЕРАТОР'),
    ('LOOKING FOR ANTENNA', 'ПОИСК АНТЕННЫ'), ('CALIBRATION', 'КАЛИБРОВКА'), ('COFFEE', 'КОФЕ'),
    ('TRUST ME', 'ВЕРЮ'), ('LOW', 'МАЛО'), ('READY.', 'ГОТОВ.'),
    # Buy an antenna
    ('Buy an antenna', 'Купить антенну'), ('BUY AN ANTENNA', 'КУПИТЬ АНТЕННУ'),
    ('868 MHz antennas for Meshtastic', 'Антенны 868 МГц для Meshtastic'),
    # Number pad
    ('Type it, then press kHz or MHz.', 'Введите и нажмите кГц или МГц.'), ('Outside this band\'s sweep', 'Вне развёртки диапазона'),
]


def enc(s):
    out = []
    for ch in s:
        o = ord(ch)
        if ch == '\n':
            out.append('\\n')
        elif ch in '"\\':
            out.append('\\' + ch)
        elif o < 0x80:
            out.append(ch)
        else:
            b = 0x84 + o - 0x410 if 0x410 <= o <= 0x44F else {'Ё': 0xC4, 'ё': 0xC5}.get(ch)
            if b is None:
                raise SystemExit(f'no code for {ch!r} in {s!r}')
            out.append('\\%03o' % b)
    return '"' + ''.join(out) + '"'


def table(name, pairs):
    seen = set()
    lines = [f'static const char *const {name}[][2] = {{']
    for en, ru in pairs:
        if en in seen:
            raise SystemExit(f'{en!r} twice in {name}')
        seen.add(en)
        lines.append(f'  {{{enc(en)}, {enc(ru)}}},   // {ru.replace(chr(10), " / ")}')
    lines.append('};')
    lines.append(f'#define {name.upper()}_N ((int)(sizeof {name} / sizeof {name}[0]))')
    return lines


if __name__ == '__main__':
    out = sys.argv[1] if len(sys.argv) > 1 else 'vna_modules'
    h = ['// Generated by tools/dtl_ru.py, do not edit: Russian for DipStick Lite (make ... RU=1).',
         '// {English as drawn, Russian in the one-byte code of dt_fonts_ru.c}', '#pragma once', '']
    h += table('l_ru_keys', KEYS) + [''] + table('l_ru_text', TEXT)
    open(f'{out}/dtl_ru.h', 'w', encoding='utf-8', newline='\n').write('\n'.join(h) + '\n')
    print(f'{len(KEYS)} keys, {len(TEXT)} texts', file=sys.stderr)
