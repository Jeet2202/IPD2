"""Pytest config for tests/address.

test_addresses.py is a live-server script (run it with `python tests/address/test_addresses.py`
against a running dev server), not a pytest suite, so pytest must not collect it.
"""

collect_ignore = ["test_addresses.py"]
