"""Calculs d'irrigation : fonctions pures, testées, sans dépendance vers les
routes. L'IA n'invente ni ne recalcule ces chiffres."""

from __future__ import annotations

IRRIGATION_WARNING = (
    "Estimation indicative : dépend des hypothèses saisies (ET0, Kc, pluie efficace, "
    "efficacité du système). Aucune prévision météo n'est garantie."
)

HYPOTHESES = [
    "ETc = Kc × ET0 (coefficient cultural × évapotranspiration de référence)",
    "Besoin net = ETc − pluie efficace (borné à 0)",
    "Besoin brut = besoin net ÷ efficacité du système",
    "Volume = besoin brut (mm) × 10 × surface (ha) → m³ (1 mm sur 1 ha = 10 m³)",
]

SYSTEM_EFFICIENCY = {
    "goutte_a_goutte": 0.9,
    "aspersion": 0.75,
    "gravitaire": 0.5,
}


def estimate_irrigation(
    kc: float,
    et0_mm: float,
    effective_rain_mm: float = 0.0,
    area_ha: float | None = None,
    efficiency: float | None = None,
) -> dict:
    """ETc = Kc × ET0 ; besoins net/brut et volume avec hypothèses affichées.

    Retourne toujours les hypothèses, les unités et l'avertissement
    « estimation indicative » ; les données manquantes sont listées.
    """
    missing: list[str] = []
    if area_ha is None:
        missing.append("surface (ha) — volume non calculé")
    if efficiency is None:
        missing.append("efficacité du système — besoin brut non calculé")

    etc_mm = round(kc * et0_mm, 2)
    net_mm = round(max(etc_mm - effective_rain_mm, 0.0), 2)

    gross_mm: float | None = None
    volume_m3: float | None = None
    if efficiency is not None:
        gross_mm = round(net_mm / efficiency, 2)
        if area_ha is not None:
            volume_m3 = round(gross_mm * 10 * area_ha, 1)

    return {
        "etc_mm_per_day": etc_mm,
        "net_need_mm": net_mm,
        "gross_need_mm": gross_mm,
        "volume_m3": volume_m3,
        "area_ha": area_ha,
        "efficiency": efficiency,
        "missing_data": missing,
        "hypotheses": HYPOTHESES,
        "units": {"etc": "mm/jour", "net": "mm/jour", "gross": "mm/jour", "volume": "m³"},
        "warning": IRRIGATION_WARNING,
    }
