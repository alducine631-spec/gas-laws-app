#!/usr/bin/env python3
"""Genera el Documento Técnico profesional en PDF de Gas Laws Studio.

Uso:
    .venv/bin/python docs/generar_documento_tecnico.py

Produce:
    docs/Documento_Tecnico_Gas_Laws.pdf

Nota de integridad:
- Los campos institucionales no proporcionados (materia, integrantes, docente)
  permanecen como marcadores explícitos editables en `PORTADA_CONFIG`.
- Las pruebas técnicas reflejan únicamente ejecuciones reales verificadas
  (72/72 pruebas automatizadas aprobadas, 0 hallazgos en `flutter analyze`).
- La evaluación con 15 estudiantes no inventa respuestas; si en el futuro se
  capturan encuestas reales en `docs/evaluacion_usuarios/plantilla_resultados_15_estudiantes.csv`
  y se ejecuta `analizar_encuestas.py`, este script las integra automáticamente.
"""

from __future__ import annotations

import os
from pathlib import Path

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
from reportlab.graphics.shapes import Drawing, Line, Polygon, Rect, String
from reportlab.lib import colors
from reportlab.lib.enums import TA_CENTER, TA_JUSTIFY, TA_LEFT
from reportlab.lib.pagesizes import letter
from reportlab.lib.styles import ParagraphStyle, getSampleStyleSheet
from reportlab.lib.units import cm, inch
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.platypus import (
    Image,
    KeepTogether,
    PageBreak,
    Paragraph,
    SimpleDocTemplate,
    Spacer,
    Table,
    TableStyle,
)

# ---------------------------------------------------------------------------
# Configuración editable de portada (NO inventar datos faltantes)
# ---------------------------------------------------------------------------
PORTADA_CONFIG: dict[str, str] = {
    "institucion": "Universidad Veracruzana",
    "facultad": "Facultad de Ciencias Químicas",
    "materia": "[Por completar: Nombre de la Experiencia Educativa / Materia]",
    "actividad": (
        "Desarrollo de una Aplicación Móvil para la Resolución y Simulación "
        "de las Leyes de los Gases y la Ecuación de Van der Waals"
    ),
    "subtitulo": "Documento Técnico de Ingeniería de Software — Gas Laws Studio (Android)",
    "integrantes": "[Por completar: Integrantes del equipo]",
    "docente": "[Por completar: Nombre del docente]",
    "fecha": "25 de noviembre de 2026",
}

ROOT_DIR = Path(__file__).resolve().parent.parent
DOCS_DIR = ROOT_DIR / "docs"
EVIDENCIAS_DIR = DOCS_DIR / "evidencias"
EVAL_DIR = DOCS_DIR / "evaluacion_usuarios"
OUTPUT_PDF = DOCS_DIR / "Documento_Tecnico_Gas_Laws.pdf"
TECH_CHART_PATH = DOCS_DIR / "_chart_pruebas_tecnicas.png"

# Paleta científica coherente con la identidad visual de la aplicación
NAVY = colors.HexColor("#0F3D5E")
TEAL = colors.HexColor("#0D8A9E")
AMBER = colors.HexColor("#D97706")
ICE = colors.HexColor("#F4F7FA")
BORDER = colors.HexColor("#CBD5E1")
INK = colors.HexColor("#102A43")
MUTED = colors.HexColor("#486581")
SUCCESS = colors.HexColor("#15803D")
SUCCESS_BG = colors.HexColor("#ECFDF3")
WARN_BG = colors.HexColor("#FFFBEB")


def register_unicode_fonts() -> None:
    """Registra la familia DejaVuSans (cobertura completa Unicode y matemática)."""
    ttf_dir = Path(matplotlib.get_data_path()) / "fonts" / "ttf"
    fonts = {
        "AppSans": ttf_dir / "DejaVuSans.ttf",
        "AppSans-Bold": ttf_dir / "DejaVuSans-Bold.ttf",
        "AppSans-Oblique": ttf_dir / "DejaVuSans-Oblique.ttf",
        "AppSans-BoldOblique": ttf_dir / "DejaVuSans-BoldOblique.ttf",
        "AppMono": ttf_dir / "DejaVuSansMono.ttf",
    }
    for name, path in fonts.items():
        if not path.exists():
            raise FileNotFoundError(f"Fuente requerida no encontrada: {path}")
        pdfmetrics.registerFont(TTFont(name, str(path)))

    pdfmetrics.registerFontFamily(
        "AppSans",
        normal="AppSans",
        bold="AppSans-Bold",
        italic="AppSans-Oblique",
        boldItalic="AppSans-BoldOblique",
    )


def build_styles() -> dict[str, ParagraphStyle]:
    base = getSampleStyleSheet()
    return {
        "cover_inst": ParagraphStyle(
            "cover_inst",
            parent=base["Normal"],
            fontName="AppSans-Bold",
            fontSize=15,
            leading=20,
            textColor=colors.white,
            alignment=TA_CENTER,
        ),
        "cover_fac": ParagraphStyle(
            "cover_fac",
            parent=base["Normal"],
            fontName="AppSans",
            fontSize=12,
            leading=16,
            textColor=colors.HexColor("#E0F2FE"),
            alignment=TA_CENTER,
        ),
        "cover_title": ParagraphStyle(
            "cover_title",
            parent=base["Title"],
            fontName="AppSans-Bold",
            fontSize=19,
            leading=25,
            textColor=NAVY,
            alignment=TA_CENTER,
            spaceBefore=16,
            spaceAfter=10,
        ),
        "cover_sub": ParagraphStyle(
            "cover_sub",
            parent=base["Normal"],
            fontName="AppSans",
            fontSize=11,
            leading=16,
            textColor=TEAL,
            alignment=TA_CENTER,
            spaceAfter=22,
        ),
        "h1": ParagraphStyle(
            "h1",
            parent=base["Heading1"],
            fontName="AppSans-Bold",
            fontSize=14.5,
            leading=19,
            textColor=NAVY,
            spaceBefore=14,
            spaceAfter=8,
            keepWithNext=True,
        ),
        "h2": ParagraphStyle(
            "h2",
            parent=base["Heading2"],
            fontName="AppSans-Bold",
            fontSize=11.5,
            leading=15.5,
            textColor=TEAL,
            spaceBefore=10,
            spaceAfter=5,
            keepWithNext=True,
        ),
        "body": ParagraphStyle(
            "body",
            parent=base["Normal"],
            fontName="AppSans",
            fontSize=9.6,
            leading=14.2,
            textColor=INK,
            alignment=TA_JUSTIFY,
            spaceAfter=6,
        ),
        "bullet": ParagraphStyle(
            "bullet",
            parent=base["Normal"],
            fontName="AppSans",
            fontSize=9.4,
            leading=13.8,
            textColor=INK,
            leftIndent=14,
            firstLineIndent=-9,
            spaceAfter=3.5,
        ),
        "code": ParagraphStyle(
            "code",
            parent=base["Normal"],
            fontName="AppMono",
            fontSize=8.0,
            leading=11.2,
            textColor=INK,
            backColor=ICE,
            borderColor=BORDER,
            borderWidth=0.6,
            borderPadding=7,
            spaceAfter=8,
        ),
        "cell": ParagraphStyle(
            "cell",
            parent=base["Normal"],
            fontName="AppSans",
            fontSize=8.2,
            leading=11.2,
            textColor=INK,
            alignment=TA_LEFT,
        ),
        "cell_bold": ParagraphStyle(
            "cell_bold",
            parent=base["Normal"],
            fontName="AppSans-Bold",
            fontSize=8.2,
            leading=11.2,
            textColor=INK,
            alignment=TA_LEFT,
        ),
        "cell_header": ParagraphStyle(
            "cell_header",
            parent=base["Normal"],
            fontName="AppSans-Bold",
            fontSize=8.3,
            leading=11.0,
            textColor=colors.white,
            alignment=TA_LEFT,
        ),
        "caption": ParagraphStyle(
            "caption",
            parent=base["Normal"],
            fontName="AppSans-Oblique",
            fontSize=8.2,
            leading=11.0,
            textColor=MUTED,
            alignment=TA_CENTER,
            spaceBefore=3,
            spaceAfter=8,
        ),
        "callout": ParagraphStyle(
            "callout",
            parent=base["Normal"],
            fontName="AppSans",
            fontSize=9.0,
            leading=13.2,
            textColor=INK,
            alignment=TA_JUSTIFY,
        ),
        "apa": ParagraphStyle(
            "apa",
            parent=base["Normal"],
            fontName="AppSans",
            fontSize=9.1,
            leading=13.8,
            textColor=INK,
            leftIndent=20,
            firstLineIndent=-20,
            spaceAfter=6,
            alignment=TA_JUSTIFY,
        ),
    }


