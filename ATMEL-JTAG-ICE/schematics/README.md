# Схемы, документация и аналоги AVR JTAG ICE

Проверено 2026-12-04. Точная схема PCB 00532SP13067 (ATmega16A + CH340T + TI LV244A + AMS1117-3.3) не найдена. **Схемы ниже не являются схемой нашего экземпляра.** Они нужны для сопоставления; не переносить их распиновки, положения перемычек и fuse/firmware в наш проект без проверки.

Собственная предварительная [функциональная схема SVG](../hardware/block-diagram.svg) сохранена в репозитории. [План прозвонки](../labs/LAB-JTAG-02/README.md).

| ID | Источник и прямые ссылки | Что установлено | Отличия |
|---|---|---|---|
| S01 | Atmel, [AVR JTAG ICE User Guide, 2475A-09/01](https://ww1.microchip.com/downloads/en/DeviceDoc/DOC2475.PDF), §2.3–2.4, §5 | Оригинальная нумерация JTAG и архитектура модулей | RS-232, другая схема питания; не наш клон |
| S02 | [Клон AVR JTAG ICE, Библиотека радиолюбителя](https://d88b.ru/shemy/mikrokontrollery/klon-avr-jtag-ice/) | ATmega16, 7.3728 MHz, CD74AC244, схема и BOM | MAX232, иной буфер и источник питания |
| S03 | emmd lab, [USB JTAG ICE](https://emmd.ro/jtag-ice-usb), [схема PDF](https://emmd.ro/wp-content/uploads/2013/07/usb_jtag_schematic.pdf), [сервисный адаптер PDF](https://emmd.ro/wp-content/uploads/2013/07/if_update.pdf) | ATmega16, FT232BM, USB-питание, UART, ISP через адаптер; оба PDF визуально просмотрены | Нет CH340T и отдельного LV244A; иная коммутация; автор разрешает распространение схемы |
| S04 | [vyivanov/AVR-JTAG-ICE-mkI](https://github.com/vyivanov/AVR-JTAG-ICE-mkI), [Eagle CAD](https://github.com/vyivanov/AVR-JTAG-ICE-mkI/tree/master/eagle) | Редактируемый проект клона | FT232; лицензия отдельно не подтверждена |
| S05 | [LCSOFT AVR-JTAG Rev.A, 2011-01-07, PDF](https://www.openimpulse.com/blog/wp-content/uploads/wpsc/downloadables/AVR-JTAG-Schematic-Diagram.pdf), [страница изделия](https://www.openimpulse.com/blog/products-page/product-category/usb-jtag-emulator-avr-microcontrollers/) | ATmega16/32, PL2303HX, 12/7.3728 MHz, два VCC в JTAG, прямые линии через резисторы; PDF визуально просмотрен | Нет LV244A, другой USB-UART, иная схема питания |
| S06 | [MadWizard AVR JTAG adapter](https://www.madwizard.org/electronics/projects/avrjtag) | Вариант IsoJtagISP с буферизацией и защитой; автор сообщает об исправлении OE и неполной проверке | Иная PCB; условия использования ограничены некоммерческим применением |
| S07 | [gen-so/AVR-JTAG-ICE-Version-2.0](https://github.com/gen-so/AVR-JTAG-ICE-Version-2.0), [схема в USB_JTAG_ICE](https://github.com/gen-so/AVR-JTAG-ICE-Version-2.0/blob/main/USB_JTAG_ICE/schematics.JPG) | README: CH340T + ATmega16 + HC245; приложенная схема отдельно просмотрена и фактически содержит FT232RL, без HC245 | Даже собственная приложенная схема не соответствует описанию этого клона; только аналог. Маркетинговое Version 2.0 не доказывает протокол mkII |
| S08 | [ElectroDragon AVR USB JTAG ICE](https://w.electrodragon.com/w/AVR_USB_JTAG_ICE_Programmer) | CH340/CH341, описание питания и legacy AVR Studio | Источник рекомендует pin 7 NC, у нашего корпуса pin 7 VCC; не использовать инструкции по обновлению |
| S09 | [Flux Workshop, LC Technology AVR JTAG](https://fluxworkshop.com/products/caaa100030-usb-jtag-for-avr-lc-blue?variant=32458612015164) | По индексированному описанию CH340T + ATmega16A; страница непосредственно не открылась | Не подтверждены совпадение PCB и схемы |

## Сопоставление для реконструкции

1. S02 — наиболее полезен для ATmega16 и внешнего буфера 244.
2. S05 — полезен для сравнения внешнего разъёма и применения линий SPI/Port B вместо собственного JTAG U2; это не подтверждает разводку нашей PCB.
3. S03/S04 — сравнение USB-UART, последовательной связи и сервисного программирования.
4. S07/S08 — ближайшее по классу USB-устройство, но отличается буфером/питанием.
5. S01 и datasheets компонентов — нормативная основа сравнения, а не заводская схема клона.

## Хранение материалов

Сохранены адреса оригинальных схем и авторские атрибуции. Сторонние бинарные файлы в этот коммит не включены; условия повторной публикации большинства не установлены. У S03 разрешено распространение схемы; [Fetch-ReferenceSchematics.ps1](Fetch-ReferenceSchematics.ps1) скачивает её и (по отдельному флагу) другие материалы для локального изучения. Не загружает прошивки, драйверы и не выполняет скачанные файлы. Скачивание и проверка контрольных сумм на компьютере владельца ещё не проводились.

Не использовать встречающиеся в источниках файлы firmware и рекомендации по fuse, bootloader или автоматическому upgrade для нашей платы.
