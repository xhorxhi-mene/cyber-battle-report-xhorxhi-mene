#!/usr/bin/env bash
#
# analyze_wpscan.sh — Analizza wpscan_report.json e genera una tabella rischi
# già pronta per il report (Markdown), raggruppando le vulnerabilità per
# gravità invece di elencarle tutte una per una.
#
# Uso:
#   ./analyze_wpscan.sh wpscan_report.json > report_rischi.md
#
# Richiede: jq (sudo apt install jq)

set -euo pipefail

if [ $# -lt 1 ]; then
  echo "Uso: $0 <wpscan_report.json>" >&2
  exit 1
fi

FILE="$1"

if ! command -v jq &> /dev/null; then
  echo "jq non trovato. Installa con: sudo apt install jq" >&2
  exit 1
fi

# Funzione: assegna un punteggio P (probabilità) e I (impatto) in base
# alle parole chiave nel titolo della vulnerabilità. Euristica semplice,
# da aggiustare a mano nel report se necessario.
classify() {
  local title="$1"
  local p=2
  local i=2
  local lower
  lower=$(echo "$title" | tr '[:upper:]' '[:lower:]')

  case "$lower" in
    *rce*|*remote\ code*|*deserialization*|*"file upload"*|*"php object injection"*)
      p=4; i=5 ;;
    *sqli*|*"sql injection"*|*"account takeover"*|*"privilege escalation"*|*"call any action"*|*"update any option"*)
      p=4; i=5 ;;
    *"arbitrary file download"*|*"backup download"*|*"sensitive data"*|*"system information disclosure"*)
      p=4; i=4 ;;
    *"unauthenticated"*"stored xss"*|*"unauthenticated"*)
      p=4; i=3 ;;
    *"contributor+"*|*"author+"*|*"editor+"*|*"admin+"*)
      p=2; i=3 ;;
    *xss*|*"cross-site scripting"*)
      p=3; i=2 ;;
    *csrf*|*"cross-site request forgery"*)
      p=2; i=2 ;;
    *disclosure*|*information*)
      p=3; i=2 ;;
    *dos*|*"denial of service"*)
      p=2; i=2 ;;
    *)
      p=2; i=2 ;;
  esac
  echo "$p $i"
}

echo "# Tabella Rischi — generata da analyze_wpscan.sh"
echo ""
echo "Target: $(jq -r '.target_url' "$FILE")"
echo "Data generazione: $(date '+%d/%m/%Y %H:%M')"
echo ""

# ---------------------------------------------------------------------------
# 1. WordPress core
# ---------------------------------------------------------------------------
echo "## WordPress Core"
echo ""
CORE_VERSION=$(jq -r '.version.number // "N/D"' "$FILE")
CORE_VULN_COUNT=$(jq '.version.vulnerabilities | length' "$FILE")
echo "- Versione rilevata: **${CORE_VERSION}**"
echo "- Vulnerabilità totali rilevate: **${CORE_VULN_COUNT}**"
echo ""

echo "### Top vulnerabilità core (RCE / SQLi / Privilege Escalation)"
echo ""
echo "| Titolo | CVE | Fixed in |"
echo "|---|---|---|"
jq -r '.version.vulnerabilities[]
  | select(.title | test("RCE|Remote Code|SQLi|SQL Injection|Account Takeover|Privilege Escalation|Call Any Action"; "i"))
  | "| " + .title + " | " + ((.references.cve // ["-"]) | join(", ")) + " | " + (.fixed_in // "-") + " |"' "$FILE"
echo ""

OTHER_COUNT=$(jq '[.version.vulnerabilities[]
  | select(.title | test("RCE|Remote Code|SQLi|SQL Injection|Account Takeover|Privilege Escalation|Call Any Action"; "i") | not)]
  | length' "$FILE")
echo "_Altre ${OTHER_COUNT} vulnerabilità minori (XSS, CSRF, info disclosure) — dettaglio completo in Allegato A (wpscan_report.json)._"
echo ""

# ---------------------------------------------------------------------------
# 2. Plugin
# ---------------------------------------------------------------------------
echo "## Plugin"
echo ""

while read -r slug; do
  VERSION=$(jq -r --arg s "$slug" '.plugins[$s].version.number // "N/D"' "$FILE")
  VULN_COUNT=$(jq --arg s "$slug" '.plugins[$s].vulnerabilities | length' "$FILE")

  echo "### ${slug} (v${VERSION})"
  echo ""

  if [ "$VULN_COUNT" -eq 0 ]; then
    echo "_Nessuna vulnerabilità nota per questa versione._"
    echo ""
    continue
  fi

  echo "| Titolo | CVE | Fixed in |"
  echo "|---|---|---|"
  jq -r --arg s "$slug" '.plugins[$s].vulnerabilities[]
    | "| " + .title + " | " + ((.references.cve // ["-"]) | join(", ")) + " | " + (.fixed_in // "-") + " |"' "$FILE"
  echo ""
done < <(jq -r '.plugins | keys[]' "$FILE")

# ---------------------------------------------------------------------------
# 3. Tabella rischi riassuntiva con P/I/R calcolato (euristica)
# ---------------------------------------------------------------------------
echo "## Tabella Rischi riassuntiva (P x I) — DA RIVEDERE MANUALMENTE"
echo ""
echo "_Punteggi P/I assegnati automaticamente per euristica sul titolo._"
echo "_Controlla e correggi i valori prima di metterli nel report finale._"
echo ""
echo "| ID | Componente | Vulnerabilità | P | I | R=PxI |"
echo "|---|---|---|---|---|---|"

ID=1

# Core: solo le top (RCE/SQLi/escalation) — usiamo process substitution
# per evitare che il while finisca in una subshell e perda il valore di ID
while IFS= read -r title; do
  read -r p i <<< "$(classify "$title")"
  r=$((p * i))
  echo "| R${ID} | WordPress Core | ${title} | ${p} | ${i} | ${r} |"
  ID=$((ID + 1))
done < <(jq -r '.version.vulnerabilities[]
  | select(.title | test("RCE|Remote Code|SQLi|SQL Injection|Account Takeover|Privilege Escalation|Call Any Action"; "i"))
  | .title' "$FILE")

# Plugin: tutte le vulnerabilità di ogni plugin
while IFS=$'\t' read -r slug title; do
  read -r p i <<< "$(classify "$title")"
  r=$((p * i))
  echo "| R${ID} | ${slug} | ${title} | ${p} | ${i} | ${r} |"
  ID=$((ID + 1))
done < <(jq -r '.plugins | to_entries[] | .key as $slug | .value.vulnerabilities[] | [$slug, .title] | @tsv' "$FILE")

echo ""
echo "## Utenti enumerati"
echo ""
jq -r '.users | keys[]' "$FILE" | while read -r user; do
  echo "- ${user}"
done

echo ""
echo "---"
echo "_Report generato automaticamente — rivedi sempre i punteggi P/I e le descrizioni prima di consegnare._"
