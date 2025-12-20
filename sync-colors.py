#!/usr/bin/env python3
# -*- coding: utf-8 -*-

import json
import re
import os
from pathlib import Path

# Путь к корню проекта
PROJECT_ROOT = Path(__file__).parent
THEME_DIR = PROJECT_ROOT / "Retro95-Dark"
PALETTE_FILE = PROJECT_ROOT / "colors-palette.json"

def load_palette():
    """Загружает палитру из JSON файла"""
    with open(PALETTE_FILE, 'r', encoding='utf-8') as f:
        return json.load(f)

def update_gtk3_css(palette):
    """Обновляет базовую палитру в gtk-3.0/gtk.css"""
    css_file = THEME_DIR / "gtk-3.0" / "gtk.css"
    
    with open(css_file, 'r', encoding='utf-8') as f:
        content = f.read()
    
    # Находим секцию базовой палитры (между /* Base color palette */ и /* Theme color definitions */)
    pattern = r'(/\* Base color palette \*/\n)(.*?)(\n/\* Theme color definitions \*/\n)'
    
    # Генерируем новую палитру
    palette_lines = []
    for color_name in sorted(palette.keys()):
        hex_value = palette[color_name]
        palette_lines.append(f'@define-color {color_name} {hex_value};')
    
    new_palette_section = '\n'.join(palette_lines)
    
    # Заменяем секцию палитры
    new_content = re.sub(
        pattern,
        r'\1' + new_palette_section + r'\3',
        content,
        flags=re.DOTALL
    )
    
    with open(css_file, 'w', encoding='utf-8') as f:
        f.write(new_content)
    
    print(f"✓ Обновлен {css_file}")

def update_gtk2_gtkrc(palette):
    """Обновляет gtk_color_scheme в gtk-2.0/gtkrc"""
    gtkrc_file = THEME_DIR / "gtk-2.0" / "gtkrc"
    
    with open(gtkrc_file, 'r', encoding='utf-8') as f:
        lines = f.readlines()
    
    # Маппинг цветов для GTK-2
    gtk2_mapping = {
        'fg_color': palette['color_gray_text'],
        'bg_color': palette['color_gray_bg'],
        'base_color': palette['color_gray_base'],
        'text_color': palette['color_gray_text'],
        'selected_bg_color': palette['color_accent_teal'],
        'selected_fg_color': palette['color_white']
    }
    
    # Генерируем строку gtk_color_scheme
    color_scheme_parts = []
    for key, value in gtk2_mapping.items():
        color_scheme_parts.append(f"{key}:{value}")
    
    color_scheme_str = "\\n".join(color_scheme_parts)
    color_scheme_line = f'gtk_color_scheme = "{color_scheme_str}"'
    
    # Заменяем строку 4 (индекс 3)
    if len(lines) > 3 and 'gtk_color_scheme' in lines[3]:
        lines[3] = color_scheme_line + '\n'
    else:
        # Ищем строку с gtk_color_scheme
        for i, line in enumerate(lines):
            if line.strip().startswith('gtk_color_scheme'):
                lines[i] = color_scheme_line + '\n'
                break
    
    with open(gtkrc_file, 'w', encoding='utf-8') as f:
        f.writelines(lines)
    
    print(f"✓ Обновлен {gtkrc_file}")

def update_xfwm4_themerc(palette):
    """Обновляет цвета текста в xfwm4/themerc"""
    themerc_file = THEME_DIR / "xfwm4" / "themerc"
    
    with open(themerc_file, 'r', encoding='utf-8') as f:
        content = f.read()
    
    # Используем color_gray_text_light для текста окон
    text_color = palette['color_gray_text_light']
    
    # Заменяем active_text_color и inactive_text_color
    content = re.sub(
        r'active_text_color=#[0-9a-fA-F]{6}',
        f'active_text_color={text_color}',
        content
    )
    content = re.sub(
        r'inactive_text_color=#[0-9a-fA-F]{6}',
        f'inactive_text_color={text_color}',
        content
    )
    
    with open(themerc_file, 'w', encoding='utf-8') as f:
        f.write(content)
    
    print(f"✓ Обновлен {themerc_file}")

