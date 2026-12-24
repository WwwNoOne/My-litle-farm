#!/usr/bin/env python3
"""Sube modelos, imágenes y audio a Roblox con Open Cloud (no necesita Studio).

    ./scripts/upload-asset.py --check                      Valida la key sin subir nada
    ./scripts/upload-asset.py assets/exports/Valle.glb     Sube un archivo
    ./scripts/upload-asset.py archivo.png --name "Paleta"  Sube con otro nombre

Lee ROBLOX_API_KEY y ROBLOX_USER_ID del entorno o de .env, y nunca muestra la key.
Los assets subidos son permanentes: assets/uploads.json guarda el hash de cada
archivo para no subir dos veces el mismo contenido.
"""

import argparse
import hashlib
import json
import os
import sys
import time
import urllib.error
import urllib.request
import uuid
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MANIFEST = ROOT / "assets" / "uploads.json"
API = "https://apis.roblox.com"
MAX_BYTES = 20 * 1000 * 1000
POLL_SECONDS = 3
POLL_ATTEMPTS = 40

TYPES = {
    ".glb": ("Model", "model/gltf-binary"),
    ".fbx": ("Model", "model/fbx"),
    ".rbxm": ("Model", "model/x-rbxm"),
    ".rbxmx": ("Model", "model/x-rbxm"),
    ".png": ("Image", "image/png"),
    ".jpg": ("Image", "image/jpeg"),
    ".jpeg": ("Image", "image/jpeg"),
    ".bmp": ("Image", "image/bmp"),
    ".tga": ("Image", "image/tga"),
    ".mp3": ("Audio", "audio/mpeg"),
    ".ogg": ("Audio", "audio/ogg"),
    ".wav": ("Audio", "audio/wav"),
    ".flac": ("Audio", "audio/flac"),
}


def fail(message):
    sys.exit(f"[ERROR] {message}")


def load_setting(name):
    value = os.environ.get(name, "").strip()
    env_file = ROOT / ".env"
    if not value and env_file.exists():
        for line in env_file.read_text(encoding="utf-8").splitlines():
            key, sep, raw = line.partition("=")
            if sep and key.strip() == name:
                value = raw.strip().strip("\"'")
    if not value:
        fail(f"Falta {name}. Escríbelo en {env_file}")
    return value


def request(method, path, headers=None, data=None):
    req = urllib.request.Request(API + path, data=data, headers=headers or {}, method=method)
    try:
        with urllib.request.urlopen(req, timeout=120) as res:
            return json.load(res)
    except urllib.error.HTTPError as err:
        detail = err.read().decode("utf-8", "replace")[:500]
        hint = " (revisa la key y sus permisos assets: Read y Write)" if err.code in (401, 403) else ""
        fail(f"HTTP {err.code} en {path}{hint}: {detail}")
    except (urllib.error.URLError, TimeoutError) as err:
        fail(f"Sin respuesta de Roblox en {path}: {err}. Si era una subida, mira el Creator Dashboard antes de repetir.")


def check_key(key, user_id):
    body = json.dumps({"apiKey": key}).encode()
    info = request("POST", "/api-keys/v1/introspect", {"Content-Type": "application/json"}, body)
    operations = set()
    for scope in info.get("scopes", []):
        # Sin lista de usuarios o con "*" vale para todos los que la key permita.
        users = [str(u) for u in scope.get("userIds", ["*"])]
        if scope.get("name") == "asset" and ("*" in users or user_id in users):
            operations.update(scope.get("operations", []))
    problems = []
    if not info.get("enabled"):
        problems.append("está desactivada")
    if info.get("expired"):
        problems.append("ha caducado")
    if str(info.get("authorizedUserId")) != user_id:
        problems.append("es de otro usuario que ROBLOX_USER_ID")
    problems += [f"le falta el permiso asset:{op}" for op in ("read", "write") if op not in operations]
    if problems:
        fail("La key " + ", ".join(problems))
    extra = sorted({s.get("name") for s in info["scopes"]} - {"asset"})
    print(f"[OK] Key '{info.get('name')}' activa, con asset:read y asset:write.")
    if extra:
        print(f"[AVISO] Tiene permisos que no hacen falta: {', '.join(extra)}")


