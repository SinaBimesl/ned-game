"""Use the managed HTTP proxy and the system CA store without storing credentials."""
import os
from pathlib import Path
from urllib.parse import urlparse

managed = {
    'systemProp.https.proxyHost', 'systemProp.https.proxyPort',
    'systemProp.http.proxyHost', 'systemProp.http.proxyPort',
    'systemProp.http.nonProxyHosts', 'systemProp.javax.net.ssl.trustStore',
}
path = Path(os.environ.get('GRADLE_USER_HOME', '/workspace/.gradle')) / 'gradle.properties'
lines = path.read_text().splitlines() if path.exists() else []
lines = [line for line in lines if line.split('=', 1)[0].strip() not in managed]
proxy = urlparse(os.environ.get('HTTPS_PROXY') or os.environ.get('https_proxy') or '')
if proxy.hostname:
    if proxy.username or proxy.password:
        raise RuntimeError('Configure authenticated proxy access through environment settings.')
    for scheme in ['https', 'http']:
        lines.extend([
            f'systemProp.{scheme}.proxyHost={proxy.hostname}',
            f'systemProp.{scheme}.proxyPort={proxy.port or 80}',
        ])
    lines.append('systemProp.http.nonProxyHosts=localhost|127.*|[::1]')
store = Path('/etc/ssl/certs/java/cacerts')
if store.is_file():
    lines.append(f'systemProp.javax.net.ssl.trustStore={store}')
path.parent.mkdir(parents=True, exist_ok=True)
path.write_text('\n'.join(lines) + '\n')
print('Gradle network and CA configuration refreshed. TLS verification remains enabled.')
