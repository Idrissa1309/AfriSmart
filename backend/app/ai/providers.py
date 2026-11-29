"""Providers interchangeables : l'implémentation « echo » compose une réponse
déterministe exclusivement à partir des chunks récupérés (anti-hallucination
par construction) ; l'implémentation OpenAI-compatible reste derrière la même
interface et derrière un flag de configuration."""

from __future__ import annotations

from dataclasses import dataclass

import httpx

from app.models.ai import RagChunk

from .safety import (
    AGRI_NOTICE,
    BOTANY_NO_CONSUMPTION_NOTICE,
    HEALTH_NOTICE,
)


@dataclass
class ChatResult:
    text: str
    prompt_tokens: int
    completion_tokens: int


class ProviderError(Exception):
    """Erreur fournisseur sans donnée de requête destinée aux logs ou à l'API."""


class ProviderAdapter:
    name = "base"
    model = "base"

    async def complete_chat(self, system_prompt: str, question: str, chunks: list[RagChunk]) -> ChatResult:
        raise NotImplementedError


class EchoProvider(ProviderAdapter):
    """Réponse composée uniquement des passages sourcés — aucun contenu inventé."""

    name = "echo"
    model = "echo-composer-1"

    async def complete_chat(self, system_prompt: str, question: str, chunks: list[RagChunk]) -> ChatResult:
        lines = ["Voici ce que nos sources validées indiquent :", ""]
        for chunk in chunks:
            lines.append(f"• {chunk.title} — {chunk.section} : {chunk.content}")
            lines.append("")
        lines.append(self._notice(chunks[0].domain if chunks else "general"))
        text = "\n".join(lines).strip()
        prompt_tokens = max(1, (len(system_prompt) + len(question) + sum(len(c.content) for c in chunks)) // 4)
        completion_tokens = max(1, len(text) // 4)
        return ChatResult(text=text, prompt_tokens=prompt_tokens, completion_tokens=completion_tokens)

    def _notice(self, domain: str) -> str:
        if domain == "health":
            return HEALTH_NOTICE
        if domain == "botanique":
            return BOTANY_NO_CONSUMPTION_NOTICE
        return AGRI_NOTICE


class OpenAICompatibleProvider(ProviderAdapter):
    """Adaptateur OpenAI-compatible (texte). Non activé tant qu'aucune clé
    n'est configurée ; même interface que EchoProvider."""

    name = "openai-compatible"

    def __init__(
        self,
        base_url: str,
        api_key: str,
        model: str,
        timeout_seconds: float = 15,
        transport: httpx.AsyncBaseTransport | None = None,
    ) -> None:
        self._base_url = base_url.rstrip("/")
        self._api_key = api_key
        self.model = model
        self._timeout_seconds = timeout_seconds
        self._transport = transport

    async def complete_chat(self, system_prompt: str, question: str, chunks: list[RagChunk]) -> ChatResult:
        context = "\n\n".join(
            f"[{c.title} — {c.section} | {c.source_title}] {c.content}" for c in chunks
        )
        try:
            async with httpx.AsyncClient(
                timeout=self._timeout_seconds,
                transport=self._transport,
            ) as client:
                response = await client.post(
                    f"{self._base_url}/chat/completions",
                    headers={"Authorization": f"Bearer {self._api_key}"},
                    json={
                        "model": self.model,
                        "messages": [
                            {"role": "system", "content": f"{system_prompt}\n\nPassages sourcés :\n{context}"},
                            {"role": "user", "content": question},
                        ],
                    },
                )
                response.raise_for_status()
                payload = response.json()
        except (
            httpx.TimeoutException,
            httpx.RequestError,
            httpx.HTTPStatusError,
            httpx.InvalidURL,
            ValueError,
        ) as exc:
            raise ProviderError("Le fournisseur IA est indisponible") from exc

        try:
            message = payload["choices"][0]["message"]["content"]
            if not isinstance(message, str):
                raise TypeError("Invalid response message")
            usage = payload.get("usage", {})
            prompt_tokens = int(usage.get("prompt_tokens", 0))
            completion_tokens = int(usage.get("completion_tokens", 0))
        except (KeyError, IndexError, TypeError, AttributeError, ValueError) as exc:
            raise ProviderError("Réponse fournisseur IA invalide") from exc
        return ChatResult(
            text=message,
            prompt_tokens=prompt_tokens,
            completion_tokens=completion_tokens,
        )


def get_provider():
    from app.core.config import settings

    if settings.ai_provider == "openai-compatible":
        return OpenAICompatibleProvider(
            base_url=settings.ai_base_url,
            api_key=settings.ai_api_key,
            model=settings.ai_model,
            timeout_seconds=settings.ai_provider_timeout_seconds,
        )
    return EchoProvider()
