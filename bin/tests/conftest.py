"""Pytest configuration for bin tests."""

import sys
from pathlib import Path

# Add bin parent directory to path
bin_dir = Path(__file__).parent.parent
sys.path.insert(0, str(bin_dir))
