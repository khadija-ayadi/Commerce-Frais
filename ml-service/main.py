"""
API FastAPI exposant les predictions de ventes.
"""

from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from predict import entrainer_et_predire, get_tous_produits_ids

app = FastAPI(title="Commerce Frais - API Predictions")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.get("/")
def root():
    return {"message": "API de prediction des ventes - Commerce Frais"}


@app.get("/predict/{produit_id}")
def predict_produit(produit_id: int):
    result = entrainer_et_predire(produit_id)
    if result is None:
        raise HTTPException(
            status_code=404,
            detail="Pas assez de donnees pour ce produit (minimum 5 jours d'historique).",
        )
    return result


@app.get("/predict")
def predict_tous():
    ids = get_tous_produits_ids()
    resultats = []
    for pid in ids:
        result = entrainer_et_predire(pid)
        if result is not None:
            resultats.append(result)
    return resultats
