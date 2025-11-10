# UWU Package - Universal Wrapper for Output
# Import everything from uwu.py for backwards compatibility
from .uwu import *

__all__ = [
    # Configuration
    'UWUConfig',

    # Output functions
    'debug',
    'info',
    'warn',
    'error',

    # Verbosity control
    'set_verbose_level_1',
    'set_verbose_level_2',
    'set_verbose_level_3',
    'set_silent',

    # Utility
    'init',
    'check_output_level',
]
