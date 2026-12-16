# Cybersecurity Risk Assessment Report

*Penetration Test / Capture The Flag Lab — Rete di laboratorio 192.168.50.10*


## Executive Summary

Nel corso dell'esercitazione sono stati individuati **19 finding** su un ambiente di laboratorio composto da applicazioni web, servizi SSH e traffico di rete catturato. **14 finding su 19 (74%)** ricadono nella fascia di rischio 🔴 Alto (R = 16–25), a conferma che l'ambiente — per sua natura didattica — concentra vulnerabilità gravi e immediatamente sfruttabili (diverse delle quali portano a Remote Code Execution: SQL Injection, Command Injection, LFI, Unrestricted File Upload, XXE, Insecure Deserialization, SSTI). Tutti i finding sono stati **validati attivamente** tramite proof-of-concept con acquisizione di evidenza (flag `CYBSEX{...}`), secondo la metodologia descritta al paragrafo 2. Le azioni correttive prioritarie sono riepilogate al paragrafo 4 e nella checklist di verifica in Allegato D.

## 1. Contesto

- **Organizzazione:** Corso IFTS "Cyber Security Expert 1.0" — Formatica, Pisa
- **Ambito dell'analisi:** Vulnerability assessment e penetration test su un ambiente di laboratorio (CTF) composto da più servizi esposti su host `192.168.50.10`: applicazioni web (porte 8003–8011), servizi SSH (porte 2222–2224), traffico di rete catturato (file `.pcap`) e cifrature custom.
- **Data:** 16 dicembre 2026
- **Team responsabile:** Xhorxhi Mene (analista/pentester)
- **Scopo dell'analisi:** verificare in condizioni controllate e autorizzate la resistenza dei servizi esposti a tecniche di attacco comuni (OWASP Top 10 e debolezze di configurazione infrastrutturale), a scopo didattico nell'ambito del corso IFTS; i risultati non sono riferiti a sistemi di produzione.
- **Limitazioni:** l'analisi copre esclusivamente i servizi e gli host indicati in Allegato A nella finestra temporale dell'esercitazione (16/12/2026, 08:30–13:30); non costituisce un assessment esaustivo dell'intera infrastruttura del laboratorio.

## 2. Metodologia

- **Framework utilizzato:** OWASP Testing Guide / OWASP Risk Rating Methodology, con riferimento alle categorie OWASP Top 10 (Injection, Broken Access Control, Security Misconfiguration, Insecure Design) per la classificazione delle vulnerabilità applicative riscontrate.
- **Classificazione del rischio:** basata su combinazione di Probabilità (P) e Impatto (I); ogni finding è stato validato tramite sfruttamento attivo (proof of concept) e cattura di evidenza (flag in formato `CYBSEX{...}`).
- **Scala valori:**
  - Probabilità (P): da 1 (improbabile) a 5 (frequente) — qui riflette anche il fatto che ogni vulnerabilità è stata effettivamente sfruttata con successo.
  - Impatto (I): da 1 (basso) a 5 (critico), valutato in funzione di confidenzialità, integrità e disponibilità del sistema coinvolto.
  - **Formula del rischio:** R = P × I
- **Strumenti utilizzati:** Burp Suite (proxy/intercettazione), Wireshark/tshark (analisi traffico), script Python (crittografia, exploit pickle/JWT/RSA), curl, client SSH, GTFOBins (riferimento privilege escalation).

## 3. Risultati dell'analisi

### Tabella dei Rischi

