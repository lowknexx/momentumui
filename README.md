# Momentum UI

Momentum — библиотека интерфейса для Roblox на Luau. Модули приложения добавляются через публичный API. При создании окна библиотека не добавляет демонстрационных модулей.

## Установка

Опубликуй `momentum_ui.lua` в корне репозитория `lowknexx/kontra`. Основной скрипт может загружать библиотеку отдельно.

```lua
local Momentum = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/lowknexx/kontra/main/momentum_ui.lua"
))()

local Window = Momentum:CreateWindow({
    Title = "momentum",
    MenuKey = Enum.KeyCode.Insert,
    Blur = true,
})
```

`momentum.lua` также содержит готовый загрузчик с локальным fallback для разработки.

## Вкладки и секции

Встроенные вкладки — Combat, ESP, Visuals, World, Player и Settings.

```lua
local Combat = Window:GetTab("Combat")
local General = Combat:CreateSection("General", {
    Column = "Left",
})

local Tools = Window:CreateTab("Tools", "wrench")
local ToolsSection = Tools:CreateSection("Tools", {
    Column = "Left",
})
Tools:Select()
```

Альтернативная форма:

```lua
local Extra = Window:CreateTab({
    Name = "Extra",
    Icon = "layers",
})

local Section = Window:CreateSection("Extra", "General", {
    Column = "Right",
})

Window:SelectTab("Extra")
```

- `CreateTab(name, icon)` создаёт вкладку и возвращает объект Tab. Повторный вызов с существующим именем возвращает уже созданную вкладку.
- `GetTab(name)` возвращает объект Tab или `nil`.
- `CreateSection(title, options)` создаёт секцию внутри Tab.
- `Column` принимает `"Left"` или `"Right"`.
- В Combat и ESP правая колонка зарезервирована для превью. Settings зарезервирована для встроенных настроек.
- Дополнительные вкладки находятся в прокручиваемой боковой панели.

Поддерживаются Lucide-иконки `crosshair`, `eye`, `palette`, `globe`, `user-round`, `settings`, `layout-grid`, `activity`, `box`, `circle-dot`, `code`, `folder`, `gamepad-2`, `layers`, `mouse`, `shield`, `sliders-horizontal`, `star`, `wrench`, `zap`. Можно передать Roblox asset URI другой иконки Lucide.

## Создание модулей

Логика модуля должна находиться в callback основного скрипта. Пример нейтрального переключателя:

```lua
local Settings = Window:CreateSection("Visuals", "Display")

local Enabled = Settings:AddToggle({
    Name = "Enabled",
    Flag = "display.enabled",
    Default = false,
    Callback = function(value)
        print("Enabled:", value)
    end,
})

local Opacity = Settings:AddSlider({
    Name = "Opacity",
    Flag = "display.opacity",
    Min = 0,
    Max = 100,
    Step = 5,
    Default = 50,
    Suffix = "%",
    Callback = function(value)
        print("Opacity:", value)
    end,
})
```

`Flag` — необязательный уникальный идентификатор. Значения флагов находятся в `Window.Flags` и включаются в встроенные конфиги.

## Контролы

Все контролы создаются методами объекта Section.

| Метод | Параметры |
|---|---|
| `AddToggle` | `Name`, `Default` (boolean), `Flag`, `Callback(value)` |
| `AddCheckbox` | `Name`, `Default` (boolean), `Flag`, `Callback(value)` |
| `AddSlider` | `Name`, `Min`, `Max`, `Step`, `Default`, `Suffix`, `Flag`, `Callback(value)` |
| `AddDropdown` | `Name`, `Values` (массив), `Default`, `Flag`, `Callback(value)` |
| `AddTextbox` | `Name`, `Placeholder`, `Default`, `Flag`, `Callback(value)` |
| `AddKeybind` | `Name`, `Default`, `Flag`, `Callback(key)`, `OnPressed(keyCode)`, `BindTo` |
| `AddButton` | `Name`, `Callback()` |
| `AddLabel` | Строка или таблица с `Name` / `Text` |
| `AddDivider` | Без параметров |

Пример:

```lua
local Mode = Settings:AddDropdown({
    Name = "Mode",
    Values = {"Normal", "Compact"},
    Default = "Normal",
    Flag = "display.mode",
    Callback = function(value)
        print(value)
    end,
})

Settings:AddCheckbox({Name = "Grid", Default = false, Flag = "display.grid"})
Settings:AddTextbox({Name = "Label", Placeholder = "Enter text", Flag = "display.label"})
Settings:AddButton({Name = "Reset", Callback = function()
    Enabled:SetValue(false)
    Opacity:SetValue(50)
end})

Settings:AddLabel("Controls")
Settings:AddDivider()
```

Контролы со значением возвращают объект со следующими методами:

```lua
print(Opacity:GetValue())
Opacity:SetValue(75)
Opacity:SetValue(50, true) -- без основного Callback

local disconnect = Opacity:OnChanged(function(value)
    print("New value:", value)
end)

disconnect()
Mode:Destroy()
```

Начальное значение применяется без основного callback. `AddTextbox` вызывает callback после завершения ввода. `AddLabel` возвращает объект с методом `SetText(text)`. Все контролы поддерживают `Destroy()`.

## Кейбинды

Кейбинд может переключать связанный Toggle и отображать его состояние в Keybind List.

```lua
local Bind = Settings:AddKeybind({
    Name = "Display enabled",
    Default = "V",
    BindTo = Enabled,
    Flag = "display.bind",
    OnPressed = function(keyCode)
        print("Pressed:", keyCode.Name)
    end,
})
```

Чтобы зарегистрировать собственный модуль только в визуальном списке кейбиндов:

```lua
Window.SetKeybind("Display enabled", Enum.KeyCode.V, true)
Window.RemoveKeybind("Display enabled")
```

## Превью персонажей

Combat и ESP имеют независимый выбор зон тела. Допустимые имена R6-зон:
`Head`, `Torso`, `Left Arm`, `Right Arm`, `Left Leg`, `Right Leg`.

```lua
local combatRegions = Window:GetSelectedRegions("Combat")
local espRegions = Window:GetSelectedRegions("ESP")

Window:SetRegionSelected("Combat", "Head", true)

local unsubscribe = Window:OnRegionChanged(function(region, selected, tab)
    print(tab, region, selected)
end)
```

Выбор относится исключительно к встроенной 3D-модели превью. Значения сохраняются в конфиге.

## Завершение работы

```lua
Window:OnUnload(function()
    unsubscribe()
    -- Отключить принадлежащие твоему модулю события и освободить ресурсы.
end)

-- Удалить отдельную секцию:
ToolsSection:Destroy()

-- Или выгрузить интерфейс:
Window:Unload()
```

Библиотека экспортирует также `Window.Pages` (объекты страниц Roblox), `Window.Tabs` (объекты Tab) и `Window.Gui` (корневой ScreenGui).
