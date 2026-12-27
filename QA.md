# Pathghat QA 1.2

## Device test
Install the QA APK on an arm64 Android phone. Record phone model, Android version, graphics setting and battery/temperature conditions. Open menu → পরীক্ষার তথ্য ও FPS, reset counters and enable FPS. Drive through the market, village and river landing for 10 minutes each. Record the session frame count, percentage over 33.34 ms and worst frame time. Repeat at low graphics. The overlay reports frame delta, including pauses in rendering, and is not a GPU profiler.

## Touch checklist
- Hold forward and turn simultaneously. Release both in either order.
- Drag the camera with a second finger while driving.
- Slide between forward and reverse. Lift all fingers and confirm motion stops.
- Compare acceleration, braking and steering across the motorcycle, default car, pickup and small car.
- Bump moving traffic at low and higher speed. Confirm the player slows or rebounds and traffic continues without repeated jitter.
- In the N809 corridor, steer into both road edges and the roadside trees. Confirm the car stays out of scenery and can steer away after contact.
- Open the menu while holding a control, return and confirm no stuck input.
- Background and resume the app. Check controls and saved progress.
- Repeat in different screen sizes. Check Bengali text, button overlap and photo capture.

## Physics update 1.9
The 1.9 source changes are not included in the linked 1.8 APK. Export the 1.9 QA APK before starting this checklist. Record edge contacts, traffic impacts and frame timing on a physical arm64 Android device; these checks have not been completed yet.

## Local playtest
Recruit 5–10 local players with their consent. Give each a route, a photo task and a delivery task. Record completion, time, confusion points and device issues without collecting personal identifiers. Ask local reviewers to flag incorrect place names, relative positions and road connections. Prioritize repeated issues and retest fixes.

## Map accuracy
The world remains a compressed fictional road layout inspired by Lakshmipur. It is not suitable for real navigation. These independently referenced anchors are for reviewer comparison only and do not establish road geometry:
- Dalal Bazar Zamindar Bari, approximately 22.9683, 90.8044. https://commons.wikimedia.org/wiki/Category:Dalal_Bazar_Zamindar_Bari (photo viewpoints)
- Moju Chowdhury Hat, approximately 22.87389, 90.78389. https://en.wikipedia.org/wiki/Moju_Chowdhury_Hat
A faithful map needs verified road geometry, land use and local review. The remaining journal positions are illustrative.

## Release
This build is for QA only. The publisher must supply its own release identity and complete store review. Physical device tests and human playtests remain unverified.
