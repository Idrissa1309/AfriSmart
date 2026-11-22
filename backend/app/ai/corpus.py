"""Corpus agricole technique : documents validés (guides institutionnels),
chargés dans le RAG à chaque réindexation. Le domaine Général n'a aucun corpus."""

AGRI_CORPUS = [
    {
        "title": "Guide de production du mil",
        "section": "Préparation du sol et semis",
        "content": (
            "Pour le mil : labour léger dès les premières pluies, 2 à 3 sarclages. "
            "Semis en poquets dès que la pluie est bien installée (20 à 30 mm en 48 h), "
            "densité conseillée de 8 000 à 12 000 poquets par hectare. "
            "Retarder le semis quand la pluie est irrégulière pour éviter les levées hétérogènes."
        ),
        "source_title": "Guide technique ISRA — Céréales pluviales",
        "source_publisher": "ISRA",
    },
    {
        "title": "Guide de production du riz irrigué",
        "section": "Calendrier et semis",
        "content": (
            "Pour le riz irrigué : pépinière de 15 à 21 jours puis repiquage à 2-3 feuilles, "
            "espacement conseillé 20 × 20 cm. Maintenir une lame d'eau de 5 cm en début de cycle, "
            "drainer en fin de maturation. Prévoir la fertilisation en 2 à 3 apports fractionnés."
        ),
        "source_title": "Guide rizicole de l'Anambé",
        "source_publisher": "SAED",
    },
    {
        "title": "Guide arachide",
        "section": "Rotation et assolement",
        "content": (
            "Pour l'arachide : alterner avec des céréales (mil, maïs) pour préserver la fertilité "
            "et limiter les maladies de sol. Une rotation sur 2 à 3 ans est recommandée. "
            "Éviter de semer l'arachide deux années de suite sur la même parcelle."
        ),
        "source_title": "Itinéraire technique arachide",
        "source_publisher": "ISRA",
    },
    {
        "title": "Irrigation de complément",
        "section": "Apports d'eau",
        "content": (
            "L'irrigation de complément en saison des pluies comble les pauses pluviométriques. "
            "Le besoin en eau d'une culture se calcule avec ETc = Kc × ET0 : "
            "ET0 est l'évapotranspiration de référence (mm/jour) et Kc le coefficient cultural du stade. "
            "La pluie efficace est déduite du besoin net ; le besoin brut tient compte de l'efficacité "
            "du système d'irrigation (goutte-à-goutte 90 %, aspersion 75 %, gravitaire 50 %)."
        ),
        "source_title": "Manuel d'irrigation de complément",
        "source_publisher": "FAO",
    },
    {
        "title": "Gestion des ravageurs",
        "section": "Prévention",
        "content": (
            "La prévention des ravageurs repose sur la rotation, le semis précoce, "
            "le nettoyage des résidus et la surveillance hebdomadaire des parcelles. "
            "Les traitements ne se justifient qu'au-delà des seuils de nuisance ; "
            "respecter les doses homologuées et les délais avant récolte."
        ),
        "source_title": "Protection intégrée des cultures",
        "source_publisher": "FAO",
    },
    {
        "title": "Fertilité des sols",
        "section": "Fertilisation et compost",
        "content": (
            "Le compost (5 à 10 tonnes par hectare) améliore la structure et la réserve en eau du sol. "
            "Associer matière organique et fumure minérale : fractionner l'azote, apporter le phosphore "
            "au semis. Une analyse de sol tous les 2 à 3 ans oriente les doses."
        ),
        "source_title": "Gestion durable de la fertilité des sols",
        "source_publisher": "ISRA",
    },
]
