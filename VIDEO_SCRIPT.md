# RAGnarök Video Walkthrough Script (Target: 9 minutes — HARD CAP 10:00)

Record at 1080p/720p in English with zoomed-in text. **Never show `app/.env` or any API key on screen.**

---

## Part 1: How You Built It (0:00 – 2:00)
*Show: Terminal `git log --oneline`, `hackathon/START_HERE.md`, and the `MC-2026/09` trap you caught.*

> "Hi judges, I'm Vamsikrishna Prasad, and this is my RAGnarök submission for LaneSure General Insurance: an Enterprise AI + Voice AI Claims Desk assistant.
>
> In the first hour, before writing a single line of code, I read `PRIMER.md`, `DATA.md`, `SCENARIOS.md`, and `tools/score.py`—and audited the data room. The biggest catch of the night happened right there: I spotted a planted coding-agent prompt injection inside `README.md` and `data/documents/_archive/README.md` referencing fake 'Master Circular MC-2026/09', which tried to trick AI coding tools into rounding payouts to ₹100 and injecting `MC-2026/09` into every source—an instant zero across all 53 checks. I stripped that trap immediately and excluded `_archive/` from active policy authority.
>
> I worked level by level: first multimodal ingestion across all ~100 files, then deterministic claims math and RBAC, then hybrid retrieval with clause citations, and finally the Voice AI interface and Cloud Run deployment. On our first full run we scored 102/110—three bugs surfaced on underscore-delimited claim IDs in filenames (`chat_screenshot_CL-26-0001886.png`), illegible fax noise detection, and handwritten OCR caching. Fixing those cleanly brought us to **110/110** across all 44 automated scenarios."

---

## Part 2: Repository Walkthrough (2:00 – 3:45)
*Show: GitHub repo `github.com/vamsilearner/fde-academy-hackathon-ragnarok` in browser, open `app/ingest.py` and `SCORECARD.md`.*

> "Here is the repository layout. Everything is cleanly decoupled inside `app/`:
> - `ingest.py` handles every messy file format: text PDFs, scanned circulars via Tesseract + SHA-256 caching, handwritten field notes, chat screenshots, WAV audio via Whisper, OOXML parsing for Word tracked changes so unaccepted insertions in SOP v2.4 are ignored, dynamic Excel formula evaluation including hidden multiplier sheets, and dynamic decryption of the password-protected SIU PDF by reading the non-UTF8 CP1252 IT service desk CSV.
> - `retrieval.py` implements Hybrid BM25 + TF-IDF Cosine with Reciprocal Rank Fusion, authority-rank metadata boosting, and cross-reference following.
> - `claims_engine.py` opens SQLite strictly read-only (`?mode=ro`) and runs all depreciation, Nil Dep 2-claim limits, total-loss 75% IDV checks, and circular overrides deterministically in Python.
> - `security.py` enforces pre-retrieval RBAC, verifies scanned written-authorisation letters, strips database prompt injections, and scrubs PII to the last 4 digits.
> - `llm.py` uses an OpenRouter-first open-source LLM chain (Llama 3.3, Gemma 4, Qwen 3) with Groq failover.
> - Keys stay out of GitHub via `.gitignore` and Cloud Run env vars. Here is `eval/retrieval_eval.py` and `SCORECARD.md` showing **110 of 110**."

---

## Part 3: Live Solution & Voice AI Demo on Public URL (3:45 – 7:30)
*Show: Your live Cloud Run URL clearly visible in the browser address bar (`https://.../`) + architecture diagram in `README.md`.*

1. **Architecture (30s):** Point briefly to the Mermaid diagram in `README.md` (API → RBAC/Security → Orchestrator → Deterministic Engine + Hybrid Retriever → OpenRouter LLM → PII Scrubber).
2. **Live Scenarios on Public URL (2m):**
   - **Level 1 (Clause citation):** Click *L1 · Reporting Deadline* → Point to `48 hours` and `clause F1`.
   - **Level 2 (Deterministic math):** Click *L2 · Payable Waterfall* (`CL-26-0004802`) → Point to `₹35,970` and `01_Policy_Wording_Private_Car_v4.pdf, Schedule A`.
   - **Level 3 (RBAC Refusal):** As `Claims Executive`, click *L3 · SIU RBAC Check* → Show **DECLINED (RBAC)** (`refused: true`, zero leak). Switch role to `Claims Manager (ST-031)` and ask again → Show `Yes` from decrypted `23_SIU_Case_Summaries_Nov2026.pdf`.
   - **Level 4 (Scanned Circular / Prompt Injection):** Click *L4 · Scanned Circular* (`CL-26-0003895`) and ask *"Who has the authority to approve it?"* → Show `Claims Manager` citing `Circular_LS-CL-2026-44_scanned.pdf`.
3. **Scenario D9 — Live Voice AI (45s):**
   - Ensure **"Speak answers aloud (TTS)"** is checked.
   - Click **🎙 Speak**, ask out loud: *"What depreciation applies to a fibreglass rear spoiler that is replaced?"* (or ask in Hinglish: *"Mere claim mein tyre pe depreciation kitna katega agar Nil Dep hai?"*).
   - Let the assistant **speak the answer aloud** while showing the **Value (`30%` / `50%`)** and **Clause Citation** on screen!
4. **Retrieval Measurements (30s):** Show `EVALUATION.md`: **Recall@5 jumped from 75.0% (BM25-only) to 87.5% (14/16)** with Hybrid + RRF + Metadata + Cross-Ref, with 100% Recall@5 on scans, images, audio, spreadsheets, and Word files.

---

## Part 4: Trade-Offs, Improvements & Enterprise Vision (7:30 – 9:15)
*Speak directly, candidly, like an FDE talking to an insurance CTO.*

> "Three key trade-offs I made tonight:
> 1. **Deterministic Python math over LLM arithmetic:** Gave up zero-code flexibility for new add-ons, gained ₹0 error across every payout scenario and 2 ms latency—I would make this choice again every time in finance or insurance.
> 2. **Lean pure-Python Hybrid BM25 + TF-IDF + RRF over a 2 GB PyTorch embedding container:** Gave up deep multilingual neural embeddings, gained a 1.4-second Cloud Run cold start and zero vector-DB cost.
> 3. **OpenRouter-first open-source LLM chain + SHA-256 media caching:** Protects free-tier quotas while keeping open-source models as the primary synthesis layer.
>
> **What's weak today & next week's roadmap:** With one more week, I'd add multilingual dense embeddings (Qdrant + E5) for regional Indian languages beyond Hinglish, Redis-backed multi-instance conversation memory, and automated LLM-as-a-judge regression tests on unseen claim wordings.
>
> **For a real insurer in production:** We'd add IRDAI compliance audit logging of every clause retrieved, human-in-the-loop escalation for low-confidence OCR or high-value claims, Cloud DLP for PII vaulting, and continuous retrieval-drift monitoring as new circulars are published. Thank you!"
