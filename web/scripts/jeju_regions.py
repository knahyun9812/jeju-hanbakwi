"""제주 읍면동 경계 → 홈 지도 일러스트용 경계선 · 이름표 좌표 만들기.
웹은 web/src/lib/jejuRegions.ts, 앱은 app/lib/logic/jeju_regions.dart (앱에는 손그림 해안선도 함께 넣어 한 곳에서 관리).

왜 따로 만드나: 전국 행정동 경계 파일은 35MB 라 화면에 그대로 실을 수 없습니다.
제주 43개 읍면동에서 "두 지역이 맞닿은 선"만 골라 점을 줄이면 수십 KB 로 작아집니다.
해안선은 손으로 그린 둥근 섬(lib/jejuArt.ts)을 그대로 쓰고, 여기서는 안쪽 경계선만 만듭니다.

자료: 통계청 SGIS 행정동 경계(공공누리 제1유형)를 가공한 vuski/admdongkor (CC BY 4.0)
      https://github.com/vuski/admdongkor  ver20261001/HangJeongDong_ver20261001.geojson

쓰는 법(저장소 맨 위에서):
    python web/scripts/jeju_regions.py <내려받은 geojson 경로>
"""

import json
import math
import re
import sys
from collections import defaultdict
from pathlib import Path

OUT = Path(__file__).resolve().parents[1] / "src" / "lib" / "jejuRegions.ts"
DART_OUT = Path(__file__).resolve().parents[2] / "app" / "lib" / "logic" / "jeju_regions.dart"
ART = Path(__file__).resolve().parents[1] / "src" / "lib" / "jejuArt.ts"  # 손그림 해안선(COASTLINE)을 여기서 읽음

SKIP = {"추자면"}  # 본섬에서 50km 떨어져 지도 범위 밖
ROUND = 6  # 맞닿은 점을 같은 점으로 알아보는 자릿수
COAST_STEP = 0.002  # 해안에 닿는 선 끝을 손그림 해안선 밖까지 조금씩 늘리는 한 걸음(도). 그림에서 섬 모양으로 잘라 냅니다
COAST_MARGIN = 0.004  # 해안선을 넘은 뒤 더 늘리는 여유(둥근 곡선이 다각형보다 살짝 바깥으로 부풀어서)
TOLERANCE = {"eupmyeon": 0.0012, "dong": 0.0006}  # 점 줄이기 허용 오차(도, 약 130m · 65m)


def short_name(adm_nm: str) -> str:
    return adm_nm.split()[-1]


def is_dong(name: str) -> bool:
    return name.endswith("동")


def rings(geometry):
    polygons = geometry["coordinates"] if geometry["type"] == "MultiPolygon" else [geometry["coordinates"]]
    for polygon in polygons:
        yield from polygon


def key(point):
    return (round(point[0], ROUND), round(point[1], ROUND))


def simplify(points, tolerance):
    """더글러스-포커: 곧은 줄에 가까운 점을 빼서 점 수를 줄입니다."""
    if len(points) < 3:
        return points
    (x1, y1), (x2, y2) = points[0], points[-1]
    length = math.hypot(x2 - x1, y2 - y1) or 1e-12
    far, far_i = 0.0, 0
    for i in range(1, len(points) - 1):
        x0, y0 = points[i]
        d = abs((y2 - y1) * x0 - (x2 - x1) * y0 + x2 * y1 - y2 * x1) / length
        if d > far:
            far, far_i = d, i
    if far <= tolerance:
        return [points[0], points[-1]]
    return simplify(points[: far_i + 1], tolerance)[:-1] + simplify(points[far_i:], tolerance)


def chain(edges):
    """맞닿은 짧은 선분들을 이어 긴 선(점 목록)으로 만듭니다."""
    graph = defaultdict(list)
    for a, b in edges:
        graph[a].append(b)
        graph[b].append(a)
    used = set()
    lines = []

    def walk(start, nxt):
        line = [start, nxt]
        used.add(frozenset((start, nxt)))
        while len(graph[line[-1]]) == 2:
            a, b = graph[line[-1]]
            step = a if b == line[-2] else b
            if frozenset((line[-1], step)) in used:
                break
            used.add(frozenset((line[-1], step)))
            line.append(step)
        return line

    # 끝점(이웃이 2개가 아닌 점)에서 먼저 출발하고, 남은 것은 고리 모양
    for node in [n for n in graph if len(graph[n]) != 2] + list(graph):
        for nxt in graph[node]:
            if frozenset((node, nxt)) not in used:
                lines.append(walk(node, nxt))
    return lines


