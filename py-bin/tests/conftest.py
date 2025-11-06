"""Pytest configuration for py-bin tests."""

import sys
from pathlib import Path

# Add py-bin parent directory to path
py_bin_dir = Path(__file__).parent.parent
sys.path.insert(0, str(py_bin_dir))
