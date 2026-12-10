<p align="center"><img src="docs/icon.png" width="128" alt="Иконка Bolt"></p>

<h1 align="center">Bolt</h1>

<p align="center">Приложение в строке меню macOS: не даёт Mac уснуть и умеет держать заряд на 80%.<br>
<a href="README.md">English</a></p>

<p align="center"><a href="https://github.com/igorkuznecov/boltbar/raw/main/Bolt.zip"><img src="docs/download-ru.svg" width="236" height="48" alt="Скачать Bolt для macOS"></a></p>

<p align="center">
  <img src="docs/menu-on-ru.png" width="328" alt="Меню при включённом Bolt">
  <img src="docs/menu-off-ru.png" width="328" alt="Меню при выключенном Bolt">
</p>

## Что умеет

- **Включено** — Mac не засыпает: ни экран, ни система (`caffeinate -dimsu`). При следующем запуске Bolt включается в том состоянии, в котором был при выходе.
- **Ограничить заряд до 80%** — пока Bolt включён, ставит системный лимит заряда (Настройки → Аккумулятор) на 80%, а когда выключен — снимает его. Галочка сохраняется; пока лимит не действует, пункт серый.
- **Запускать при входе** — Bolt стартует при входе в систему.

## Установка

Распакуйте `Bolt.zip` и перенесите `Bolt.app` в «Программы». Bolt не нотаризован, поэтому первый запуск macOS заблокирует: откройте Системные настройки → Конфиденциальность и безопасность и нажмите «Все равно открыть».

## Требования

- macOS 13 или новее, Apple silicon или Intel.
- Для лимита заряда нужен Mac, у которого в настройках аккумулятора есть «Лимит заряда» (проверено на macOS 27, Apple silicon). Иначе пункта в меню не будет.

## Сборка

```sh
cd "Source Code"
./build.sh
```

Нужны Command Line Tools от Xcode. Скрипт собирает универсальный `Bolt.app` с ad-hoc подписью и упаковывает его в `Bolt.zip` в корне репозитория.

## Важно

Публичного API для лимита заряда в macOS нет. Bolt использует `PowerUISmartChargeClient` из приватного фреймворка PowerUI — тот же клиент, что и Системные настройки, поэтому обновление macOS может его сломать.

## Лицензия

[MIT](LICENSE)
