# Redmi Note 8T (willow) · LineageOS 24.0

Ядро Linux 4.14 для Android 17 с SukiSU Ultra (ветка builtin). Основа — LineageOS для SM6125 с конфигурацией ginkgo/willow. Ревизии ядра, SukiSU, Clang и AnyKernel3 закреплены в build.sh. Физический Redmi Note 8T для проверки загрузки недоступен.

## Сборка и установка

Во вкладке Actions откройте успешный запуск Build willow kernel и скачайте артефакт willow-lineage24-sukisu. Распакуйте внешний архив. Для установки через recovery предназначен внутренний файл willow-lineage24-sukisu.zip. Контрольные суммы находятся в SHA256SUMS.

Перед установкой сохраните boot.img именно от установленной сборки LineageOS. Для восстановления на разблокированном загрузчике используйте fastboot flash boot boot.img. Установщик заменяет ядро внутри текущего boot-раздела и сохраняет ramdisk и дерево устройства. Официальная прошивка объединяет ginkgo и willow, поэтому recovery может показывать любое из этих имён. Целевое устройство этой сборки — Redmi Note 8T. Для управления root нужен менеджер SukiSU Ultra с подписью проекта (пакет com.sukisu.ultra).

## Производительность и батарея

По умолчанию действует штатная таблица GPU LineageOS с максимумом 950 МГц. Ручной разгон поднимает только верхнюю ступень Adreno 610 до 979,2 МГц под нагрузкой. Используется тот же класс напряжения. Запись gpu_oc принимает 1 или 0, требует root и сбрасывается при перезагрузке. Пониженные ступени и штатное терморегулирование действуют в обоих режимах. Стабильность разгона зависит от экземпляра чипа.

Для применения настроек с компьютера скопируйте скрипт на телефон и запустите нужную команду. Разрешите shell доступ к root в менеджере.

```sh
adb push willow-profile.sh /data/local/tmp/willow-profile.sh
adb shell su -c 'sh /data/local/tmp/willow-profile.sh status'
adb shell su -c 'sh /data/local/tmp/willow-profile.sh battery'
```

Профиль battery отключает разгон, ограничивает GPU до штатной ступени 745 МГц и выбирает для каждого кластера CPU доступную частоту до 80% паспортного максимума, учитывая действующие ограничения. Включает schedutil при наличии. Реальное время работы зависит от нагрузки. Перезагрузка возвращает настройки прошивки. Для отдельной проверки разгона перезагрузитесь после профиля battery.

```sh
adb shell su -c 'sh /data/local/tmp/willow-profile.sh gpu-oc-on'
adb shell su -c 'cat /sys/class/kgsl/kgsl-3d0/gpuclk'
adb shell su -c 'sh /data/local/tmp/willow-profile.sh gpu-oc-off'
```

Интеграция использует исходники LineageOS, SukiSU Ultra и AnyKernel3. За основу точек подключения SukiSU взята работа rasvanjaya21/kernel-ksu-next-ginkgo.
