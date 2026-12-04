#!/bin/bash

set -ex

echo "my run.sh"

exec socat TCP4-LISTEN:9222,fork TCP4:127.0.0.1:9223 &

# Chrome in headless mode advertises "HeadlessChrome/<major>" as its default
# User-Agent, which Cloudflare Turnstile treats as a bot signal — so the UA has
# to be overridden. Deriving it from the installed binary keeps it honest: a
# hardcoded string drifts from the engine on every Chrome release, and a UA
# claiming a different major than the JS engine exposes is itself a bot signal.
CHROME_MAJOR=$(google-chrome --version | grep -oE '[0-9]+\.' | head -1 | tr -d '.')
if [ -z "${CHROME_MAJOR}" ]; then
  echo "ERROR: cannot derive the Chrome major version from '$(google-chrome --version)'" >&2
  exit 1
fi

exec google-chrome \
--disable-dev-shm-usage \
--disable-gpu \
--disable-software-rasterizer \
--headless=new \
--no-sandbox \
--no-zygote \
--remote-debugging-port=9223 \
--disable-blink-features=AutomationControlled \
--disable-background-networking \
--disable-component-update \
--disable-default-apps \
--disable-sync \
--disable-features=GcmRegistration,UpdaterService,Translate \
--no-first-run \
--user-agent="Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/${CHROME_MAJOR}.0.0.0 Safari/537.36"
