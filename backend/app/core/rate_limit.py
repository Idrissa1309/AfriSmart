"""Limiteur de débit mémoire pour le développement et Redis pour le distribué."""

import hashlib
import hmac
import time
from collections import defaultdict

from app.core.config import settings

_hits: dict[str, list[float]] = defaultdict(list)
_redis_client = None

_INCREMENT_WITH_TTL = """
local count = redis.call('INCR', KEYS[1])
if count == 1 then
    redis.call('PEXPIRE', KEYS[1], ARGV[1])
end
return count
"""


async def allow(key: str, attempts: int | None = None, window_seconds: int | None = None) -> bool:
    max_attempts = attempts if attempts is not None else settings.login_rate_limit_attempts
    window = window_seconds if window_seconds is not None else settings.login_rate_limit_window_seconds
    if settings.rate_limit_backend == "redis":
        count = await _redis().eval(
            _INCREMENT_WITH_TTL,
            1,
            _storage_key(key),
            window * 1000,
        )
        return int(count) <= max_attempts

    now = time.monotonic()
    storage_key = _storage_key(key)
    bucket = _hits[storage_key]
    while bucket and now - bucket[0] > window:
        bucket.pop(0)
    if len(bucket) >= max_attempts:
        return False
    bucket.append(now)
    return True


async def reset(key: str) -> None:
    if settings.rate_limit_backend == "redis":
        await _redis().delete(_storage_key(key))
        return
    _hits.pop(_storage_key(key), None)


async def close_rate_limit_client() -> None:
    global _redis_client
    if _redis_client is not None:
        await _redis_client.aclose()
        _redis_client = None


async def check_rate_limit_backend() -> None:
    if settings.rate_limit_backend == "redis":
        await _redis().ping()


def _redis():
    global _redis_client
    if _redis_client is None:
        from redis.asyncio import Redis

        _redis_client = Redis.from_url(settings.redis_url, decode_responses=True)
    return _redis_client


def _storage_key(key: str) -> str:
    digest = hmac.new(
        settings.jwt_secret.encode(),
        key.encode(),
        hashlib.sha256,
    ).hexdigest()
    return f"afrismart:rate-limit:{digest}"
