# QA report — 1.6 preview

## Completed
Godot 4.4.1 headless: 137 existing checks passed. Atlas, corridor, notes, touch geometry and input checks passed. 3,000 spatial-grid comparisons found zero missing intersections. Touch controls were resized after visual inspection showed overlap.

## Desktop rendering
Windows, NVIDIA GeForce RTX 2050, OpenGL Compatibility, 1152 × 648, dummy audio. Automated forward input for 360 rendered frames per zone. Camera reset between zones. Results are specific to this machine and run.

| Zone | Frames | Reported average FPS | p95 frame time | Frames above 33.34 ms |
| --- | ---: | ---: | ---: | ---: |
| Market | 360 | 145 | 10.8 ms | 0 |
| Village | 360 | 145 | 10.4 ms | 0 |
| Landing | 360 | 145 | 10.8 ms | 0 |

## Outstanding
Y05 appeared in Windows as a portable device but exposed no storage and was not listed by the Android device tool. No physical Android FPS or touch measurements were obtained. No human playtest was conducted. Full local geographic validation and publisher-controlled release identity remain outstanding. Desktop screenshots are reference previews.

## Device test
Open the menu, choose পরীক্ষার তথ্য ও FPS, reset counters and enable the overlay. Drive in each zone, test simultaneous steering and acceleration, and check camera dragging with another finger. Open খেলার মতামত to record issues locally. Test background and resume, photo capture and save/load. Record model, Android version and graphics setting with results.