| ID | Descrizione del Rischio | Porta/Servizio | P | I | R (P×I) | Livello | Azione Raccomandata |
|----|--------------------------|-----------------|---|---|---------|---------|----------------------|
| R1 | SQL Injection in form di login (bypass autenticazione) | non specificata nel log | 5 | 5 | 25 | 🔴 Alto | Query parametrizzate/prepared statements, input validation, WAF |
| R2 | Command Injection (esecuzione comandi OS da input utente) | non specificata nel log | 5 | 5 | 25 | 🔴 Alto | Evitare chiamate a shell con input utente; whitelisting, escaping, sandboxing |
| R3 | IDOR — accesso a profili altrui tramite modifica parametro `id` | non specificata nel log | 4 | 4 | 16 | 🔴 Alto | Controlli di autorizzazione lato server (object-level), riferimenti indiretti |
| R4 | Credenziale recuperabile da file immagine (Reperto #3, forensics) | n/d (reperto offline) | 3 | 3 | 9 | 🟡 Moderato | Non incorporare segreti in file statici; cifratura e gestione centralizzata credenziali |
| R5 | **Local File Inclusion** (path traversal) — lettura file arbitrari | 8003 | 5 | 5 | 25 | 🔴 Alto | Validare/sanificare il parametro `page`, whitelist dei file ammessi, `chroot`/sandbox del path base |
| R6 | JWT firmato con chiave segreta debole/corta (bruteforce offline) | 8005 | 4 | 5 | 20 | 🔴 Alto | Chiave HMAC ≥32 byte, algoritmi forti (RS256), rotazione periodica |
| R7 | Backup/.env esposto pubblicamente (directory listing) | 8007 | 4 | 5 | 20 | 🔴 Alto | Disabilitare directory listing, rimuovere file sensibili dalla webroot, `.gitignore` |
| R8 | Cifratura XOR con chiave debole/riutilizzata (key reuse) | n/d (offline) | 3 | 3 | 9 | 🟡 Moderato | Non usare XOR per dati sensibili; adottare AES-GCM con chiavi/nonce univoci |
| R9 | Credenziali in chiaro intercettabili su rete (traffico `.pcap`) | n/d (form login HTTP) | 4 | 4 | 16 | 🔴 Alto | Forzare HTTPS/TLS ovunque, HSTS, niente credenziali in query/body non cifrati |
| R10 | Credenziali SSH deboli/di default (`dev:dev`) — accesso non autorizzato | 2223 (SSH) | 4 | 4 | 16 | 🔴 Alto | Password policy robusta, disabilitare credenziali di default, MFA, audit periodico permessi SUID come verifica preventiva |
| R11 | XXE — XML External Entity (lettura file locali tramite profilo XML) | 8009 | 4 | 5 | 20 | 🔴 Alto | Disabilitare DTD/entità esterne nel parser XML, usare parser sicuri |
| R12 | Unrestricted File Upload → Remote Code Execution (webshell PHP) | 8006 | 5 | 5 | 25 | 🔴 Alto | Whitelist estensioni su contenuto reale, disabilitare esecuzione in `uploads/`, rename random lato server |
| R13 | Password debole e coincidente con lo username (account `student`) | 2222 (SSH) | 4 | 3 | 12 | 🟠 Medio | Password policy robusta, blocco credenziali banali, MFA |
| R14 | DNS Exfiltration / tunneling non rilevato su rete | n/d (traffico DNS) | 3 | 4 | 12 | 🟠 Medio | Monitoraggio/alerting DNS, resolver aziendali con filtering, rate limiting query |
| R15 | Accesso SSH non autorizzato come utente `ops` (metodo di acquisizione credenziali non documentato nello screenshot) | 2224 (SSH) | 3 | 3 | 9 | 🟡 Moderato | Cifratura end-to-end delle comunicazioni, segmentazione di rete, IDS, MFA, audit periodico Linux capabilities come verifica preventiva |
| R16 | Insecure Deserialization (`pickle`) → Remote Code Execution | 8011 | 5 | 5 | 25 | 🔴 Alto | Mai deserializzare pickle da input client; usare JSON; firmare/autenticare i cookie (HMAC) |
| R17 | Chiave RSA debole (modulo 512 bit, fattori primi troppo vicini) | n/d (offline) | 4 | 5 | 20 | 🔴 Alto | Chiavi RSA ≥2048/3072 bit generate con libreria crittografica certificata, test di robustezza primi |
| R18 | Privilege Escalation — `sudo` NOPASSWD su `/usr/bin/find` (GTFOBins) | 2222 (SSH, stesso host di R13) | 5 | 5 | 25 | 🔴 Alto | Rimuovere NOPASSWD su binari pericolosi, wrapper dedicati, audit periodico sudoers |
| R19 | Server-Side Template Injection (Jinja2) → Remote Code Execution | 8010 | 5 | 5 | 25 | 🔴 Alto | Mai iniettare input utente nel sorgente del template; `SandboxedEnvironment`; validazione input |

**Codifica Colori:** 🟢 Basso (1-5) accettabile · 🟡 Moderato (6-10) monitorare · 🟠 Medio (11-15) mitigare · 🔴 Alto (16-25) azione immediata

### Mappatura OWASP Top 10 / categoria di debolezza

| Finding | Categoria |
|---------|-----------|
| R1 (SQLi), R2 (Command Injection), R5 (LFI), R11 (XXE), R16 (Deserialization), R19 (SSTI) | A03:2021 — Injection |
| R3 (IDOR) | A01:2021 — Broken Access Control |
| R6 (JWT debole), R17 (RSA debole), R8 (XOR debole) | A02:2021 — Cryptographic Failures |
| R7 (backup/.env esposto), R12 (upload non ristretto) | A05:2021 — Security Misconfiguration |
| R10, R13, R15 (credenziali deboli/di default), R18 (sudo NOPASSWD) | A07:2021 — Identification and Authentication Failures / A05:2021 — Security Misconfiguration |
| R4 (credenziale in immagine) | A02:2021 — Cryptographic Failures (gestione segreti) |
| R9 (credenziali in chiaro su rete) | A02:2021 — Cryptographic Failures (dati in transito) |
| R14 (DNS exfiltration) | A09:2021 — Security Logging and Monitoring Failures |

## 4. Mitigazioni e Raccomandazioni

Le raccomandazioni puntuali sono riportate nella tabella del paragrafo 3; di seguito le priorità trasversali, in ordine di urgenza (etichettate **M1–M6** per non confonderle con gli ID dei finding R1–R19):

- **M1 (priorità massima):** correggere le vulnerabilità di livello Alto che consentono Remote Code Execution o lettura file arbitraria: SQL Injection, Command Injection, LFI, Unrestricted File Upload, XXE, Insecure Deserialization (pickle) e SSTI (Jinja2). Adottare validazione/parametrizzazione rigorosa dell'input e, dove applicabile, sandboxing del motore di esecuzione.
- **M2:** irrobustire identità e accessi — policy password complesse e uniche, MFA su accessi amministrativi e SSH, eliminazione di credenziali deboli, di default o coincidenti con lo username.
- **M3:** hardening della configurazione — disabilitare directory listing e rimuovere file sensibili (`.env`, backup) dalla webroot, rafforzare le chiavi crittografiche (JWT ≥32 byte, RSA ≥2048 bit), evitare cifrari simmetrici deboli (XOR) per dati sensibili.
- **M4:** hardening di sistema — audit periodico dei permessi SUID/capabilities e delle regole sudoers (eliminare NOPASSWD su binari pericolosi come `find`, consultando GTFOBins), principio del privilegio minimo.
- **M5:** sicurezza di rete e monitoraggio — imporre TLS/HTTPS ovunque per evitare intercettazione di credenziali, monitoraggio/alerting su DNS tunneling e traffico anomalo, segmentazione di rete (VLAN/ACL).
- **M6:** introdurre un ciclo di patch management continuo e ripetere l'assessment periodicamente per verificare l'efficacia delle remediation.

## 5. Allegati

### Allegato A — Sistemi/servizi analizzati

Host `192.168.50.10`: applicazioni web sulle porte **8003, 8005, 8006, 8007, 8009, 8010, 8011**; servizi SSH sulle porte **2222, 2223, 2224** (container distinti dietro la stessa porta pubblicata: rispettivamente hostname `180542deccc3`, `6581dc1a0342`, `7fe5604c8816`); traffico di rete catturato (file `.pcap`: login HTTP su rete interna `10.10.0.0/24` — host `intranet.prodigi.local` —, DNS tunneling verso `exfil.prodigi-lab.local`); un reperto forense offline (immagine, Reperto #3).

### Allegato B — Dettaglio tecnico per vulnerabilità (tecnica, evidenza e screenshot)

#### R1 — SQL Injection
- **Tecnica:** payload `a' OR 1 --` nel form di login.
- **Evidenza:** `CYBSEX{sqli_7a2a58ecf935}`
- *(nessuno screenshot disponibile nel log originale per questo finding)*

#### R2 — Command Injection
- **Tecnica:** `ls ..` per enumerare il filesystem, poi `cat ../flag.txt`.
- **Evidenza:** `CYBSEX{cmdi_fdfcbf4668ed}`
- *(nessuno screenshot disponibile)*

#### R3 — IDOR
- **Tecnica:** modifica del parametro `id` nell'URL (da `id=proprio` a `id=1`, profilo admin).
- **Evidenza:** `CYBSEX{idor_6684140b8afa}`
- *(nessuno screenshot disponibile)*

#### R4 — Credenziale in immagine (forensics)
- **Tecnica:** apertura del file immagine (Reperto #3) con Notepad per leggere metadati/testo in chiaro.
- **Evidenza:** nessuna flag assegnata nel log a questo reperto (voce da 100 punti nello scoreboard, distinta dal servizio `:8003` da 150 punti — vedi R5).

#### R5 — Local File Inclusion (path traversal)
- **Tecnica:** parametro `page` del servizio su porta 8003 non sanificato, consente la risalita di directory (`../../etc/passwd`, poi `../../flag.txt`).
- **Evidenza:** `CYBSEX{lfi_223828e31fa2}`

![LFI - lettura /etc/passwd e flag.txt via path traversal](images/lfi.png)

#### R6 — JWT con secret debole
- **Servizio:** porta 8005 (endpoint `/area-riservata`, accesso autenticato tramite cookie/header `Authorization: Bearer <JWT>`).
- **Tecnica:** bruteforce offline della chiave HMAC (6 byte, sotto il minimo raccomandato di 32) con `crack_jwt.py`, secret trovato: `secret`; token admin rigenerato con `forge_jwt.py` e utilizzato per autenticarsi come `role: admin` sull'endpoint riservato.
- **Evidenza:** `CYBSEX{jwt_e0fa1ba71eb7}`

![JWT - crack della chiave HMAC e forging del token](images/jwt.png)

#### R7 — Backup/.env esposto
- **Tecnica:** `curl -i http://192.168.50.10:8007/backup/` espone directory listing con file `.env` scaricabile, contenente la chiave dell'applicazione.
- **Evidenza:** `CYBSEX{backup_91e1048a9785}`

![Directory listing /backup con file .env esposto](images/backup.png)

#### R8 — Cifratura XOR debole
- **Tecnica:** analisi dei byte `0x00` nel cifrato (XOR con se stesso = 0) per dedurre che la chiave coincide con il prefisso noto `CYBSEX`, poi decifrato l'intero messaggio.
- **Evidenza:** `CYBSEX{xor_bf5d08543d5c}`
- *(nessuno screenshot dedicato — solo script Python nel log)*

#### R9 — Credenziali in chiaro via pcap
- **Tecnica:** analisi con Wireshark di una richiesta HTTP `POST /login` non cifrata, estratti i campi `username`/`password` dal form.
- **Dettaglio di rete:** la cattura mostra traffico interno tra `10.10.0.50` e `10.10.0.10`, con header `Host: intranet.prodigi.local` — segmento di rete distinto dall'host principale `192.168.50.10` usato per le altre challenge (verosimilmente una sotto-rete/VLAN simulata ad hoc per questo scenario).
- **Evidenza:** `CYBSEX{pcap_246e2e286987}`

![Wireshark - cattura form di login in chiaro](images/pcap.png)

#### R10 — Credenziali SSH deboli (host `6581dc1a0342`)
- **Tecnica:** accesso SSH con credenziali di default `dev:dev` sulla porta 2223, enumerazione del filesystem e lettura di `flags/suid.txt`.
- **Nota:** il nome del file/flag (`suid.txt`) richiama la categoria "SUID" della challenge, ma l'evidenza raccolta documenta solo l'accesso con credenziali deboli — nel log non è presente alcuna enumerazione di binari SUID (`find / -perm -4000`) né uno sfruttamento effettivo di un binario SUID per l'escalation. Il finding è quindi classificato come **credenziali deboli**, non come vulnerabilità SUID; un'eventuale debolezza SUID su questo host resta da verificare con un'analisi dedicata (vedi Allegato D).
- **Evidenza:** `CYBSEX{suid_f17b71718be7}`

![SSH su porta 2223 (utente dev) - lettura flags/suid.txt](images/suid.png)

#### R11 — XXE (XML External Entity)
- **Tecnica:** upload di un profilo XML con `DOCTYPE` e `ENTITY` esterna (`file:///etc/passwd`, poi `file:///flag.txt`) sul servizio porta 8009, per lettura file arbitraria lato server.
- **Evidenza:** `CYBSEX{xxe_038856f97352}`

![XXE - lettura /etc/passwd tramite entità esterna](images/xxe1.png)

![XXE - lettura di flag.txt tramite entità esterna](images/xxe2.png)

#### R12 — Unrestricted File Upload → RCE
- **Tecnica:** intercettazione dell'upload con Burp Suite, modifica del `filename` in `shell.php` nel body multipart; nessun controllo server-side sull'estensione/contenuto reale → webshell PHP eseguita su porta 8006 (`?c=cat /flag.txt`).
- **Evidenza:** `CYBSEX{upload_8c7b3debfb80}`
- *(il log mostra solo blocchi di codice/richieste HTTP testuali, non screenshot dell'interfaccia Burp)*

#### R13 — Password debole (account student)
- **Tecnica:** accesso SSH porta 2222 con credenziali `student:student` (password identica allo username).
- **Evidenza:** `CYBSEX{box_user_3e7e65d9f55d}`

![SSH su porta 2222 (utente student) - user.txt](images/box_user.png)

#### R14 — DNS Exfiltration
- **Tecnica:** analisi di un file `.pcap` con `tshark`, filtro `dns.flags.response == 0`; identificati sottodomini con prefisso progressivo e payload esadecimale verso `exfil.prodigi-lab.local`; ricomposizione dei frammenti e decodifica hex→ASCII.
- **Evidenza:** `CYBSEX{dns_3d8eb2e9fd6b}`
- *(nessuno screenshot — analisi da riga di comando riportata come testo)*

#### R15 — Accesso SSH come utente `ops` (host `7fe5604c8816`)
- **Tecnica:** accesso SSH porta 2224 con utente `ops`, lettura di `flags/cap.txt`.
- **Nota:** il nome del file/flag (`cap.txt`) richiama la categoria "Capabilities" Linux (`getcap`), ma lo screenshot disponibile documenta solo la sessione SSH riuscita e la lettura della flag, non il metodo con cui la credenziale `ops` è stata ottenuta né un'eventuale enumerazione di Linux capabilities.
- **Evidenza:** `CYBSEX{cap_73a8227d14ff}`

![SSH su porta 2224 (utente ops) - flags/cap.txt](images/cap.png)

#### R16 — Insecure Deserialization (pickle)
- **Tecnica:** l'applicazione (porta 8011) deserializza con `pickle.loads()` il cookie `prefs` (base64); payload malevolo con classe `__reduce__` che richiama `subprocess.check_output(['cat','/flag.txt'])`; cookie forgiato inviato via `curl --cookie`.
- **Evidenza:** `CYBSEX{deserial_230e43c5d2e2}` — confermata dallo screenshot, che mostra la risposta del server con la flag restituita nel tag `<pre>`.

![Exploit pickle - risposta del server con la flag nel cookie forgiato](images/deserial.png)

#### R17 — RSA debole (fattorizzazione di Fermat)
- **Tecnica:** modulo RSA a 512 bit con fattori primi `p`,`q` troppo vicini (differenza di soli 256); fattorizzati con l'algoritmo di Fermat, ricavata `d` e decifrato il messaggio.
- **Evidenza:** `CYBSEX{rsa_b3cb2e11f7cc}`
- *(nessuno screenshot — solo script Python nel log)*

#### R18 — Privilege Escalation (sudo find / GTFOBins)
- **Tecnica:** sullo stesso host di R13 (utente `student`, porta 2222), `sudo -l` rivela `NOPASSWD: /usr/bin/find`; escalation con `sudo find . -exec /bin/sh -p \; -quit` per ottenere una shell root.
- **Evidenza:** `CYBSEX{box_root_b3c3b790b17f}`

![Privilege escalation - sudo find -exec per shell root](images/privesc.png)

#### R19 — SSTI (Server-Side Template Injection)
- **Tecnica:** parametro `name` del servizio porta 8010 iniettato direttamente in un template Jinja2; confermato con `{{7*7}}` → `49`; escalation a RCE tramite catena `self.__init__.__globals__.__builtins__.__import__('os').popen(...)`.
- **Evidenza:** `CYBSEX{ssti_074eab8189f5}`
- *(nessuno screenshot — richieste `curl` riportate come testo nel log)*

### Allegato C — Screenshot e catture di sessione

Tutte le catture disponibili nel log originale (terminale, Wireshark, browser) sono riportate in Allegato B, ritagliate e posizionate accanto al relativo finding. Non sono disponibili screenshot per i finding R1, R2, R3, R8, R12, R14, R17, R19 (nel log originale questi passaggi sono documentati solo in forma testuale/codice). 

### Allegato D — Checklist di verifica post-remediation

- [ ] Hardening SSH/sudoers (porte 2222, 2223, 2224): rimozione NOPASSWD su `find`, password policy, MFA
- [ ] Rimozione file `.env`/backup dalla webroot (porta 8007)
- [ ] Rotazione e rafforzamento del secret JWT
- [ ] Validazione/sanificazione del parametro `page` (LFI, porta 8003)
- [ ] Patch del parser XML (disabilitare DTD esterne, porta 8009)
- [ ] Disabilitazione esecuzione script nella cartella `uploads/` (porta 8006)
- [ ] Sostituzione di `pickle` con JSON e firma dei cookie (porta 8011)
- [ ] Aggiornamento a chiavi RSA ≥2048 bit generate correttamente
- [ ] Sandboxing del motore Jinja2 (porta 8010)
- [ ] Monitoraggio DNS per rilevare tunneling/exfiltration

## 6. Conclusioni

L'ambiente analizzato presenta un numero elevato di vulnerabilità critiche, in larga parte riconducibili a due cause ricorrenti: **(1) assenza di validazione/sanificazione dell'input** lato server (injection in tutte le sue forme: SQLi, Command Injection, LFI, XXE, SSTI, deserializzazione insicura) e **(2) gestione debole di credenziali e segreti** (password di default, chiavi crittografiche sottodimensionate, segreti esposti in chiaro). Nessuna delle vulnerabilità identificate richiede strumenti sofisticati per essere sfruttata: tutte sono state riprodotte con proof-of-concept elementari (curl, script Python, client SSH standard), a conferma che si tratta di debolezze di base e non di tecniche avanzate — un segnale positivo in ottica di remediation, perché le correzioni richieste sono altrettanto standard (validazione input, policy su credenziali e chiavi, hardening di configurazione).

Si raccomanda di ripetere l'assessment dopo l'implementazione delle mitigazioni indicate al paragrafo 4 e di adottare un ciclo di verifica periodico, in linea con un programma di sicurezza applicativa continuativo piuttosto che un controllo puntuale una tantum.

---