def make_table(
    headers: list[str],
    rows: list[list[str]],
    col_widths: list[float],
    styles: dict[str, ParagraphStyle],
) -> Table:
    data = [[Paragraph(h, styles["cell_header"]) for h in headers]]
    for row in rows:
        data.append([Paragraph(col, styles["cell"]) for col in row])

    table = Table(data, colWidths=col_widths, repeatRows=1)
    table.setStyle(
        TableStyle(
            [
                ("BACKGROUND", (0, 0), (-1, 0), NAVY),
                ("ROWBACKGROUNDS", (0, 1), (-1, -1), [colors.white, ICE]),
                ("GRID", (0, 0), (-1, -1), 0.45, BORDER),
                ("VALIGN", (0, 0), (-1, -1), "TOP"),
                ("LEFTPADDING", (0, 0), (-1, -1), 6),
                ("RIGHTPADDING", (0, 0), (-1, -1), 6),
                ("TOPPADDING", (0, 0), (-1, -1), 5),
                ("BOTTOMPADDING", (0, 0), (-1, -1), 5),
            ]
        )
    )
    return table


def make_callout(
    title: str,
    body: str,
    styles: dict[str, ParagraphStyle],
    bg_color: colors.Color = ICE,
    accent: colors.Color = TEAL,
) -> Table:
    content = Paragraph(f"<b>{title}</b><br/>{body}", styles["callout"])
    tbl = Table([[content]], colWidths=[16.6 * cm])
    tbl.setStyle(
        TableStyle(
            [
                ("BACKGROUND", (0, 0), (-1, -1), bg_color),
                ("LINEBEFORE", (0, 0), (0, -1), 3.2, accent),
                ("BOX", (0, 0), (-1, -1), 0.5, BORDER),
                ("LEFTPADDING", (0, 0), (-1, -1), 10),
                ("RIGHTPADDING", (0, 0), (-1, -1), 10),
                ("TOPPADDING", (0, 0), (-1, -1), 7),
                ("BOTTOMPADDING", (0, 0), (-1, -1), 7),
            ]
        )
    )
    return tbl


def build_architecture_diagram() -> Drawing:
    """Diagrama vectorial de Clean Architecture (Presentation, Domain, Data, Core)."""
    d = Drawing(470, 188)

    def box(x: float, y: float, w: float, h: float, fill: colors.Color, title: str, sub: str) -> None:
        d.add(Rect(x, y, w, h, rx=7, ry=7, fillColor=fill, strokeColor=NAVY, strokeWidth=0.9))
        d.add(String(x + w / 2, y + h - 16, title, textAnchor="middle", fontName="AppSans-Bold", fontSize=8.0, fillColor=colors.white))
        d.add(String(x + w / 2, y + h - 30, sub, textAnchor="middle", fontName="AppSans", fontSize=6.1, fillColor=colors.HexColor("#E2E8F0")))

    def arrow(x1: float, y1: float, x2: float, y2: float) -> None:
        d.add(Line(x1, y1, x2, y2, strokeColor=NAVY, strokeWidth=1.2))
        if y2 < y1:
            d.add(Polygon([x2, y2, x2 - 3.5, y2 + 6, x2 + 3.5, y2 + 6], fillColor=NAVY, strokeColor=NAVY))
        elif x2 > x1:
            d.add(Polygon([x2, y2, x2 - 6, y2 - 3.5, x2 - 6, y2 + 3.5], fillColor=NAVY, strokeColor=NAVY))
        elif x2 < x1:
            d.add(Polygon([x2, y2, x2 + 6, y2 - 3.5, x2 + 6, y2 + 3.5], fillColor=NAVY, strokeColor=NAVY))

    # Composition root
    box(115, 144, 240, 38, colors.HexColor("#1E3A5F"), "Composition Root (lib/app)", "GasLawsApp • AppDependencies (DI) • AppRouter")

    # Presentation, Domain & Data
    box(8, 74, 144, 46, TEAL, "Presentation (Material 3)", "9 Pantallas • 7 Widgets • Controladores")
    box(164, 74, 142, 46, NAVY, "Domain (100% Dart puro)", "6 Casos de Uso • Entidades • Contratos")
    box(318, 74, 144, 46, colors.HexColor("#334155"), "Data (Repositorios)", "12 Gases CRC • SharedPreferences")

    # Core
    box(14, 8, 442, 42, colors.HexColor("#B45309"), "Core (100% Dart puro — sin dependencias de UI)", "PhysicalConstants (SI 2019) • UnitConverter • PhysicsValidator • HybridRootFinder • GasLawException")

    # Arrows
    arrow(175, 144, 80, 120)
    arrow(235, 144, 235, 120)
    arrow(295, 144, 390, 120)
    arrow(152, 97, 164, 97)
    arrow(318, 97, 306, 97)
    arrow(80, 74, 145, 50)
    arrow(235, 74, 235, 50)
    arrow(390, 74, 325, 50)
    return d


def generate_technical_tests_chart() -> Path:
    """Genera una gráfica real de las 72 pruebas automatizadas verificadas."""
    categories = [
        "Unitarias — Van der Waals",
        "Unitarias — 5 Leyes ideales",
        "Unitarias — Core y Datos",
        "Interfaz / Adaptabilidad UI",
        "Integración (capas)",
        "Humo aplicación raíz",
    ]
    counts = [12, 24, 23, 9, 3, 1]
    palette = ["#6D28D9", "#0F3D5E", "#0D8A9E", "#15803D", "#D97706", "#486581"]

    fig, ax = plt.subplots(figsize=(7.6, 3.6), dpi=200)
    y_pos = list(range(len(categories)))
    bars = ax.barh(y_pos, counts, color=palette, height=0.6)
    ax.set_yticks(y_pos)
    ax.set_yticklabels(categories, fontsize=8.8)
    ax.invert_yaxis()
    ax.set_xlim(0, 31)
    ax.set_xlabel("Número de casos de prueba automatizados (100 % aprobados)", fontsize=8.8)
    ax.set_title("Distribución real de las 72 pruebas técnicas verificadas (ISO/IEC/IEEE 29119)", fontsize=9.8, fontweight="bold", color="#102A43")
    ax.grid(axis="x", linestyle=":", alpha=0.55)
    for bar, count in zip(bars, counts):
        label_word = "aprobada" if count == 1 else "aprobadas"
        ax.text(
            count + 0.5,
            bar.get_y() + bar.get_height() / 2,
            f"{count} {label_word}",
            va="center",
            fontsize=8.3,
            fontweight="bold",
            color="#102A43",
        )
    fig.tight_layout()
    fig.savefig(TECH_CHART_PATH)
    plt.close(fig)
    return TECH_CHART_PATH


