# Battle Pentest — Checklist comandi (16 dicembre)

Segui l'ordine. Ogni blocco ha: comando → cosa guardare → dove va nel report.

---

## FASE 0 — Setup iniziale

```bash
# Trova il target (se non dato dal prof)
nmap -sn 192.168.1.0/24

# Segna qui l'IP target: _______________
```

---

## FASE 1 — RECON (nmap)

```bash
# Scansione completa, salva tutto
nmap -sV -sC -p- -oN scan_completo.txt -Pn <IP_TARGET>
```

**Guarda**: porte aperte, versioni servizi (Apache/nginx/PHP/SSH), OS fingerprint.
**Va nel report**: sezione "Analisi" → "Strategie e strumenti adottati" + dati grezzi in Allegato A.

```bash
# Script NSE mirati HTTP/WordPress
nmap --script http-enum,http-wordpress-enum,http-title,http-headers -p 80,443 <IP_TARGET>

# Vulnerability scan
nmap --script vuln -p 80,443,22 <IP_TARGET>
```

---

## FASE 2 — ENUMERATION (wpscan)

```bash
wpscan --url http://<IP_TARGET> --api-token <TUO_TOKEN> \
  --enumerate vp,vt,u -o wpscan_report.json --format json
```

**Se la porta non è 80** (es. 8080 come nel tuo lab):
```bash
wpscan --url http://<IP_TARGET>:<PORTA> --api-token <TUO_TOKEN> \
  --enumerate vp,vt,u -o wpscan_report.json --format json
```

**Guarda**: versione WP, plugin installati + versioni, utenti.
**Subito dopo**: lancia lo script `analyze_wpscan.sh` (vedi sotto) per avere la tabella rischi già pronta.

---

## FASE 3 — VULNERABILITY ASSESSMENT

```bash
# Cerca exploit pubblici per quello che hai trovato
searchsploit wordpress <nome-plugin-trovato>
searchsploit apache <versione-trovata>
searchsploit wordpress <versione-core-trovata>
```

**Va nel report**: sezione "Rischi rilevati" (tabella ID/Impatto/Probabilità/Rischio).

---

## FASE 4 — EXPLOITATION (solo se richiesto/autorizzato dal lab)

```bash
# Se trovi credenziali deboli via enumerazione utenti + bruteforce autorizzato
hydra -l <user> -P <wordlist_piccola_mirata.txt> -t 4 -W 3 ssh://<IP_TARGET>

# Se SSH riuscito, documenta l'impatto
whoami
id
sudo -l
find / -perm -4000 2>/dev/null
```

**Non fare mai** bruteforce con rockyou.txt intero in tempo di battle: troppo lento, usa una wordlist piccola mirata (10-30 password comuni).

---

## FASE 5 — SCRIVI IL REPORT (man mano, non alla fine)

Per ogni rischio trovato, compila SUBITO questa riga (non aspettare la fine):

| ID | Descrizione | P | I | R=P×I | Azione raccomandata |
|---|---|---|---|---|---|

**Criteri rapidi P/I** (vedi guida completa se serve):
- P alto (4-5) = nessuna autenticazione richiesta + exploit pubblico
- I alto (4-5) = RCE, accesso admin, lettura credenziali/DB

**Screenshot da fare per ogni fase**: output terminale di nmap, wpscan, eventuale shell ottenuta.

---

## Checklist finale prima di consegnare

- [ ] Tutti i comandi e output salvati (`scan_completo.txt`, `wpscan_report.json`)
- [ ] Tabella rischi compilata con almeno 4-5 righe (non "bla bla")
- [ ] Sezione Mitigazioni con un'azione concreta per ogni rischio
- [ ] Allegati citati nel testo e allegati davvero al file
- [ ] Rilette le sezioni "Contesto" e "Conclusioni" (sono quelle più facili da dimenticare)
