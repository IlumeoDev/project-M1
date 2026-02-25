# Projet Terraform + Ansible (builtin uniquement)

Ce projet déploie:
- 2 serveurs applicatifs EC2 (Ubuntu)
- 1 base PostgreSQL RDS
- une application Flask configurée par Ansible

Contrainte respectée: côté Ansible, uniquement des modules `ansible.builtin` et `ansible-playbook`.

## 1) Prérequis

- Terraform >= 1.6
- Ansible installé localement
- AWS CLI configuré (ou variables d'environnement AWS)
- Une keypair EC2 existante (`ssh_key_name`) ou un fichier public key local (`ssh_public_key_path`)

## 2) Déployer l'infra Terraform

```bash
cd terraform
terraform init
terraform validate
terraform apply -auto-approve
```

Pour éviter `InvalidKeyPair.NotFound`, deux options:
- Keypair déjà existante sur AWS: renseigner `ssh_key_name`.
- Création automatique par Terraform: renseigner `ssh_key_name` + `ssh_public_key_path` (ex: `~/.ssh/msaillardpop.pub`).

## 3) Préparer Ansible depuis les outputs Terraform

### 3.1 Inventaire (automatique)

Le fichier `ansible/inventory/hosts.ini` est généré automatiquement par Terraform au `apply`.

### 3.2 Variables globales

Copier l'exemple:

```bash
cd ../ansible
cp group_vars/all.yml.example group_vars/all.yml
```

Puis renseigner:
- `ansible_ssh_private_key_file`
- `postgres_db_host` avec `terraform output -raw db_endpoint`
- `postgres_db_password` (même valeur que `terraform.tfvars`)

## 4) Exécuter Ansible

```bash
cd ansible
ansible-playbook -i inventory/hosts.ini site.yml
```

## 5) Vérifier l'app et la DB

Sur ton poste:

```bash
curl http://<IP_APP1>/
curl http://<IP_APP2>/
```

La réponse JSON expose:
- la config DB injectée à l'app (`db_host`, `db_name`, `db_user`)
- l'état de connexion DB (`reachable`)
- la preuve d'initialisation SQL (`healthcheck_rows`)

## 6) Nettoyage

```bash
cd ../terraform
terraform destroy -auto-approve
```