def make_screenshot_pair(
    img1_name: str,
    cap1: str,
    img2_name: str,
    cap2: str,
    styles: dict[str, ParagraphStyle],
) -> KeepTogether:
    """Maqueta dos capturas reales lado a lado con marco limpio y pies de figura."""
    img_w = 6.7 * cm
    # Relación original 824 x 1830 -> ~14.88 cm; usamos altura cómoda ~13.6 cm
    img_h = img_w * (1830.0 / 824.0) * 0.92
    img_w_adj = img_h * (824.0 / 1830.0)

    p1 = EVIDENCIAS_DIR / img1_name
    p2 = EVIDENCIAS_DIR / img2_name

    def framed_image(path: Path) -> Table:
        im = Image(str(path), width=img_w_adj, height=img_h)
        frame = Table([[im]], colWidths=[img_w_adj + 4])
        frame.setStyle(
            TableStyle(
                [
                    ("BOX", (0, 0), (-1, -1), 0.7, BORDER),
                    ("LEFTPADDING", (0, 0), (-1, -1), 2),
                    ("RIGHTPADDING", (0, 0), (-1, -1), 2),
                    ("TOPPADDING", (0, 0), (-1, -1), 2),
                    ("BOTTOMPADDING", (0, 0), (-1, -1), 2),
                    ("ALIGN", (0, 0), (-1, -1), "CENTER"),
                ]
            )
        )
        return frame

    grid = Table(
        [
            [framed_image(p1), framed_image(p2)],
            [Paragraph(cap1, styles["caption"]), Paragraph(cap2, styles["caption"])],
        ],
        colWidths=[8.2 * cm, 8.2 * cm],
    )
    grid.setStyle(
        TableStyle(
            [
                ("ALIGN", (0, 0), (-1, -1), "CENTER"),
                ("VALIGN", (0, 0), (-1, -1), "TOP"),
                ("LEFTPADDING", (0, 0), (-1, -1), 4),
                ("RIGHTPADDING", (0, 0), (-1, -1), 4),
                ("TOPPADDING", (0, 0), (-1, -1), 2),
                ("BOTTOMPADDING", (0, 0), (-1, -1), 2),
            ]
        )
    )
    return KeepTogether([grid, Spacer(1, 6)])


def draw_header_footer(canvas, doc) -> None:
    """Dibuja encabezado y pie de página en todas las páginas posteriores a la portada."""
    page_num = canvas.getPageNumber()
    if page_num == 1:
        return
    canvas.saveState()
    width, height = letter
    # Header
    canvas.setStrokeColor(BORDER)
    canvas.setLineWidth(0.6)
    canvas.line(2.2 * cm, height - 1.55 * cm, width - 2.2 * cm, height - 1.55 * cm)
    canvas.setFont("AppSans-Bold", 7.8)
    canvas.setFillColor(NAVY)
    canvas.drawString(2.2 * cm, height - 1.38 * cm, "Gas Laws Studio — Documento Técnico")
    canvas.setFont("AppSans", 7.8)
    canvas.setFillColor(MUTED)
    canvas.drawRightString(width - 2.2 * cm, height - 1.38 * cm, "Universidad Veracruzana • Facultad de Ciencias Químicas")

    # Footer
    canvas.line(2.2 * cm, 1.55 * cm, width - 2.2 * cm, 1.55 * cm)
    canvas.setFont("AppSans", 7.8)
    canvas.setFillColor(MUTED)
    canvas.drawString(2.2 * cm, 1.15 * cm, "Leyes de los Gases y Ecuación de Van der Waals (Android APK)")
    canvas.setFont("AppSans-Bold", 7.8)
    canvas.setFillColor(NAVY)
    canvas.drawRightString(width - 2.2 * cm, 1.15 * cm, f"Página {page_num}")
    canvas.restoreState()


