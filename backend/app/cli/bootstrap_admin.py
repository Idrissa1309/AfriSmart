import asyncio
import getpass
import sys

from pydantic import ValidationError

from app.core.admin_bootstrap import AdminBootstrapError, bootstrap_admin
from app.core.config import settings
from app.core.database import SessionLocal


async def _run() -> None:
    if not settings.admin_bootstrap_token:
        print("AFRISMART_ADMIN_BOOTSTRAP_TOKEN doit être configuré temporairement.", file=sys.stderr)
        raise SystemExit(2)

    full_name = input("Nom complet de l'administrateur : ").strip()
    email = input("Email de l'administrateur : ").strip()
    password = getpass.getpass("Mot de passe administrateur : ")
    password_confirmation = getpass.getpass("Confirmer le mot de passe : ")
    if password != password_confirmation:
        print("Les mots de passe ne correspondent pas.", file=sys.stderr)
        raise SystemExit(2)

    try:
        async with SessionLocal() as session:
            user = await bootstrap_admin(
                session,
                bootstrap_token=settings.admin_bootstrap_token,
                full_name=full_name,
                email=email,
                password=password,
            )
    except AdminBootstrapError as exc:
        print(str(exc), file=sys.stderr)
        raise SystemExit(1) from exc
    except ValidationError as exc:
        print("Les informations saisies sont invalides.", file=sys.stderr)
        raise SystemExit(2) from exc

    print(f"Administrateur créé : {user.email}")


def main() -> None:
    asyncio.run(_run())


if __name__ == "__main__":
    main()
