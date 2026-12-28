# `scripts/lib/ssh-signing.mjs`

[Documentación](../../../../README.md) › [Referencia del código](../../README.md) › `scripts/lib/ssh-signing.mjs`

**Qué es** (del [mapa del código](../../../../arquitectura/mapa-del-codigo/README.md)): Funciones compartidas del formato de firma SSH.

*JavaScript (Node) · 169 líneas*

## Funciones

| Nombre | Tipo | Qué hace |
|---|---|---|
| `gitSshKeygenCandidates` | función | El `ssh-keygen` del Git para Windows que esté en el PATH (`<git>\cmd`, `<git>\bin` o `<git>\mingw64\bin`), aunque Git no viva en sus carpetas de siempre: en la VM nueva (28-11) estaba en la carpeta propia de WTerminal y se acababa usando el de Win32-OpenSSH, que no lee la clave Ed25519 en PEM (PKCS#8) con la que se firma («invalid format»); el de Git sí. |
| `resolveSshKeygen` | función | — |
| `resolveSshSigningConfiguration` | función | — |
| `verifySshManifest` | función | — |
| `signSshManifest` | función | — |

## Relaciones

**Lo usan:** [`scripts/sign-release-ssh.mjs`](../sign-release-ssh.mjs.md), [`scripts/test-build-report.mjs`](../test-build-report.mjs.md), [`scripts/test-dev-test.mjs`](../test-dev-test.mjs.md), [`scripts/test-release-ssh-signature.mjs`](../test-release-ssh-signature.mjs.md)
