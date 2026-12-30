# Kikita WoW UI API 1

WoW 3.3.5a, Lua 5.1. В TOC потребителя указать OptionalDeps: KikitaWoWUI и загрузить `Lib\UI.lua` до собственного кода.
В начале Lua файла получить local UI = KikitaUI. Проверять UI.apiVersion == 1.
В TOC указывать пути с обратным слешем, например `Lib\UI.lua`. Корневой `Bindings.xml` клиент загружает автоматически.

Компоненты возвращают кадр WoW. Геометрию задают SetPoint и SetSize.

| Метод | Аргументы |
| --- | --- |
| UI.Dialog | name, title, width, height |
| UI.Button | parent, {label, width, size, variant, onClick, iconTex, badge} |
| UI.Input | parent, width, text, onChange, numeric, size |
| UI.TextArea | parent, width, minHeight, maxHeight, text, onChange |
| UI.Check | parent, label, checked, onChange |
| UI.Segmented | parent, options, value, onChange, width |
| UI.Slider | parent, width, label, min, max, step, value, onChange |
| UI.RangeSlider | parent, width, label, min, max, low, high, onChange |
| UI.Dropdown | parent, width, value, onSelect, items |
| UI.Label | parent, text, size, color, fontObject |
| UI.Alert | parent, width, text, variant |
| UI.Pill | parent, text, variant |
| UI.WithBadge | target, count, variant |
| UI.Frame | kind, name, parent, template |

Темы blizzard, dark, light. Размеры sm, md, lg. Варианты primary, danger, ok, warn.
Segmented принимает пары {value,label}. Dropdown принимает узлы {value,label} либо {label,children={...}}.
TextArea возвращает контейнер с editBox. Для событий и таймеров предназначен UI.Frame.
UI.Open() открывает галерею повторно без скрытия. UI.OpenTransfer(importing) переносит только настройки ui.
Настройки темы и плотности имеют схему 1. Сохранение выполняется кнопкой «Сохранить и перезагрузить UI» внизу галереи.
Изменение темы применяется к вновь создаваемым элементам. Уже созданные окна потребителей обновляются самим потребителем.

Внутренние поля UI.State и методы UI_* не являются публичным API потребителей.
Экспорт и импорт демонстрационных фильтров галереи не поддерживаются, они не являются настройками поиска.
UI.Keybind(parent, value, onChange, width) захватывает сочетание и передаёт его onChange. Escape, скрытие и бой выключают захват. Назначение привязки и проверка занятого действия принадлежат потребителю.
UI.Tooltip(target, title, text) добавляет подсказку с выбором стороны.


UI.Input возвращает элемент с editBox и методами SetText/GetText/SetFocus/ClearFocus/SetMaxLetters/HighlightText во всех темах. Для OnTextChanged используйте callback конструктора или editBox.
SetValue/GetValue доступны у Slider, Segmented, Dropdown и Keybind. RangeSlider имеет SetValues/GetValues. Check имеет SetChecked/GetChecked. WithBadge возвращает badge даже для нуля и имеет SetCount. Программные setter не вызывают callback. Dropdown.SetItems заменяет дерево без пересоздания кадра.
Нативный вариант API из .github/shared/UI.lua генерируется tools/sync-shared.cjs. Он используется только при отсутствии загруженного UI аддона. Исходники компонентов — в этом репозитории.
