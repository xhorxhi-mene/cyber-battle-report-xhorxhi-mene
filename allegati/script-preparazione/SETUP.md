# Lab WordPress per esercitazione pentest

## 1. Avvio (sulla tua macchina Linux, con Docker installato)

```bash
mkdir wp-pentest-lab && cd wp-pentest-lab
# copia qui dentro compose.yaml
docker compose up -d
```

Verifica che sia su:
```bash
docker compose ps
```

## 2. Target

- **WordPress**: http://localhost:8080 (o `http://<IP_della_tua_VM>:8080` se lavori da un'altra macchina/VM della rete)
- **SSH volutamente debole**: porta 2222, utente `root`, password `password123`

## 3. Completa il setup di WordPress (una volta sola)

Apri http://localhost:8080, scegli lingua, crea un sito con:
- Titolo: qualsiasi
- Utente admin: es. `admin`
- Password: scegline una debole tipo `admin123` (fallo apposta, per esercitarti sull'enumerazione utenti/credenziali)

Poi, per rendere l'esercitazione più realistica, installa 1-2 plugin vecchi/vulnerabili da Plugin → Aggiungi nuovo (cerca plugin con CVE note, es. versioni vecchie di "Contact Form 7" o simili) — se vuoi puoi anche lasciarlo "pulito" e concentrarti solo su versione WP + credenziali deboli.

## 4. Esercitati con gli stessi comandi di domani

```bash
# Recon
nmap -sV -sC -p- -oN scan.txt localhost -p 8080,2222

# Enumerazione WordPress
wpscan --url http://localhost:8080 --enumerate vp,vt,u

# Se hai l'API token (gratuito su wpscan.com)
wpscan --url http://localhost:8080 --api-token <TUO_TOKEN> --enumerate vp,vt,u

# Bruteforce SSH (il servizio vulnbox, porta 2222) - solo locale, mai farlo su target reali senza permesso
hydra -l root -P /usr/share/wordlists/rockyou.txt -s 2222 ssh://localhost
```

## 5. Stop / pulizia

```bash
docker compose down        # ferma tutto
docker compose down -v     # ferma e cancella anche i dati (per ripartire da zero)
```

## Note

- Il tag `wordpress:6.2.2` è una versione datata apposta: così `wpscan` troverà vulnerabilità reali da riportare nel tuo report, esattamente come ti capiterà domani sul Raspberry Pi.
- Tutto gira solo su localhost: nessun rischio di toccare sistemi di altri.
- Puoi riusare questo stesso ambiente anche per allenarti a scrivere il report (compila la tabella rischi con quello che trovi qui, è lo stesso procedimento di domani).
