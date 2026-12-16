"""
Script de generation de donnees de ventes simulees.
Genere un historique de 90 jours pour chaque produit existant,
avec une tendance de base + saisonnalite hebdomadaire + bruit aleatoire.

IMPORTANT : ces donnees sont simulees car aucun historique reel
n'etait disponible au moment du stage. A documenter dans le rapport.
"""

import psycopg2
import random
from datetime import date, timedelta

DB_CONFIG = {
    "host": "localhost",
    "port": 5433,
    "dbname": "commerce",
    "user": "commerce_user",
    "password": "commerce_pass",
}

JOURS_HISTORIQUE = 90


def generer_quantite(jour_index, base, produit_id):
    tendance = jour_index * 0.05
    jour_semaine = jour_index % 7
    saisonnalite = 5 if jour_semaine in (5, 6) else 0
    bruit = random.uniform(-3, 3)
    quantite = base + tendance + saisonnalite + bruit
    return max(0, round(quantite))


def main():
    conn = psycopg2.connect(**DB_CONFIG)
    cur = conn.cursor()

    cur.execute("SELECT id, nom FROM produit")
    produits = cur.fetchall()

    if not produits:
        print("Aucun produit trouve. Cree d'abord des produits via l'API.")
        return

    print(f"Produits trouves : {[p[1] for p in produits]}")

    today = date.today()
    total_insere = 0

    for produit_id, nom in produits:
        base_ventes = random.uniform(8, 20)

        for jour_index in range(JOURS_HISTORIQUE):
            jour = today - timedelta(days=JOURS_HISTORIQUE - jour_index)
            quantite = generer_quantite(jour_index, base_ventes, produit_id)

            cur.execute(
                "INSERT INTO vente (date, quantite_vendue, produit_id) VALUES (%s, %s, %s)",
                (jour, quantite, produit_id),
            )
            total_insere += 1

    conn.commit()
    cur.close()
    conn.close()

    print(f"{total_insere} enregistrements de vente inseres avec succes.")


if __name__ == "__main__":
    main()