def build_pdf() -> None:
    register_unicode_fonts()
    styles = build_styles()
    tech_chart = generate_technical_tests_chart()

    doc = SimpleDocTemplate(
        str(OUTPUT_PDF),
        pagesize=letter,
        leftMargin=2.2 * cm,
        rightMargin=2.2 * cm,
        topMargin=2.1 * cm,
        bottomMargin=2.0 * cm,
        title="Documento Técnico — Gas Laws Studio",
        author="Universidad Veracruzana — Facultad de Ciencias Químicas",
    )

    story: list = []

    # =========================================================================
    # 1. PORTADA
    # =========================================================================
    banner = Table(
        [
            [Paragraph(PORTADA_CONFIG["institucion"].upper(), styles["cover_inst"])],
            [Paragraph(PORTADA_CONFIG["facultad"], styles["cover_fac"])],
        ],
        colWidths=[16.6 * cm],
    )
    banner.setStyle(
        TableStyle(
            [
                ("BACKGROUND", (0, 0), (-1, -1), NAVY),
                ("TOPPADDING", (0, 0), (-1, 0), 18),
                ("BOTTOMPADDING", (0, 0), (-1, 0), 4),
                ("TOPPADDING", (0, 1), (-1, 1), 2),
                ("BOTTOMPADDING", (0, 1), (-1, 1), 18),
                ("ALIGN", (0, 0), (-1, -1), "CENTER"),
            ]
        )
    )
    story.append(Spacer(1, 0.6 * cm))
    story.append(banner)
    story.append(Spacer(1, 1.5 * cm))
    story.append(Paragraph(PORTADA_CONFIG["actividad"], styles["cover_title"]))
    story.append(Paragraph(PORTADA_CONFIG["subtitulo"], styles["cover_sub"]))

    # Línea decorativa cian
    accent_bar = Table([[""]], colWidths=[6.0 * cm], rowHeights=[3.2])
    accent_bar.setStyle(TableStyle([("BACKGROUND", (0, 0), (-1, -1), TEAL)]))
    story.append(accent_bar)
    story.append(Spacer(1, 1.4 * cm))

    meta_rows = [
        ["Institución", PORTADA_CONFIG["institucion"]],
        ["Entidad académica", PORTADA_CONFIG["facultad"]],
        ["Materia / Experiencia Educativa", PORTADA_CONFIG["materia"]],
        ["Nombre de la actividad", PORTADA_CONFIG["actividad"]],
        ["Integrantes del equipo", PORTADA_CONFIG["integrantes"]],
        ["Docente", PORTADA_CONFIG["docente"]],
        ["Fecha", PORTADA_CONFIG["fecha"]],
    ]
    meta_table = Table(
        [
            [Paragraph(f"<b>{k}</b>", styles["cell_bold"]), Paragraph(v, styles["cell"])]
            for k, v in meta_rows
        ],
        colWidths=[5.4 * cm, 11.2 * cm],
    )
    meta_table.setStyle(
        TableStyle(
            [
                ("ROWBACKGROUNDS", (0, 0), (-1, -1), [colors.white, ICE]),
                ("BOX", (0, 0), (-1, -1), 0.8, NAVY),
                ("INNERGRID", (0, 0), (-1, -1), 0.4, BORDER),
                ("VALIGN", (0, 0), (-1, -1), "MIDDLE"),
                ("LEFTPADDING", (0, 0), (-1, -1), 10),
                ("RIGHTPADDING", (0, 0), (-1, -1), 10),
                ("TOPPADDING", (0, 0), (-1, -1), 8),
                ("BOTTOMPADDING", (0, 0), (-1, -1), 8),
            ]
        )
    )
    story.append(meta_table)
    story.append(Spacer(1, 1.8 * cm))
    story.append(
        make_callout(
            "Resumen técnico del entregable",
            "Plataforma objetivo: Android (APK instalable, minSdk 24, targetSdk 36) • "
            "Tecnología: Flutter 3.50.1 / Dart 3.14.0 (sin React/React Native) • "
            "Arquitectura: Clean Architecture + SOLID • Calidad y pruebas: ISO/IEC 25010 e "
            "ISO/IEC/IEEE 29119 (72/72 pruebas automatizadas aprobadas, 0 advertencias de análisis estático).",
            styles,
            bg_color=ICE,
            accent=NAVY,
        )
    )
    story.append(PageBreak())

    # =========================================================================
    # 2. INTRODUCCIÓN
    # =========================================================================
    story.append(Paragraph("1. Introducción", styles["h1"]))
    story.append(
        Paragraph(
            "El estudio cuantitativo del comportamiento de los gases constituye uno de los pilares de la "
            "fisicoquímica, la termodinámica y la ingeniería química moderna. Desde las leyes empíricas clásicas "
            "de Boyle (relación inversa presión-volumen a temperatura constante), Charles (dilatación térmica "
            "isobárica) y Gay-Lussac (variación isocórica de presión con temperatura), hasta su unificación en "
            "la ley combinada y la ecuación de estado de los gases ideales (P·V = n·R·T), estos modelos permiten "
            "predecir estados de equilibrio, dimensionar equipos y analizar procesos energéticos.",
            styles["body"],
        )
    )
    story.append(
        Paragraph(
            "En la industria química, petroquímica, farmacéutica y energética, los gases rara vez operan "
            "exclusivamente a bajas presiones y altas temperaturas. En sistemas de compresión, transporte de "
            "gases industriales (CO₂, N₂, O₂, NH₃, CH₄), reactores catalíticos, almacenamiento criogénico y "
            "diseño de recipientes a presión, las fuerzas de atracción intermolecular y el volumen finito de las "
            "moléculas producen desviaciones significativas respecto al comportamiento ideal. Para describir tales "
            "regímenes, Johannes Diderik van der Waals formuló en 1873 la ecuación de estado cúbica "
            "(P + a·(n/V)²)·(V − n·b) = n·R·T, incorporando el parámetro atractivo a y el covolumen excluido b.",
            styles["body"],
        )
    )
    story.append(
        Paragraph(
            "En el ámbito universitario, la resolución manual de problemas termodinámicos suele enfrentar errores "
            "recurrentes: operar directamente en grados Celsius en lugar de Kelvin, mezclar unidades incompatibles "
            "(atm, bar, kPa, mmHg, L, mL, m³), utilizar valores inadecuados de la constante universal R y la "
            "dificultad algebraica de despejar el volumen V o la cantidad de sustancia n en la ecuación cúbica "
            "de Van der Waals, especialmente cerca o por debajo de la temperatura crítica (T < Tc). Disponer de "
            "una herramienta móvil diseñada bajo criterios formales de Ingeniería de Software —capaz de calcular "
            "con rigor matemático, validar restricciones físicas y mostrar cada paso del procedimiento— fortalece "
            "tanto el aprendizaje conceptual como la verificación técnica en prácticas de laboratorio.",
            styles["body"],
        )
    )

    # =========================================================================
    # 3. OBJETIVO DE LA APLICACIÓN
    # =========================================================================
    story.append(Paragraph("2. Objetivo de la aplicación", styles["h1"]))
    story.append(Paragraph("2.1 Objetivo general", styles["h2"]))
    story.append(
        Paragraph(
            "Analizar, diseñar, desarrollar, probar y documentar una aplicación móvil Android funcional, modular "
            "y matemáticamente rigurosa (<b>Gas Laws Studio</b>) para resolver y simular problemas de las cinco "
            "leyes clásicas de los gases y de la ecuación de Van der Waals, presentando conversiones automáticas "
            "de unidades, validaciones físicas estrictas y el procedimiento matemático dinámico paso a paso.",
            styles["body"],
        )
    )
    story.append(Paragraph("2.2 Objetivos específicos", styles["h2"]))
    for obj in [
        "Implementar seis módulos de cálculo independientes (Boyle, Charles, Gay-Lussac, Ley Combinada, Gases Ideales y Van der Waals) con despeje automático de la variable desconocida.",
        "Garantizar la exactitud termodinámica mediante conversión obligatoria a escala Kelvin (T > 0 K), normalización interna al Sistema Internacional (Pa, m³, K, mol) y constante universal R exacta (CODATA SI 2019).",
        "Desarrollar un motor numérico salvaguardado (aislamiento de intervalos por derivada + Newton-Raphson con respaldo de Bisección) para resolver V y n en Van der Waals, detectando regiones subcríticas (T < Tc) con múltiples raíces reales.",
        "Incluir una biblioteca verificada de 12 gases reales (CRC Handbook of Chemistry and Physics) junto con un modo de ingreso manual de constantes a y b en múltiples sistemas de unidades.",
        "Aplicar Clean Architecture, principios SOLID, control de versiones Git y pruebas automatizadas en tres niveles (unitarias, integración e interfaz) alineadas con ISO/IEC 25010 e ISO/IEC/IEEE 29119.",
        "Preparar un instrumento digital estructurado y herramientas reproducibles para evaluar la aceptación con al menos 15 estudiantes universitarios seleccionados aleatoriamente.",
    ]:
        story.append(Paragraph(f"• {obj}", styles["bullet"]))

    # =========================================================================
    # 4. DESARROLLO DE LA APLICACIÓN
    # =========================================================================
    story.append(Paragraph("3. Desarrollo de la aplicación", styles["h1"]))

    story.append(Paragraph("3.1 Tecnología seleccionada y entorno verificado", styles["h2"]))
    story.append(
        Paragraph(
            "Cumpliendo la restricción de no emplear React, React Native ni derivados, se seleccionó "
            "<b>Flutter 3.50.1 con Dart 3.14.0</b> frente a Kotlin con Jetpack Compose. La elección se fundamenta "
            "en cuatro criterios de ingeniería: (1) compilación nativa ARM para Android (APK instalable) con "
            "portabilidad inmediata a otras plataformas desde un solo código fuente; (2) soporte completo de POO "
            "y tipos modernos en Dart 3 (abstract interface class, sealed class, Sound Null Safety) que permite "
            "aislar 100 % las capas Core y Domain sin importar librerías gráficas; (3) ejecución ultrarrápida de "
            "pruebas unitarias, de integración y de interfaz en modo headless; y (4) motor gráfico propio "
            "consistente para fórmulas y tarjetas Material 3.",
            styles["body"],
        )
    )
    story.append(
        make_table(
            ["Componente", "Versión verificada", "Función en el proyecto"],
            [
                ["Flutter SDK / Dart SDK", "3.50.1 (stable) / 3.14.0", "Framework móvil Android, motor Material 3 y pruebas automatizadas."],
                ["OpenJDK", "17.0.21.1 (Homebrew)", "Compilación Gradle 9.5.0 y Android Gradle Plugin (AGP) 9.3.1."],
                ["Android SDK", "Platform 36, Build-Tools 36.0.0, Platform-Tools 37.0.3", "Empaquetado nativo APK (minSdk 24, targetSdk 36)."],
                ["material_ui", "^1.1.0 (Runtime)", "Biblioteca oficial de componentes Material 3 en Flutter 3.50."],
                ["flutter_lints / flutter_test", "^6.0.0 / SDK (Dev)", "Análisis estático estricto y suite de pruebas en 3 niveles."],
                ["Git", "Rama main (commits por fase)", "Control de versiones incremental y trazabilidad de cambios."],
            ],
            [4.5 * cm, 4.7 * cm, 7.4 * cm],
            styles,
        )
    )
    story.append(Spacer(1, 6))
    story.append(
        make_callout(
            "Política de cero dependencias innecesarias",
            "Al evaluar paquetes externos como shared_preferences 2.5.6 mediante análisis previo (--dry-run), "
            "se comprobó que introducía 29 dependencias transitivas (incluyendo jni y requisitos nativos). En su "
            "lugar, se retiró cupertino_icons y se implementó una interfaz propia KeyValueStorage conectada "
            "mediante MethodChannel al almacenamiento nativo Android SharedPreferences (Context.MODE_PRIVATE), "
            "reduciendo la superficie de mantenimiento y eliminando dependencias superfluas.",
            styles,
        )
    )

    story.append(Paragraph("3.2 Arquitectura de software y estructura del proyecto", styles["h2"]))
    story.append(
        Paragraph(
            "La aplicación implementa <b>Clean Architecture</b> con cuatro capas desacopladas y una raíz de "
            "composición explícita (lib/app/di.dart). La verificación estática confirmó <b>cero importaciones de "
            "Flutter/UI</b> dentro de lib/core/ y lib/domain/, y <b>cero lógica matemática</b> dentro de "
            "lib/presentation/screens/ y lib/presentation/widgets/.",
            styles["body"],
        )
    )
    story.append(KeepTogether([build_architecture_diagram(), Paragraph("Figura A. Arquitectura en capas y dirección de dependencias de Gas Laws Studio.", styles["caption"])]))

    story.append(
        Paragraph(
            "gas_laws_app/<br/>"
            "├── lib/main.dart &amp; lib/app/ (app.dart, di.dart, router.dart)<br/>"
            "├── lib/core/ (constants/, converters/, errors/, math/, validators/) — 100 % Dart puro<br/>"
            "├── lib/domain/ (entities/, repositories/, usecases/ [6 leyes + biblioteca + historial]) — 100 % Dart puro<br/>"
            "├── lib/data/ (datasources/, models/, repositories/) — 12 gases CRC + historial local<br/>"
            "├── lib/presentation/ (controllers/, screens/ [9 pantallas], states/, theme/, widgets/ [7])<br/>"
            "├── android/.../MainActivity.kt (puente nativo SharedPreferences MODE_PRIVATE)<br/>"
            "├── test/ (unit/ [11 suites], integration/ [1 suite], widget/ [3 suites])<br/>"
            "└── docs/ (arquitectura, UML, oráculos, 10 evidencias, kit 15 estudiantes, PDF)",
            styles["code"],
        )
    )

    story.append(Paragraph("3.3 Clases principales y responsabilidades (Principio SRP)", styles["h2"]))
    story.append(
        make_table(
            ["Capa", "Clase / Componente", "Responsabilidad única"],
            [
                ["Core", "PhysicalConstants", "Define R exacta SI 2019 (8.31446261815324 Pa·m³/(mol·K)), 273.15 K y factores de conversión."],
                ["Core", "UnitConverter", "Centraliza toda conversión reversible hacia/desde SI canónico (Pa, m³, K, mol, a, b) y calcula R compatible."],
                ["Core", "PhysicsValidator", "Valida finitud, positividad, T > 0 K, incógnita única, divisor ≠ 0 y restricción de covolumen V > n·b."],
                ["Core", "HybridRootFinder", "Aísla intervalos monótonos por derivada y ejecuta Newton-Raphson salvaguardado con Bisección, registrando iteraciones."],
                ["Core", "GasLawException (sealed)", "Modela 6 errores tipados (formato, incógnita, cero absoluto, dominio físico, división por cero, convergencia)."],
                ["Domain", "CalculateBoyle / Charles / GayLussac / Combined / IdealGas / VanDerWaalsUseCase", "Seis casos de uso independientes que ejecutan cada ley y construyen pasos dinámicos, metadatos y advertencias."],
                ["Domain", "GetGasLibraryUseCase & ManageHistoryUseCase", "Casos de uso de acceso a la biblioteca de gases reales y gestión del historial local."],
                ["Data", "LocalGasDataSource & GasRepositoryImpl", "Provee la tabla verificada de 12 gases reales (CRC Handbook) mapeada a entidades GasSubstance."],
                ["Data", "KeyValueStorage, LocalHistoryDataSource & Impl", "Serializa en JSON hasta 50 cálculos recientes sobre SharedPreferences nativo de Android (o memoria en pruebas)."],
                ["Presentation", "GasCalculatorController, VanDerWaalsController, HistoryController", "Coordinan estado reactivo sellado (CalculationState), validación visual, conversión de (a, b) y persistencia."],
                ["Presentation", "9 Pantallas + 7 Widgets reutilizables", "Interfaz Material 3 adaptativa sin lógica matemática: Bienvenida, Menú, 6 leyes e Historial."],
            ],
            [2.3 * cm, 5.5 * cm, 8.8 * cm],
            styles,
        )
    )
    story.append(Spacer(1, 6))

    story.append(Paragraph("3.4 Fórmulas implementadas y algoritmo numérico de Van der Waals", styles["h2"]))
    story.append(
        make_table(
            ["Módulo", "Ecuación base", "Variables / Despejes", "Condiciones y validaciones"],
            [
                ["1. Boyle", "P₁ · V₁ = P₂ · V₂", "P₁, V₁, P₂, V₂ (4)", "T y n constantes; P, V > 0."],
                ["2. Charles", "V₁ / T₁ = V₂ / T₂", "V₁, T₁, V₂, T₂ (4)", "P y n constantes; V > 0; T > 0 K (°C → K)."],
                ["3. Gay-Lussac", "P₁ / T₁ = P₂ / T₂", "P₁, T₁, P₂, T₂ (4)", "V y n constantes; P > 0; T > 0 K (°C → K)."],
                ["4. Combinada", "(P₁·V₁)/T₁ = (P₂·V₂)/T₂", "P₁, V₁, T₁, P₂, V₂, T₂ (6)", "n constante; P, V > 0; T > 0 K."],
                ["5. Gases Ideales", "P · V = n · R · T", "P, V, n, T (4)", "P, V, n > 0; T > 0 K; R compatible mostrada en vivo."],
                ["6. Van der Waals", "(P + a(n/V)²)(V − nb) = nRT", "P, T (directo); V, n (cúbico)", "a ≥ 0, b ≥ 0, V > n·b; aviso subcrítico si T < Tc."],
            ],
            [2.8 * cm, 4.4 * cm, 3.8 * cm, 5.6 * cm],
            styles,
        )
    )
    story.append(Spacer(1, 6))

    story.append(
        Paragraph(
            "<b>Resolución numérica en Van der Waals:</b> mientras P = [nRT/(V − nb)] − a(n/V)² y "
            "T = [(P + a(n/V)²)(V − nb)]/(nR) se despejan directamente (verificando V > nb y P > 0 estable), "
            "despejar V o n genera ecuaciones polinómicas cúbicas. Para eliminar problemas de escala entre "
            "mililitros y metros cúbicos, el motor formula ambas incógnitas en variables adimensionales:",
            styles["body"],
        )
    )
    story.append(
        Paragraph(
            "• <b>Volumen (V > n·b):</b> se introduce u = V / s con s = max(n·b, nRT/P), obteniendo "
            "F(u) = u³ − c₂·u² + c₁·u − c₀ = 0 sobre (nb/s, u_max). Los ceros reales de la derivada F'(u) = 0 "
            "particionan el dominio en subintervalos monótonos donde se ejecuta Newton-Raphson salvaguardado "
            "con Bisección (tolerancia ≤ 10⁻¹²). Si T &lt; Tc = 8a/(27Rb) y aparecen 3 raíces reales, se selecciona "
            "la raíz mayor (fase gaseosa) y se emite una advertencia termodinámica informando también la fase "
            "líquida y la raíz mecánicamente inestable.",
            styles["bullet"],
        )
    )
    story.append(
        Paragraph(
            "• <b>Cantidad de sustancia (0 &lt; n &lt; V/b):</b> se define la fracción de empaquetamiento "
            "y = n·b/V ∈ (0, 1), obteniendo G(y) = [y³ − y² + α·y − β]/M = 0 donde G(0) &lt; 0 y G(1) &gt; 0 "
            "garantizan analíticamente la existencia de raíz por el Teorema de Bolzano. Se aísla con G'(y) = 0 "
            "y se selecciona la menor densidad (fase gaseosa). En ambos casos se valida el residuo físico "
            "relativo |(P + a(n/V)²)(V − nb) − nRT|/(nRT) &lt; 10⁻⁶ y se tratan exactamente los casos límite "
            "(a = 0 y/o b = 0).",
            styles["bullet"],
        )
    )

    story.append(Paragraph("3.5 Biblioteca verificada de gases reales y conversión de unidades", styles["h2"]))
    story.append(
        Paragraph(
            "Las constantes de biblioteca provienen del <i>CRC Handbook of Chemistry and Physics</i> en unidades "
            "modernas (a en bar·L²/mol², b en L/mol). UnitConverter convierte todas las magnitudes al SI antes de "
            "calcular usando relaciones exactas: 1 atm = 101 325 Pa, 1 bar = 100 000 Pa, 1 kPa = 1 000 Pa, "
            "1 mmHg = 101 325/760 Pa, 1 L = 10⁻³ m³, 1 mL = 10⁻⁶ m³, T[K] = T[°C] + 273.15, "
            "1 bar·L²/mol² = 0.1 Pa·m⁶/mol² y 1 atm·L²/mol² = 0.101325 Pa·m⁶/mol².",
            styles["body"],
        )
    )
    story.append(
        make_table(
            ["Gas", "Fórmula", "a (bar·L²/mol²)", "b (L/mol)", "Gas", "Fórmula", "a (bar·L²/mol²)", "b (L/mol)"],
            [
                ["Helio", "He", "0.0346", "0.0238", "Monóxido de C", "CO", "1.472", "0.0395"],
                ["Hidrógeno", "H₂", "0.2453", "0.02651", "Metano", "CH₄", "2.303", "0.0431"],
                ["Neón", "Ne", "0.208", "0.0167", "Dióxido de C", "CO₂", "3.658", "0.0429"],
                ["Argón", "Ar", "1.355", "0.03201", "Amoníaco", "NH₃", "4.225", "0.03713"],
                ["Nitrógeno", "N₂", "1.370", "0.0387", "Vapor de agua", "H₂O", "5.537", "0.03049"],
                ["Oxígeno", "O₂", "1.382", "0.0319", "Cloro", "Cl₂", "6.343", "0.05422"],
            ],
            [2.20 * cm, 1.80 * cm, 2.50 * cm, 1.80 * cm, 2.20 * cm, 1.80 * cm, 2.50 * cm, 1.80 * cm],
            styles,
        )
    )
    story.append(Spacer(1, 6))

    story.append(Paragraph("3.6 Diseño de interfaz (UI/UX) y validaciones", styles["h2"]))
    story.append(
        Paragraph(
            "La interfaz utiliza Material 3 con paleta científica: Azul Laboratorio (#0F3D5E), Cian Termodinámico "
            "(#0D8A9E), Ámbar Térmico (#D97706) y fondo claro (#F4F7FA) con tarjetas blancas con borde sutil. "
            "Cada módulo mantiene el mismo flujo cognitivo: encabezado pedagógico (FormulaBanner), formulario "
            "con selector de unidad integrado (QuantityInputField), barra Calcular/Limpiar, mensajes semánticos "
            "de validación (tarjeta roja con causa física) y tarjeta verde de resultado con procedimiento "
            "numerado dinámico y texto seleccionable. Toda pantalla es desplazable y adaptable a teléfonos "
            "compactos (360×640), estándar (412×915) y tablets (800×1280).",
            styles["body"],
        )
    )

    # =========================================================================
    # 5. FUNCIONAMIENTO DE LA APLICACIÓN (CAPTURAS REALES)
    # =========================================================================
    story.append(PageBreak())
    story.append(Paragraph("4. Funcionamiento de la aplicación y evidencias reales", styles["h1"]))
    story.append(
        Paragraph(
            "Todas las capturas presentadas en esta sección fueron renderizadas directamente desde la ejecución "
            "real de <b>Gas Laws Studio</b> a resolución móvil Android (412×915 dp @2x) con los seis módulos "
            "conectados al motor matemático real.",
            styles["body"],
        )
    )
    story.append(Paragraph("4.1 Pantalla de bienvenida y menú principal", styles["h2"]))
    story.append(
        Paragraph(
            "Al abrir la aplicación se muestra la pantalla de bienvenida con la síntesis de capacidades y el "
            "botón <i>Ingresar al menú de leyes</i>. El menú principal presenta tarjetas claras para cada una "
            "de las seis leyes con su fórmula, subtítulo de proceso y acceso directo al <i>Historial de cálculos</i>.",
            styles["body"],
        )
    )
    story.append(
        make_screenshot_pair(
            "01_bienvenida.png",
            "Figura 1. Pantalla de bienvenida de Gas Laws Studio.",
            "02_menu_principal.png",
            "Figura 2. Menú principal con los seis módulos y acceso a historial.",
            styles,
        )
    )

    story.append(Paragraph("4.2 Módulos 1 y 2: Ley de Boyle y Ley de Charles", styles["h2"]))
    story.append(
        Paragraph(
            "<b>Ejemplo Boyle (Figura 3):</b> ingresando P₁ = 2 atm, V₁ = 5 L y P₂ = 4 atm (dejando V₂ vacío), "
            "el sistema normaliza al SI, despeja V₂ = (P₁·V₁)/P₂ y entrega <b>V₂ = 2.5 L</b> (0.0025 m³). "
            "<b>Ejemplo Charles (Figura 4):</b> con V₁ = 2 L, T₁ = 25 °C y T₂ = 100 °C, la app convierte "
            "automáticamente a 298.15 K y 373.15 K antes de calcular, obteniendo <b>V₂ = 2.5031 L</b>; si el "
            "usuario ingresa ≤ −273.15 °C se bloquea con error de cero absoluto.",
            styles["body"],
        )
    )
    story.append(
        make_screenshot_pair(
            "03_ley_boyle_resultado.png",
            "Figura 3. Ley de Boyle: resultado V₂ = 2.5 L y procedimiento paso a paso.",
            "04_ley_charles_resultado.png",
            "Figura 4. Ley de Charles: conversión automática °C → K y resultado V₂ = 2.5031 L.",
            styles,
        )
    )

    story.append(Paragraph("4.3 Módulos 3 y 4: Ley de Gay-Lussac y Ley Combinada", styles["h2"]))
    story.append(
        Paragraph(
            "<b>Ejemplo Gay-Lussac (Figura 5):</b> con P₁ = 1.5 atm, T₁ = 20 °C (293.15 K) y T₂ = 80 °C "
            "(353.15 K), la presión final calculada es <b>P₂ = 1.80701 atm</b>. "
            "<b>Ejemplo Ley Combinada (Figura 6):</b> agrupa visualmente Estado inicial (1) y Estado final (2); "
            "con P₁ = 1 atm, V₁ = 10 L, T₁ = 0 °C, P₂ = 2 atm y T₂ = 273.15 °C (546.30 K) despeja "
            "<b>V₂ = 10 L</b> con su trazabilidad completa.",
            styles["body"],
        )
    )
    story.append(
        make_screenshot_pair(
            "05_ley_gay_lussac_resultado.png",
            "Figura 5. Ley de Gay-Lussac: resultado P₂ = 1.80701 atm.",
            "06_ley_combinada_resultado.png",
            "Figura 6. Ley Combinada: despeje automático de V₂ = 10 L.",
            styles,
        )
    )

    story.append(Paragraph("4.4 Módulos 5 y 6: Gases Ideales y Ecuación de Van der Waals", styles["h2"]))
    story.append(
        Paragraph(
            "<b>Ejemplo Gases Ideales (Figura 7):</b> al cambiar las unidades de P y V, el encabezado actualiza "
            "en vivo la constante R compatible (p. ej. 0.08205737 atm·L/(mol·K)). Para condiciones CNPT "
            "(1 atm, 1 mol, 273.15 K) calcula el volumen molar estándar <b>V = 22.414 L</b>. "
            "<b>Módulo Van der Waals (Figuras 8 y 9):</b> permite elegir uno de los 12 gases reales de la "
            "biblioteca CRC o activar el modo <i>Manual</i>, cambiar las unidades de a y b, y resolver P/T de "
            "forma directa o V/n numéricamente. En el ejemplo subcrítico de CO₂ (P = 45 bar, n = 1 mol, T = 280 K "
            "&lt; Tc = 303.86 K), el solucionador converge en 8 iteraciones con residuo relativo 1.953 × 10⁻¹⁶ "
            "a la raíz de fase gaseosa <b>V = 0.362571 L</b>, contrasta con V_ideal = 0.517344 L y muestra la "
            "alerta termodinámica con las tres raíces reales (líquido, inestable y gas).",
            styles["body"],
        )
    )
    story.append(
        make_screenshot_pair(
            "07_gases_ideales_resultado.png",
            "Figura 7. Gases Ideales: volumen molar CNPT y constante R compatible.",
            "08_van_der_waals_formulario.png",
            "Figura 8. Van der Waals: biblioteca CRC (CO₂), modo manual y unidades de a y b.",
            styles,
        )
    )

    story.append(Paragraph("4.5 Resultado numérico subcrítico en Van der Waals e Historial local", styles["h2"]))
    story.append(
        Paragraph(
            "Cada cálculo válido se registra automáticamente en el historial local del dispositivo (Figura 10), "
            "mostrando la ley aplicada, fecha/hora, resultado y etiquetas de entrada, con opciones de borrado "
            "individual y limpieza total protegida por diálogo de confirmación.",
            styles["body"],
        )
    )
    story.append(
        make_screenshot_pair(
            "09_van_der_waals_subcritico.png",
            "Figura 9. Van der Waals (CO₂ subcrítico): 8 iteraciones, residuo 1.95×10⁻¹⁶ y aviso de 3 raíces.",
            "10_historial_calculos.png",
            "Figura 10. Historial local de cálculos con borrado individual y limpieza total.",
            styles,
        )
    )

    # =========================================================================
    # 6. RESULTADOS Y PRUEBAS
    # =========================================================================
    story.append(PageBreak())
    story.append(Paragraph("5. Resultados y pruebas", styles["h1"]))
    story.append(
        Paragraph(
            "En apego a la transparencia científica y a ISO/IEC/IEEE 29119, esta sección distingue claramente "
            "las <b>pruebas técnicas automatizadas ejecutadas y verificadas</b> por el equipo de desarrollo "
            "(apartado 5.1) de la <b>evaluación empírica con 15 estudiantes universitarios</b> (apartado 5.2), "
            "la cual cuenta con todo su instrumento y análisis listos para registrar únicamente datos reales.",
            styles["body"],
        )
    )

    story.append(Paragraph("5.1 Pruebas técnicas ejecutadas por el equipo (verificadas)", styles["h2"]))
    story.append(
        Paragraph(
            "Se aplicó una estrategia de verificación multinivel basada en <b>ISO/IEC/IEEE 29119</b> y "
            "atributos de <b>ISO/IEC 25010</b> (adecuación funcional, confiabilidad, usabilidad, mantenibilidad "
            "y portabilidad). Los resultados obtenidos mediante <i>flutter analyze</i> y <i>flutter test</i> fueron:",
            styles["body"],
        )
    )
    story.append(
        make_table(
            ["Nivel / Suite de prueba", "Casos ejecutados", "Aprobados", "Fallidos", "Cobertura verificada"],
            [
                ["Unitarias — Core (UnitConverter, Validator, RootFinder, Formatter)", "20", "20", "0", "Conversiones exactas, cero absoluto, V ≤ nb, aislamiento cúbico y formato."],
                ["Unitarias — 5 Leyes (Boyle, Charles, Gay-Lussac, Combinada, Ideal)", "24", "24", "0", "Todos los despejes (22), unidades mixtas, CNPT y constante R compatible."],
                ["Unitarias — Van der Waals", "12", "12", "0", "Oráculos VDW-01 a VDW-07, CO₂ super/subcrítico (3 raíces), casos límite y escalas mL/m³."],
                ["Unitarias — Capa Data (12 gases CRC + Historial JSON)", "3", "3", "0", "Integridad de constantes CRC, persistencia, borrado y tolerancia a JSON corrupto."],
                ["Integración (Presentación → Dominio → Datos)", "3", "3", "0", "Flujo completo en 6 leyes, invarianza de unidades (a, b) y aislamiento de errores."],
                ["Interfaz y adaptabilidad (Widget tests)", "10", "10", "0", "Navegación a 9 pantallas, 3 resoluciones (360×640, 412×915, 800×1280) y flujos E2E."],
                ["<b>TOTAL AUTOMATIZADO + Análisis estático</b>", "<b>72</b>", "<b>72 (100 %)</b>", "<b>0</b>", "<b>flutter analyze: 0 errores, 0 advertencias, 0 avisos.</b>"],
            ],
            [4.8 * cm, 1.9 * cm, 2.0 * cm, 1.4 * cm, 6.5 * cm],
            styles,
        )
    )
    story.append(Spacer(1, 8))
    story.append(
        KeepTogether(
            [
                Image(str(tech_chart), width=15.6 * cm, height=7.4 * cm),
                Paragraph("Figura 11. Resumen cuantitativo real de las 72 pruebas técnicas automatizadas aprobadas.", styles["caption"]),
            ]
        )
    )

    story.append(Paragraph("Defectos reales detectados durante QA técnico y corregidos", styles["h2"]))
    for bug in [
        "<b>Desbordamiento RenderFlex (177 px) en pantalla compacta 360×640:</b> detectado por la prueba multirresolución en el subtítulo de FormulaBanner; se corrigió envolviendo encabezados en Flexible/Expanded en FormulaBanner, VanDerWaalsGasSelector y ResultProcedureCard.",
        "<b>Falta de glifos Unicode matemáticos (₁, ₂, ⁶) en subconjunto de Roboto:</b> detectado al inspeccionar las capturas reales; se agregó fontFamilyFallback global en AppTheme y en todos los DropdownButton.",
        "<b>Alineación vertical y truncamiento menor:</b> se sustituyó Center por Align.topCenter en ResponsiveBody (mejorando pantallas cortas como Historial), se ocultó la flecha de retroceso en el menú raíz y se ajustó la etiqueta 'Moles (sustancia)'.",
    ]:
        story.append(Paragraph(f"• {bug}", styles["bullet"]))

    story.append(Paragraph("5.2 Evaluación con 15 estudiantes universitarios (plantilla preparada)", styles["h2"]))
    story.append(
        make_callout(
            "Nota de integridad académica — sin datos ficticios",
            "Al momento de emitir esta versión del documento técnico, las pruebas de campo con al menos "
            "15 estudiantes seleccionados aleatoriamente de la Facultad de Ciencias Químicas aún están "
            "<b>pendientes de aplicación</b>. Por rigor ético y científico no se han inventado calificaciones, "
            "gráficas ni comentarios. El proyecto entrega el cuestionario digital completo "
            "(docs/evaluacion_usuarios/cuestionario_evaluacion.md), la plantilla de registro "
            "(plantilla_resultados_15_estudiantes.csv) y el script analizar_encuestas.py para generar "
            "automáticamente las tablas y gráficas reales tras aplicar la encuesta.",
            styles,
            bg_color=WARN_BG,
            accent=AMBER,
        )
    )
    story.append(Spacer(1, 6))

    # Comprobar si existen datos reales procesados (si no, mostrar tabla preparada en blanco)
    chart_eval_1 = EVAL_DIR / "grafica_aceptacion_dimensiones.png"
    chart_eval_2 = EVAL_DIR / "grafica_distribucion_likert.png"
    if chart_eval_1.exists() and chart_eval_2.exists():
        story.append(
            Paragraph(
                "Se detectaron resultados reales procesados en docs/evaluacion_usuarios/. A continuación "
                "se incorporan las gráficas generadas a partir de las respuestas estudiantiles:",
                styles["body"],
            )
        )
        story.append(Image(str(chart_eval_1), width=15.0 * cm, height=8.0 * cm))
        story.append(Spacer(1, 6))
        story.append(Image(str(chart_eval_2), width=14.5 * cm, height=7.6 * cm))
    else:
        story.append(
            make_table(
                ["Dimensión evaluada (Likert 1–5)", "Ítems", "Media", "Mediana", "Desv. Est.", "Aceptación (≥ 4)", "Estado"],
                [
                    ["Facilidad de uso", "FU1, FU2", "—", "—", "—", "—", "Pendiente de campo"],
                    ["Diseño de interfaz", "DI1, DI2", "—", "—", "—", "—", "Pendiente de campo"],
                    ["Comprensión de las leyes", "CL1, CL2", "—", "—", "—", "—", "Pendiente de campo"],
                    ["Funcionamiento de cálculos", "FC1, FC2", "—", "—", "—", "—", "Pendiente de campo"],
                    ["Velocidad y rendimiento", "VR1, VR2", "—", "—", "—", "—", "Pendiente de campo"],
                    ["Utilidad académica", "UA1, UA2", "—", "—", "—", "—", "Pendiente de campo"],
                    ["<b>Global (n ≥ 15 estudiantes)</b>", "<b>12 ítems</b>", "<b>—</b>", "<b>—</b>", "<b>—</b>", "<b>—</b>", "<b>Pendiente de campo</b>"],
                ],
                [3.9 * cm, 1.8 * cm, 1.5 * cm, 2.0 * cm, 2.0 * cm, 2.5 * cm, 2.9 * cm],
                styles,
            )
        )
        story.append(Spacer(1, 6))
        story.append(
            Paragraph(
                "<b>Espacio reservado para gráficas de aceptación, comentarios de usuarios y áreas de mejora:</b> "
                "una vez capturadas las respuestas de los ≥ 15 estudiantes en "
                "<i>docs/evaluacion_usuarios/plantilla_resultados_15_estudiantes.csv</i>, basta ejecutar "
                "<i>.venv/bin/python docs/evaluacion_usuarios/analizar_encuestas.py</i> y posteriormente "
                "<i>.venv/bin/python docs/generar_documento_tecnico.py</i> para incrustar automáticamente las "
                "gráficas reales de aceptación y satisfacción en este documento.",
                ParagraphStyle(
                    "body_left",
                    parent=styles["body"],
                    alignment=TA_LEFT,
                ),
            )
        )

    # =========================================================================
    # 7. CONCLUSIONES
    # =========================================================================
    story.append(Paragraph("6. Conclusiones", styles["h1"]))
    story.append(
        Paragraph(
            "El desarrollo incremental en siete fases permitió construir <b>Gas Laws Studio</b> como una "
            "aplicación móvil Android completa y auditable, alejada de un prototipo monolítico. Aplicar "
            "Clean Architecture y los principios SOLID demostró un impacto directo en la calidad del producto: "
            "al desacoplar por completo las capas Core y Domain de la interfaz Flutter, las 59 pruebas unitarias "
            "del núcleo matemático pudieron validarse antes de construir una sola pantalla, y cada una de las "
            "seis leyes evolucionó de forma independiente sin duplicar conversiones ni validaciones.",
            styles["body"],
        )
    )
    story.append(
        Paragraph(
            "Desde el punto de vista fisicoquímico y numérico, el mayor reto técnico radicó en la ecuación de "
            "Van der Waals. La reformulación adimensional de las ecuaciones cúbicas para V y n, combinada con "
            "el aislamiento de intervalos mediante los ceros de la derivada y el algoritmo híbrido de "
            "Newton-Raphson con Bisección, garantizó convergencia robusta con residuos cercanos al épsilon de "
            "máquina (~10⁻¹⁶) y detección explícita de las tres raíces reales en el régimen subcrítico (T &lt; Tc), "
            "evitando silencios numéricos y estados físicamente imposibles.",
            styles["body"],
        )
    )
    story.append(
        Paragraph(
            "En términos académicos, la herramienta ofrece a los estudiantes de la Facultad de Ciencias Químicas "
            "de la Universidad Veracruzana un apoyo didáctico verificable que refuerza el uso estricto de la "
            "escala Kelvin, la coherencia dimensional de la constante R y la interpretación física de las "
            "desviaciones de gases reales. Como siguiente paso natural, la aplicación del instrumento de "
            "evaluación preparado a la muestra aleatoria de 15 estudiantes permitirá cuantificar su aceptación "
            "real y guiar futuras iteraciones (como la incorporación de isotermas P–V interactivas).",
            styles["body"],
        )
    )

    # =========================================================================
    # 8. BIBLIOGRAFÍA (APA 7.ª EDICIÓN)
    # =========================================================================
    story.append(PageBreak())
    story.append(Paragraph("7. Bibliografía (Formato APA)", styles["h1"]))
    refs = [
        "Atkins, P., de Paula, J., &amp; Keeler, J. (2023). <i>Atkins' physical chemistry</i> (12th ed.). Oxford University Press.",
        "Burden, R. L., Faires, J. D., &amp; Burden, A. M. (2016). <i>Numerical analysis</i> (10th ed.). Cengage Learning.",
        "Google. (2026). <i>Flutter documentation</i>. https://docs.flutter.dev/",
        "International Organization for Standardization. (2022). <i>Software and systems engineering — Software testing — Part 1: General concepts</i> (ISO/IEC/IEEE Standard No. 29119-1:2022).",
        "International Organization for Standardization. (2023). <i>Systems and software engineering — Systems and software Quality Requirements and Evaluation (SQuaRE) — Product quality model</i> (ISO/IEC Standard No. 25010:2023).",
        "Martin, R. C. (2017). <i>Clean architecture: A craftsman's guide to software structure and design</i>. Prentice Hall.",
        "Rumble, J. R. (Ed.). (2023). <i>CRC handbook of chemistry and physics</i> (104th ed.). CRC Press.",
        "Smith, J. M., Van Ness, H. C., Abbott, M. M., &amp; Swihart, M. T. (2022). <i>Introduction to chemical engineering thermodynamics</i> (9th ed.). McGraw-Hill Education.",
        "Tiesinga, E., Mohr, P. J., Newell, D. B., &amp; Taylor, B. N. (2021). CODATA recommended values of the fundamental physical constants: 2018. <i>Reviews of Modern Physics</i>, 93(2), 025010. https://doi.org/10.1103/RevModPhys.93.025010",
    ]
    for ref in refs:
        story.append(Paragraph(ref, styles["apa"]))

    doc.build(story, onFirstPage=draw_header_footer, onLaterPages=draw_header_footer)

    # Limpiar gráfico auxiliar temporal para no ensuciar el repositorio
    if TECH_CHART_PATH.exists():
        os.remove(TECH_CHART_PATH)

    print(f"Documento técnico PDF generado correctamente en: {OUTPUT_PDF}")


if __name__ == "__main__":
    build_pdf()
