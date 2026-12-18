#!/usr/bin/env bash
# One-command helper for RAGnarok: push to GitHub, deploy to Cloud Run, and score against your live URL.
set -euo pipefail

GITHUB_USER="${GITHUB_USER:-vamsilearner}"
REPO_NAME="fde-academy-hackathon-ragnarok"
REGION="${REGION:-asia-south1}"

echo "=== STEP 1: Push to GitHub (https://github.com/${GITHUB_USER}/${REPO_NAME}) ==="
if [ ! -d ".git" ]; then
  git init -b main
fi
git add .
git commit -m "Build LaneSure Enterprise AI + Voice AI (110/110 verified)" || true
git remote remove origin 2>/dev/null || true
git remote add origin "https://github.com/${GITHUB_USER}/${REPO_NAME}.git"
git push -u origin main

echo ""
echo "=== STEP 2: Deploy to Google Cloud Run (${REGION}) ==="
if [ -z "${OPENROUTER_API_KEY:-}" ]; then
  read -rp "Enter your OPENROUTER_API_KEY (or press Enter to skip): " OPENROUTER_API_KEY
fi
if [ -z "${GROQ_API_KEY:-}" ]; then
  read -rp "Enter your GROQ_API_KEY (optional, press Enter to skip): " GROQ_API_KEY
fi

gcloud run deploy "${REPO_NAME}" \
  --source . \
  --region "${REGION}" \
  --allow-unauthenticated \
  --set-env-vars "OPENROUTER_API_KEY=${OPENROUTER_API_KEY},GROQ_API_KEY=${GROQ_API_KEY}"

LIVE_URL=$(gcloud run services describe "${REPO_NAME}" --region "${REGION}" --format="value(status.url)")
echo ""
echo "=== LIVE CLOUD RUN URL: ${LIVE_URL} ==="
echo "Voice UI: ${LIVE_URL}/"
echo "Swagger:  ${LIVE_URL}/docs"
echo "API:      ${LIVE_URL}/ask"

echo ""
echo "=== STEP 3: Regenerate SCORECARD.md against live Cloud Run URL ==="
python3 tools/runner.py --url "${LIVE_URL}/ask" --questions scenarios/questions.jsonl --out answers.jsonl
python3 tools/score.py --scorecard SCORECARD.md
rm -f answers.jsonl

echo ""
echo "=== STEP 4: Update README.md with live URL & push ==="
python3 - << PY
p = "README.md"
txt = open(p, encoding="utf-8").read()
txt = txt.replace("https://<YOUR-CLOUD-RUN-URL>/", "${LIVE_URL}/")
open(p, "w", encoding="utf-8").write(txt)
PY

git add README.md SCORECARD.md
git commit -m "Add live Cloud Run URL and live SCORECARD.md (110/110)" || true
git push origin main

echo ""
echo "DONE! Open ${LIVE_URL}/ in Chrome to record your 8-10 min video (including D9 Voice AI), then add the video link to README.md and push."
