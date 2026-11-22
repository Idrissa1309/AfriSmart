"""Limiteur de débit en mémoire pour le socle MVP.

Remplacé par Redis lors du passage en production (processus multiples) ;
l'interface `allow(key)` reste identique.
"""

import time
from collections import defaultdict

from app.core.config import settings

_hits: dict[str, list[float]] = defaultdict(list)


def allow(key: str, attempts: int | None = None, window_seconds: int | None = None) -> bool:
    max_attempts = attempts if attempts is not None else settings.login_rate_limit_attempts
    window = window_seconds if window_seconds is not None else settings.login_rate_limit_window_seconds
    now = time.monotonic()
    bucket = _hits[key]
    while bucket and now - bucket[0] > window:
        bucket.pop(0)
    if len(bucket) >= max_attempts:
        return False
    bucket.append(now)
    return True


def reset(key: str) -> None:
    _hits.pop(key, None)
