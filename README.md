# learning-infrastructure

Infrastruktúra-eszközök tanulásához készült példák gyűjteménye: Kubernetes, Packer, Terraform és Vagrant, eszközönként külön mappában. Azoknak szól, akik példákon keresztül tanulnak; a konfigurációk tanulási célúak, nem éles használatra készültek.

## Tartalom

| Mappa | Eszköz | Mi van benne? |
|---|---|---|
| [learning-kubernetes](learning-kubernetes/) | Kubernetes, AWX | Alap Kubernetes-manifestek öt témában, valamint AWX telepítése minikube-ra Ansible-lel |
| [learning-packer](learning-packer/) | Packer | Gépi képfájlok és konténerképek készítése AWS-, Docker-, Vagrant-, VirtualBox- és Proxmox-környezethez |
| [learning-terraform](learning-terraform/) | Terraform, Helm | Alkalmazások telepítése minikube-ra Helm chartokkal, modulokra bontva |
| [learning-vagrant](learning-vagrant/) | Vagrant | 18 egymásra épülő példa az egyetlen virtuális géptől a több gépes, Ansible-lel beállított környezetig |

### learning-kubernetes

- **[base](learning-kubernetes/base/):** [pod](learning-kubernetes/base/1.pod/), [ReplicaSet](learning-kubernetes/base/2.replicaset/), [Service](learning-kubernetes/base/3.services/), [Deployment](learning-kubernetes/base/4.deployment/) és [Ingress](learning-kubernetes/base/5.ingress/). A fájlnevek sorszáma adja a sorrendet.
- **[awx-install-in-test-environment](learning-kubernetes/awx-install-in-test-environment/):** Ansible-playbookok az AWX telepítéséhez és beállításához, valamint egy Vagrant-tesztgép. A telepítő playbook a `files/pvc.yml` és a `files/awx.yml` fájlra, a tesztplaybook egy `apt` nevű szerepkörre hivatkozik; ezek nincsenek a repóban.

### learning-packer

- **[aws](learning-packer/aws/):** Ubuntu AMI öt lépésben: alap, provisioner, változók, párhuzamos build, utófeldolgozás.
- **[docker](learning-packer/docker/):** ugyanez Docker-képpel, a hatodik példában saját nginx-kép készítésével és feltöltésével.
- **[vagrant](learning-packer/vagrant/):** Vagrant boxok öt lépésben, a Vagrant Cloudba való feltöltésig.
- **[virtualBox](learning-packer/virtualBox/):** Ubuntu 20.04 telepítése ISO-ból, preseed fájllal.
- **[proxmox](learning-packer/proxmox/):** Ubuntu 20.04 (focal) és 22.04 (jammy) sablon, mindkettő Dockerrel és anélkül.
- **[ansible](learning-packer/ansible/):** Docker-kép beállítása az `ansible-local` provisionerrel.

### learning-terraform

A belépési pont az [env/live](learning-terraform/env/live/) mappa. A [main.tf](learning-terraform/env/live/main.tf) jelenleg a `namespace`, `metallb`, `traefik` és `jaeger` modult használja; a többi hívása ki van kommentezve.

| Modul | Mit telepít? |
|---|---|
| [namespace](learning-terraform/modules/namespace/) | a többi modul névterei |
| [metallb](learning-terraform/modules/metallb/) | MetalLB terheléselosztó és címtartománya |
| [traefik](learning-terraform/modules/traefik/) | Traefik ingress-vezérlő és az útvonalak |
| [jaeger](learning-terraform/modules/jaeger/) | Jaeger, elosztott nyomkövetés |
| [metrics](learning-terraform/modules/metrics/) | metrics-server |
| [prometheus](learning-terraform/modules/prometheus/) | Prometheus |
| [grafana](learning-terraform/modules/grafana/) | Grafana, Kubernetes-irányítópulttal |
| [portainer](learning-terraform/modules/portainer/) | Portainer |
| [gitlab](learning-terraform/modules/gitlab/) | GitLab |
| [ceph](learning-terraform/modules/ceph/) | Rook Ceph operátor és fürt |

A mappában lévő [Vagrantfile](learning-terraform/Vagrantfile) egy öt gépből álló kubeadm-fürtöt ír le. Két fájlja (`configs/config-runc.toml`, `configs/checking.sh`) nincs a repóban, ezért módosítás nélkül nem fut végig.

