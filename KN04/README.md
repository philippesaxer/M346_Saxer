# KN04 – Gruppe A

## A) Netzwerk
- **VPC und Subnetz:** VPC (`172.31.0.0/16`) isoliert das Netzwerk, Subnetze teilen es auf (6 vordefinierte `/20`-Subnetze).
- **Abdeckung:** Nein (`65'536` Adressen in `/16`, `6 × 4'096 = 24'576` in den `/20`-Subnetzen -> Platz für `172.31.101.0/24`).
- **IPs:** Private IP bleibt intern konstant; normale öffentliche IP wechselt bei Stop/Start; Elastic IP bleibt statisch (solange zugewiesen).
- **Gruppe A:** `172.31.101.0/24` mit `web` (`172.31.101.10`) und `intern` (`172.31.101.20`), ausserhalb AWS-reservierter IPs.

![Netzwerkplan](img/netzwerkplan.png)

## B) Code & Tests
- **`data` vs. `resource`:** `data` liest Bestehendes, `resource` erstellt Neues.
- **Port 3306:** Nur von `SG-Web` erlaubt, nicht von allen oder dem ganzen Subnetz.

![Apply](img/apply.png)
![HTTP](img/test_http.png)
![SSH](img/test_ssh.png)
![Intern](img/test_intern.png)
![Intern EC2](img/ec2_intern.png)
![Negativtest](img/test_negativ.png)

## C) Stop/Start
- **Bleibt gleich:** Private IPs (`172.31.101.10`, `172.31.101.20`) und Elastic IP (`3.223.222.24`).
- **Ändert sich:** Normale öffentliche IP von `intern` (`34.230.59.230` -> neu). Grund: Private IP hängt am ENI/Subnet, Elastic IP bleibt zugewiesen, dynamische Public IP wird bei Stop/Start neu vergeben.

![Vorher](img/c_vorher.png)
![Gestoppt](img/c_stopped.png)
![Nachher](img/c_nachher.png)
![Subnet-ID](img/c_subnet.png)