# CYB.S.EX 1.0 — Battle Raspberry Pi — Report Individuale

**Autore:** Xhorxhi Mene
**Corso:** IFTS "Cyber Security Expert 1.0" — Formatica, Pisa
**Esercitazione:** CYB.S.EX 1.0 — Battle (CTFd), 16/12/2026, 08:30–13:30
**Target autorizzato:** host unico `battle` (`192.168.50.10`) + sottorete di laboratorio locale pre-esercitazione (`192.168.1.0/24` / `192.168.56.0/24`)

---

## Indice

1. [Contesto](#1-contesto)
2. [Attività preparatorie](#2-attività-preparatorie)
3. [Connessioni e configurazioni di rete](#3-connessioni-e-configurazioni-di-rete)
4. [Attività e dettagli sulle sfide a battle](#4-attività-e-dettagli-sulle-sfide-a-battle)
5. [Altre attività degne di nota](#5-altre-attività-degne-di-nota)
6. [Allegati](#6-allegati)

---

## 1. Contesto

L'esercitazione **CYB.S.EX 1.0 — Battle** è una sessione di penetration testing live, autorizzata dal docente, svolta in formato CTF su piattaforma **CTFd**, contro un singolo host target (`battle`, IP `192.168.50.10`) esposto sulla rete di laboratorio del corso IFTS.

**Regole dell'esercitazione:**
- Attaccabili esclusivamente le porte/servizi del target `battle` indicato
- Vietato qualsiasi attacco di Denial of Service, bruteforce aggressivo o flood
- Vietato interferire con altri studenti, con la piattaforma CTFd, con gli Access Point o con l'infrastruttura di rete condivisa
- Consegna individuale di un report Markdown tramite repository Git (con il docente invitato come collaboratore) e tramite modulo Google

**Struttura della sfida:** 10 challenge nominate (con porta nota) e 10 challenge "???" (categoria da individuare autonomamente durante l'attacco), per un totale di flag in formato `CYBSEX{...}`.

**Strumenti indicati dal docente:** browser + developer tools, `curl`, `nmap`, `ssh`, Burp Suite/OWASP ZAP, Wireshark, CyberChef, Python.

## 2. Attività preparatorie

Prima della battle sono state svolte le seguenti attività di preparazione, nei giorni precedenti:

### 2.1 Ripasso strumenti di enumerazione
Studio e primo utilizzo guidato di `nmap` (scansione porte/servizi, `-sV`, `-sC`, `-p-`) e `wpscan` (enumerazione plugin/temi/utenti WordPress vulnerabili), su un target di prova in rete locale (`192.168.1.11x`).

### 2.2 Laboratorio di pratica WordPress + SSH vulnerabile
Realizzato un ambiente Docker Compose locale (vedi `allegati/script-preparazione/compose.yaml` e `SETUP.md`) con:
- container WordPress (versione volutamente datata, `6.2.2-php8.1-apache`) + MariaDB
- container SSH deliberatamente debole (`linuxserver/openssh-server`)
- 5 plugin WordPress con CVE note installati manualmente per esercitarsi con `wpscan` (es. Contact Form 7 CVE-2020-35489, Duplicator CVE-2020-11738, WP GDPR Compliance CVE-2018-19207)

Esercitazioni svolte sul lab: scansione con `wpscan --enumerate vp,vt,u`, bruteforce SSH mirato con `hydra` (osservato anche il rate-limiting difensivo del servizio SSH), lettura ed interpretazione di un report `wpscan` in formato JSON.

### 2.3 Script di supporto preparati in anticipo
- **`analyze_wpscan.sh`**: script Bash+`jq` per trasformare un report `wpscan` JSON in una tabella di rischio raggruppata e classificata (P×I), per velocizzare la stesura del report durante la battle (vedi Allegato 6.1)
- **`battle_checklist.md`**: scaletta operativa con la sequenza di comandi da seguire il giorno della battle (ricognizione → enumerazione → vulnerability assessment → exploitation → stesura report) (vedi Allegato 6.1)

## 3. Connessioni e configurazioni di rete

### 3.1 Tentativo iniziale: Kali Linux su VirtualBox
Prima scelta: macchina virtuale Kali Linux su VirtualBox con **Bridged Adapter** sulla scheda Wi-Fi dell'host. Problemi riscontrati:
- Mancata acquisizione IP (`nmcli` bloccato su "acquisizione configurazione IP"), verosimilmente per filtro MAC/bridging limitato tipico delle schede Wi-Fi quando si fa bridging
- `dhclient` non più presente nelle release moderne di Kali
- Kernel panic ricorrente della VM (freeze completo, LED tastiera lampeggiante), mitigato disabilitando l'accelerazione 3D (VMSVGA)
- Fallimento dell'installazione delle Guest Additions (non bloccante)

**Decisione:** passaggio da Bridged a NAT non risolutivo in tempi rapidi → abbandonata la VM in favore di un approccio containerizzato.

### 3.2 Soluzione adottata: Kali in container Docker su Windows
Container `kalilinux/kali-rolling` eseguito direttamente su Windows 11 tramite Docker Desktop (backend WSL2), con installazione di `nmap`, `wpscan`, `exploitdb`, `curl`, `jq`, `tshark`/`xortool` (on-demand durante la battle) via `apt`.

Questa soluzione si è dimostrata stabile e con connettività affidabile verso la rete `192.168.50.0/24` del target, risolvendo i problemi di rete della VM.

### 3.3 Trasferimento file tra host Windows e container
Scambio file bidirezionale tramite `docker cp` (es. payload di webshell preparati nel container e trasferiti su Windows per l'upload via browser, e viceversa per screenshot/log). Unica criticità: quoting dei path con spazi su PowerShell (risolta racchiudendo il path di destinazione tra virgolette doppie).

### 3.4 Proxy di intercettazione
Per le sfide che richiedevano la manipolazione di richieste HTTP (upload file), è stato installato **Burp Suite Community Edition** direttamente su Windows, configurato come proxy (`127.0.0.1:8080`) con il browser puntato ad esso, per intercettare e modificare a mano richieste multipart/form-data prima dell'invio.

## 4. Attività e dettagli sulle sfide a battle

Tutte le sfide seguenti sono state affrontate durante la finestra 08:30–13:30 del 16/12/2026 contro l'host `192.168.50.10` (porte indicate per ciascuna) e relativi container SSH dedicati. Per il dettaglio tecnico completo di ciascuna sfida (tecnica, comandi, evidenza, screenshot) si rimanda al documento **Allegato 6.2 — Risk Assessment Report**, che analizza in profondità tutti e 19 i finding individuati con relativa classificazione del rischio (P×I) e raccomandazioni di mitigazione.

Delle 20 challenge totali disponibili (10 nominate + 10 "???"), sono state affrontate 13 sfide nella finestra di tempo disponibile, con **12 risolte** e **1 non risolta** (SSRF, vedi tabella e nota sotto).

Riepilogo cronologico delle sfide affrontate (ordine di risoluzione durante la sessione):

| # | Challenge | Porta/Servizio | Categoria | Flag |
|---|-----------|-----------------|-----------|------|
| 1 | LFI / Path Traversal | 8003 | ??? → Local File Inclusion | `CYBSEX{lfi_223828e31fa2}` |
| 2 | Crypto — XOR debole | offline (`cipher.b64`) | ??? → Debolezza crittografica | `CYBSEX{xor_bf5d08543d5c}` |
| 3 | JWT | 8005 | ??? → Autenticazione debole | `CYBSEX{jwt_e0fa1ba71eb7}` |
| 4 | Network Forensics (pcap) | offline (`.pcap`) | DNS Exfiltration *(nominata, inizialmente scambiata per questo — vedi nota sotto)* | `CYBSEX{pcap_246e2e286987}` |
| 5 | Robots.txt / Backup esposto | 8007 | ??? → Information Disclosure | `CYBSEX{backup_91e1048a9785}` |
| 6 | XXE | 8009 (endpoint `/parse`) | ??? → XML External Entity | `CYBSEX{xxe_038856f97352}` |
| 7 | Unrestricted File Upload | 8006 | ??? → RCE via upload | `CYBSEX{upload_8c7b3debfb80}` |
| 8 | DNS Exfiltration | offline (`.pcap` DNS) | Nominata | `CYBSEX{dns_3d8eb2e9fd6b}` |
| 9 | SSRF | 8008 | Nominata | **non risolta** — vedi nota sotto |
| 10 | Insecure Deserialization | 8011 | ??? → Pickle RCE | `CYBSEX{deserial_230e43c5d2e2}` |
| 11 | Privilege Escalation | 2222 (SSH, utente `student`) | Nominata | `CYBSEX{box_user_3e7e65d9f55d}` + `CYBSEX{box_root_b3c3b790b17f}` |
| 12 | SSTI | 8010 | Nominata | `CYBSEX{ssti_074eab8189f5}` |
| 13 | SSH deboli (host ausiliari) | 2223, 2224 | ??? → Credenziali deboli | `CYBSEX{suid_f17b71718be7}`, `CYBSEX{cap_73a8227d14ff}` |

**Note cronologiche/metodologiche rilevanti:**
- Il primo file `.pcap` analizzato è stato inizialmente ipotizzato come DNS exfiltration (per analogia con la challenge nominata "DNS Exfiltration"), ma l'analisi con filtro Wireshark ha mostrato solo 4 pacchetti HTTP in chiaro (handshake TCP + `POST /login`): si trattava quindi di una challenge distinta di intercettazione credenziali via pcap, non della vera DNS exfiltration — individuata separatamente in un secondo file `.pcap` con `tshark`.
- La challenge **JWT** ha richiesto un primo tentativo di attacco `alg: none` (respinto dal server, a conferma di una whitelist degli algoritmi lato server) seguito da un bruteforce offline riuscito della chiave HMAC con wordlist mirata.
- La challenge **SSRF** (porta 8008, "URL preview / link checker") è stata individuata correttamente come SSRF — l'endpoint `/fetch?url=` scarica lato server qualsiasi URL fornito, descrizione della challenge stessa ("c'è qualcosa che gira solo in locale") a conferma. È stato impostato un brute-force delle porte interne (`http://localhost:<porta>/`) tramite l'endpoint vulnerabile stesso, poiché il servizio nascosto non è visibile da una scansione `nmap` esterna. **La challenge non è stata risolta entro la finestra della battle**: le porte comuni testate (80, 81, 8000–9090, 3000, 5000–5001, 7000–7001) non hanno rivelato il servizio interno target; sarebbe stato necessario un brute-force più ampio (es. sull'intero range 1–65535) o un approccio più mirato, non completato per vincoli di tempo.
- Per la challenge **Unrestricted File Upload**, è stato necessario intercettare la richiesta con Burp Suite per modificare manualmente il campo `filename` nel body multipart (il form rinominava automaticamente i file lato client), bypassando così l'assenza di controllo reale sull'estensione lato server.
- Per la challenge **Privilege Escalation**, l'enumerazione `sudo -l` sull'utente a basso privilegio `student` ha rivelato `NOPASSWD: /usr/bin/find`, sfruttato tramite la tecnica nota di GTFOBins (`sudo find . -exec /bin/sh -p \; -quit`) per ottenere una shell root.

## 5. Altre attività degne di nota

- **Osservazione positiva lato difesa:** durante i tentativi di bruteforce SSH nel lab di pratica preparatorio, il servizio SSH ha attivato un rate-limiting automatico sulle connessioni fallite ripetute, bloccando `hydra` dopo poche decine di tentativi — comportamento difensivo corretto, degno di nota anche se osservato fuori dall'ambiente di battle vero e proprio.
- **Interferenza con Windows Defender:** durante la preparazione dei payload PHP (webshell) per la challenge di upload, Windows Defender ha rilevato e bloccato più volte il file (`Trojan:PHP/Chopper!dha`), richiedendo di operare il file solo all'interno del container Kali e di trasferirlo sul target remoto senza farlo transitare/eseguire sul proprio host Windows.
- **Redteam vs convenienza:** per alcune sfide di crittografia (es. XOR debole) è stato tentato anche l'uso di tool automatici (`xortool`) che però, su ciphertext troppo corti, non hanno fornito un risultato affidabile — risolto con analisi manuale mirata (proprietà `X ⊕ X = 0` sui byte nulli del plaintext noto).

## 6. Allegati

### 6.1 Script e configurazioni di preparazione
Cartella `allegati/script-preparazione/`:
- `compose.yaml` + `SETUP.md` — ambiente di pratica Docker (WordPress + MariaDB + SSH vulnerabile)
- `battle_checklist.md` — scaletta comandi preparata prima della battle
- `analyze_wpscan.sh` — script di analisi/triage automatico di report `wpscan` JSON

### 6.2 Risk Assessment Report dettagliato
Cartella `allegati/risk-assessment/`: report completo con metodologia OWASP Risk Rating, tabella dei 19 finding con classificazione P×I, mappatura OWASP Top 10, dettaglio tecnico per vulnerabilità (tecnica, comando, evidenza, screenshot) e checklist di remediation — vedi `Cybersecurity_Risk_Assessment_Report.md` e relativa cartella `images/`.

### 6.3 Screenshot e catture
Tutti gli screenshot delle sessioni (terminale, Wireshark, browser) sono raccolti nelle cartelle `images/` all'interno di `allegati/risk-assessment/` e referenziati puntualmente nel relativo documento.
