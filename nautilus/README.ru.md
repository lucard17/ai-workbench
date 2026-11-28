# Nautilus (Файлы) — «Copy path» в меню правого клика

## Основной способ — расширение (пункт прямо в меню)

`extensions/copy_path.py`: правый клик по файлу → **Copy path**; правый клик по пустому месту папки → **Copy folder path**. Сценарии (ниже) всегда живут в подменю «Сценарии», поэтому для пункта верхнего уровня нужно расширение.

Как устроено: пакет `python3-nautilus` учит Nautilus загружать расширения на Python из `~/.local/share/nautilus-python/extensions/`; расширение добавляет пункт меню и отдаёт путь в `wl-copy`.

```bash
sudo apt-get install -y python3-nautilus      # один раз
ln -sfn "$PWD/nautilus/extensions/copy_path.py" ~/.local/share/nautilus-python/extensions/copy_path.py
nautilus -q                                   # перезапуск Файлов
```

Откат: `rm ~/.local/share/nautilus-python/extensions/copy_path.py` (и при желании `sudo apt remove python3-nautilus`).

Без расширения: выделить файл → `Ctrl+C` → вставить в терминал (`Ctrl+Shift+V`) — вставится путь. В Zed: правый клик в панели файлов → Copy Path / Copy Relative Path.

Попутно заработало расширение самого Ghostty (`/usr/share/nautilus-python/extensions/ghostty.py`, из пакета ghostty) — пункт «Open in Ghostty».

Пробовали и сценарий (`~/.local/share/nautilus/scripts/`), но сценарии всегда в подменю «Сценарии» — убран 17.11.2026 в пользу расширения.
