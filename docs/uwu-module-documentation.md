# UWU Module - Complete Documentation

**Created**: 2025-11-04
**Author**: Amelia (Developer Agent)
**Project**: MGK Fleet - Python Script Refactoring

---

## Overview

The **UWU (Universal Wrapper for Output)** module is a reusable, themable output system for Python scripts. It provides consistent, styled output with verbosity control across all refactored Python scripts in the mgk-fleet project.

## Key Features

✅ **Easily Themable** - Change colors, emojis, prefixes from a central location
✅ **Verbosity Control** - 4 levels: silent, error, info, debug
✅ **Type Hints** - Full mypy strict mode support
✅ **No Code Duplication** - Import once, use everywhere
✅ **Simple API** - Easy to use: `uwu.info()`, `uwu.debug()`, `uwu.error()`
✅ **Extensible** - Create custom themes and configurations

## File Structure

```
py-bin/
├── uwu.py              # Main UWU module (the reusable code)
├── uwu-demo.py         # Demo showing all features
├── UWU-USAGE.md        # Usage guide
├── list-hosts          # Using UWU (import uwu)
├── gen-machine-id      # Using UWU (import uwu)
├── __init__.py         # Makes py-bin a Python package
├── py.typed            # Marks package as typed
└── tests/
    ├── conftest.py
    └── test_gen_machine_id.py
```

## Quick Usage

### In Any Python Script:

```python
# Import the UWU module
import uwu  # type: ignore[import-not-found]

# Use the simple functions
uwu.info("This is an info message")
uwu.debug("This is a debug message")
uwu.error("This is an error message")

# Set verbosity
uwu.set_verbosity(2)  # 0=silent, 1=errors, 2=info, 3=debug
```

### Using Custom Themes:

```python
# Use pre-built themes
uwu.apply_arda_theme()  # Changes to [Arda] prefix
uwu.apply_owo_theme()   # Changes to [OwO] prefix

# Or create your own
config = uwu.UWUConfig()
config.PREFIX = "[MyProject]"
config.EMOJIS[2] = "✨"  # Info emoji
custom_uwu = uwu.UWU(config)
custom_uwu.info("Using custom theme!")
```

## What Can Be Customized

In the `UWUConfig` class:

1. **PREFIX** - Change `[UwU]` to any text (e.g., `[Arda]`, `[OwO]`, `[MyProject]`)
2. **COLORS** - Modify ANSI color codes for all elements
3. **EMOJIS** - Change emojis for each message level
4. **LEVEL_NAMES** - Customize level names (e.g., "ERROR/WARNING" → "ALERT")
5. **DEFAULT_VERBOSITY** - Set default verbosity level

## Configuration Location

**Centralized in**: `py-bin/uwu.py` at the top of the file

```python
class UWUConfig:
    """Configuration for UWU output system. Customize these values to change the theme."""

    # Change this to customize the prefix
    PREFIX = "[UwU]"

    # Change colors here
    COLORS = {
        "reset": "\033[0m",
        "bright_black": "\033[0;90m",
        "blue": "\033[0;34m",
        "cyan": "\033[0;36m",
        "yellow": "\033[0;33m",
        "red": "\033[0;31m",
        "green": "\033[0;32m",
        "white": "\033[0;37m",
    }

    # Change emojis here
    EMOJIS = {
        1: "❌",  # Error/Warning
        2: "👾",  # Info
        3: "🐛",  # Debug
    }
```

## Available Functions

### Global Convenience Functions
- `uwu.set_verbosity(level)` - Set verbosity (0-3)
- `uwu.output(level, message)` - Output with specific level
- `uwu.info(message)` - Info message (level 2)
- `uwu.debug(message)` - Debug message (level 3)
- `uwu.error(message)` - Error message (level 1)
- `uwu.set_silent()` - Set to silent mode
- `uwu.set_verbose_level_3()` - Set to maximum verbosity
- `uwu.apply_arda_theme()` - Apply Arda theme
- `uwu.apply_owo_theme()` - Apply OwO theme

### Class-Based (for advanced use)
- `uwu.UWU(config)` - Create new instance with custom config
- `instance.set_verbosity(level)`
- `instance.info(message)`
- `instance.debug(message)`
- `instance.error(message)`

## Examples in the Project

### Example 1: list-hosts (py-bin/list-hosts)
```python
import uwu  # type: ignore[import-not-found]

def main() -> int:
    uwu.info("Listing available hosts...")

    try:
        hosts = list_hosts(repo_root)
        for host in hosts:
            print(host)
        uwu.info("Host listing complete.")
    except FileNotFoundError as e:
        uwu.error(str(e))
        return 1
```

### Example 2: gen-machine-id (py-bin/gen-machine-id)
```python
import uwu  # type: ignore[import-not-found]

def main() -> int:
    if not host_dir.exists():
        uwu.error(f"Host directory '{host_dir}' not found.")
        return 1

    uwu.info(f"Successfully generated and saved machine-id for {hostname}")
    return 0
```

## Color Reference

Common ANSI color codes for customization:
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
- `\033[0;92m` - Bright Green
- `\033[0;93m` - Bright Yellow
- `\033[0;94m` - Bright Blue
- `\033[0;95m` - Bright Magenta
- `\033[0;96m` - Bright Cyan
- `\033[0;97m` - Bright White

## Verbosity Levels

- **0 (SILENT)** - No output at all
- **1 (ERROR)** - Only errors and warnings
- **2 (INFO)** - Normal operation (default, used for general messages)
- **3 (DEBUG)** - Maximum verbosity (includes debug information)

## Testing

All scripts using UWU pass:
- ✅ mypy --strict (type checking)
- ✅ pytest (unit tests)
- ✅ Functional testing (manual verification)

## Benefits of This Design

1. **No Code Duplication** - Don't copy UWU functions to each script
2. **Consistent Output** - All scripts use the same styling
3. **Easy Theming** - Change everything from one place
4. **Extensible** - Add new features to UWU, all scripts get them
5. **Type Safe** - Full type hints for IDE support and mypy
6. **Testable** - Separate module can be tested independently

## Future Enhancements

Future improvements could include:
- JSON output mode for scripting
- File logging integration
- Timestamps
- Custom formatters
- Color scheme presets
- Environment variable configuration

## For More Details

- **Demo**: Run `python py-bin/uwu-demo.py` to see all features
- **Usage Guide**: See `py-bin/UWU-USAGE.md` for detailed examples
- **Source Code**: `py-bin/uwu.py` - All the implementation

---

## Summary

The UWU module successfully:
- ✅ Eliminates code duplication across scripts
- ✅ Provides consistent, themed output
- ✅ Allows easy customization from a central location
- ✅ Supports type checking with mypy
- ✅ Is ready for use in all future Python scripts

**To use in your scripts**: Just add `import uwu  # type: ignore[import-not-found]` and use `uwu.info()`, `uwu.debug()`, `uwu.error()`

**To customize**: Edit `py-bin/uwu.py` and modify the `UWUConfig` class
