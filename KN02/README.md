# B2
![Instanz-Details](<./img/Screenshot 2026-11-16 085358.png>)
* **Instanz-Name / ID:** KN02 (`i-0d2064d131b8297b6`)
* **Betriebssystem:** Ubuntu Server 26.04 LTS (`ubuntu-resolute-26.04-amd64-server`)
* **Instanz-Typ / CPUs:** `t3.micro` mit 2 vCPUs
* **RAM:** 1 GiB Arbeitsspeicher
* **Diskgrösse:** 8 GiB (EBS gp3 Root-Volume)
* **Zugewiesenes Key Pair:** `philippe_M346_1`[cite: 4, 8, 9, 10]
![SSH-Erfolg](<./img/Screenshot 2026-11-16 094542.png>)
![Ablehnung](<./img/Screenshot 2026-11-16 100840.png>)
![Vergleich](<./img/Screenshot 2026-11-16 101313.png>)

**Erklärung:**  
Der Public Key aus meiner Datei philippe_M346_1.pem stimmt genau mit dem Schlüssel in ~/.ssh/authorized_keys auf dem Server überein. Weil AWS beim Start nur diesen ersten Schlüssel auf dem Server hinterlegt hat funktioniert der Login nur damit, während der zweite Schlüssel abgewiesen wird.

## C

### C1
Die Datei [`cloud-init-kn01.yaml`](cloud-init-kn01.yaml) wurde um `ssh_authorized_keys` für `philippe` (Key aus `philippe_M346_1.pem`) ergänzt und als User data auf einer neuen EC2-Instanz (`Ubuntu 26.04`, `t3.micro`, `us-east-1`, `34.234.94.98`) mit Key Pair `philippe_M346_2` gestartet.

![Instanz-Details C1](img/c1_instance_details.png)
![SSH Login ubuntu mit Key 2](img/c1_ssh_ubuntu_key2.png)
![SSH Login philippe mit Key 1](img/c1_ssh_philippe_key1.png)
![SSH Login philippe mit Key 2 abgelehnt](img/c1_ssh_philippe_key2_denied.png)

### C2
Nach dem Login als `philippe` (`philippe_M346_1.pem`) wurden die KN01-Erweiterungen und das `cloud-init`-Log geprüft.

![KN01-Erweiterung in AWS](img/c2_erweiterung.png)
![Cloud-init Log Auszug](img/c2_log.png)

### C3
Die Datei [`cloud-init-template.yaml`](cloud-init-template.yaml) ergänzt die C1-Konfiguration um:
* Zwei Keys unter `ssh_authorized_keys` (eigener Key + Key der Lehrperson).
* `ssh_pwauth: false` und `disable_root: true` zur Härtung.
* `package_update: true` für aktuelle Paketquellen.

**Reflexion:** Dieselbe `cloud-init`-Datei funktioniert lokal in Multipass und in AWS, weil die Zielumgebung deklarativ und unabhängig von der Plattform beschrieben wird. Das macht die Konfiguration portabel, wiederholbar und weniger fehleranfällig als manuelle Klicks. Bei GUI-Klicks ist das prinzipiell nicht möglich, weil Menüs, Abläufe und Zustände je nach Tool oder Cloud unterschiedlich sind und nicht als reproduzierbarer Code vorliegen.
