#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"
PROJECT_DIR="$(pwd -P)"
CAPTURE_URL="${CAPTURE_URL:-http://127.0.0.1:3000}"
CAPTURE_DIR="${CAPTURE_DIR:?CAPTURE_DIR is required}"
mkdir -p "$CAPTURE_DIR"

CAPTURE_SCRIPT="$PROJECT_DIR/.capture.mjs"
cat > "$CAPTURE_SCRIPT" <<'NODE'
import { chromium } from 'playwright';

const url = process.env.CAPTURE_URL;
const dir = process.env.CAPTURE_DIR;
let browser;

try {
  browser = await chromium.launch({ headless: true, args: ['--no-sandbox'] });
  const desktop = await browser.newPage({ viewport: { width: 1440, height: 900 }, deviceScaleFactor: 1 });
  await desktop.goto(url, { waitUntil: 'domcontentloaded', timeout: 30000 });
  await desktop.locator('body').waitFor({ state: 'visible', timeout: 30000 });
  await desktop.waitForTimeout(1800);
  await desktop.screenshot({ path: `${dir}/final-desktop.png`, fullPage: true });

  const mobile = await browser.newPage({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 1, isMobile: true, hasTouch: true });
  await mobile.goto(url, { waitUntil: 'domcontentloaded', timeout: 30000 });
  await mobile.locator('body').waitFor({ state: 'visible', timeout: 30000 });
  await mobile.waitForTimeout(1800);
  await mobile.screenshot({ path: `${dir}/final-mobile.png`, fullPage: true });

  await browser.close();
  browser = null;
} catch (error) {
  if (browser) await browser.close().catch(() => {});
  const message = String(error?.message || error);
  const temporary = /Timeout|ERR_|net::|Navigation|browser/i.test(message);
  console.error(message);
  process.exit(temporary ? 75 : 1);
}
NODE

trap 'rm -f "$CAPTURE_SCRIPT"' EXIT
/usr/bin/time -p env CAPTURE_URL="$CAPTURE_URL" CAPTURE_DIR="$CAPTURE_DIR" node "$CAPTURE_SCRIPT"
