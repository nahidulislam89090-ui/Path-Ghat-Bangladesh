# Pathghat Bangladesh

Current source: 2.0 district atlas, physics and mobile joystick updates. The linked APK is the older 1.8 QA build and does not contain these changes: [builds/Pathghat-1.8-QA.apk](builds/Pathghat-1.8-QA.apk). Godot is not installed in this environment, so the 2.0 APK has not been exported.

Open project.godot in Godot 4.4.1 to run the source.

# Pathghat Bangladesh — 1.1 Preview

Godot 4.4.1 Android exploration prototype.

## Controls

মোবাইলে বাম-নিচের গোল joystick টেনে গাড়ি বা চরিত্র চালান; অন্য জায়গায় টেনে ক্যামেরা ঘোরান।
গাড়ি / হাঁটা দিয়ে ওঠানামা করুন। ছবি ও মানচিত্রের বোতাম ব্যবহার করুন।
মেনুতে যান নির্বাচন, আলো, শব্দ, গ্রাফিক্স, জার্নাল ও ভ্রমণসূচি আছে।
ডেস্কটপে WASD / তীর, E, P, Esc ব্যবহার করুন।

## বর্তমান কাজ

২০টি জার্নাল স্থান, ৩২টি ঐচ্ছিক ভ্রমণ, ছবি ও সরবরাহের কাজ।
রাস্তার গ্রাফ ধরে নির্দেশনা, রং আনলক, ট্রাফিক ও পথচারী,
স্থানীয় save/load এবং ছবি অ্যালবাম রয়েছে।

মানচিত্র প্রক্রিয়াগত ও সংকুচিত। ঐতিহাসিক স্থাপনা ব্যাখ্যামূলক মডেল।
বাস্তব সড়কের নির্ভুল জ্যামিতি এখনও যুক্ত হয়নি।
৩–৫ ঘণ্টার কনটেন্টের লক্ষ্য এবং স্থানীয় খেলোয়াড়ের পর্যালোচনা যাচাই বাকি।

## Build ও পরীক্ষা

Godot 4.4.1 দিয়ে project.godot খুলুন।
Android export-এর জন্য matching templates, JDK 17 ও Android SDK 34 ব্যবহার করুন।
QA release APK পরীক্ষার জন্য debug key দিয়ে signed। প্রকাশের জন্য নিজস্ব release key প্রয়োজন।

Godot headless পরীক্ষায় ১৩৭টি check সফল হয়েছে।
এতে রুট, simulated trip actions, আলো মেলানো, যান নির্বাচন, চলাচল, মানচিত্র ও save পরীক্ষা রয়েছে।
বাস্তব ছবি capture, touch, Android install, ৩০ FPS ও ৫–১০ জনের playtest যাচাই হয়নি।

## স্থানীয় সূত্র

লক্ষ্মীপুর জেলা সরকারি পোর্টালের দর্শনীয় স্থানের তালিকা:
https://file-chittagong.portal.gov.bd/uploads/7d1691a1-c59f-4135-b816-709b46da74f9/66c/435/a4c/66c435a4c11cd728472757.pdf

https://beautifulbangladesh.gov.bd/district-destination/lakshmipur/heritage/225
https://www.sadai.gov.bd/market-directory?page=240

স্থানের নাম যাচাইয়ের জন্য ব্যবহৃত। মডেলগুলো নিজস্ব সরলীকৃত শিল্পকর্ম।

## 1.2 QA additions
Menu → পরীক্ষার তথ্য ও FPS opens frame timing and touch counters. The FPS overlay is optional. See QA.md for device and local playtest procedures and map references.
Headless tests: 137 existing checks passed and additional diagnostics, touch and menu checks passed. Godot reported an ObjectDB cleanup warning on headless exit. Physical Android performance, real touch behavior and local playtests remain unverified.

## 1.3 geographic corridor
The menu item N809 ভৌগোলিক পথে চালান opens a separate guided driving corridor. It uses the stored N809 geographic polyline, projected locally and compressed to 22% scale. Road width, scenery and vehicles are illustrative. The corridor is not a navigation aid and does not replace the fictional main world. The stored line ends at the northern extent of the source data, before the bus stand.

