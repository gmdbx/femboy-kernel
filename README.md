# Redmi Note 8T (willow) · LineageOS 24.0

Ядро Linux 4.14 для Android 17 с SukiSU Ultra (ветка builtin). Основа — LineageOS для SM6125 с конфигурацией ginkgo/willow. Ревизии ядра, SukiSU, Clang и AnyKernel3 закреплены в build.sh. Физический Redmi Note 8T для проверки загрузки недоступен.

## Сборка и установка

Во вкладке Actions откройте успешный запуск Build willow kernel и скачайте артефакт willow-lineage24-sukisu. Распакуйте внешний архив. Для установки через recovery предназначен внутренний файл willow-lineage24-sukisu.zip. Контрольные суммы находятся в SHA256SUMS.

Перед установкой сохраните boot.img именно от установленной сборки LineageOS. Для восстановления на разблокированном загрузчике используйте fastboot flash boot boot.img. Установщик заменяет ядро внутри текущего boot-раздела и сохраняет ramdisk и дерево устройства. Официальная прошивка объединяет ginkgo и willow, поэтому recovery может показывать любое из этих имён. Целевое устройство этой сборки — Redmi Note 8T. Для управления root нужен менеджер SukiSU Ultra с подписью проекта (пакет com.sukisu.ultra).

## Частоты CPU и GPU

В настройках версия ядра содержит «femboy kernel by @hryyj». Выдайте выбранному менеджеру ядра root в SukiSU Ultra. Для CPU доступны scaling_min_freq и scaling_max_freq в каталогах cpufreq/policy*, для Adreno — min_freq и max_freq в kgsl-3d0/devfreq. Доступные ступени определяет драйвер, температурные ограничения имеют приоритет.
