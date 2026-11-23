"""Create a local, source-only backup without caches, builds, or credentials."""
from datetime import datetime, timezone
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED
import os

root = Path(__file__).resolve().parent.parent
destination = root / 'backups'
destination.mkdir(exist_ok=True)
excluded = {'.git', '.tools', '.local', '.cache', '.dart_tool', '.gradle', '.kotlin', 'node_modules', 'build', 'backups', '.secrets'}
suffixes = {'.jks', '.keystore', '.log', '.pem', '.p12', '.apk', '.aab'}

def sources():
    for folder, directories, filenames in os.walk(root, followlinks=False):
        directories[:] = [name for name in directories if name not in excluded]
        base = Path(folder)
        if base == root / 'backend/functions':
            directories[:] = [name for name in directories if name != 'lib']
        for filename in filenames:
            path = base / filename
            if path.is_symlink():
                continue
            name = filename.lower()
            if name.startswith('.env') or 'serviceaccount' in name or 'service-account' in name:
                continue
            if name in {'local.properties', 'key.properties', 'credentials.json'} or path.suffix in suffixes:
                continue
            yield path, path.relative_to(root)

stamp = datetime.now(timezone.utc).strftime('%Y%m%dT%H%M%S%fZ')
target = destination / f'source-{stamp}.zip'
with ZipFile(target, 'x', compression=ZIP_DEFLATED) as archive:
    for path, relative in sources():
        archive.write(path, relative)
with ZipFile(target) as archive:
    if archive.testzip() is not None:
        raise RuntimeError('Backup integrity check failed')
    if 'app/lib/main.dart' not in archive.namelist():
        raise RuntimeError('Flutter source missing from backup')
print(f'Backup created and ZIP integrity verified: {target.name}')