Data attribution: Bangladesh Bureau of Statistics (BBS), ECDS open data portal and Roads and Highways Department, via Wikimedia Commons. Source https://commons.wikimedia.org/wiki/Data:Bangladesh_N809_national_highway.map . The derived coordinate database is distributed under ODbL 1.0 https://opendatacommons.org/licenses/odbl/1-0/ . Original metadata and attribution are included in n809_route.json. Local road conditions and all other locations require field verification.

Run corridor checks with Godot --headless --path . --script res://tests/qa_corridor.gd .

## 1.4 QA status
The earlier atlas provided six reference points and the N809 polyline. It has since been replaced by the district vector atlas described in section 2.0. The previous six points had varying precision and were not surveyed coordinates.

Headless checks passed for the original 137 checks, corridor, atlas and touch diagnostics. Headless audio playback is disabled to avoid retaining audio playback objects during automated tests. Device FPS, touch feel, full map verification, player feedback and publisher release identity remain unverified.

## 1.5 performance and feedback
Static collision and camera checks now use a spatial grid. A regression test compared 3,000 queries against the full obstacle list with no missing intersections. This measures correctness on the test machine, not Android FPS. The menu now includes খেলার মতামত, which stores notes and session counters locally in user://playtest_notes.json. No feedback is uploaded automatically.

## 1.7 map return
The local map and geographic atlas now have a visible return button at the top. Android back closes the map or returns from the atlas and N809 corridor. Automated notification and button tests passed. Physical Android back behavior remains to be confirmed on device.

## 1.8 live minimap
The gameplay HUD shows a north-up minimap centered on the player. The arrow indicates heading, roads and nearby journal points are drawn, and active trip guidance appears in gold. The caption shows the nearby location or area. Tap the minimap to open the full map. Automated checks cover projection, clipping, heading, location and opening the map.

## 1.9 physics source update
Player vehicles now use vehicle-specific acceleration, braking, coasting and steering rates. Moving traffic responds to impact with a mass-weighted speed change. The N809 corridor now checks shoulder edges and nearby roadside trees, with collision slowdown and steering response. Static obstacles and corridor scenery use spatial grids to limit collision checks.

The earlier Android export preset targeted version 1.9.0-preview (code 9). The current preset targets version 2.0.0-preview (code 10) and `builds/Pathghat-2.0-QA.apk`; this APK has not been exported. Android touch feel, map rendering performance and frame time need physical-device verification.

## 2.0 Lakshmipur district atlas
The geographic atlas now draws the mapped Lakshmipur district boundary, all five mapped upazila boundaries, 2,326 OSM road ways, 198 waterways, 3,597 mapped water polygons, and 154 named OSM places and public-service features. It supports pan, zoom, selecting and searching named entries. District and upazila geometry is stored in WGS84 and projected for display with a local latitude correction.

The vector export is `lakshmipur_map.json`; `tools/build_lakshmipur_map.py` rebuilds it from the raw Overpass extracts in `geodata/`. OSM snapshot: 2026-12-27. OSM data is © OpenStreetMap contributors and available under ODbL 1.0. The atlas links to the Bangladesh Bureau of Statistics (BBS) 2022 Lakshmipur District Report for administrative reference.

This dataset is a detailed mapped-data base, not a verified exhaustive gazetteer: OSM name coverage does not include every BBS village, market, bridge, or public place. OSM boundary and feature accuracy varies, and field verification is still needed. The main 3D driving world remains the existing compact fictional layout; the district atlas is an integrated real-world exploration/reference map, not yet a district-scale 3D driving world. Do not use it for navigation or emergency response.

The four directional touch buttons were replaced by one shared circular joystick in the main game and N809 driving corridor. It provides analog throttle and steering while driving, and camera-relative 360-degree movement while walking. Its size adapts to viewport height, it returns to center after release, and keyboard controls remain available on desktop. Android hardware behavior still needs device testing.
