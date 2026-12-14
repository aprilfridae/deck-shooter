# Meridian city scenes

Run from the repository root in Blender 5.2. The build generates editable scenes and camera renders in `build/city`, plus the Luau layout modules under `src/client`. Save any hand-edited scenes under separate names before regenerating. The Python generators are the source for the game layouts.

```powershell
H:\blener\blender.exe --background --factory-startup --disable-autoexec --python-exit-code 1 --python tools/city/build.py -- Hex Outpost
lune run tests/run.luau
```

Use one stud per Blender unit. Blender coordinates (x, y, z) become Studio (x, z, -y) relative to the arena origin. The last collection in each file approximates the server collision shell for preview. The game keeps the actual shell, its triggers, weather, physics and props. Blender uses bevels, procedural surfaces and Cycles lighting. Studio uses the exported box and cylinder transforms with eight packaged material variants and native materials. Both scenes omit signage and emissive trim. The texture IDs are in default.project.json.

- Hex uses `hex_district.py` for the city and `collapse.py` for the broken rail span.
- The Outpost uses `outpost_district.py` for the exchange and `harbor.py` for the waterfront.
- `District.client.luau` builds one local folder named Meridian under the current destination, then discards it on travel. `CityKit` decodes positions and sizes in hundredths of a stud, followed by optional right and up vectors in ten-thousandths. All scenery is anchored and excluded from touch, collision and queries.
- In Play, inspect the plaza from both lookout ramps. Check that the rain shaft is clear overhead from all four approaches, then inspect the two kiosks and dock windows. Use the return terminal and verify there is only one active Meridian folder with the Ready attribute.
