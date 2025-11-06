# UWU Module Usage Guide

## Quick Start

To use the UWU module in your Python scripts:

```python
import uwu  # type: ignore[import-not-found]

# Use the convenience functions
uwu.info("This is an info message")
uwu.debug("This is a debug message")
uwu.error("This is an error message")

# Set verbosity
uwu.set_verbosity(2)  # 0=silent, 1=errors, 2=info, 3=debug
uwu.set_silent()      # Set to silent mode
uwu.set_verbose_level_3()  # Set to maximum verbosity
```

## Customizing the Theme

### Easy Customization - Pre-built Themes

```python
import uwu  # type: ignore[import-not-found]

# Use Arda theme
uwu.apply_arda_theme()
uwu.info("Now using [Arda] prefix and different emojis")

# Use OwO theme
uwu.apply_owo_theme()
uwu.info("Now using [OwO] prefix")
```

### Advanced Customization

```python
import uwu  # type: ignore[import-not-found]

# Create custom config
config = uwu.UWUConfig()
config.PREFIX = "[MyProject]"

# Change colors
config.COLORS["blue"] = "\033[0;95m"  # Purple instead of blue

# Change emojis
config.EMOJIS[1] = "🔴"  # Error
config.EMOJIS[2] = "🟢"  # Info
config.EMOJIS[3] = "🔵"  # Debug

# Change level names
config.LEVEL_NAMES[2] = "MY_INFO"

# Create new UWU instance with custom config
custom_uwu = uwu.UWU(config)
custom_uwu.info("Using custom theme!")
```

## What You Can Customize

In the `UWUConfig` class:

1. **PREFIX** - Change `[UwU]` to any text
2. **COLORS** - Modify ANSI color codes
3. **EMOJIS** - Change emojis for each level
4. **LEVEL_NAMES** - Customize level names
5. **DEFAULT_VERBOSITY** - Set default verbosity level

## Color Codes Reference

Common ANSI color codes:
- `\033[0m` - Reset
- `\033[0;31m` - Red
- `\033[0;32m` - Green
- `\033[0;33m` - Yellow
- `\033[0;34m` - Blue
- `\033[0;35m` - Magenta
- `\033[0;36m` - Cyan
- `\033[0;37m` - White
- `\033[0;90m` - Bright Black (gray)
- `\033[0;91m` - Bright Red
- etc.

## Verbosity Levels

- **0 (SILENT)** - No output
- **1 (ERROR)** - Only errors and warnings
- **2 (INFO)** - Normal operation (default)
- **3 (DEBUG)** - Maximum verbosity with debug info

## Files in the UWU System

- `uwu.py` - The main UWU module
- `uwu-demo.py` - Example showing all features
- `__init__.py` - Makes py-bin a Python package
- `py.typed` - Marks package as having type hints

## All Available Functions

### Global Functions (use default instance)
- `uwu.set_verbosity(level)`
- `uwu.output(level, message, file_handle)`
- `uwu.info(message)`
- `uwu.debug(message)`
- `uwu.error(message)`
- `uwu.set_silent()`
- `uwu.set_verbose_level_3()`
- `uwu.apply_arda_theme()`
- `uwu.apply_owo_theme()`

### Class-Based Usage
- `uwu.UWU(config)` - Create new instance
- `instance.set_verbosity(level)`
- `instance.output(level, message)`
- `instance.info(message)`
- `instance.debug(message)`
- `instance.error(message)`
- `instance.set_silent()`
- `instance.set_verbose_level_3()`

## Tips

1. **For scripts**: Just use the global functions (`uwu.info()`, etc.)
2. **For libraries**: Create your own UWU instance with custom config
3. **Colors**: Test your color changes in different terminals
4. **Performance**: UWU is very lightweight, use it freely
5. **Thread safety**: Each UWU instance is independent
