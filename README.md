# CYB.S.EX 1.0 — Battle Raspberry Pi — Report Individuale

![Challenge](https://img.shields.io/badge/challenge%20risolte-19%2F20-brightgreen)
![Finding](https://img.shields.io/badge/finding-19-blue)
![Rischio alto](https://img.shields.io/badge/rischio%20alto-14%2F19-red)
![Metodologia](https://img.shields.io/badge/metodologia-OWASP%20Risk%20Rating-orange)
![Formato](https://img.shields.io/badge/report-Markdown-lightgrey)

> **In breve:** penetration test autorizzato in formato CTF contro l'host `battle` (`192.168.50.10`), svolto in un'unica finestra di 5 ore. Delle 20 challenge disponibili ne sono state **risolte 19** (1 non risolta: SSRF). Ogni vulnerabilità è stata sfruttata attivamente e documentata con evidenza (flag `CYBSEX{...}`), per un totale di **19 finding** classificati con metodologia **OWASP Risk Rating**, di cui **14 ad alto rischio**. Questo README è il report completo; il dettaglio tecnico per finding è nel [Risk Assessment Report](risk-assessment/Cybersecurity_Risk_Assessment_Report.md).

- **Autore:** Xhorxhi Mene
- **Corso:** IFTS "Cyber Security Expert 1.0" — Formatica, Pisa
- **Esercitazione:** CYB.S.EX 1.0 — Battle (CTFd), 16/12/2026, 08:30–13:30
- **Target autorizzato:** host unico `battle` (`192.168.50.10`) + sottorete di laboratorio locale pre-esercitazione (`192.168.1.0/24` / `192.168.56.0/24`)


> ## 📄 [➜ Apri il Risk Assessment Report completo](risk-assessment/Cybersecurity_Risk_Assessment_Report.md)
> 19 finding classificati con OWASP Risk Rating, mappatura OWASP Top 10, evidenze con screenshot e checklist di remediation.

---

## Come usare questo report

Questo repository è la consegna dell'esercitazione ed è pensato per essere consultato da un collega tecnico. Ordine di lettura consigliato:

1. **Questo README** — è il report completo (contesto, preparazione, rete, cronologia delle sfide con orari, note metodologiche). Partire da qui.
2. **[Risk Assessment Report](risk-assessment/Cybersecurity_Risk_Assessment_Report.md)** — per ogni finding `R1`–`R19`: tecnica, comando usato, evidenza, screenshot, classificazione del rischio (P×I), mappatura OWASP e remediation. Gli ID `R1`–`R19` sono gli stessi usati nella tabella della sezione 4 di questo README, così da passare rapidamente dall'elenco cronologico al dettaglio tecnico.
3. **Cartella [`script/`](script/)** — materiale di preparazione riutilizzabile (ambiente Docker di pratica, checklist comandi, script di triage).

**Struttura del repository:**

```
.
├── README.md              # questo report
├── LICENSE                # nota d'uso interno/didattico
├── risk-assessment/
│   ├── Cybersecurity_Risk_Assessment_Report.md
│   └── images/            # screenshot a corredo dei finding
└── script/
    ├── compose.yaml       # ambiente di pratica Docker (WordPress + MariaDB + SSH)
    ├── SETUP.md           # istruzioni dell'ambiente di pratica
    ├── battle_checklist.md# scaletta comandi preparata prima della battle
    └── analyze_wpscan.sh  # triage automatico di report wpscan JSON
```

> **Ambito e autorizzazione:** tutte le attività sono state svolte in un contesto didattico autorizzato dal docente, contro il solo target `battle` (`192.168.50.10`) e la sottorete di laboratorio indicata. Le flag `CYBSEX{...}` sono le evidenze di avvenuto sfruttamento previste dalla piattaforma CTFd. Il materiale è a uso interno/didattico del corso — vedi [`LICENSE`](LICENSE).

---

## Indice

- [Come usare questo report](#come-usare-questo-report)

1. [Contesto](#1-contesto)
2. [Attività preparatorie](#2-attività-preparatorie)
3. [Connessioni e configurazioni di rete](#3-connessioni-e-configurazioni-di-rete)
   - [3.0 Topologia e superficie d'attacco](#30-topologia-e-superficie-dattacco)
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
Realizzato un ambiente Docker Compose locale (`script/compose.yaml` e `script/SETUP.md`) con:
- container WordPress (versione volutamente datata, `6.2.2-php8.1-apache`) + MariaDB
- container SSH deliberatamente debole (`linuxserver/openssh-server`)
- 5 plugin WordPress con CVE note installati manualmente per esercitarsi con `wpscan` (es. Contact Form 7 CVE-2020-35489, Duplicator CVE-2020-11738, WP GDPR Compliance CVE-2018-19207)

Esercitazioni svolte sul lab: scansione con `wpscan --enumerate vp,vt,u`, bruteforce SSH mirato con `hydra` (osservato anche il rate-limiting difensivo del servizio SSH), lettura ed interpretazione di un report `wpscan` in formato JSON.

### 2.3 Script di supporto preparati in anticipo
- **`analyze_wpscan.sh`**: script Bash+`jq` per trasformare un report `wpscan` JSON in una tabella di rischio raggruppata e classificata (P×I), per velocizzare la stesura del report durante la battle (vedi Allegato 6.1)
- **`battle_checklist.md`**: scaletta operativa con la sequenza di comandi da seguire il giorno della battle (ricognizione → enumerazione → vulnerability assessment → exploitation → stesura report) (vedi Allegato 6.1)

## 3. Connessioni e configurazioni di rete

### 3.0 Topologia e superficie d'attacco

```mermaid
flowchart LR
    subgraph HOST["Host attaccante — Windows 11"]
        KALI["Kali Linux<br/>(container Docker)"]
        BURP["Burp Suite<br/>proxy 127.0.0.1:8080"]
        KALI --- BURP
    end

    subgraph LAB["Rete di laboratorio"]
        CTF["Piattaforma CTFd<br/>192.168.50.5"]
    end

    subgraph TARGET["Target autorizzato — battle · 192.168.50.10"]
        direction TB
        WEB["Servizi web<br/>8003 LFI · 8005 JWT · 8006 Upload<br/>8007 Backup · 8008 SSRF (n/r)<br/>8009 XXE · 8010 SSTI · 8011 Deserial"]
        SSH["Servizi SSH<br/>2222 student→root · 2223 dev · 2224 ops"]
    end

    OFF["File offline<br/>cipher.b64 (XOR) · .pcap (creds/DNS) · RSA"]

    KALI -->|HTTP / exploit| WEB
    KALI -->|SSH| SSH
    KALI -->|invio flag| CTF
    OFF -.->|analisi locale| KALI
```

> **Nota:** la challenge **SSRF** (porta 8008) è l'unica non risolta nella finestra della battle. I file *offline* (`cipher.b64`, `.pcap`, parametri RSA) sono stati scaricati dalla piattaforma e analizzati localmente nel container Kali.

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

Delle 20 challenge totali disponibili (10 nominate + 10 "???"), sono state affrontate 20 sfide nella finestra di tempo disponibile, con **19 risolte** e **1 non risolta** (SSRF, vedi tabella e nota sotto). La numerazione `R1`–`R19` corrisponde agli ID dei finding nel [Risk Assessment Report](risk-assessment/Cybersecurity_Risk_Assessment_Report.md), a cui si rimanda per il dettaglio tecnico completo (tecnica, comandi, evidenza, screenshot e classificazione del rischio).

Riepilogo cronologico delle sfide affrontate (ordine di risoluzione durante la sessione):

| Ora | ID | Challenge | Porta/Servizio | Categoria | Flag |
|------|----|-----------|-----------------|-----------|------|
| 09:17 | R1 | SQL Injection (bypass login) | web | ??? → SQLi | `CYBSEX{sqli_7a2a58ecf935}` |
| 09:23 | R2 | Command Injection | web | ??? → OS Command Injection | `CYBSEX{cmdi_fdfcbf4668ed}` |
| 09:25 | R3 | IDOR | web | ??? → Broken Access Control | `CYBSEX{idor_6684140b8afa}` |
| 09:42 | R4 | Credenziale nascosta in immagine (Reperto #3) | offline | Forensics / Stego | *(password recuperata; flag non annotata durante la sessione)* |
| 09:51 | R5 | LFI / Path Traversal | 8003 | ??? → Local File Inclusion | `CYBSEX{lfi_223828e31fa2}` |
| 10:34 | R6 | JWT | 8005 | ??? → Autenticazione debole | `CYBSEX{jwt_e0fa1ba71eb7}` |
| 11:00 | R7 | Backup / `.env` esposto | 8007 | ??? → Information Disclosure | `CYBSEX{backup_91e1048a9785}` |
| 11:36 | R8 | Crypto — XOR debole | offline (`cipher.b64`) | ??? → Debolezza crittografica | `CYBSEX{xor_bf5d08543d5c}` |
| 11:42 | R9 | Credenziali in chiaro da `.pcap` | offline (`.pcap`) | Network Forensics | `CYBSEX{pcap_246e2e286987}` |
| 11:44 | R10 | SSH credenziali deboli (`dev:dev`) | 2223 (SSH) | ??? → Credenziali deboli | `CYBSEX{suid_f17b71718be7}` |
| 11:50 | R11 | XXE | 8009 (`/parse`) | ??? → XML External Entity | `CYBSEX{xxe_038856f97352}` |
| 12:41 | R12 | Unrestricted File Upload → RCE | 8006 | ??? → RCE via upload | `CYBSEX{upload_8c7b3debfb80}` |
| 12:44 | R13 | Credenziale debole = username (`student`) | 2222 (SSH) | Nominata → accesso iniziale | `CYBSEX{box_user_3e7e65d9f55d}` |
| 12:55 | R14 | DNS Exfiltration | offline (`.pcap` DNS) | Nominata | `CYBSEX{dns_3d8eb2e9fd6b}` |
| 12:59 | R15 | SSH accesso utente `ops` (capabilities) | 2224 (SSH) | ??? → Credenziali / capabilities | `CYBSEX{cap_73a8227d14ff}` |
| 13:13 | R16 | Insecure Deserialization (`pickle`) → RCE | 8011 | ??? → Pickle RCE | `CYBSEX{deserial_230e43c5d2e2}` |
| 13:15 | R17 | RSA debole (fattorizzazione di Fermat) | offline | Nominata → Crypto | `CYBSEX{rsa_b3cb2e11f7cc}` |
| 13:30 | R18 | Privilege Escalation (`sudo find`, GTFOBins) | 2222 (SSH, stesso host di R13) | Nominata → PrivEsc | `CYBSEX{box_root_b3c3b790b17f}` |
| 13:30 | R19 | SSTI (Jinja2) → RCE | 8010 | Nominata | `CYBSEX{ssti_074eab8189f5}` |
| — | — | SSRF | 8008 | Nominata | **non risolta** — vedi nota sotto |

**Note cronologiche/metodologiche rilevanti:**
- Il primo file `.pcap` analizzato è stato inizialmente ipotizzato come DNS exfiltration (per analogia con la challenge nominata "DNS Exfiltration"), ma l'analisi con filtro Wireshark ha mostrato solo 4 pacchetti HTTP in chiaro (handshake TCP + `POST /login`): si trattava quindi di una challenge distinta di intercettazione credenziali via pcap, non della vera DNS exfiltration — individuata separatamente in un secondo file `.pcap` con `tshark`.
- La challenge **JWT** ha richiesto un primo tentativo di attacco `alg: none` (respinto dal server, a conferma di una whitelist degli algoritmi lato server) seguito da un bruteforce offline riuscito della chiave HMAC con wordlist mirata.
- La challenge **SSRF** (porta 8008, "URL preview / link checker") è stata individuata correttamente come SSRF — l'endpoint `/fetch?url=` scarica lato server qualsiasi URL fornito, descrizione della challenge stessa ("c'è qualcosa che gira solo in locale") a conferma. È stato impostato un brute-force delle porte interne (`http://localhost:<porta>/`) tramite l'endpoint vulnerabile stesso, poiché il servizio nascosto non è visibile da una scansione `nmap` esterna. **La challenge non è stata risolta entro la finestra della battle**: le porte comuni testate (80, 81, 8000–9090, 3000, 5000–5001, 7000–7001) non hanno rivelato il servizio interno target; sarebbe stato necessario un brute-force più ampio (es. sull'intero range 1–65535) o un approccio più mirato, non completato per vincoli di tempo.
- Per la challenge **Unrestricted File Upload**, è stato necessario intercettare la richiesta con Burp Suite per modificare manualmente il campo `filename` nel body multipart (il form rinominava automaticamente i file lato client), bypassando così l'assenza di controllo reale sull'estensione lato server.
- La challenge **RSA** (R17) presentava una chiave a 512 bit con fattori primi troppo vicini: risolta con la **fattorizzazione di Fermat** (una sola iterazione), ricavando `p`, `q`, `d` e decifrando il testo.
- Le prime tre sfide (**SQLi**, **Command Injection**, **IDOR**) sono state risolte rapidamente nei primi 10 minuti come web-win iniziali (SQLi con ` OR 1`, command injection scoprendo `flag.txt` con `ls ..`/`cat ../flag.txt`, IDOR manipolando il parametro `id` nell'URL dopo login con `mario:mario`).
- La challenge **R4 — Reperto #3** consisteva nel recuperare una password nascosta in un file immagine aprendolo come testo (es. con un editor): la password è stata estratta e la challenge risolta, ma la relativa flag `CYBSEX{...}` non è stata annotata durante la sessione.
- Per la challenge **Privilege Escalation**, l'enumerazione `sudo -l` sull'utente a basso privilegio `student` ha rivelato `NOPASSWD: /usr/bin/find`, sfruttato tramite la tecnica nota di GTFOBins (`sudo find . -exec /bin/sh -p \; -quit`) per ottenere una shell root.

## 5. Altre attività degne di nota

- **Interferenza con Windows Defender:** durante la preparazione dei payload PHP (webshell) per la challenge di upload, Windows Defender ha rilevato e bloccato più volte il file (`Trojan:PHP/Chopper!dha`), richiedendo di operare il file solo all'interno del container Kali e di trasferirlo sul target remoto senza farlo transitare/eseguire sul proprio host Windows.
- **Redteam vs convenienza:** per alcune sfide di crittografia (es. XOR debole) è stato tentato anche l'uso di tool automatici (`xortool`) che però, su ciphertext troppo corti, non hanno fornito un risultato affidabile — risolto con analisi manuale mirata (proprietà `X ⊕ X = 0` sui byte nulli del plaintext noto).

## 6. Allegati

### 6.1 Script e configurazioni di preparazione
Cartella [`script/`](script/):
- `compose.yaml` + `SETUP.md` — ambiente di pratica Docker (WordPress + MariaDB + SSH vulnerabile)
- `battle_checklist.md` — scaletta comandi preparata prima della battle
- `analyze_wpscan.sh` — script di analisi/triage automatico di report `wpscan` JSON

### 6.2 Risk Assessment Report dettagliato
[`risk-assessment/Cybersecurity_Risk_Assessment_Report.md`](risk-assessment/Cybersecurity_Risk_Assessment_Report.md): report completo con metodologia OWASP Risk Rating, tabella dei 19 finding con classificazione P×I, mappatura OWASP Top 10, dettaglio tecnico per vulnerabilità (tecnica, comando, evidenza, screenshot) e checklist di remediation, con screenshot nella cartella [`risk-assessment/images/`](risk-assessment/images/).

### 6.3 Screenshot e catture
Tutti gli screenshot delle sessioni (terminale, Wireshark, browser) sono raccolti nelle cartelle `images/` all'interno di [`risk-assessment/`](risk-assessment/) e referenziati puntualmente nel relativo documento.
