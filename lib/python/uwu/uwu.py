#!/usr/bin/env python3
"""
UWU - Universal Wrapper for Output

A themable output system with verbosity control for Python scripts.
Easily customize colors, prefixes, and formatting.
"""

import sys
from typing import TextIO, Optional


# ============================================================
# CONFIGURATION - Easily customizable theme settings
# ============================================================

class UWUConfig:
    """Configuration for UWU output system. Customize these values to change the theme."""

    # Output prefix - [UwU] can be changed to [Arda], [OwO], etc.
    PREFIX = "[UwU]"

    # Color codes for terminal output (ANSI escape sequences)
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

    # Emojis for different message levels
    EMOJIS = {
        0: "⚠️",  # Warning (new level)
        1: "❌",  # Error
        2: "👾",  # Info
        3: "🐛",  # Debug
    }

    # Message level names
    LEVEL_NAMES = {
        0: "WARNING",
        1: "ERROR",
        2: "INFO",
        3: "DEBUG",
    }

    # Default verbosity level (0=silent, 1=errors, 2=info, 3=debug, warnings shown at level 0)
    DEFAULT_VERBOSITY = 2


# ============================================================
# CORE UWU SYSTEM
# ============================================================

# Global state (single instance)
_uwu_instance: Optional["UWU"] = None


class UWU:
    """UWU output system with verbosity control and theming support."""

    def __init__(self, config: UWUConfig = UWUConfig()) -> None:
        """Initialize UWU with configuration.

        Args:
            config: UWUConfig instance with theme settings
        """
        self.config = config
        self.verbosity = config.DEFAULT_VERBOSITY

    def set_verbosity(self, level: int) -> None:
        """Set the verbosity level.

        Args:
            level: Verbosity level (0=silent, 1=errors, 2=info, 3=debug)
        """
        self.verbosity = level

    def output(
        self,
        level: int,
        message: str,
        file_handle: TextIO = sys.stdout,
    ) -> None:
        """Output a message with UWU formatting and verbosity control.

        Args:
            level: Message level (0=warning, 1=error, 2=info, 3=debug)
            message: The message to output
            file_handle: File handle to write to (default: stdout)
        """
        if self.verbosity >= level:
            # Build the prefix with colors
            colors = self.config.COLORS
            prefix = (
                f"{colors['bright_black']}["
                f"{colors['blue']}U"
                f"{colors['cyan']}w"
                f"{colors['blue']}U"
                f"{colors['bright_black']}]{colors['yellow']}:"
            )

            # Build the emoji
            emoji = self.config.EMOJIS.get(level, "❓")
            level_name = self.config.LEVEL_NAMES.get(level, "UNKNOWN")

            # Select color for the level
            if level == 0:  # Warning
                level_color = colors["yellow"]
                file_handle = sys.stderr
            elif level == 1:  # Error
                level_color = colors["red"]
                file_handle = sys.stderr
            elif level == 2:  # Info
                level_color = colors["cyan"]
            elif level == 3:  # Debug
                level_color = colors["green"]
            else:  # Unknown
                level_color = colors["white"]

            # Build the full message
            output = (
                f"{prefix} {level_color}{emoji} {level_name.upper()}: "
                f"{message}{colors['reset']}"
            )

            print(output, file=file_handle)

    def error(self, message: str) -> None:
        """Output an error message (level 1).

        Args:
            message: The error message
        """
        self.output(1, message, sys.stderr)

    def info(self, message: str) -> None:
        """Output an info message (level 2).

        Args:
            message: The info message
        """
        self.output(2, message, sys.stdout)

    def debug(self, message: str) -> None:
        """Output a debug message (level 3).

        Args:
            message: The debug message
        """
        self.output(3, message, sys.stdout)

    def warn(self, message: str) -> None:
        """Output a warning message (level 0).

        Args:
            message: The warning message
        """
        self.output(0, message, sys.stderr)

    def set_verbose_level_3(self) -> None:
        """Set verbosity to maximum (debug level)."""
        self.set_verbosity(3)

    def set_silent(self) -> None:
        """Set verbosity to minimum (silent)."""
        self.set_verbosity(0)


# ============================================================
# MODULE-LEVEL CONVENIENCE FUNCTIONS
# ============================================================

def _get_instance() -> UWU:
    """Get or create the global UWU instance."""
    global _uwu_instance
    if _uwu_instance is None:
        _uwu_instance = UWU()
    return _uwu_instance


def set_verbosity(level: int) -> None:
    """Set the global verbosity level.

    Args:
        level: Verbosity level (0=silent, 1=errors, 2=info, 3=debug)
    """
    _get_instance().set_verbosity(level)


def output(level: int, message: str, file_handle: TextIO = sys.stdout) -> None:
    """Output a message with UWU formatting and verbosity control.

    Args:
        level: Message level (0=warning, 1=error, 2=info, 3=debug)
        message: The message to output
        file_handle: File handle to write to (default: stdout)
    """
    _get_instance().output(level, message, file_handle)


def error(message: str) -> None:
    """Output an error message (level 1).

    Args:
        message: The error message
    """
    _get_instance().error(message)


def info(message: str) -> None:
    """Output an info message (level 2).

    Args:
        message: The info message
    """
    _get_instance().info(message)


def debug(message: str) -> None:
    """Output a debug message (level 3).

    Args:
        message: The debug message
    """
    _get_instance().debug(message)


def warn(message: str) -> None:
    """Output a warning message (level 0).

    Args:
        message: The warning message
    """
    _get_instance().warn(message)


def set_verbose_level_3() -> None:
    """Set verbosity to maximum (debug level)."""
    _get_instance().set_verbose_level_3()


def set_silent() -> None:
    """Set verbosity to minimum (silent)."""
    _get_instance().set_silent()


# ============================================================
# CUSTOMIZATION EXAMPLES
# ============================================================

def apply_arda_theme() -> None:
    """Apply Arda-themed colors and prefix.

    Example of how to easily customize the theme.
    """
    global _uwu_instance
    config = UWUConfig()
    config.PREFIX = "[Arda]"
    config.EMOJIS[2] = "✨"  # Change info emoji
    config.EMOJIS[3] = "⚔️"  # Change debug emoji
    config.LEVEL_NAMES[2] = "ARDRA"
    _uwu_instance = UWU(config)


def apply_owo_theme() -> None:
    """Apply OwO-themed colors and prefix.

    Example of how to easily customize the theme.
    """
    global _uwu_instance
    config = UWUConfig()
    config.PREFIX = "[OwO]"
    config.EMOJIS[1] = "💢"  # Error
    config.EMOJIS[2] = "✨"  # Info
    config.EMOJIS[3] = "💖"  # Debug
    _uwu_instance = UWU(config)


if __name__ == "__main__":
    # Demo/test the UWU module
    info("UWU system initialized")
    debug("This is a debug message")
    error("This is an error message")
    info("Customize by modifying UWUConfig class")
    print("\nAvailable themes:")
    print("  - Default: [UwU] with default colors")
    print("  - Call apply_arda_theme() for Arda theme")
    print("  - Call apply_owo_theme() for OwO theme")
