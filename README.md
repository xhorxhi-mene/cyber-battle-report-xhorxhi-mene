# CYB.S.EX 1.0 — Battle Raspberry Pi — Report Individuale (Xhorxhi Mene)

Repository di consegna per l'esercitazione **CYB.S.EX 1.0 — Battle** (16/12/2026), corso IFTS "Cyber Security Expert 1.0" — Formatica, Pisa.

## Come leggere questo repository

| Percorso | Contenuto |
|---|---|
| [`report/report.md`](report/report.md) | **Report principale** — contesto, preparazione, configurazione di rete, cronologia e dettaglio delle sfide affrontate. Partire da qui. |
| [`allegati/risk-assessment/Cybersecurity_Risk_Assessment_Report.md`](allegati/risk-assessment/Cybersecurity_Risk_Assessment_Report.md) | Analisi tecnica approfondita dei 19 finding (metodologia OWASP, classificazione del rischio P×I, mappatura OWASP Top 10, dettaglio tecnico per vulnerabilità con comandi e screenshot, raccomandazioni di remediation) |
| `allegati/risk-assessment/images/` | Screenshot a supporto del risk assessment (uno per finding documentato) |
| `allegati/script-preparazione/` | Script e configurazioni preparati prima della battle (vedi sotto) |

## Contenuto di `allegati/script-preparazione/`

- **`compose.yaml` + `SETUP.md`** — ambiente Docker Compose di pratica (WordPress datato + MariaDB + container SSH volutamente debole), usato per esercitarsi con `nmap`/`wpscan`/`hydra` prima della battle. Per riprodurlo: `docker compose up -d`, poi seguire `SETUP.md`.
- **`battle_checklist.md`** — scaletta di comandi preparata in anticipo per la giornata della battle (ricognizione → enumerazione → exploitation → stesura report).
- **`analyze_wpscan.sh`** — script Bash (richiede `jq`) che trasforma un report `wpscan --format json` in una tabella di rischio raggruppata e già classificata (P×I), per velocizzare la stesura dei finding durante un assessment WordPress. Uso: `./analyze_wpscan.sh wpscan_report.json`.

## Ambiente e strumenti utilizzati

- **Target:** host singolo `battle` (`192.168.50.10`), più sottorete locale `192.168.56.0/24` per il lab di pratica preparatorio
- **Macchina d'attacco:** container `kalilinux/kali-rolling` su Docker Desktop (Windows 11, backend WSL2) — scelto dopo problemi di rete non risolvibili in tempi rapidi su una VM Kali in VirtualBox (dettagli in `report/report.md`, §3)
- **Strumenti principali:** `nmap`, `wpscan`, `curl`, client `ssh`, Wireshark/`tshark`, Burp Suite Community Edition, Python 3 (script custom per crittografia, JWT, deserializzazione), `hydra`

## Note per chi consulta questo report

- Tutte le flag sono riportate nel formato originale `CYBSEX{...}` fornito dalla piattaforma CTFd, a scopo di tracciabilità e verifica da parte del docente.
- Il risk assessment (`allegati/risk-assessment/`) include anche un'**errata corrige** incorporata nelle note di ogni finding dove la descrizione iniziale non era pienamente supportata dall'evidenza raccolta (es. R10/R15): si è preferito segnalare esplicitamente i limiti dell'evidenza piuttosto che affermare conclusioni non verificabili.
- La challenge **SSRF** (porta 8008) non è stata risolta entro la finestra della battle; è documentata comunque con l'approccio tentato, per completezza e onestà del resoconto.
- Nessuna credenziale reale, chiave privata o segreto di produzione è presente in questo repository: tutti i segreti citati (es. `secret` come chiave JWT, credenziali SSH `dev:dev`/`student:student`) appartengono esclusivamente all'ambiente di laboratorio didattico e non sono riutilizzabili al di fuori di esso.