### learning-vagrant

- **1–4:** egy gép, linked clone, erőforráskorlátok, beágyazott shell-szkript
- **5–9:** külső szkript, porttovábbítás, megosztott mappa, belső hálózat, extra lemez
- **10–14:** második gép, SSH-kulcs, több gép ciklussal, lemezzel és eltérő boxszal
- **15–18:** szkriptek és szinkronizált mappák, fájlmásolás, Ansible, portok

## Használat

A négy fő mappa egymástól független. Ahol a mappának részletes README-je van, onnan indulj: [minikube és Terraform](learning-terraform/README.md), [AWX](learning-kubernetes/awx-install-in-test-environment/README.md).

| Mappa | Mi kell hozzá? | Futtatás |
|---|---|---|
| `learning-kubernetes/base` | minikube és `kubectl` | `kubectl apply -f <fájl>` |
| `learning-packer` | Packer és a célkörnyezet: AWS-hozzáférés, Docker, Vagrant és VirtualBox, vagy Proxmox | az adott mappából: `packer init 0.packer-init.pkr.hcl`, majd `packer build <fájl>` |
| `learning-packer/proxmox` | Proxmox-hozzáférés és telepített Proxmox-bővítmény; `0.packer-init.pkr.hcl` itt nincs | a sablon mappájából: `packer build -var-file=../credentials.pkr.hcl <fájl>` |
| `learning-terraform` | minikube, Terraform, `kubectl`, `bash` és `jq` | az `env/live` mappából: `terraform init`, majd `terraform plan` |
| `learning-vagrant` | Vagrant és VirtualBox; a 17. és 18. példához Ansible | a példa mappájából: `vagrant up` |

A Packer-példákat fájlonként futtasd, ne az egész mappára: az `aws`, a `docker` és a `vagrant` mappa fájljai külön-külön példák. A `4.aws-ubuntu-parallel.pkr.hcl` egy szintaktikai hiba miatt jelenleg nem fut.

A példák rögzített, részben régebbi verziókat használnak (például Ubuntu 16.04 és 18.04), ezért nem biztos, hogy módosítás nélkül lefutnak.

## Kitöltendő értékek

- `<GITHUB_USER>`, `<TOWER_OAUTH_TOKEN>`: az AWX-példában a saját fiókod és tokened.
- `<DOCKER_NAMESPACE>`: a [Packer Ansible-példájában](learning-packer/ansible/1.ansible-local-provisioner.pkr.hcl) egy olyan Docker-kép névtere, amelyben van Ansible.
- `example/...`: a feltöltött vagy helyben létrehozott képek és boxok neve; írd át a sajátodra.
- `example.org`: a Terraform-modulok mintadoménje.
- [credentials.pkr.hcl](learning-packer/proxmox/credentials.pkr.hcl): a Proxmox címe és API-tokenje.
- [certs](learning-terraform/modules/traefik/certs/): a Traefik tanúsítványának és kulcsának helye; a mellékelt két fájl nem valódi tanúsítvány.

A kitöltött titkokat ne commitold.

## Biztonság

A konfigurációk helyi tesztkörnyezethez készültek:

- Több helyen közismert alapértelmezett jelszó szerepel (például `vagrant`, `password`, `changeme`). Éles rendszeren ne használd őket.
- A Proxmox-sablonok felhasználója jelszó nélküli `sudo`-jogot kap, a metrics-server pedig nem ellenőrzi a kubelet TLS-tanúsítványát.
- Az AWS-példák futtatása költséggel járhat.
- A [6.docker-ubuntu-with-nginx.pkr.hcl](learning-packer/docker/6.docker-ubuntu-with-nginx.pkr.hcl) a végén `docker system prune -af` parancsot futtat, ami a gép összes nem használt Docker-képét törli.
- A learning-terraform README-jében lévő `kubectl delete all --all --all-namespaces` minden névtérből töröl. Előtte ellenőrizd, hogy a `kubectl` a minikube-ra mutat-e.

## CI

A repónak nincs CI-folyamata, a példákat semmi nem ellenőrzi automatikusan.

## Licenc

A repó [MIT-licencű](LICENSE).
