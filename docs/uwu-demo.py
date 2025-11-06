#!/usr/bin/env python3
"""
Demo script showing how to use and customize the UWU module.

Run this to see different UWU themes in action.
"""

import uwu


def main() -> None:
    """Demonstrate UWU module features."""
    print("=" * 60)
    print("UWU Module Demo - Default Theme")
    print("=" * 60)

    uwu.info("This is an info message")
    uwu.debug("This is a debug message")
    uwu.error("This is an error message")

    print("\n" + "=" * 60)
    print("Applying Arda Theme...")
    print("=" * 60)

    uwu.apply_arda_theme()
    uwu.info("Now using Arda theme with [Arda] prefix")
    uwu.debug("Debug messages with Arda colors")
    uwu.error("Error messages with Arda theme")

    print("\n" + "=" * 60)
    print("Applying OwO Theme...")
    print("=" * 60)

    uwu.apply_owo_theme()
    uwu.info("Now using OwO theme with [OwO] prefix")
    uwu.debug("Debug messages with OwO colors")
    uwu.error("Error messages with OwO theme")

    print("\n" + "=" * 60)
    print("Customizing Colors...")
    print("=" * 60)

    # Create a custom config
    config = uwu.UWUConfig()
    config.PREFIX = "[Custom]"
    config.EMOJIS[2] = "🌟"  # Change info emoji
    config.LEVEL_NAMES[2] = "STAR"
    custom_uwu = uwu.UWU(config)
    custom_uwu.info("Using completely custom theme!")
    custom_uwu.debug("You can change everything!")

    print("\n" + "=" * 60)
    print("Verbosity Levels...")
    print("=" * 60)

    # Test verbosity
    uwu.set_silent()
    uwu.info("This won't show (silent)")

    uwu.set_verbosity(2)
    uwu.info("This will show (info level)")

    uwu.set_verbose_level_3()
    uwu.debug("This will show (debug level)")

    print("\n" + "=" * 60)
    print("Demo complete!")
    print("=" * 60)


if __name__ == "__main__":
    main()
