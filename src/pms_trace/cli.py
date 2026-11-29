"""Command-line interface for pms-trace."""
from . import __version__
from ._cli_main import *  # noqa: F401,F403
from ._cli_main import main

__all__ = ["main", "__version__"]

if __name__ == "__main__":
    raise SystemExit(main())
