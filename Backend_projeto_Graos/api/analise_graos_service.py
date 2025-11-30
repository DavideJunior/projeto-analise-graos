# api/analise_graos_service.py

import cv2
import numpy as np
from pathlib import Path
from django.conf import settings


AREA_MINIMA_BASE = 100
FATOR_AREA_MINIMA = 0.3


def analisar_cenario(img):
    h, w = img.shape[:2]
    borda_top = img[0:10, :]
    borda_bottom = img[h - 10:h, :]

    amostra_fundo = np.vstack([borda_top, borda_bottom])
    media_b, media_g, media_r = cv2.mean(amostra_fundo)[:3]

    if media_b > media_r + 30:
        return "FUNDO_AZUL"
    else:
        return "FUNDO_CLARO"


def processar_fundo_azul(img):
    lab = cv2.cvtColor(img, cv2.COLOR_BGR2Lab)
    _, _, b = cv2.split(lab)
    b_blur = cv2.GaussianBlur(b, (5, 5), 0)
    _, img_thresh = cv2.threshold(
        b_blur, 0, 255, cv2.THRESH_BINARY + cv2.THRESH_OTSU
    )
    kernel = np.ones((3, 3), np.uint8)
    img_clean = cv2.morphologyEx(img_thresh, cv2.MORPH_OPEN, kernel, iterations=2)
    img_clean = cv2.morphologyEx(img_clean, cv2.MORPH_CLOSE, kernel, iterations=4)
    return img_clean


def processar_fundo_claro(img):
    b, g, r = cv2.split(img)
    img_blur = cv2.GaussianBlur(b, (7, 7), 0)
    _, img_thresh = cv2.threshold(
        img_blur, 0, 255, cv2.THRESH_BINARY_INV + cv2.THRESH_OTSU
    )
    kernel = np.ones((3, 3), np.uint8)
    img_clean = cv2.morphologyEx(img_thresh, cv2.MORPH_OPEN, kernel, iterations=2)
    img_clean = cv2.morphologyEx(img_clean, cv2.MORPH_CLOSE, kernel, iterations=2)
    return img_clean


def segmentar_watershed(img_original, img_binaria):
    kernel = np.ones((3, 3), np.uint8)
    sure_bg = cv2.dilate(img_binaria, kernel, iterations=3)
    dist_transform = cv2.distanceTransform(img_binaria, cv2.DIST_L2, 5)
    _, sure_fg = cv2.threshold(
        dist_transform, 0.45 * dist_transform.max(), 255, 0
    )
    sure_fg = np.uint8(sure_fg)
    unknown = cv2.subtract(sure_bg, sure_fg)

    _, markers = cv2.connectedComponents(sure_fg)
    markers = markers + 1
    markers[unknown == 255] = 0
    markers = cv2.watershed(img_original, markers)
    return markers


def extrair_metricas(markers, area_minima=100):
    contornos_validos = []
    areas_validas = []

    labels_unicos = np.unique(markers)
    for label in labels_unicos:
        if label <= 1:
            continue
        mask = np.zeros(markers.shape, dtype=np.uint8)
        mask[markers == label] = 255
        cnts, _ = cv2.findContours(mask, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE)
        if not cnts:
            continue
        c = max(cnts, key=cv2.contourArea)
        area = cv2.contourArea(c)
        if area >= area_minima:
            contornos_validos.append(c)
            areas_validas.append(area)

    return contornos_validos, np.array(areas_validas, dtype=float)


