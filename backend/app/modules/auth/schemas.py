import re

from pydantic import BaseModel, EmailStr, Field, model_validator

PHONE_RE = re.compile(r"^\+?[0-9]{8,15}$")


def normalize_phone(phone: str) -> str:
    return re.sub(r"[\s\-]", "", phone).strip()


class RegisterIn(BaseModel):
    full_name: str = Field(min_length=2, max_length=120)
    email: EmailStr | None = None
    phone: str | None = Field(default=None, max_length=20)
    password: str = Field(min_length=8, max_length=128)
    accept_terms: bool

    @model_validator(mode="after")
    def check_register(self) -> "RegisterIn":
        if self.email is None and self.phone is None:
            raise ValueError("Un email ou un numéro de téléphone est requis")
        if self.phone is not None and not PHONE_RE.fullmatch(normalize_phone(self.phone)):
            raise ValueError("Numéro de téléphone invalide")
        if not self.accept_terms:
            raise ValueError("L'acceptation des conditions est obligatoire")
        return self


class LoginIn(BaseModel):
    identifier: str = Field(min_length=3, max_length=255)
    password: str = Field(min_length=1, max_length=128)
    remember_me: bool = False


class GoogleLoginIn(BaseModel):
    id_token: str = Field(min_length=10, max_length=8192)
    accept_terms: bool = False


class RefreshIn(BaseModel):
    refresh_token: str = Field(min_length=10, max_length=200)


class TokenPairOut(BaseModel):
    access_token: str
    refresh_token: str
    token_type: str = "bearer"
    session_id: str


class ForgotPasswordIn(BaseModel):
    identifier: str = Field(min_length=3, max_length=255)


class ForgotPasswordOut(BaseModel):
    message: str
    dev_token: str | None = None


class EmailVerificationIn(BaseModel):
    code: str = Field(pattern=r"^[0-9]{6}$")


class EmailVerificationOut(BaseModel):
    message: str
    dev_code: str | None = None


class ResetPasswordIn(BaseModel):
    token: str = Field(min_length=10, max_length=200)
    new_password: str = Field(min_length=8, max_length=128)


class MessageOut(BaseModel):
    message: str
