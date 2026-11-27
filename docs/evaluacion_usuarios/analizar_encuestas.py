#!/usr/bin/env python3
"""Procesa resultados REALES de evaluación estudiantil (escala Likert 1-5).

Uso:
    .venv/bin/python docs/evaluacion_usuarios/analizar_encuestas.py [ruta_csv]

Por defecto lee `docs/evaluacion_usuarios/plantilla_resultados_15_estudiantes.csv`.
Nunca genera ni simula respuestas ficticias: si la plantilla está vacía informa
que aún no hay encuestas reales capturadas.
"""

from __future__ import annotations

import csv
import math
import statistics
import sys
from pathlib import Path

DIMENSIONES: dict[str, tuple[str, list[str]]] = {
    "facilidad_uso": ("Facilidad de uso", ["FU1", "FU2"]),
    "diseno_interfaz": ("Diseño de interfaz", ["DI1", "DI2"]),
    "comprension_leyes": ("Comprensión de las leyes", ["CL1", "CL2"]),
    "funcionamiento_calculos": ("Funcionamiento de cálculos", ["FC1", "FC2"]),
    "velocidad_rendimiento": ("Velocidad y rendimiento", ["VR1", "VR2"]),
    "utilidad_academica": ("Utilidad académica", ["UA1", "UA2"]),
}

ALL_ITEMS: list[str] = [
    item for _, items in DIMENSIONES.values() for item in items
]


def parse_likert(raw: str, row_id: str, col: str) -> int | None:
    text = raw.strip()
    if not text:
        return None
    try:
        value = int(text)
    except ValueError as exc:
        raise ValueError(f"Fila {row_id}, columna {col}: valor no entero '{raw}'") from exc
    if value < 1 or value > 5:
        raise ValueError(f"Fila {row_id}, columna {col}: valor fuera de rango 1..5 ({value})")
    return value


def load_real_responses(csv_path: Path) -> list[dict[str, object]]:
    responses: list[dict[str, object]] = []
    with csv_path.open("r", encoding="utf-8", newline="") as fh:
        reader = csv.DictReader(fh)
        for row in reader:
            row_id = (row.get("id_estudiante") or "").strip()
            scores: dict[str, int] = {}
            for col in ALL_ITEMS:
                val = parse_likert(row.get(col) or "", row_id or "?", col)
                if val is not None:
                    scores[col] = val
            if not scores:
                continue
            if len(scores) != len(ALL_ITEMS):
                missing = [c for c in ALL_ITEMS if c not in scores]
                raise ValueError(
                    f"Fila {row_id} incompleta; faltan ítems Likert: {', '.join(missing)}"
                )
            responses.append(
                {
                    "id": row_id,
                    "fecha": (row.get("fecha_aplicacion") or "").strip(),
                    "semestre": (row.get("semestre") or "").strip(),
                    "programa": (row.get("programa_educativo") or "").strip(),
                    "dispositivo": (row.get("dispositivo_android") or "").strip(),
                    "scores": scores,
                    "com_positivo": (row.get("COM_POSITIVO") or "").strip(),
                    "com_mejora": (row.get("COM_MEJORA") or "").strip(),
                    "sugerencias": (row.get("SUGERENCIAS") or "").strip(),
                }
            )
    return responses


def summarize(values: list[float]) -> dict[str, float]:
    n = len(values)
    mean = statistics.fmean(values)
    median = statistics.median(values)
    stdev = statistics.stdev(values) if n > 1 else 0.0
    accept_pct = (sum(1 for v in values if v >= 4.0) / n) * 100.0
    return {
        "n": float(n),
        "mean": mean,
        "median": median,
        "stdev": stdev,
        "min": min(values),
        "max": max(values),
        "accept_pct": accept_pct,
    }