def save_manifest(manifest):
    temp = MANIFEST.with_suffix(".tmp")
    temp.write_text(json.dumps(manifest, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    temp.replace(MANIFEST)


def start_upload(key, user_id, path, content, name, description):
    asset_type, mime = TYPES[path.suffix.lower()]
    meta = {
        "assetType": asset_type,
        "displayName": name,
        "description": description,
        "creationContext": {"creator": {"userId": user_id}},
    }
    boundary = uuid.uuid4().hex
    body = (
        f'--{boundary}\r\nContent-Disposition: form-data; name="request"\r\n\r\n{json.dumps(meta)}\r\n'
        f'--{boundary}\r\nContent-Disposition: form-data; name="fileContent"; filename="asset{path.suffix.lower()}"\r\n'
        f"Content-Type: {mime}\r\n\r\n"
    ).encode() + content + f"\r\n--{boundary}--\r\n".encode()
    headers = {"x-api-key": key, "Content-Type": f"multipart/form-data; boundary={boundary}"}
    operation = request("POST", "/assets/v1/assets", headers, body)
    return operation["path"].rsplit("/", 1)[-1]


def wait_for_asset(key, operation_id):
    for _ in range(POLL_ATTEMPTS):
        operation = request("GET", f"/assets/v1/operations/{operation_id}", {"x-api-key": key})
        if operation.get("done"):
            return operation
        time.sleep(POLL_SECONDS)
    fail("Roblox sigue procesando el archivo. Repite el mismo comando para retomarlo; no se sube de nuevo.")


def upload(path, name, description):
    if not path.is_file():
        fail(f"No existe el archivo {path}")
    if path.suffix.lower() not in TYPES:
        fail(f"Formato no admitido: {path.suffix or path.name}. Usa {', '.join(TYPES)}")
    content = path.read_bytes()
    if not 0 < len(content) <= MAX_BYTES:
        fail(f"{path.name} está vacío o supera 20 MB")

    digest = hashlib.sha256(content).hexdigest()
    manifest = json.loads(MANIFEST.read_text(encoding="utf-8")) if MANIFEST.exists() else {}
    entry = manifest.get(digest)
    if entry and entry.get("assetId"):
        print(f"[OK] {path.name} ya estaba subido: rbxassetid://{entry['assetId']}")
        return

    key = load_setting("ROBLOX_API_KEY")
    if not entry:
        user_id = load_setting("ROBLOX_USER_ID")
        operation_id = start_upload(key, user_id, path, content, name, description)
        entry = {"file": path.name, "name": name, "type": TYPES[path.suffix.lower()][0], "operationId": operation_id}
        manifest[digest] = entry
        save_manifest(manifest)

    operation = wait_for_asset(key, entry["operationId"])
    asset = operation.get("response")
    if not asset or operation.get("error"):
        del manifest[digest]
        save_manifest(manifest)
        fail(f"Roblox rechazó la subida: {json.dumps(operation.get('error'), ensure_ascii=False)}")
    state = asset.get("moderationResult", {}).get("moderationState", "desconocida")
    entry.update(assetId=str(asset["assetId"]), moderation=state)
    save_manifest(manifest)
    print(f"[OK] {path.name} -> rbxassetid://{entry['assetId']} (moderación: {state})")


def main():
    parser = argparse.ArgumentParser(description="Sube un asset a Roblox con Open Cloud.")
    parser.add_argument("file", nargs="?", type=Path)
    parser.add_argument("--name", help="nombre en Roblox (por defecto, el del archivo)")
    parser.add_argument("--description", default="", help="descripción del asset")
    parser.add_argument("--check", action="store_true", help="valida la key sin subir nada")
    args = parser.parse_args()
    if args.check:
        check_key(load_setting("ROBLOX_API_KEY"), load_setting("ROBLOX_USER_ID"))
    elif args.file:
        upload(args.file, args.name or args.file.stem, args.description)
    else:
        parser.error("indica un archivo o usa --check")


if __name__ == "__main__":
    main()
