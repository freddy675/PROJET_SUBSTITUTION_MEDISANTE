import subprocess
import os

def check_status(name, ip):
    print(f"--- Verification de {name} ({ip}) ---")
    response = os.system(f"ping -c 1 {ip} > /dev/null 2>&1")
    if response == 0:
        print(f"[OK] Le serveur {name} est en ligne.")
    else:
        print(f"[ERREUR] Le serveur {name} est INACCESSIBLE.")

if __name__ == "__main__":
    print("==========================================")
    print(" SCRIPT D'AUDIT DE SECURITE - MEDISANTE  ")
    print("==========================================\n")
    
    # Audit du reseau (Remplacer par tes vraies IPs)
    check_status("BASTION", "54.225.34.89")
    check_status("APP_SERVER", "10.0.2.14")
    
    print("\nAudit termine.")