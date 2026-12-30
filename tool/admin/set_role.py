#!/usr/bin/env python3
"""Gives someone a role in the admin panel, changes it, or takes it away.

    python3 tool/admin/set_role.py --key ~/keys/staging.json EMAIL moderator
    python3 tool/admin/set_role.py --key ~/keys/staging.json EMAIL none

Roles: owner, reviewer, moderator, none. The person must have signed in to
the panel with Google once, so that the account exists.

The key is a service account key of the project (Firebase console > Project
settings > Service accounts). Keep it outside this repository; the script
refuses one inside it. The prod project also needs --prod.

Needs only Python and openssl. With FIREBASE_AUTH_EMULATOR_HOST set it talks
to the local emulator and needs no key.
"""
import argparse
import base64
import json
import os
import subprocess
import sys
import tempfile
import time
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path

ROLES = ('owner', 'reviewer', 'moderator')
STAGING, PROD = 'deen-sathi-staging', 'deen-sathi-35833'
REPO = Path(__file__).resolve().parents[2]
TOKEN_URL = 'https://oauth2.googleapis.com/token'
EMULATOR = os.environ.get('FIREBASE_AUTH_EMULATOR_HOST')


def post(url, body, headers):
    request = urllib.request.Request(url, body, headers)
    try:
        with urllib.request.urlopen(request, timeout=30) as response:
            return json.load(response)
    except urllib.error.HTTPError as e:
        sys.exit(f'Refused ({e.code}): {e.read().decode()[:400]}')
    except urllib.error.URLError as e:
        sys.exit(f'No connection: {e.reason}')


def read_key(path):
    path = path.expanduser().resolve()
    if REPO in path.parents:
        sys.exit('Move the key out of the repository first, so it can never '
                 'be committed.')
    try:
        key = json.loads(path.read_text())
        key['client_email'], key['private_key'], key['project_id']
    except (OSError, ValueError, KeyError, TypeError):
        sys.exit('That is not a readable service account key.')
    return key


def access_token(key):
    """Signs a short-lived request with the key (RS256, by openssl)."""
    def part(raw):
        return base64.urlsafe_b64encode(raw).rstrip(b'=')

    now = int(time.time())
    claims = {
        'iss': key['client_email'],
        'scope': 'https://www.googleapis.com/auth/identitytoolkit',
        'aud': TOKEN_URL,
        'iat': now,
        'exp': now + 600,
    }
    unsigned = b'.'.join(part(json.dumps(o).encode())
                         for o in ({'alg': 'RS256', 'typ': 'JWT'}, claims))
    with tempfile.NamedTemporaryFile() as message:
        message.write(unsigned)
        message.flush()
        # The key goes in through a pipe: never on disk or a command line.
        signed = subprocess.run(
            ['openssl', 'dgst', '-sha256', '-sign', '/dev/stdin',
             message.name],
            input=key['private_key'].encode(), capture_output=True)
    if signed.returncode:
        sys.exit('openssl could not sign with this key.')
    body = urllib.parse.urlencode({
        'grant_type': 'urn:ietf:params:oauth:grant-type:jwt-bearer',
        'assertion': (unsigned + b'.' + part(signed.stdout)).decode(),
    }).encode()
    return post(TOKEN_URL, body, {})['access_token']


def main():
    parser = argparse.ArgumentParser(
        description=__doc__,
        formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('email')
    parser.add_argument('role', choices=(*ROLES, 'none'))
    parser.add_argument('--key', type=Path)
    parser.add_argument('--prod', action='store_true')
    args = parser.parse_args()

    if EMULATOR:
        project, token = 'demo-deensathi', 'owner'
        host = f'http://{EMULATOR}/identitytoolkit.googleapis.com'
    else:
        if not args.key:
            parser.error('--key is needed')
        key = read_key(args.key)
        project = key['project_id']
        expected = PROD if args.prod else STAGING
        if project != expected:
            sys.exit(f'This key is for {project}, not {expected}.'
                     + ('' if args.prod else ' For prod, add --prod.'))
        token = access_token(key)
        host = 'https://identitytoolkit.googleapis.com'

    def call(method, body):
        return post(f'{host}/v1/projects/{project}/accounts:{method}',
                    json.dumps(body).encode(),
                    {'authorization': f'Bearer {token}',
                     'content-type': 'application/json'})

    users = call('lookup', {'email': [args.email]}).get('users', [])
    if not users:
        sys.exit('Nobody with this address has signed in to the panel yet.')
    user = users[0]
    providers = [p.get('providerId') for p in user.get('providerUserInfo', [])]
    if 'google.com' not in providers:
        sys.exit('This account does not sign in with Google.')

    claims = json.loads(user.get('customAttributes') or '{}')
    before = claims.pop('role', 'none')
    if args.role != 'none':
        claims['role'] = args.role
    call('update', {'localId': user['localId'],
                    'customAttributes': json.dumps(claims)})
    print(f'{project}: {before} -> {args.role}')
    if args.role == 'none':
        print('A panel that is open now can keep working for up to an hour.')
    else:
        print('They can press "Check again" in the panel.')


if __name__ == '__main__':
    main()
