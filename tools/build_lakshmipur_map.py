import json
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
RAW_PATH = ROOT / "geodata" / "lakshmipur_osm_raw.json"
BOUNDARY_PATH = ROOT / "geodata" / "lakshmipur_boundaries_raw.json"
OUTPUT_PATH = ROOT / "lakshmipur_map.json"


def coord(point):
    return [round(float(point["lon"]), 7), round(float(point["lat"]), 7)]


def point_key(point):
    return (round(float(point["lon"]), 7), round(float(point["lat"]), 7))


def stitch_segments(members):
    groups = {}
    for member in members:
        geometry = member.get("geometry", [])
        if len(geometry) >= 2:
            groups.setdefault(member.get("role", "outer"), []).append(geometry)

    rings = []
    for role, source_segments in groups.items():
        segments = [list(segment) for segment in source_segments]
        while segments:
            ring = segments.pop(0)
            while point_key(ring[-1]) != point_key(ring[0]):
                end = point_key(ring[-1])
                match = next(
                    (
                        i
                        for i, segment in enumerate(segments)
                        if point_key(segment[0]) == end or point_key(segment[-1]) == end
                    ),
                    None,
                )
                if match is None:
                    break
                segment = segments.pop(match)
                if point_key(segment[-1]) == end:
                    segment.reverse()
                ring.extend(segment[1:])
            rings.append({"role": role, "points": [coord(point) for point in ring]})
    return rings


def feature_tags(tags):
    keys = (
        "name",
        "name:bn",
        "name:en",
        "place",
        "highway",
        "waterway",
        "natural",
        "amenity",
        "shop",
        "tourism",
        "historic",
        "public_transport",
        "bridge",
        "railway",
        "oneway",
        "surface",
        "ref",
        "wikidata",
    )
    return {key: tags[key] for key in keys if key in tags}


def geometry_center(geometry):
    if not geometry:
        return None
    return [
        round(sum(float(point["lon"]) for point in geometry) / len(geometry), 7),
        round(sum(float(point["lat"]) for point in geometry) / len(geometry), 7),
    ]


raw = json.loads(RAW_PATH.read_text(encoding="utf-8"))
boundaries = json.loads(BOUNDARY_PATH.read_text(encoding="utf-8"))
boundary_by_id = {element["id"]: element for element in boundaries["elements"]}
district_id = 3824843
upazila_ids = (14326708, 14326890, 14326894, 19687515, 19687540)

district_source = boundary_by_id[district_id]
district = {
    "id": district_id,
    "name": district_source["tags"].get("name:bn", district_source["tags"].get("name")),
    "name_en": district_source["tags"].get("name:en", "Lakshmipur District"),
    "rings": stitch_segments(district_source.get("members", [])),
}

upazilas = []
for relation_id in upazila_ids:
    source = boundary_by_id[relation_id]
    tags = source.get("tags", {})
    upazilas.append(
        {
            "id": relation_id,
            "name": tags.get("name:bn", tags.get("name", "")),
            "name_en": tags.get("name:en", tags.get("name", "")),
            "rings": stitch_segments(source.get("members", [])),
        }
    )

roads = []
waterways = []
waterbodies = []
places = []
seen_places = set()

for element in raw.get("elements", []):
    kind = element.get("type")
    tags = element.get("tags", {})
    if kind == "way":
        geometry = element.get("geometry", [])
        if len(geometry) < 2:
            continue
        points = [coord(point) for point in geometry]
        if "highway" in tags:
            roads.append({"id": element["id"], "tags": feature_tags(tags), "points": points})
        if "waterway" in tags:
            waterways.append({"id": element["id"], "tags": feature_tags(tags), "points": points})
        if tags.get("natural") == "water":
            waterbodies.append({"id": element["id"], "tags": feature_tags(tags), "points": points})
        if tags.get("name") and any(
            key in tags for key in ("amenity", "shop", "tourism", "historic", "public_transport")
        ):
            key = ("way", element["id"])
            if key not in seen_places:
                center = geometry_center(geometry)
                if center:
                    places.append(
                        {"id": element["id"], "osm_type": "way", "point": center, "tags": feature_tags(tags)}
                    )
                    seen_places.add(key)
    elif kind == "node" and tags.get("name"):
        key = ("node", element["id"])
        if key not in seen_places and any(
            field in tags
            for field in ("place", "amenity", "shop", "tourism", "historic", "public_transport", "highway")
        ):
            places.append(
                {
                    "id": element["id"],
                    "osm_type": "node",
                    "point": [round(float(element["lon"]), 7), round(float(element["lat"]), 7)],
                    "tags": feature_tags(tags),
                }
            )
            seen_places.add(key)

dataset = {
    "schema_version": 1,
    "coordinate_order": "longitude,latitude",
    "crs": "EPSG:4326",
    "sources": {
        "osm_timestamp": raw.get("osm3s", {}).get("timestamp_osm_base", ""),
        "osm_license": "ODbL-1.0",
        "osm_attribution": "© OpenStreetMap contributors",
        "boundary_relation_ids": [district_id, *upazila_ids],
        "district_boundary_source": "OpenStreetMap administrative relation 3824843",
        "upazila_boundary_source": "OpenStreetMap administrative relations; five official upazilas",
        "bbs_reference": "Population and Housing Census 2022, District Report: Lakshmipur, geo-code list",
    },
    "district": district,
    "upazilas": upazilas,
    "roads": roads,
    "waterways": waterways,
    "waterbodies": waterbodies,
    "places": places,
}

OUTPUT_PATH.write_text(
    json.dumps(dataset, ensure_ascii=False, separators=(",", ":")), encoding="utf-8"
)
print(
    json.dumps(
        {
            "output": str(OUTPUT_PATH),
            "bytes": OUTPUT_PATH.stat().st_size,
            "district_rings": len(district["rings"]),
            "upazilas": len(upazilas),
            "roads": len(roads),
            "waterways": len(waterways),
            "waterbodies": len(waterbodies),
            "places": len(places),
            "osm_timestamp": dataset["sources"]["osm_timestamp"],
        },
        ensure_ascii=False,
    )
)
