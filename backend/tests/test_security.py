from app.core.security import (
    create_access_token,
    decode_access_token,
    hash_password,
    hash_token,
    new_refresh_token,
    verify_password,
)


def test_password_hash_roundtrip():
    h = hash_password("mot-de-passe-sûr-2026")
    assert h.startswith("$argon2")
    assert verify_password(h, "mot-de-passe-sûr-2026")


def test_password_hash_rejects_wrong_password():
    h = hash_password("correct-horse")
    assert not verify_password(h, "wrong-battery")


def test_access_token_roundtrip():
    token = create_access_token("11111111-1111-1111-1111-111111111111")
    payload = decode_access_token(token)
    assert payload["sub"] == "11111111-1111-1111-1111-111111111111"
    assert payload["type"] == "access"


def test_refresh_token_is_random_and_hashed_stable():
    a = new_refresh_token()
    b = new_refresh_token()
    assert a != b
    assert hash_token(a) == hash_token(a)
    assert len(hash_token(a)) == 64
