# Kikita WoW UI API 1

WoW 3.3.5a, Lua 5.1. Потребитель указывает OptionalDeps: KikitaWoWUI и загружает Lib\UI.lua до своего кода. Проверяется UI.apiVersion == 1. При отсутствии отдельного аддона используется нативная копия из .github/shared.

## Компоненты

| Метод | Аргументы |
| --- | --- |
| UI.Dialog | name, title, width, height, subtitle (необязательно) |
| UI.Button | parent, {label, width, height, size, variant, onClick, iconTex, badge} |
| UI.Input | parent, width, text, onChange, numeric, size |
| UI.TextArea | parent, width, minHeight, maxHeight, text, onChange |
| UI.Check / UI.Radio | parent, label, checked, onChange |
| UI.Segmented | parent, {{value,label}, ...}, value, onChange, width |
| UI.Slider | parent, width, label, min, max, step, value, onChange |
| UI.RangeSlider | parent, width, label, min, max, low, high, onChange |
| UI.Dropdown | parent, width, value, onSelect, items |
| UI.Scroll | parent, width, height |
| UI.Label | parent, text, size, color, fontObject |
| UI.Alert / UI.Pill | parent, width, text, variant / parent, text, variant |
| UI.WithBadge | target, count, variant |
| UI.Keybind | parent, value, onChange, width |
| UI.Tooltip | target, title, text |
| UI.Frame | kind, name, parent, template |

Компоненты возвращают кадр. Геометрия задаётся SetPoint и SetSize. TextArea предоставляет editBox, Input предоставляет editBox и методы ввода. Dropdown принимает {value,label} и {label,children={...}}. Scroll предоставляет scroll, SetContent(child) и SyncScroll(). Скроллбар появляется только при переполнении.

Dialog предоставляет SetTitle и SetSubtitle. UI.FocusDialog поднимает окно. UI.CaptureDialog и UI.RestoreDialog сохраняют положение относительно центра экрана. UI.Surface и UI.OnTheme позволяют оформлять собственные карточки с живой сменой темы. Цвет UI.Label можно задавать именем токена, например textMuted.

SetValue/GetValue доступны у Slider, Segmented, Dropdown и Keybind. RangeSlider имеет SetValues/GetValues. Check имеет SetChecked/GetChecked. WithBadge имеет SetCount. Программные setter не вызывают callback. Dropdown.SetItems заменяет дерево без пересоздания кадра.

## Настройки и тема

При включённом аддоне по умолчанию используется Kikita Dark. Светлая тема выбирается в окне /kui. Старое значение Blizzard, использовавшееся по умолчанию, один раз мигрирует в Dark. Старые экспорты схемы 1 принимаются. Нативная реализация без отдельного аддона использует тот же макет с оформлением Blizzard.

UI.SetTheme(theme) сохраняет и немедленно перекрашивает существующие кадры. Прокрутка, введённый текст и фокус сохраняются. Плотность схемы 1 сохраняется для совместимости. Размеры sm, md, lg составляют 28, 34 и 40 единиц. UI.OpenTransfer(importing) переносит настройки UI.

## Восстановление окон

UI.RegisterView(id, getStore, capture, restore) регистрирует вид окна. getStore() возвращает собственный объект SavedVariables аддона. capture() возвращает nil для закрытого окна или таблицу положения, вкладки и прокрутки. restore(state) открывает окно и восстанавливает вид.

UI.Reload() сохраняет вид зарегистрированных окон и вызывает ReloadUI по явному действию пользователя. При PLAYER_ENTERING_WORLD данные используются один раз. Обычный выход очищает маркеры. Захват клавиш и незавершённые диалоги не восстанавливаются. Данные вида не включаются в экспорт.

UI.Keybind прекращает захват после назначения, Escape, скрытия или начала боя. Потребитель отвечает за проверку занятой привязки и её назначение. Публичный API сохраняет версию 1, ревизия реализации доступна в UI.revision. Внутренние UI.State и методы UI_* не предназначены для потребителей.

Нативный вариант генерируется tools/sync-shared.cjs. После изменения общей реализации синхронизировать копии и проверить порядок загрузки TOC.
