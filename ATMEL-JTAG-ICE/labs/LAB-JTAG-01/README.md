# LAB-JTAG-01 — идентификация USB-устройства

**Дата:** 2026-12-03. **Режим:** без изменения прошивок, драйверов и конфигурации целевой микросхемы.

## Команды

```powershell
Get-PnpDevice -PresentOnly |
    Where-Object {
        $_.FriendlyName -match 'JTAG|Atmel|FTDI|CH340|COM\d+'
    } |
    Format-Table Status, FriendlyName, InstanceId -AutoSize

avrdude -c "?" 2>&1 |
    Select-String "jtag|atmelice"
```

## Результат

- `USB-SERIAL CH340 (COM4)`, `VID_1A86&PID_7523`, статус `OK`.
- Владелец подтвердил принадлежность COM4 данному устройству.
- В AVRDUDE есть `jtag1`, `jtagmkI` и `jtag1slow`.

См. [console-excerpt.txt](console-excerpt.txt). Приведены только значимые строки из переданного вывода; локальный суффикс PnP InstanceId опущен.

## Критерии

| Критерий | Статус |
|---|---|
| ОС обнаружила USB-UART | PASS |
| Привязка COM4 к экземпляру подтверждена | PASS |
| AVRDUDE перечисляет профили mkI | PASS |
| Ответ устройства на команды mkI | NOT TESTED |
| Работа с целевой микросхемой | NOT TESTED |

**Итог:** первичная USB-идентификация завершена. Работоспособность аппаратной отладки не подтверждена; испытания следующих этапов отложены.
