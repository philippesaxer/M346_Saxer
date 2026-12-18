# KN05 – Speicher als Code

## A) Persistenz-Experiment

Datei von Hand erstellt, dann Instanz mit `tofu apply -replace="aws_instance.speicher"` ersetzt: Die Datei ist weg.

![Datei vorhanden](img/a_vorher.png)
![Datei weg](img/a_nachher.png)
![Volumes der Instanz](img/a_volumes.png)
![Delete on termination: Root-Disk Ja, Daten-Volume Nein](img/a_storage.png)

- **Warum flüchtig?** Die Root-Disk ist zwar ein EBS-Volume, ihr Attribut **Delete on termination** (`delete_on_termination`) steht aber auf `Ja`. Beim Ersetzen wird die alte Instanz terminiert und AWS löscht die Root-Disk gleich mit. Die neue Instanz startet mit einer frischen Disk aus dem AMI.
- **Warum sinnvoll?** Nach dem Prinzip «ersetzen statt reparieren» ist eine Instanz ein Wegwerfprodukt, das sich aus AMI und cloud-init jederzeit neu erstellen lässt. So bleiben keine verwaisten Volumes zurück, die weiter kosten. Wichtige Daten gehören deshalb auf einen separaten Speicher.

## B1) Blockspeicher (EBS)

Separates 5-GB-Volume angehängt, einmal formatiert und die Instanz ersetzt. Nach dem erneuten Mounten ist die Datei noch da.

![Volume nach dem Replace](img/b1_nachher.png)

- **Warum kein `mkfs` mehr?** Das Volume ist dasselbe und hat bereits ein Dateisystem mit Daten. `mkfs` würde ein neues, leeres Dateisystem anlegen und die Daten wären verloren. `mount` genügt.

## B2) Objektspeicher (S3)

Bucket von Hand erstellt und im Code mit `data` referenziert.

![aws s3 cp](img/b2_cp.png)
![Bucket-Inhalt](img/b2_bucket.png)

- **Warum Instance Profile?** Auf der Instanz liegen keine dauerhaften Zugangsdaten, die gestohlen werden oder im Repo landen könnten. Die Instanz erhält über die Rolle temporäre Credentials, die AWS automatisch erneuert. Die Rechte lassen sich zentral an der Rolle anpassen oder entziehen.

## C) Einordnung

| Erlebt in diesem KN | Speichermodell | AWS-Dienst | persistent? | Zugriffsklasse | typischer Einsatz |
|---|---|---|---|---|---|
| Root-Disk | Block (flüchtig genutzt) | EBS | Nein, wird mit der Instanz gelöscht | Hot | Betriebssystem, temporäre Daten |
| `/data`-Volume | Block | EBS | Ja, überlebt die Instanz | Hot | Datenbanken |
| Bucket | Objekt | S3 | Ja, unabhängig von Instanzen | Hot bis Cold, je nach Storage Class | Backups, Uploads, Archiv |
| Nicht erlebt | Datei | EFS | Ja, unabhängig von Instanzen | Hot/Warm | Gemeinsames Verzeichnis, das mehrere Server gleichzeitig mounten |

- **Profilbilder: S3 (Hot).** Alle Instanzen hinter dem Load Balancer greifen auf denselben Bucket zu. Wird eine Instanz ersetzt, bleiben die Bilder erhalten. Ein EBS-Volume hängt dagegen normalerweise nur an einer Instanz.
- **MariaDB: separates EBS-Volume (Hot).** Eine Datenbank ändert laufend kleine Blöcke und braucht ein Dateisystem mit tiefer Latenz. S3 ist falsch, weil man Objekte nur als Ganzes ersetzen kann und jeder Zugriff über eine API läuft.
- **Jahresabschlüsse: S3 Glacier Deep Archive (Cold).** Die Daten werden praktisch nie gelesen, darum zählt vor allem der tiefe Preis pro GB. Die Wartezeit von mehreren Stunden beim Abruf ist hier kein Problem.

## Aufgeräumt

Instanz, Security Group und Volume mit `tofu destroy` entfernt, Bucket separat geleert und gelöscht.