def generate_charts(
    dim_stats: list[tuple[str, dict[str, float]]],
    all_raw_scores: list[int],
    output_dir: Path,
) -> tuple[Path, Path]:
    import matplotlib

    matplotlib.use("Agg")
    import matplotlib.pyplot as plt

    # 1. Gráfica de promedio por dimensión
    labels = [name for name, _ in dim_stats]
    means = [st["mean"] for _, st in dim_stats]
    stdevs = [st["stdev"] for _, st in dim_stats]

    fig, ax = plt.subplots(figsize=(8.2, 4.4), dpi=180)
    y_pos = list(range(len(labels)))
    bars = ax.barh(
        y_pos,
        means,
        xerr=stdevs,
        color="#0F3D5E",
        alpha=0.9,
        capsize=4,
        ecolor="#486581",
    )
    ax.axvline(4.0, color="#15803D", linestyle="--", linewidth=1.2, label="Umbral de aceptación (4.0)")
    ax.set_yticks(y_pos)
    ax.set_yticklabels(labels)
    ax.invert_yaxis()
    ax.set_xlim(1.0, 5.25)
    ax.set_xlabel("Calificación promedio (escala Likert 1–5)")
    ax.set_title("Evaluación por dimensión — Gas Laws Studio")
    ax.grid(axis="x", linestyle=":", alpha=0.5)
    ax.legend(loc="lower right")
    for bar, mean in zip(bars, means):
        ax.text(
            min(5.15, mean + 0.08),
            bar.get_y() + bar.get_height() / 2,
            f"{mean:.2f}",
            va="center",
            fontsize=9,
            fontweight="bold",
            color="#102A43",
        )
    fig.tight_layout()
    chart1 = output_dir / "grafica_aceptacion_dimensiones.png"
    fig.savefig(chart1)
    plt.close(fig)

    # 2. Gráfica de distribución global de respuestas Likert (1 a 5)
    counts = [all_raw_scores.count(k) for k in range(1, 6)]
    total = max(1, len(all_raw_scores))
    pcts = [(c / total) * 100.0 for c in counts]
    colors = ["#B91C1C", "#EA580C", "#D97706", "#0D8A9E", "#15803D"]

    fig2, ax2 = plt.subplots(figsize=(7.6, 4.0), dpi=180)
    bars2 = ax2.bar(["1", "2", "3", "4", "5"], pcts, color=colors, width=0.58)
    ax2.set_ylim(0, max(pcts + [10]) * 1.18)
    ax2.set_xlabel("Puntuación en escala Likert (1 = Total desacuerdo, 5 = Total acuerdo)")
    ax2.set_ylabel("Porcentaje de respuestas (%)")
    ax2.set_title("Distribución general de satisfacción estudiantil")
    ax2.grid(axis="y", linestyle=":", alpha=0.5)
    for bar, pct, cnt in zip(bars2, pcts, counts):
        ax2.text(
            bar.get_x() + bar.get_width() / 2,
            pct + 1.2,
            f"{pct:.1f}%\n(n={cnt})",
            ha="center",
            va="bottom",
            fontsize=8.5,
            fontweight="bold",
        )
    fig2.tight_layout()
    chart2 = output_dir / "grafica_distribucion_likert.png"
    fig2.savefig(chart2)
    plt.close(fig2)

    return chart1, chart2


