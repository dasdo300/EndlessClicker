# Endless Clicker — iOS 18.6.2 (сборка без мака)

Бесконечный кликер с апгрейдами: тапаешь по печеньке, покупаешь курсоры/фабрики/фермы,
престиж «Сияние» умножает весь доход навсегда. Прогресс сохраняется (UserDefaults).

## Что внутри

- `Sources/` — SwiftUI-код (EndlessClickerApp, GameState, Views: кликер / магазин / статистика)
- `Assets.xcassets/` — картинки (cookie, coin, cursor, factory, farm, mine, lab, prestige) + AppIcon
- `Info.plist` — CFBundleDisplayName "Endless Clicker", deployment target 18.6.2
- `Project.yml` — спецификация для xcodegen (генерирует `.xcodeproj` на стороне CI)
- `.github/workflows/build-ipa.yml` — облачная сборка: macOS-раннер GitHub Actions ставит xcodegen,
  собирает архив и пакует `.ipa` (ad-hoc подпись `CODE_SIGN_IDENTITY="-"` — специально для TrollStore)

## Как собрать IPA (мака нет — всё делает GitHub Actions)

1. Заведи репозиторий на GitHub (можно публичный — Actions на public-репо бесплатные;
   имя любое, например `EndlessClicker`).
2. Залей **содержимое этой папки** в корень репозитория (файлы `Project.yml`, `Info.plist`,
   папки `Sources`, `Assets.xcassets`, `.github`).
3. GitHub Actions сам запустит workflow `Build IPA` (кнопка Actions сверху).
4. Через 5–10 минут в завершённом ране нажми **Artifacts → EndlessClicker.ipa → Download**.
   (Артефакт хранится 30 дней.)

## Как поставить на телефон

**TrollStore (джейлбрейк, навсегда, без Apple ID):**
1. Скачай `.ipa` на айфон (Safari → «Загрузки»).
2. Поделись файлом в **TrollStore** (или открой в TrollStoreApp → Install IPA).
3. Иконка появится без подписи и без 7-дневной пересборки — навсегда.

**Если у тебя нет TrollStore:** тот же `.ipa` можно ставить через SideStore/AltStore
(бесплатный Apple ID, пересборка раз в 7 дней по Wi-Fi, без мака), но на джейлбрейке
TrollStore проще и навсегда.

## Настройки

- **Bundle ID:** `com.gaylauncher.endlessclicker` (если захочешь ещё одну копию — поменяй
  `bundleId` в `Project.yml` и `PRODUCT_BUNDLE_IDENTIFIER` не трогай, он берётся оттуда).
- **Deployment target:** `18.6.2` (на системах ниже 18.6.2 не поставится — как ты и просил).
- **Имя приложения:** "Endless Clicker" (`CFBundleDisplayName` в `Info.plist`).

## Если сборка упала

- Открой Actions → ран → «build-ipa» и посмотри лог шага, где красный крест (обычно это
  `xcodegen generate` или `archive`). Приложи лог — починю.
- Частая причина: имя папки/файла не ASCII — тут всё ASCII, проблем быть не должно.

## Сброс прогресса

В приложении: вкладка «Статистика» → «Сбросить игру» (с подтверждением).