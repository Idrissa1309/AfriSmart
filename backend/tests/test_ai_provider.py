import httpx
import pytest

from app.ai.providers import OpenAICompatibleProvider, ProviderError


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