def point_in_ring(x, y, ring):
    inside = False
    j = len(ring) - 1
    for i in range(len(ring)):
        xi, yi = ring[i][:2]
        xj, yj = ring[j][:2]
        if (yi > y) != (yj > y) and x < (xj - xi) * (y - yi) / (yj - yi) + xi:
            inside = not inside
        j = i
    return inside


def hand_coastline():
    """lib/jejuArt.ts 의 COASTLINE 표([위도, 경도] 37개)를 읽어 [경도, 위도] 목록으로."""
    text = ART.read_text(encoding="utf-8")
    block = text[text.index("export const COASTLINE") : text.index("];", text.index("export const COASTLINE"))]
    pairs = re.findall(r"\[(33\.\d+), (126\.\d+|127\.\d+)\]", block)
    return [(float(lng), float(lat)) for lat, lng in pairs]


def label_point(geometry):
    """이름표 자리: 가장 큰 조각 안에서 경계와 가장 먼 점(가늘고 긴 지역도 안쪽에 놓이게)."""
    polygons = geometry["coordinates"] if geometry["type"] == "MultiPolygon" else [geometry["coordinates"]]
    outer = max((p[0] for p in polygons), key=len)
    xs = [p[0] for p in outer]
    ys = [p[1] for p in outer]
    best, best_d = None, -1.0
    steps = 40
    for i in range(1, steps):
        for j in range(1, steps):
            x = min(xs) + (max(xs) - min(xs)) * i / steps
            y = min(ys) + (max(ys) - min(ys)) * j / steps
            if not point_in_ring(x, y, outer):
                continue
            d = min(math.hypot(x - px, (y - py) * 1.2) for px, py in outer[::2])
            if d > best_d:
                best, best_d = (x, y), d
    return best


