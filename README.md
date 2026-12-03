# KONTAKTS — JTAG

Исследовательская и учебная лаборатория программаторов, аппаратных отладчиков и интерфейсов отладки микроконтроллеров и FPGA.

Цель — воспроизводимые аппаратные эксперименты: от идентификации USB-устройства до чтения памяти, аппаратной отладки и проверки протоколов. Название JTAG используется как название проекта; не все рассматриваемые интерфейсы являются JTAG.

Канал: [KONTAKTS](https://www.youtube.com/@KONTAKTS) · [GitHub AIDevelopersMonster](https://github.com/AIDevelopersMonster)

## Каталог

| Раздел | Содержание | Состояние |
|---|---|---|
| [ATMEL-JTAG-ICE](ATMEL-JTAG-ICE/) | USB-клон AVR JTAG ICE, CH340 | USB PASS; протокол не проверен |
| [DAPLink-CMSIS-DAP](DAPLink-CMSIS-DAP/) | Отладчики CMSIS-DAP | План |
| [WCH-Link](WCH-Link/) | Семейство WCH-Link | План |
| [WCH-LinkE](WCH-LinkE/) | Семейство WCH-LinkE | План |
| [USB-Blaster](USB-Blaster/) | Программирование FPGA/CPLD | План |
| [OpenOCD](OpenOCD/) | Инструментальная поддержка отладки | План |
| [Protocols](Protocols/) | JTAG, SWD, debugWIRE | План |
| [Documentation](Documentation/) | Методика и реестр испытаний | v0.1.0 |

## Правила лаборатории

- Различаем обнаружение USB, обмен с отладчиком и подтверждённую работу целевой микросхемы.
- Первые тесты не изменяют прошивки, fuse/lock bits и конфигурацию драйверов.
- Перед подключением цели проверяем распиновку, уровни сигналов, питание и общую землю.
- Храним исходные результаты, команды, версии ПО и условия эксперимента. Не объявляем непроверенные функции работающими.

## Связанные ресурсы

- [AVRDUDE](https://github.com/avrdudes/avrdude)
- [Microchip](https://www.microchip.com/)
- [OpenOCD](https://openocd.org/)
- [Arduino-Nano — наш репозиторий](https://github.com/AIDevelopersMonster/Arduino-Nano)
- [Исследование архитектуры ATmega328PB](https://doi.org/10.5281/zenodo.24746544)

Материалы сторонних производителей сохраняют собственные условия использования. Лицензия на материалы данного репозитория в начальной версии не назначена.