def write_report(
    responses: list[dict[str, object]],
    dim_stats: list[tuple[str, dict[str, float]]],
    overall: dict[str, float],
    output_dir: Path,
) -> Path:
    n = len(responses)
    lines: list[str] = [
        "# Reporte de Evaluación con Estudiantes — Gas Laws Studio",
        "",
        f"**Respuestas válidas analizadas:** {n} estudiantes"
        + (" *(cumple mínimo de 15)*" if n >= 15 else " *(advertencia: faltan respuestas para alcanzar el mínimo de 15)*"),
        f"**Satisfacción global promedio:** {overall['mean']:.2f} / 5.00 (DE = {overall['stdev']:.2f})",
        f"**Índice de aceptación global (respuestas ≥ 4):** {overall['accept_pct']:.1f} %",
        "",
        "## 1. Tabla de resultados por dimensión",
        "",
        "| Dimensión | Media | Mediana | Desv. Est. | Mín | Máx | Aceptación (≥ 4) |",
        "|-----------|-------|---------|------------|-----|-----|------------------|",
    ]
    for name, st in dim_stats:
        lines.append(
            f"| {name} | {st['mean']:.2f} | {st['median']:.2f} | {st['stdev']:.2f} "
            f"| {st['min']:.1f} | {st['max']:.1f} | {st['accept_pct']:.1f} % |"
        )

    lines.extend(
        [
            "",
            "## 2. Gráficas generadas",
            "- `grafica_aceptacion_dimensiones.png`",
            "- `grafica_distribucion_likert.png`",
            "",
            "## 3. Análisis de aceptación y áreas de mejora prioritarias",
        ]
    )

    sorted_dims = sorted(dim_stats, key=lambda pair: pair[1]["mean"])
    lowest_name, lowest_st = sorted_dims[0]
    highest_name, highest_st = sorted_dims[-1]
    lines.append(
        f"- **Fortaleza principal:** *{highest_name}* obtuvo la valoración más alta ({highest_st['mean']:.2f} / 5.00)."
    )
    lines.append(
        f"- **Área de oportunidad prioritaria:** *{lowest_name}* registró el menor promedio ({lowest_st['mean']:.2f} / 5.00)."
    )
    below_threshold = [name for name, st in dim_stats if st["mean"] < 4.0]
    if below_threshold:
        lines.append(
            f"- **Dimensiones por debajo del umbral de 4.0:** {', '.join(below_threshold)}."
        )
    else:
        lines.append(
            "- Todas las dimensiones evaluadas superaron el umbral de aceptación institucional (≥ 4.0 / 5.0)."
        )

    lines.extend(["", "## 4. Comentarios y sugerencias recopiladas", ""])
    for r in responses:
        rid = r["id"]
        pos = r["com_positivo"]
        mej = r["com_mejora"]
        sug = r["sugerencias"]
        if pos or mej or sug:
            lines.append(f"- **{rid}:** Positivo: _{pos or 'N/A'}_ | Mejora: _{mej or 'N/A'}_ | Sugerencia: _{sug or 'N/A'}_")

    report_path = output_dir / "reporte_resultados_encuestas.md"
    report_path.write_text("\n".join(lines) + "\n", encoding="utf-8")
    return report_path


def main() -> int:
    default_csv = Path(__file__).parent / "plantilla_resultados_15_estudiantes.csv"
    csv_path = Path(sys.argv[1]) if len(sys.argv) > 1 else default_csv

    if not csv_path.exists():
        print(f"Error: no se encontró el archivo {csv_path}")
        return 1

    responses = load_real_responses(csv_path)
    if not responses:
        print(
            "Estado: 0 respuestas reales registradas en "
            f"{csv_path.name}.\n"
            "No se generan gráficas ni estadísticas ficticias. Captura las "
            "encuestas reales de los 15 estudiantes y vuelve a ejecutar este script."
        )
        return 0

    dim_stats: list[tuple[str, dict[str, float]]] = []
    all_raw_scores: list[int] = []
    for _, (label, items) in DIMENSIONES.items():
        dim_vals: list[float] = []
        for r in responses:
            scores: dict[str, int] = r["scores"]  # type: ignore[assignment]
            for it in items:
                dim_vals.append(float(scores[it]))
                all_raw_scores.append(scores[it])
        dim_stats.append((label, summarize(dim_vals)))

    overall = summarize([float(s) for s in all_raw_scores])
    out_dir = csv_path.parent
    chart1, chart2 = generate_charts(dim_stats, all_raw_scores, out_dir)
    report = write_report(responses, dim_stats, overall, out_dir)

    print(f"Análisis completado con {len(responses)} respuestas reales.")
    print(f"Media global: {overall['mean']:.2f}/5.00 | Aceptación (≥4): {overall['accept_pct']:.1f}%")
    print(f"Archivos generados:\n - {report}\n - {chart1}\n - {chart2}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
