import json

import httpx
import pytest

from app.ai.providers import (
    GOOGLE_BASE_URL,
    NVIDIA_BASE_URL,
    OPENROUTER_BASE_URL,
    EchoProvider,
    GoogleProvider,
    OpenAICompatibleProvider,
    ProviderError,
    get_provider,
)
from app.core.config import settings


@pytest.mark.asyncio
async def test_openai_provider_uses_async_request_and_parses_usage():
    requests = []

    def handler(request):
        requests.append(request)
        return httpx.Response(
            200,
            json={
                "choices": [{"message": {"content": "Réponse contrôlée"}}],
                "usage": {"prompt_tokens": 12, "completion_tokens": 4},
            },
        )
    provider = OpenAICompatibleProvider(
        "https://provider.test/v1",
        "secret",
        "model",
        transport=httpx.MockTransport(handler),
    )

    result = await provider.complete_chat("system", "question", [])

    assert result.text == "Réponse contrôlée"
    assert result.prompt_tokens == 12
    assert result.completion_tokens == 4
    assert str(requests[0].url) == "https://provider.test/v1/chat/completions"
    assert httpx.Headers(requests[0].headers)["Authorization"] == "Bearer secret"
    assert "question" in requests[0].content.decode()


@pytest.mark.asyncio
async def test_openai_provider_wraps_timeout_without_exposing_request():
    def handler(_):
        raise httpx.ReadTimeout("private question")

    provider = OpenAICompatibleProvider(
        "https://provider.test/v1",
        "secret",
        "model",
        transport=httpx.MockTransport(handler),
    )

    with pytest.raises(ProviderError) as error:
        await provider.complete_chat("system", "private question", [])

    assert "private question" not in str(error.value)


@pytest.mark.asyncio
async def test_google_provider_uses_gemini_request_and_parses_usage():
    requests = []

    def handler(request):
        requests.append(request)
        return httpx.Response(
            200,
            json={
                "candidates": [
                    {"content": {"parts": [{"text": "Première partie"}, {"text": "Seconde partie"}]}}
                ],
                "usageMetadata": {"promptTokenCount": 17, "candidatesTokenCount": 8},
            },
        )

    provider = GoogleProvider(
        api_key="google-secret",
        model="gemini-test",
        base_url="https://google.test/v1beta",
        transport=httpx.MockTransport(handler),
    )

    result = await provider.complete_chat("system rules", "question", [])

    request = requests[0]
    payload = json.loads(request.content)
    assert str(request.url) == "https://google.test/v1beta/models/gemini-test:generateContent"
    assert request.headers["x-goog-api-key"] == "google-secret"
    assert payload["systemInstruction"]["parts"][0]["text"].startswith("system rules")
    assert payload["contents"][0]["parts"][0]["text"] == "question"
    assert result.text == "Première partie\nSeconde partie"
    assert result.prompt_tokens == 17
    assert result.completion_tokens == 8


@pytest.mark.parametrize(
    ("provider_name", "expected_base_url"),
    [
        ("openrouter", OPENROUTER_BASE_URL),
        ("nvidia", NVIDIA_BASE_URL),
    ],
)
def test_openai_compatible_provider_presets(monkeypatch, provider_name, expected_base_url):
    monkeypatch.setattr(settings, "ai_provider", provider_name)
    monkeypatch.setattr(settings, "ai_api_key", "test-key")
    monkeypatch.setattr(settings, "ai_model", "test-model")

    provider = get_provider()

    assert isinstance(provider, OpenAICompatibleProvider)
    assert provider.name == provider_name
    assert provider._base_url == expected_base_url


def test_google_provider_factory_and_health_privacy_default(monkeypatch):
    monkeypatch.setattr(settings, "ai_provider", "google")
    monkeypatch.setattr(settings, "ai_api_key", "test-key")
    monkeypatch.setattr(settings, "ai_model", "gemini-test")
    monkeypatch.setattr(settings, "ai_external_health_enabled", False)

    assert isinstance(get_provider(), GoogleProvider)
    assert isinstance(get_provider("health"), EchoProvider)

    monkeypatch.setattr(settings, "ai_external_health_enabled", True)
    assert isinstance(get_provider("health"), GoogleProvider)
