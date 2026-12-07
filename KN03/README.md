# KN03 OpenTofu (Infrastructure as Code)

Automatisierte Bereitstellung, Änderung, Wiederherstellung und Drift-Prüfung einer EC2-Instanz (`t3.micro`, Ubuntu 26.04) sowie einer Security Group (Ports 22 und 80) in `us-east-1` mit OpenTofu und `cloud-init`.

## Nachweise und Screenshots

* **OpenTofu Installation (A1):**
  ![OpenTofu Version](img/tofuversion.png)

* **Bereitstellung und Public IP (B1):**
  ![tofu apply und Public IP](img/approved.png)

* **SSH-Login und `cloud-init` (B1):**
  ![SSH-Login und cloud-init](img/ssh.png)

* **Update in-place bei Tag-Änderung (B2):**
  ![Plan Update in-place](img/update.png)

* **Drift-Erkennung nach manuellem Terminieren (C2):**
  ![Plan Drift-Erkennung](img/intancedelete.png)

## Zerstören & Wiederherstellen (C1)

* Kompletter Abbau mit `tofu destroy` und Neuaufbau mit `tofu apply`: **23 Sekunden**.
* Am Ende der Session mit `tofu destroy` aufgeräumt, damit keine laufenden Ressourcen im Lab verbleiben.

## KI-Review (D)

* Kritische Probleme wie fest codierte Credentials (`access_key` / `secret_key`) sowie offene `0.0.0.0/0`-Regeln auf Port `3306` und `22` wurden erkannt, priorisiert und aus der Konfiguration entfernt.
