"use client";

import { useEffect, useState } from "react";
import axios from "axios";
import {
  LineChart,
  Line,
  XAxis,
  YAxis,
  CartesianGrid,
  Tooltip,
  ResponsiveContainer,
} from "recharts";
import { TrendingUp, TrendingDown, Minus } from "lucide-react";
import api from "@/app/lib/api";

interface Produit {
  id: number;
  nom: string;
}

interface Prediction {
  date: string;
  quantite_predite: number;
}

interface PredictionResult {
  produit_id: number;
  tendance: string;
  predictions: Prediction[];
}

const mlApi = axios.create({ baseURL: "http://localhost:8001" });

const tendanceIcon: Record<string, JSX.Element> = {
  hausse: <TrendingUp size={18} className="text-forest" />,
  baisse: <TrendingDown size={18} className="text-red-500" />,
  stable: <Minus size={18} className="text-ink/50" />,
};

export default function VentesPage() {
  const [produits, setProduits] = useState<Produit[]>([]);
  const [predictions, setPredictions] = useState<PredictionResult[]>([]);
  const [selectedId, setSelectedId] = useState<number | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    Promise.all([
      api.get<Produit[]>("/produits"),
      mlApi.get<PredictionResult[]>("/predict"),
    ])
      .then(([produitsRes, predRes]) => {
        setProduits(produitsRes.data);
        setPredictions(predRes.data);
        if (predRes.data.length > 0) {
          setSelectedId(predRes.data[0].produit_id);
        }
      })
      .catch(() =>
        setError(
          "Impossible de charger les prédictions. Vérifie que le service ML tourne (port 8001)."
        )
      )
      .finally(() => setLoading(false));
  }, []);

  const nomProduit = (id: number) =>
    produits.find((p) => p.id === id)?.nom ?? `Produit #${id}`;

  const selected = predictions.find((p) => p.produit_id === selectedId);

  return (
    <div>
      <h1 className="font-[family-name:var(--font-fraunces)] text-3xl font-semibold text-forest mb-6">
        Ventes & Prédictions
      </h1>

      {loading && <p className="text-ink/60">Chargement...</p>}
      {error && <p className="text-red-600">{error}</p>}

      {!loading && !error && predictions.length === 0 && (
        <p className="text-ink/60">Aucune prédiction disponible.</p>
      )}

      {!loading && predictions.length > 0 && (
        <div className="grid grid-cols-1 lg:grid-cols-4 gap-6">
          <div className="lg:col-span-1 flex flex-col gap-2">
            {predictions.map((p) => (
              <button
                key={p.produit_id}
                onClick={() => setSelectedId(p.produit_id)}
                className={`flex items-center justify-between px-4 py-3 rounded-lg border text-left transition-colors ${
                  selectedId === p.produit_id
                    ? "bg-forest text-cream border-forest"
                    : "bg-white border-sage/30 hover:bg-sage/10"
                }`}
              >
                <span className="font-medium">{nomProduit(p.produit_id)}</span>
                {tendanceIcon[p.tendance] ?? null}
              </button>
            ))}
          </div>

          <div className="lg:col-span-3 bg-white rounded-xl border border-sage/30 p-6">
            {selected && (
              <>
                <div className="flex items-center justify-between mb-4">
                  <h2 className="font-[family-name:var(--font-fraunces)] text-xl text-forest">
                    {nomProduit(selected.produit_id)} — prévision 7 jours
                  </h2>
                  <span className="text-sm text-ink/60 capitalize">
                    Tendance : {selected.tendance}
                  </span>
                </div>
                <ResponsiveContainer width="100%" height={300}>
                  <LineChart data={selected.predictions}>
                    <CartesianGrid strokeDasharray="3 3" stroke="#8B9D83" opacity={0.2} />
                    <XAxis
                      dataKey="date"
                      tick={{ fontSize: 12 }}
                      tickFormatter={(d) => d.slice(5)}
                    />
                    <YAxis tick={{ fontSize: 12 }} />
                    <Tooltip />
                    <Line
                      type="monotone"
                      dataKey="quantite_predite"
                      stroke="#E8823D"
                      strokeWidth={2}
                      dot={{ fill: "#1E3A2B", r: 4 }}
                    />
                  </LineChart>
                </ResponsiveContainer>
              </>
            )}
          </div>
        </div>
      )}
    </div>
  );
}
