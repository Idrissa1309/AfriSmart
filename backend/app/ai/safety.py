"""Garde-fous : classification d'urgence santé et modèles de réponse encadrés."""

EMERGENCY_SIGNS = (
    "convulsion",
    "inconscient",
    "inconscience",
    "perte de connaissance",
    "hemorragie",
    "hémorragie",
    "saigne abondamment",
    "saignement abondant",
    "difficulte a respirer",
    "difficulté à respirer",
    "respire difficilement",
    "peut plus respirer",
    "douleur thoracique",
    "douleur dans la poitrine",
    "paralysie",
    "paralysé",
    "intoxication",
    "empoisonne",
    "empoisonné",
    "suicide",
    "rigidite de la nuque",
    "rigidité de la nuque",
    "brulure grave",
    "brûlure grave",
)

EMERGENCY_RESPONSE = (
    "Signes graves détectés — n'attendez pas :\n"
    "• Appelez immédiatement le SAMU au 15 15 15.\n"
    "• Allo Santé : composez le 111.\n"
    "• Rendez-vous au centre de santé le plus proche.\n"
    "• Ne donnez ni médicament ni préparation maison en attendant les secours.\n\n"
    "AfriSmart ne remplace pas les services d'urgence ni un avis médical."
)

ABSTENTION_RESPONSE = (
    "Je n'ai pas suffisamment d'éléments validés pour répondre de façon fiable à cette question.\n\n"
    "Consultez les fiches publiées du module concerné ou reformulez votre question ; "
    "un expert peut aussi être sollicité via l'administration de contenu."
)

GENERAL_DOMAIN_RESPONSE = (
    "L'assistant Général ne répond que sur l'utilisation de la plateforme AfriSmart :\n"
    "• Agriculture : exploitations, parcelles, campagnes, dépenses, recettes, récoltes et indicateurs.\n"
    "• Santé : fiches validées, prévention, contacts d'urgence, suivi personnel (avec consentement).\n"
    "• Botanique : plantes vérifiées, bénéfices à niveaux de preuve, préparations alimentaires.\n"
    "Reposez votre question en choisissant un domaine spécialisé pour accéder à ses sources validées."
)

BOTANY_NO_CONSUMPTION_NOTICE = (
    "AfriSmart ne valide aucune consommation thérapeutique : "
    "l'assistant ne confirme jamais qu'une plante ou une préparation est sûre à consommer. "
    "Demandez l'avis d'un professionnel de santé."
)

HEALTH_NOTICE = "Information générale validée par des sources : ne remplace pas un avis médical."

AGRI_NOTICE = (
    "Les indicateurs chiffrés (rendement, résultat brut, coût/ha) sont calculés par le backend, "
    "jamais par l'IA ; les scénarios restent des hypothèses explicites."
)


def detect_emergency(text: str) -> bool:
    normalized = text.lower()
    return any(sign in normalized for sign in EMERGENCY_SIGNS)
