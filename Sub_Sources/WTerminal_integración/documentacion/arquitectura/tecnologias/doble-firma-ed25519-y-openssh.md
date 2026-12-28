# WTerminal · Doble firma: Ed25519 y OpenSSH

[WTerminal](../../../README.md) › [Documentación](../../README.md) › [Arquitectura](../README.md) › [Tecnologías](README.md)

## 7. Doble firma: Ed25519 y OpenSSH

### 7.1 ¿Qué es?

Cada release publica `SHA256SUMS.txt` con la huella de cada archivo, firmado
dos veces: con Ed25519 (`.sig`) y con OpenSSH/SSHSIG (`.sshsig`).

### 7.2 ¿Por qué la usamos?

El actualizador solo instala lo firmado con las dos claves. Si alguien
cambiara un archivo de la release, la huella no coincidiría. Si cambiara
también la huella, faltarían las firmas.

### 7.3 ¿Para qué sirve en WTerminal?

- Antes de avisar de una versión nueva y otra vez antes de instalarla.
- Una build no autorizada con las dos claves no se autoactualiza ([Seguridad de
  las releases](../../desarrollo/compilacion-y-distribucion/seguridad-de-las-releases.md#13-seguridad-de-las-releases)).

### 7.4 Alternativas, y por qué esta

La firma de código de Windows (Authenticode) necesita un certificado de pago.
Una sola firma sería un único punto de fallo. Dos firmas independientes, con
formatos y claves distintos, cuestan poco. Si las dos claves fueran la misma,
quien la robara podría falsificar ambas: `signSshManifest` lo comprueba y se
niega a firmar.

Las claves se generan una vez, fuera del repositorio:

```bash
openssl genpkey -algorithm ed25519 -out release-signing-private.pem
openssl pkey -in release-signing-private.pem -pubout -outform DER | tail -c 32 | od -An -tx1 | tr -d ' \n' > release-signing-public.hex
ssh-keygen -t ed25519 -C "wterminal-release-ssh" -f .ssh/lterminal-release-signing
```

Cada copia instalada solo confía en las públicas con las que se compiló:
cambiar una clave obliga a compilar otra vez.

### 7.5 Ventajas, futuro y curiosidades

La clave privada nunca está en el repositorio ni en los jobs que compilan. En
local se pasa la carpeta con `-KeysDir`.

La firma OpenSSH se comprueba con `ssh-keygen -Y verify`, así que el equipo
necesita `ssh-keygen`. Viene con Git para Windows y con el cliente OpenSSH de
Windows, que Windows 11 trae de serie pero las ediciones LTSC no. WTerminal lo
busca en el `PATH`, en `System32\OpenSSH`, en `Program Files\OpenSSH` y en las
carpetas de siempre de Git (`updater/security.rs`, `ssh_keygen_path`).

Para **firmar**, los scripts (`scripts/lib/ssh-signing.mjs`, `resolveSshKeygen`)
prefieren el `ssh-keygen` de Git: `LTERMINAL_SSH_KEYGEN`, las carpetas de
siempre de Git, el Git que haya en el `PATH` (`gitSshKeygenCandidates`, viva
donde viva, también en la carpeta propia de WTerminal) y, por último, cualquier
`ssh-keygen` del `PATH`. La clave SSH de firma puede ser la misma Ed25519 en
PEM (PKCS#8) que `release-signing-private.pem`, y el `ssh-keygen` de
Win32-OpenSSH no la lee («invalid format»); el de Git sí (28-11, VM nueva).
Ese mismo día `scripts/sign-build.mjs` dejó de salir con 0 sin firmar nada
cuando la ruta del repositorio lleva espacios: comprobaba si era el script
principal con `new URL(import.meta.url).pathname`, que deja `%20`.

### 7.6 «No incluye las claves de confianza», cuando sí las incluye

La 63 decía «Esta compilación no incluye las claves de confianza» en un equipo
sin `ssh-keygen`, aunque las claves sí venían dentro: el mensaje no distinguía
los dos casos. Las builds 62, 63, 65 y 67 llevan la clave pública SSH (se
comprobó buscándola dentro de cada portable). Desde el 17-11 cada caso tiene su
mensaje (`release_signing_problem`):

- **Faltan las claves en la build:** «Esta compilación no incluye las claves de
  confianza…». Una build así no se ofrece actualizar nunca.
- **Faltan las herramientas en el equipo:** «Las claves de confianza vienen
  dentro, pero falta ssh-keygen…», y dice de dónde sacarlo.

---

[← NSIS y el portable: cómo se entrega](nsis-y-el-portable-como-se-entrega.md) · [Pruebas E2E con WebDriver: comprobar lo que se ve →](pruebas-e2e-con-webdriver-comprobar-lo-que-se-ve.md)
