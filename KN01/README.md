## Fehler 
### Multipass Hash Mismatch Fehler

Beim Versuch, eine Instanz mit Multipass zu starten, habe ich folgenden Fehler erhalten:

```cmd
launch failed: Hash of C:/ProgramData/Multipass/cache/hcs/vault/images/resolute-20261016/ubuntu-26.04-server-cloudimg-amd64.img does not match (expected 5645d0318ad21f643ebb1ac4567514620e9893380b07b0201fda163baa5b7eb5 but got e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855)
```
Ich habe es zuerst mit `multipass launch --name smoke -c 1 -m 1G -d 5G 26.04` versucht.  
Danach habe ich es einfach mit `multipass launch --name demo` probiert.  
Bei mir kam in beiden Fällen exakt das gleiche Resultat. Es hat keinen Unterschied gemacht, welchen Namen oder welche Parameter ich mitgegeben habe.  
Ich habe jetzt eine Lösung gefunden. Ich habe es zuhause heruntergeladen.

## B) Hypervisor-Experiment

### 1. Vergleich Hypervisor Typen
| Person | Betriebssystem | Multipass-Backend (`local.driver`) | Hypervisor-Typ | Begründung |
| :--- | :--- | :--- | :--- | :--- |
| **Philippe** | Windows 11 Home | `hcs` | **Typ 1** (Bare-Metal) | Obwohl es Windows 11 Home ist nutzt das hcs Backend direkt die eingebaute Windows-Hypervisor-Plattform. Der Hypervisor läuft direkt auf der Hardware unterhalb von Windows. |
| **Lennis** | Windows 11 Home | `virtualbox` | **Typ 2** (Hosted) | VirtualBox läuft als klassische Desktop Anwendung auf dem Host Betriebssystem und greift erst über dieses auf die Hardware zu. |

### 2. Host-Ressourcen

* **Mein Host (Philippe):** 
  ![Meine Host-Ressourcen](img/hcs.png)

* **Host von Lennis**
  ![Host-Ressourcen Kollege](img/lennis_host.png)

### 3. Overcommitment Tests 

* **Meine Tests (`hcs`):** 14 logische Prozessoren, 16 GB RAM
  ![Meine Overcommitment-Tests](img/test.png)

* **Tests von Lennis (`virtualbox`):** 14 logische Prozessoren, 32 GB RAM
  ![Overcommitment-Tests CPU Lennis](img/lennis_cpu.png)
  ![Overcommitment-Tests RAM Lennis](img/lennis_ram.png)

### 4. Erklärung 

* **Vergleich der Backends (`hcs` und `virtualbox`):** Die beiden Backends reagieren unterschiedlich: Bei meinem `hcs`-Treiber (Typ 1) wird zu viel CPU direkt beim Start blockiert, während mehr RAM als vorhanden akzeptiert wird. Bei Lennis' VirtualBox (Typ 2) wird hingegen zu viel RAM sofort abgelehnt, und beim CPU-Test läuft die VM in einen Timeout.
* **CPU-Overcommitment (Zeitscheiben):** Ein Hypervisor kann CPU-Kerne über Zeitscheiben zwischen mehreren VMs aufteilen, weil nicht jede VM ständig Volllast braucht. Einer einzelnen VM mehr Kerne zuzuweisen, als der PC physisch hat (`-c 20` bzw. `-c 18`), macht aber keinen Sinn und wird bei mir sofort blockiert bei VirtualBox hängt sich die VM dadurch beim Starten komplett auf.
* **RAM-Overcommitment (Swap):** RAM lässt sich nicht in Zeitscheiben aufteilen. Bei `hcs` funktionieren die 24 GB trotzdem, weil die VM erst einmal nur so viel Speicher braucht, wie sie wirklich nutzt, und Windows den Rest über Swap (Auslagerungsdatei) auf die SSD schiebt. VirtualBox prüft dagegen schon vor dem Start, ob die 40 GB wirklich frei sind, und bricht ab, damit der Host-PC nicht abstürzt.

## C

### C1 

Beim Start einer neuen VM über `cloud-init` werden Basis-Pakete, Begrüssungstext und Befehle automatisch während des Bootvorgangs ausgeführt.

![Installierte Pakete in C1](img/c1_pakete.png)

![Begrüssungstext in C1](img/c1_begruessung.png)

![Cloud-init Log in C1](img/c1_log.png)

**Hinweis zu Fehlerquellen:** Im Schulnetz kam es bei `apt-get update` teilweise zu Abbrüchen (`Exit code 100`) durch Netzwerk-/Proxy-Einschränkungen. Über einen Hotspot liess sich dies sauber abschliessen.

### C2 

Für C2 wurde die Konfiguration in der Datei [`cloud-init-kn01.yaml`](cloud-init-kn01.yaml) kommentiert umgesetzt und auf der Instanz `kn01v2` getestet:

* **Benutzer:** Neuer Benutzer `philippe` mit `sudo`-Rechten und `/bin/bash`
* **Pakete:** `fastfetch`, `tree` und `htop`
* **Datei:** `/home/philippe/info.txt` mit eigenem Text
* **Verzeichnis:** `/home/philippe/projekte` per `runcmd` angelegt

![Nachweis C2 Konfiguration](img/c2_nachweis.png)

## D

### Zeitvergleich: Manuell vs Cloud Init

| Kriterium / Szenario | Manuelle Einrichtung | Automatisiert mit `cloud-init` |
| :--- | :--- | :--- |
| **Aktive Arbeitszeit (1 VM)** | 39 Sekunden (manuelle Befehle) | ca. 5 Sekunden (1 Befehl) |
| **Gesamtdauer Einrichtung / Start (1 VM)** | 39 Sekunden | 1 Minute 40 Sekunden |
| **Fehleranfälligkeit** | Hoch (Tippfehler vergessene Schritte) | Sehr gering (identischer Ablauf) |

### Fazit
Bei einer einzelnen VM liegt die reine Gesamtlaufzeit mit `cloud-init` (1 Minute 40 Sekunden) durch den automatischen Paket Download während des Bootvorgangs leicht über den 39 Sekunden reiner Tippzeit in einer bereits laufenden VM. Wenn man jedoch mehr Befehle hat lohnt es sich wohl mehr mit Cloud Init zu arbeiten.
