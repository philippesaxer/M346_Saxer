# KN07 – Skalierung als Code

## A) App und Atlas

![Swagger](img/a_swagger.png)
![Produkte](img/a_products.png)
![Daten in Atlas](img/a_atlas.png)

- **IP-Range:** `0.0.0.0/0`, weil die IPs wechseln. Nur noch das Passwort schützt die Datenbank.
- **Reverse Proxy:** nginx nimmt Anfragen auf Port 80 an und gibt sie intern an die App auf Port 5000 weiter.

Probleme im [cloud-init](teil-ab/cloud-init-web.yaml):

- **Import:** Jede neue Instanz löscht die Daten und importiert sie neu.
- **Passwort:** Es steht im Klartext auf der Instanz.
- **Version:** `git clone` holt immer den neusten Stand, nicht eine feste Version.
- **Installation beim Start:** dauert Minuten und hängt von fremden Servern ab.
- **Kein HTTPS:** Daten sind unverschlüsselt.

## B) Vertikal

![Plan Disk](img/b_plan_disk.png)
![Plan Instanztyp](img/b_plan_typ.png)

- **Disk:** Ging im Betrieb. `df -h` zeigte den Platz erst nach dem Neustart.
- **Instanztyp:** Brauchte einen Stop, weil CPU und RAM vom Host kommen. Die öffentliche IP änderte sich. Beides passt zur Theorie.
- **Grenzen:** Es gibt einen grössten Typ, und eine einzige Instanz kann immer ausfallen.

## C) Horizontal

![Swagger über Load Balancer](img/c_swagger_lb.png)
![Zwei gesunde Targets](img/c_targets.png)
![Selbstheilung](img/c_selbstheilung.png)

- **Selbstheilung:** Ich habe eine Instanz im GUI beendet. Die Auto Scaling Group merkte es und startete sofort einen Ersatz. Dieser installierte die App selbst per cloud-init und war nach rund einer Minute `healthy`. Die Seite blieb erreichbar, weil die zweite Instanz weiterlief.
- **Security Groups:** Nur der Load Balancer ist auf Port 80 öffentlich. Die Instanzen nehmen Port 80 nur von ihm an. Port 22 ist für die Administration.
- **Elastic IP:** Nicht mehr nötig. Der feste Einstieg ist der DNS-Name des Load Balancers, die Instanzen dahinter wechseln.

## D) Automatisch

![stress-ng](img/d_stress.png)
![CPU-Verlauf](img/d_cpu.png)
![Activity-History: hoch](img/d_activity.png)
![Activity-History: runter](img/d_scale_in.png)
![Grössere Flotte](img/d_instanzen.png)

- **Ablauf:** `stress-ng` brachte die CPU auf 100 %. Nach 5 Minuten wuchs die Flotte von 2 auf 4, danach auf 5. Rund 15 Minuten nach Lastende schrumpfte sie automatisch von 4 auf 2.
- **Lab-Limit:** Die fünfte Instanz wurde mehrmals von aussen beendet, vermutlich weil das Lab nur 9 laufende Instanzen erlaubt. Darum habe ich von Hand von 5 auf 4 gestellt.
- **Kein Netzwerk-Lasttest:** Er sieht aus wie ein DoS-Angriff. Der Autoscaler schaut nur auf die CPU, egal woher die Last kommt.
- **Kosten:** Auto Scaling lohnt sich bei schwankender Last, weil man in ruhigen Zeiten nur 2 statt 5 Instanzen zahlt. Bei konstant hoher Last spart es nichts. Neue Instanzen brauchen aber ein paar Minuten.
