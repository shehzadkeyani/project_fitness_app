"""Turns an IAM secret key (standard input) into an SES SMTP password.

The steps are AWS's own: https://docs.aws.amazon.com/ses/latest/dg/smtp-credentials.html
"""
import base64
import hashlib
import hmac
import sys


def sign(key, text):
    return hmac.new(key, text.encode(), hashlib.sha256).digest()


key = ("AWS4" + sys.stdin.read().strip()).encode()
for part in ("11111111", sys.argv[1], "ses", "aws4_request", "SendRawEmail"):
    key = sign(key, part)
print(base64.b64encode(b"\x04" + key).decode())
