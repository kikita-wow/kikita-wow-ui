# Kikita WoW UI API 1

WoW 3.3.5a, Lua 5.1. Потребитель указывает `OptionalDeps: KikitaWoWUI`, загружает `Lib\UI.lua` до своего кода и использует `local UI = KikitaUI`. Проверяется `UI.apiVersion == 1`; ревизия реализации — `UI.revision`. Без отдельного аддона работает нативная копия с тем же API.

Конструкторы возвращают кадр. Положение задаётся `SetPoint`. Программные методы `Set…` не вызывают обработчики.

## Окна

| Метод | Аргументы |
| --- | --- |
| UI.Dialog | name, title, width, height, subtitle |
| UI.Confirm | {title, text, acceptLabel, …} |
| UI.MinimapButton | id, opts |
| UI.Frame | kind, name, parent, template |

Окно: `SetTitle`, `SetSubtitle`. `UI.FocusDialog(f)`, `UI.CaptureDialog(f)`, `UI.RestoreDialog(f, state)`.

## Кнопки и переходы

| Метод | Аргументы |
| --- | --- |
| UI.Button | parent, {label, width, height, size, variant, onClick, iconTex, iconName, badge, disabled} |
| UI.CloseButton | parent, onClick |
| UI.Tooltip | text может быть функцией (с 1.2.0) |
| UI.ItemFrame | button (настоящая ячейка игры; `SetState{empty,quality,selected,pinned}`, с 1.2.0) |
| UI.IconPath | name: sort, stop, grid, gear, lock, x (с 1.2.0) |
| UI.Segmented | parent, {{value,label}, …}, value, onChange, width |
| UI.Tabs | parent, {{value,label}, …}, value, onChange, width |
| UI.NavItem | parent, {label, icon, badge, active, width, onClick} |
| UI.Keybind | parent, value, onChange, width, title (`false` — без подписи, клавиша по центру) |
| UI.Menu | owner, title, items, onPick |
| UI.Dropdown | parent, width, value, onSelect, items |

`variant`: primary, danger, ghost. `size`: sm 28, md 34, lg 40. Пункт меню: `{value, label, icon, danger, disabled, func}`, `{separator=true}`, `{label, children={…}}`.

## Ввод

| Метод | Аргументы |
| --- | --- |
| UI.Input | parent, width, text, onChange, numeric, size |
| UI.Search | parent, width, placeholder, onChange |
| UI.TextArea | parent, width, minHeight, maxHeight, text, onChange |
| UI.Check | parent, label, checked, onChange, radio |
| UI.Radio, UI.Switch | parent, label, checked, onChange |
| UI.Slider | parent, width, label, min, max, step, value, onChange |
| UI.RangeSlider | parent, width, label, min, max, low, high, onChange |

## Списки

| Метод | Аргументы |
| --- | --- |
| UI.Scroll | parent, width, height, trackWidth |
| UI.List | parent, width, height, items, onSelect, opts |
| UI.Table | parent, width, height, columns, rows, onSelect, opts |
| UI.ItemSlot | parent, onClick, onMenu |

## Сообщения и надписи

| Метод | Аргументы |
| --- | --- |
| UI.Label | parent, text, size, color, fontObject |
| UI.Alert | parent, width, text, variant, {title, action} |
| UI.Pill | parent, text, variant |
| UI.WithBadge | target, count, variant |
| UI.Progress | parent, width, value, text, variant |
| UI.Spinner | parent, size |
| UI.Toast | text, variant, seconds |
| UI.Empty | parent, width, title, text, actionLabel, onAction, icon |
| UI.Tooltip | target, title, text |
| UI.Surface, UI.Divider | parent…; оформление с живой сменой темы |

## Значения

- `SetValue`/`GetValue`: Segmented, Tabs, Slider, Dropdown, Keybind, Progress (`SetValue(nil)` — неизвестный ход).
- `SetValues`/`GetValues`: RangeSlider. `SetChecked`/`GetChecked`, `SetPartial`: Check.
- `SetRows`, `GetSelected`, `SetSort`: Table. Колонка Table: `{key, title, width, align, color}`; `color(row)` возвращает `{r,g,b}` для данных (например, цвет класса). `SetItem`, `SetSelected`: ItemSlot. `SetCount`: бейдж.
- `SetContent`, `SyncScroll`, `ScrollTo`: Scroll.

## Тема, настройки, перенос

`UI.SetTheme("dark"|"light"|"blizzard")` сохраняет и сразу перекрашивает созданные кадры, сохраняя прокрутку, текст и фокус. `UI.OnTheme(frame, paint)` — то же для своих элементов; цвета берутся из `UI.Pal()`. `UI.SetDensity("compact"|"normal"|"large")` — размер S, M, L из `/kui` (с 1.2.0): все окна кита масштабируются на 28/34, 1 и 40/34. `UI.ExportSettings()`, `UI.PrepareImport(data, schema)`, `UI.OpenTransfer(importing)`.

## Восстановление окон

`UI.RegisterView(id, getStore, capture, restore)`: `capture()` возвращает состояние или nil, `restore(state)` восстанавливает. `UI.Reload()` вызывается только по явному действию игрока. Окна возвращаются после любой перезагрузки (команда, другой аддон, сервер): они запоминаются при каждом уходе интерфейса, кроме выхода из игры или из персонажа; запись старше минуты не открывает ничего.

Поля `UI.State`, `UI.Skins` и имена с `_` не предназначены для потребителей.

## Растягивание окна

`UI.Resizable(window, {store, onResize, minWidth, minHeight})` добавляет захваты по краям и углам. `store()` возвращает таблицу из SavedVariables аддона, в неё пишутся `width` и `height`. `window.LoadSize()` заново берёт размер из `store()` (после импорта) и ужимает его до экрана (с 1.1.1). `onResize(w, h)` переставляет содержимое; вызывается сразу и при каждом изменении размера. Наименьший размер — тот, с которым окно построено, наибольший — экран. Таблица: `table:Resize(w, h)`, колонка с `grow` получает свою долю лишней ширины. `horizontal` оставляет захваты только слева и справа (высоту ставит аддон), `onStop()` вызывается, когда игрок отпустил край (с 1.2.0). До 1.1.0 функции нет, потребитель проверяет `if UI.Resizable then`.

`UI.Resizable` с 1.2.1 принимает `snapWidth(width)`: возвращает ширину, до которой подтянуть окно во время растяжения (например, целое число столбцов).

С 1.2.1 обычный вид игры использует тот же масштаб, что и кит: размеры окон совпадают. Значки по имени ставит `UI.SetIconTexture(texture, name)`.

`UI.KeepOpen(window, keep)` (с 1.2.1): Escape пропускает окно, закрывают его крестик и команды аддона. Значок для такой кнопки — `clip`.
