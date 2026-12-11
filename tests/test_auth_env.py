"""The two secrets from the environment where there is no Keychain (core/auth.py)."""

from __future__ import annotations

import keyring
import pytest
from keyring.errors import NoKeyringError

from tastydesk.core import auth


def _no_keychain(*_args: object) -> None:
    raise NoKeyringError("no keyring here")


def test_no_keychain_reads_the_environment(monkeypatch: pytest.MonkeyPatch) -> None:
    monkeypatch.setattr(keyring, "get_password", _no_keychain)
    monkeypatch.setenv("TASTYDESK_CLIENT_SECRET", "s-from-env")
    monkeypatch.setenv("TASTYDESK_REFRESH_TOKEN", "t-from-env")
    creds = auth.load_credentials()
    assert creds.client_secret == "s-from-env"
    assert creds.refresh_token == "t-from-env"
    assert auth.credentials_present()


def test_the_keychain_comes_first(monkeypatch: pytest.MonkeyPatch) -> None:
    stored = {auth.SERVICE_CLIENT_SECRET: "s-keychain", auth.SERVICE_REFRESH_TOKEN: "t-keychain"}
    monkeypatch.setattr(keyring, "get_password", lambda service, _account: stored.get(service))
    monkeypatch.setenv("TASTYDESK_CLIENT_SECRET", "s-from-env")
    monkeypatch.setenv("TASTYDESK_REFRESH_TOKEN", "t-from-env")
    assert auth.load_credentials().client_secret == "s-keychain"


def test_neither_says_how_to_set_it_up(monkeypatch: pytest.MonkeyPatch) -> None:
    monkeypatch.setattr(keyring, "get_password", _no_keychain)
    monkeypatch.delenv("TASTYDESK_CLIENT_SECRET", raising=False)
    monkeypatch.delenv("TASTYDESK_REFRESH_TOKEN", raising=False)
    assert not auth.credentials_present()
    with pytest.raises(auth.CredentialError):
        auth.load_credentials()