def main(src: str):
    data = json.loads(Path(src).read_text(encoding="utf-8"))
    features = [f for f in data["features"] if f["properties"].get("sidonm") == "제주특별자치도"]
    features = [f for f in features if short_name(f["properties"]["adm_nm"]) not in SKIP]

    owners = defaultdict(set)  # 선분 → 그 선분을 둘레로 가진 지역들
    for f in features:
        name = f["properties"]["adm_nm"]
        for ring in rings(f["geometry"]):
            for a, b in zip(ring, ring[1:]):
                ka, kb = key(a), key(b)
                if ka != kb:
                    owners[frozenset((ka, kb))].add(name)

    city = {f["properties"]["adm_nm"]: f["properties"]["sggnm"] for f in features}
    by_level = {"eupmyeon": [], "dong": []}
    for edge, names in owners.items():
        if len(names) < 2:
            continue  # 한 지역만 가진 선분 = 해안선
        a, b = sorted(names)[:2]
        same_city_dongs = is_dong(short_name(a)) and is_dong(short_name(b)) and city[a] == city[b]
        by_level["dong" if same_city_dongs else "eupmyeon"].append(tuple(edge))

    # 해안에 닿는 끝점: 안쪽 경계선 전체에서 한 번만 나오는 점
    degree = defaultdict(int)
    for edges in by_level.values():
        for a, b in edges:
            degree[a] += 1
            degree[b] += 1

    coast = hand_coastline()

    def extend(line):
        """해안 쪽 끝을 손그림 해안선 밖까지 곧게 늘립니다. 방향은 끝에서 약 1km 안쪽 점 → 끝."""
        line = list(line)
        for end in (0, -1):
            if degree[line[end]] != 1:
                continue
            x1, y1 = line[end]
            inner = line[1:] if end == 0 else line[-2::-1]
            x0, y0 = next((p for p in inner if math.hypot(p[0] - x1, p[1] - y1) > 0.01), inner[-1])
            d = math.hypot(x1 - x0, y1 - y0) or 1
            ux, uy = (x1 - x0) / d, (y1 - y0) / d
            length = 0.0
            while point_in_ring(x1 + ux * length, y1 + uy * length, coast) and length < 0.05:
                length += COAST_STEP
            if length >= 0.05:
                continue  # 늘려도 바다가 안 나오면 방향이 안쪽(항구 방파제 같은 짧은 선) — 늘리지 않음
            length += COAST_MARGIN
            tip = (x1 + ux * length, y1 + uy * length)
            line = [tip] + line if end == 0 else line + [tip]
        return line

    out_lines = {}
    for level, edges in by_level.items():
        lines = [extend(simplify(line, TOLERANCE[level])) for line in chain(edges)]
        out_lines[level] = [[[round(y, 4), round(x, 4)] for x, y in line] for line in lines]

    labels = []
    for f in features:
        name = short_name(f["properties"]["adm_nm"])
        x, y = label_point(f["geometry"])
        # 손그림 해안선이 실제보다 안쪽인 곳(제주항 건입동 등)은 이름표가 바다에 뜨지 않게 섬 쪽(남쪽)으로 조금 내림
        while name != "우도면" and not point_in_ring(x, y, coast) and y > 33.3:
            y -= 0.001
        labels.append({"name": name, "at": [round(y, 4), round(x, 4)], "dong": is_dong(name)})

    points = sum(len(l) for ls in out_lines.values() for l in ls)
    body = [
        "// 자동 생성 파일 — 직접 고치지 말고 web/scripts/jeju_regions.py 를 다시 실행하세요.",
        "// 경계: 통계청 SGIS 행정동 경계(공공누리 제1유형)를 가공한 vuski/admdongkor (CC BY 4.0), ver20261001.",
        "// 안쪽 경계선만 담았습니다(해안선은 lib/jejuArt.ts 의 손그림). 좌표는 [위도, 경도].",
        'import type { LatLng } from "./jejuArt";',
        "",
        "/** 읍 · 면 · 시내(동 지역) 사이 경계선. 처음부터 보입니다. */",
        f"export const EUPMYEON_LINES: LatLng[][] = {json.dumps(out_lines['eupmyeon'])};",
        "",
        "/** 같은 시 안 동과 동 사이 경계선. 확대했을 때만 보입니다. */",
        f"export const DONG_LINES: LatLng[][] = {json.dumps(out_lines['dong'])};",
        "",
        "/** 읍면동 이름표 자리(지역 안쪽에서 경계와 가장 먼 점). dong 이면 확대했을 때만 보입니다. */",
        "export const REGION_LABELS: { name: string; at: LatLng; dong: boolean }[] = "
        + json.dumps(labels, ensure_ascii=False)
        + ";",
        "",
    ]
    OUT.write_text("\n".join(body), encoding="utf-8")

    # 앱(Dart)용: 같은 내용 + 손그림 해안선(웹 lib/jejuArt.ts 의 COASTLINE 을 옮김)
    def dart_points(line):
        return "[" + ", ".join(f"LatLng({lat}, {lng})" for lat, lng in line) + "]"

    def dart_lines(lines):
        return "[\n" + "".join(f"  {dart_points(l)},\n" for l in lines) + "]"

    dart_labels = "".join(
        f"  (name: '{l['name']}', at: LatLng({l['at'][0]}, {l['at'][1]}), dong: {'true' if l['dong'] else 'false'}),\n"
        for l in labels
    )
    dart = [
        "// 자동 생성 파일 — 직접 고치지 말고 web/scripts/jeju_regions.py 를 다시 실행하세요.",
        "// 경계: 통계청 SGIS 행정동 경계(공공누리 제1유형)를 가공한 vuski/admdongkor (CC BY 4.0), ver20261001.",
        "// 웹 web/src/lib/jejuRegions.ts 와 같은 자료입니다. 해안선은 웹 lib/jejuArt.ts 의 손그림을 옮긴 것입니다.",
        "import 'package:latlong2/latlong.dart';",
        "",
        "/// 손그림 제주도 해안(제주항에서 시계 방향으로 37곳). 둥근 곡선으로 이어 그립니다.",
        f"const jejuCoastline = {dart_points([(lat, lng) for lng, lat in coast])};",
        "",
        "/// 읍 · 면 · 시내(동 지역) 사이 경계선. 처음부터 보입니다.",
        f"const eupmyeonLines = {dart_lines(out_lines['eupmyeon'])};",
        "",
        "/// 같은 시 안 동과 동 사이 경계선. 확대했을 때만 보입니다.",
        f"const dongLines = {dart_lines(out_lines['dong'])};",
        "",
        "/// 읍면동 이름표 자리. dong 이면 확대했을 때만 보입니다.",
        f"const regionLabels = [\n{dart_labels}];",
        "",
    ]
    DART_OUT.write_text("\n".join(dart), encoding="utf-8")
    print(f"지역 {len(features)}곳, 경계선 읍면 {len(out_lines['eupmyeon'])}개 · 동 {len(out_lines['dong'])}개, 점 {points}개 → {OUT} · {DART_OUT}")


if __name__ == "__main__":
    main(sys.argv[1])
