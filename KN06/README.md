# KN06 – Ansible

## A) Von Hand

Gemessene Zeit: **49 s** (nur die Befehle, Instanzen liefen schon)

- `apache2`: Webserver
- `php`: führt PHP-Code aus
- `libapache2-mod-php`: verbindet Apache mit PHP
- `mariadb-server`: Datenbank
- `php-mysql`: PHP-Zugriff auf die Datenbank
- `bind-address`: MariaDB lauscht nicht nur lokal, sondern auch im Netzwerk.

![MySQL-Login](img/a_mysql_login.png)
![MySQL-Abfrage](img/a_mysql.png)
![History Web](img/a_history_web.png)
![History DB](img/a_history_db.png)
![Instanzen ersetzt](img/a_replace.png)

## B) Verbindung

![Ping](img/b_ping.png)

## C) Playbook

![Playbook-Lauf](img/c_playbook.png)
![Test 1: Startseite](img/c_test1.png)
![Test 2: info.php](img/c_test2.png)
![Test 3: db.php](img/c_test3.png)
![Test 4: Port 3306 gesperrt](img/c_test4.png)

- **Private IP:** Port 3306 ist nur für die SG-Web offen. Diese Regel greift nur über das private Netz. Zudem bleibt die private IP gleich.
- **`template`:** Füllt die Platzhalter mit den Variablen. `copy` würde `{{ db_host }}` unverändert kopieren und die Verbindung ginge nicht.

## D) Idempotenz

**D1:** Beim zweiten Lauf ändert sich nichts. Nach der Template-Änderung lief der Handler und startete Apache neu, beim nächsten Lauf nicht mehr.

![Zweiter Lauf](img/d1_idempotent.png)
![Handler](img/d1_handler.png)

**D2:** Playbook **1 min 29 s**, von Hand **49 s**. Mit Replace und Boot dauerte der Neuaufbau rund 3 min.

Von Hand war ich einmalig schneller, weil ich fertige Befehle in zwei Fenstern gleichzeitig ausführte. Ansible braucht dafür nur einen Befehl, vergisst nichts und lohnt sich bei Wiederholungen und mehr Servern.

![Replace](img/d2_replace.png)

Private IP: unverändert, weil sie im Code fest gesetzt ist.

**D3:** [KI-Version](broken-playbook.yaml), [korrigierte Version](fixed-playbook.yaml)

1. `shell` meldet immer `changed`. Echte Änderungen erkennt man so nicht.
2. Apache startet bei jedem Lauf neu, also jedes Mal kurze Downtime. Besser: Handler.
3. `apt-get` und `echo >` laufen blind. `apt` und `copy` prüfen zuerst den Zustand.

Zwei Läufe im Test: KI-Version beide Male `changed=4`, korrigierte Version `changed=0`.

## E) Speicher

![Zweiter Lauf und Datei](img/e_idempotent.png)

`filesystem` formatiert nur, wenn die Disk leer ist. Ein `shell`-Task mit erzwungenem `mkfs` (`-F`) prüft nichts und kann bei jedem Lauf alle Daten löschen.
