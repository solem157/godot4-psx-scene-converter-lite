# KODOGEEK Godot 4 PSX Scene & Material Converter Lite (MIT)

A lightweight, native **Godot 4.4+ EditorPlugin** (tested on **Godot 4.7.2**) that turns blurry `StandardMaterial3D` surfaces into crisp PS1/PSX `ShaderMaterial` assets, audits mipmap leaks in your open scene, and builds a 1-click `320x240` `NEAREST` `SubViewport` camera rig.

- **Renderers:** GL Compatibility & Forward+
- **Dependencies:** None (pure GDScript 2.0, zero autoloads)
- **License:** MIT

## Features (Lite — Free MIT)

1. **Single-Mesh / Single-Material Convert**
   - Converts the selected `MeshInstance3D`'s `StandardMaterial3D` to `ShaderMaterial` using `psx_lit_lite.gdshader`.
   - Enforces `filter_nearest` and `textureLod(..., 0.0)` to eliminate mipmap blur.
   - Configurable PSX vertex snap resolution (default `320x240`) and `affine_amount` (0.0 perspective-correct to 1.0 full PS1 affine).
   - Automatically preserves `albedo_texture`, `albedo_color`, `uv1_scale`, `uv1_offset`, and alpha scissor threshold.
2. **Mipmap & Texture Audit (Read-Only)**
   - Scans the open scene and reports every `StandardMaterial3D` still using linear/mipmapped filtering and every `.import` file with `mipmaps/generate=true`.
3. **1-Click SubViewport `320x240` Rig Helper**
   - Creates a ready-to-use `SubViewportContainer` (`TEXTURE_FILTER_NEAREST`, `stretch = true`) + `SubViewport` (`320x240`, MSAA/TAA disabled) + `Camera3D` in the current scene.

## Installation

1. Download the latest release ZIP (`Godot4_PSX_Converter_Lite_v1.0.0.zip`) or install from the **Godot Asset Library**.
2. Extract `addons/kodogeek_psx_converter_lite/` into your project's `addons/` directory.
3. Enable **KODOGEEK PSX Scene & Material Converter Lite** under **Project -> Project Settings -> Plugins**.
4. Open the **PSX Converter Lite** dock in the right sidebar of the Godot Editor.

## Lite vs. Pro Comparison

| Feature | Lite (MIT — Free) | Pro (Commercial — $6.99) |
|---|---|---|
| Single-Mesh / Single-Material PSX Convert | Yes | Yes |
| Read-Only Scene Mipmap & Texture Audit | Yes | Yes |
| 1-Click `320x240` `NEAREST` SubViewport Rig | Yes | Yes |
| Recursive Folder Batch Converter (`.tscn`, `.glb`, `.tres`) + `.bak` Undo | — | Yes |
| Batch `.import` Mipmap Killer (`mipmaps/generate=false`, lossless) | — | Yes |
| 4 Calibrated PSX Lighting & Fog Presets (`60–70%` shadow + Bayer `4x4` + `RGB555`) | — | Yes |
| GL Compatibility + Forward+ Dual Validator | — | Yes |

Get the **Pro** edition on itch.io or Gumroad: https://kodogeek.itch.io/godot4-psx-scene-converter

## Production & AI Disclosure

All GDScript plugin code, shaders, and procedural test assets were authored locally in Godot 4 and Python without any generative AI image or audio tools. AI coding tools assisted with code and text.
