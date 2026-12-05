# Sky3D — Three Material Shaders Only

This folder contains three separated Godot 4 sky shader materials:

- `Sky_DayNight.gdshader` — day/night atmospheric sky gradient.
- `Sun_Disk.gdshader` — independent sun disk and halo.
- `Cloud_Layer.gdshader` — independent procedural cloud layer.

No GDScript, scene, texture, image, moon, or upstream runtime files are included.
These are standalone separated shader implementations based on concepts in Sky3D,
not drop-in replacements for the complete Sky3D addon. The host project must assign
the shaders to separate Sky materials/passes and provide its own light direction.

The cloud shader is procedural and has no external texture dependency.
See `LICENSE.txt` for upstream license terms and attribution.
