import pytest

from app.core.config import settings
from app.core.rate_limit import _storage_key, allow, reset


class _FakeRedis:
    def __init__(self):
        self.counts = {}
        self.expiry_ms = {}
        self.script = ""

    async def eval(self, script, key_count, key, expiry_ms):
        self.script = script
        assert key_count == 1
        self.counts[key] = self.counts.get(key, 0) + 1
        if self.counts[key] == 1:
            self.expiry_ms[key] = expiry_ms
        return self.counts[key]

    async def delete(self, key):
        self.counts.pop(key, None)


@pytest.mark.asyncio
async def test_memory_limiter_enforces_window_and_reset(monkeypatch):
    monkeypatch.setattr(settings, "rate_limit_backend", "memory")
    key = "test:memory-window"
    await reset(key)

    assert await allow(key, attempts=2, window_seconds=60)
    assert await allow(key, attempts=2, window_seconds=60)
    assert not await allow(key, attempts=2, window_seconds=60)
    await reset(key)
    assert await allow(key, attempts=2, window_seconds=60)


@pytest.mark.asyncio
async def test_redis_limiter_uses_atomic_increment_with_expiry(monkeypatch):
    redis = _FakeRedis()
    monkeypatch.setattr(settings, "rate_limit_backend", "redis")
    monkeypatch.setattr("app.core.rate_limit._redis", lambda: redis)

    assert await allow("test:redis-key", attempts=2, window_seconds=17)
    assert await allow("test:redis-key", attempts=2, window_seconds=17)
    assert not await allow("test:redis-key", attempts=2, window_seconds=17)
    assert "INCR" in redis.script
    assert "PEXPIRE" in redis.script
    storage_key = _storage_key("test:redis-key")
    assert storage_key in redis.counts
    assert "test:redis-key" not in storage_key
    assert redis.expiry_ms[storage_key] == 17000

    await reset("test:redis-key")
    assert storage_key not in redis.counts
