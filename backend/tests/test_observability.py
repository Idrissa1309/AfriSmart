import json
import logging

import pytest
from starlette.requests import Request

from app.core.errors import generic_error_handler
from app.core.observability import JsonLogFormatter


@pytest.mark.asyncio
async def test_health_echoes_request_id(client):
    response = await client.get("/health", headers={"X-Request-Id": "recette-p3-123"})

    assert response.status_code == 200
    assert response.headers["X-Request-Id"] == "recette-p3-123"


@pytest.mark.asyncio
async def test_health_generates_request_id(client):
    response = await client.get("/health")

    assert response.status_code == 200
    assert response.headers["X-Request-Id"]


@pytest.mark.asyncio
async def test_unhandled_exception_is_logged_but_not_returned(monkeypatch):
    request = Request(
        {
            "type": "http",
            "method": "GET",
            "path": "/test-error",
            "query_string": b"",
            "headers": [],
            "client": ("127.0.0.1", 1234),
            "server": ("testserver", 80),
            "scheme": "http",
        }
    )
    request.state.request_id = "request-test-123"
    logged = {}

    def capture_log(message, **kwargs):
        logged["message"] = message
        logged.update(kwargs)

    monkeypatch.setattr("app.core.errors.logger.error", capture_log)
    response = await generic_error_handler(
        request,
        RuntimeError("internal detail"),
    )

    assert response.status_code == 500
    assert "internal detail" not in response.body.decode()
    assert logged["message"] == "unhandled_exception"
    assert logged["extra"]["request_id"] == "request-test-123"
    assert logged["extra"]["error_type"] == "RuntimeError"
    assert logged["exc_info"][0] is RuntimeError


def test_json_exception_log_omits_exception_message():
    try:
        raise RuntimeError("sensitive exception detail")
    except RuntimeError as exc:
        record = logging.LogRecord(
            name="afrismart.errors",
            level=logging.ERROR,
            pathname=__file__,
            lineno=1,
            msg="unhandled_exception",
            args=(),
            exc_info=(type(exc), exc, exc.__traceback__),
        )

    payload = json.loads(JsonLogFormatter().format(record))

    assert payload["error_type"] == "RuntimeError"
    assert "exception_stack" in payload
    assert "sensitive exception detail" not in json.dumps(payload)