def update_xfce_notify_gtkrc(palette):
    """Обновляет цвета в xfce-notify-4.0/gtkrc"""
    gtkrc_file = THEME_DIR / "xfce-notify-4.0" / "gtkrc"
    
    with open(gtkrc_file, 'r', encoding='utf-8') as f:
        content = f.read()
    
    # Заменяем bg[NORMAL]
    content = re.sub(
        r'bg\[NORMAL\] = "#[0-9a-fA-F]{6}"',
        f'bg[NORMAL] = "{palette["color_gray_base_alt"]}"',
        content
    )
    
    # Заменяем border-color
    content = re.sub(
        r'XfceNotifyWindow::border-color = "#[0-9a-fA-F]{6}"',
        f'XfceNotifyWindow::border-color = "{palette["color_black"]}"',
        content
    )
    
    with open(gtkrc_file, 'w', encoding='utf-8') as f:
        f.write(content)
    
    print(f"✓ Обновлен {gtkrc_file}")

def update_xfce_notify_css(palette):
    """Обновляет цвета в xfce-notify-4.0/gtk.css"""
    css_file = THEME_DIR / "xfce-notify-4.0" / "gtk.css"
    
    with open(css_file, 'r', encoding='utf-8') as f:
        lines = f.readlines()
    
    # Обрабатываем построчно
    for i, line in enumerate(lines):
        # Заменяем background-color в основном блоке
        if 'background-color:' in line and '#XfceNotifyWindow {' in ''.join(lines[max(0, i-2):i+1]):
            lines[i] = re.sub(
                r'background-color: #[0-9a-fA-F]{6};',
                f'background-color: {palette["color_gray_base_alt"]};',
                line
            )
        # Заменяем color в основном блоке
        elif '  color:' in line and '#XfceNotifyWindow {' in ''.join(lines[max(0, i-3):i+1]):
            lines[i] = re.sub(
                r'  color: #[0-9a-fA-F]{6};',
                f'  color: {palette["color_white"]};',
                line
            )
        # Заменяем border в основном блоке (не :hover)
        elif '  border: 1px solid' in line and '#XfceNotifyWindow:hover' not in ''.join(lines[max(0, i-5):i+1]):
            lines[i] = re.sub(
                r'  border: 1px solid #[0-9a-fA-F]{6};',
                f'  border: 1px solid {palette["color_black"]};',
                line
            )
        # Заменяем border в :hover блоке
        elif '  border: 1px solid' in line and '#XfceNotifyWindow:hover' in ''.join(lines[max(0, i-3):i+1]):
            lines[i] = re.sub(
                r'  border: 1px solid #[0-9a-fA-F]{6};',
                f'  border: 1px solid {palette["color_gray_bright"]};',
                line
            )
    
    with open(css_file, 'w', encoding='utf-8') as f:
        f.writelines(lines)
    
    print(f"✓ Обновлен {css_file}")

def main():
    """Главная функция"""
    if not PALETTE_FILE.exists():
        print(f"Ошибка: файл {PALETTE_FILE} не найден")
        return
    
    if not THEME_DIR.exists():
        print(f"Ошибка: директория {THEME_DIR} не найдена")
        return
    
    print("Загрузка палитры...")
    palette = load_palette()
    print(f"Загружено {len(palette)} цветов\n")
    
    print("Обновление файлов...")
    update_gtk3_css(palette)
    update_gtk2_gtkrc(palette)
    update_xfwm4_themerc(palette)
    update_xfce_notify_gtkrc(palette)
    update_xfce_notify_css(palette)
    
    print("\n✓ Синхронизация завершена!")

if __name__ == '__main__':
    main()

