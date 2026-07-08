# PROJET DE SUBSTITUTION - MediSanté Care
**Candidat :** Freddy Aidekon  
**Projet :** Mise en place d'une infrastructure Cloud sécurisée pour une PME de santé.

---

## 1. Contexte du Projet (UE1)
MediSanté Care est une PME gérant des dossiers médicaux sensibles. L'objectif est de migrer leur infrastructure vers un environnement Cloud hautement sécurisé, automatisé et conforme aux exigences de protection des données de santé (HDS/RGPD).

## 2. Architecture Cloud (AWS)
Le choix s'est porté sur **Amazon Web Services (AWS)** pour sa robustesse, sa certification HDS et ses services natifs de sécurité.

### Schéma Réseau (VPC)
L'infrastructure est isolée au sein d'un **VPC (Virtual Private Cloud)** structuré en deux zones :

*   **Zone Publique (Public Subnet) :**
    *   **Bastion Host (EC2) :** Seul point d'entrée SSH pour l'administration.
    *   **NAT Gateway :** Permet au serveur privé de télécharger des mises à jour sans être exposé sur Internet.
    *   **Internet Gateway :** Permet la sortie vers le web.

*   **Zone Privée (Private Subnet) :**
    *   **Serveur Applicatif (EC2) :** Héberge l'application Docker et la base de données. Il n'a aucune adresse IP publique.
    *   **Sécurité :** Les données de santé sont totalement isolées des attaques directes depuis Internet.

## 3. Automatisation & IaC
L'infrastructure a été entièrement déployée par **Infrastructure as Code (IaC)** :
*   **Terraform :** Déploiement automatique du réseau, des instances et des règles de sécurité (Security Groups).
*   **Ansible :** Configuration post-déploiement des serveurs (installation de Docker, mise à jour système, hardening).

## 4. Conteneurisation (UE2 & UE4)
L'application est orchestrée via **Docker Compose**, permettant une isolation des services :
*   **Conteneur Web :** Serveur d'interface pour les praticiens.
*   **Conteneur DB :** Base de données **PostgreSQL 15**.
*   **Isolation :** La base de données communique uniquement avec l'application via un réseau interne Docker (Bridge), elle n'écoute sur aucun port externe.

## 5. Sécurité & Protection des données (UE3 & UE4)
*   **Principe du Moindre Privilège :** Les Security Groups ne laissent passer que le flux SSH provenant du Bastion.
*   **Déchiffrement :** Utilisation de volumes persistants Docker pour la base de données.
*   **Audit :** Un script **Python** d'audit a été développé pour vérifier périodiquement l'état de santé et de sécurité des noeuds.

---

## Comment déployer l'infrastructure

### Prérequis
- Terraform installé
- Ansible installé
- Clés d'accès AWS (Variables d'environnement ou fichier credentials)

### Étapes
1. **Infra :** `cd terraform && terraform apply`
2. **Config :** Lancer le playbook Ansible depuis le Bastion.
3. **App :** `docker-compose up -d` sur le serveur applicatif.