def calcular_contagem_inteligente(img, contornos, areas):
    if len(areas) == 0:
        return img, 0, {}

    area_min = areas.min()
    area_mediana = np.median(areas)
    area_media = areas.mean()
    area_max = areas.max()

    # filtra núcleo da distribuição pra estimar 1 grão
    areas_core = areas[(areas > 0.7 * area_mediana) & (areas < 1.4 * area_mediana)]
    if len(areas_core) > 0:
        area_ref = areas_core.mean()
    else:
        area_ref = area_mediana

    img_final = img.copy()
    total_por_blocos = 0
    num_clusters = 0
    num_singles = 0

    for cnt, area in zip(contornos, areas):
        qtd_estimada = area / area_ref
        qtd = int(round(qtd_estimada))
        if qtd < 1:
            qtd = 1

        total_por_blocos += qtd

        if qtd == 1:
            cor = (0, 255, 0)
            num_singles += 1
        else:
            cor = (0, 140, 255)
            num_clusters += 1

        cv2.drawContours(img_final, [cnt], -1, cor, 2)

    total_global = int(round(areas.sum() / area_ref))
    total_final = total_global

    cv2.rectangle(img_final, (0, 0), (520, 70), (255, 255, 255), -1)
    cv2.putText(
        img_final,
        f"Total Estimado: {total_final}",
        (10, 30),
        cv2.FONT_HERSHEY_SIMPLEX,
        0.8,
        (0, 0, 0),
        2,
    )
    cv2.putText(
        img_final,
        f"Por blocos: {total_por_blocos}",
        (10, 60),
        cv2.FONT_HERSHEY_SIMPLEX,
        0.7,
        (0, 0, 0),
        2,
    )

    stats = {
        "area_min": float(area_min),
        "area_median": float(area_mediana),
        "area_mean": float(area_media),
        "area_max": float(area_max),
        "area_ref": float(area_ref),
        "total_by_clusters": int(total_por_blocos),
        "total_by_global_area": int(total_global),
        "num_components": int(len(contornos)),
        "num_singles": int(num_singles),
        "num_clusters": int(num_clusters),
    }

    return img_final, total_final, stats


def analisar_imagem(caminho_imagem: Path) -> dict:
    """
    Função principal chamada pela view.
    Recebe o caminho de uma imagem, roda o pipeline completo,
    salva o resultado em MEDIA_ROOT e retorna um dicionário com os dados.
    """
    img = cv2.imread(str(caminho_imagem))
    if img is None:
        raise FileNotFoundError(f"Não foi possível carregar a imagem: {caminho_imagem}")

    tipo_fundo = analisar_cenario(img)

    if tipo_fundo == "FUNDO_AZUL":
        img_bin = processar_fundo_azul(img)
    else:
        img_bin = processar_fundo_claro(img)

    markers = segmentar_watershed(img, img_bin)

    contornos, areas = extrair_metricas(markers, area_minima=AREA_MINIMA_BASE)
    if len(areas) == 0:
        return {
            "success": False,
            "message": "Nenhum grão detectado na imagem.",
        }

    area_mediana = np.median(areas)
    area_min_adapt = max(AREA_MINIMA_BASE, int(FATOR_AREA_MINIMA * area_mediana))
    contornos, areas = extrair_metricas(markers, area_minima=area_min_adapt)
    if len(areas) == 0:
        return {
            "success": False,
            "message": "Nenhum grão detectado após filtro adaptativo.",
        }

    img_final, total_est, stats = calcular_contagem_inteligente(img, contornos, areas)

    # salvar imagem final em MEDIA_ROOT/resultados
    resultados_dir = Path(settings.MEDIA_ROOT) / "resultados"
    resultados_dir.mkdir(parents=True, exist_ok=True)

    nome_saida = resultados_dir / f"{caminho_imagem.stem}_resultado.png"
    cv2.imwrite(str(nome_saida), img_final)

    processed_url = settings.MEDIA_URL + "resultados/" + nome_saida.name

    return {
        "success": True,
        "message": "Análise realizada com sucesso.",
        "background_type": tipo_fundo,
        "total_estimated": int(total_est),
        "area_stats": {
            "min": stats["area_min"],
            "median": stats["area_median"],
            "mean": stats["area_mean"],
            "max": stats["area_max"],
            "ref": stats["area_ref"],
        },
        "count_details": {
            "by_clusters": stats["total_by_clusters"],
            "by_global_area": stats["total_by_global_area"],
            "used_final": "by_global_area",
        },
        "clusters": {
            "num_components": stats["num_components"],
            "num_singles": stats["num_singles"],
            "num_clusters": stats["num_clusters"],
        },
        "processed_image_url": processed_url,
    }
