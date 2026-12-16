"""
Module d'entrainement et de prediction des ventes.
Utilise une regression lineaire simple par produit, sur l'historique
des ventes (tendance dans le temps), pour predire les 7 prochains jours.
"""

import psycopg2
import pandas as pd
import numpy as np
from sklearn.linear_model import LinearRegression
from datetime import date, timedelta

DB_CONFIG = {
    "host": "localhost",
    "port": 5433,
    "dbname": "commerce",
    "user": "commerce_user",
    "password": "commerce_pass",
}


def get_connection():
    return psycopg2.connect(**DB_CONFIG)


def get_ventes_produit(produit_id: int) -> pd.DataFrame:
    """Recupere l'historique de ventes d'un produit sous forme de DataFrame."""
    conn = get_connection()
    query = """
        SELECT date, quantite_vendue
        FROM vente
        WHERE produit_id = %s
        ORDER BY date ASC
    """
    df = pd.read_sql(query, conn, params=(produit_id,))
    conn.close()
    return df


def entrainer_et_predire(produit_id: int, jours_a_predire: int = 7):
    """Entraine un modele de regression lineaire et predit les prochains jours."""
    df = get_ventes_produit(produit_id)

    if df.empty or len(df) < 5:
        return None

    df["jour_index"] = range(len(df))

    X = df[["jour_index"]].values
    y = df["quantite_vendue"].values

    model = LinearRegression()
    model.fit(X, y)

    dernier_index = df["jour_index"].max()
    futurs_index = np.array(
        [[dernier_index + i] for i in range(1, jours_a_predire + 1)]
    )
    predictions = model.predict(futurs_index)
    predictions = np.maximum(predictions, 0)  # pas de quantite negative

    aujourdhui = date.today()
    resultat = []
    for i, pred in enumerate(predictions, start=1):
        jour = aujourdhui + timedelta(days=i)
        resultat.append({
            "date": jour.isoformat(),
            "quantite_predite": round(float(pred), 1),
        })

    tendance = "hausse" if model.coef_[0] > 0.1 else (
        "baisse" if model.coef_[0] < -0.1 else "stable"
    )

    return {
        "produit_id": produit_id,
        "tendance": tendance,
        "predictions": resultat,
    }


def get_tous_produits_ids():
    conn = get_connection()
    cur = conn.cursor()
    cur.execute("SELECT id FROM produit")
    ids = [row[0] for row in cur.fetchall()]
    cur.close()
    conn.close()
    return ids


if __name__ == "__main__":
    # Test rapide en local
    for pid in get_tous_produits_ids():
        result = entrainer_et_predire(pid)
        print(result)
