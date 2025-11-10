"""
Auto-loaded site customization to add lib/python to Python path.
This allows importing uwu as a package from anywhere.
"""
import sys
from pathlib import Path

# Add lib/python to path if not already present
lib_python = Path(__file__).parent
if str(lib_python) not in sys.path:
    sys.path.insert(0, str(lib_python))
