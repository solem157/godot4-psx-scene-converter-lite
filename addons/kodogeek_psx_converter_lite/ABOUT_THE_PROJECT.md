# About the Project

**KODOGEEK Godot 4 PSX Scene & Material Converter Lite (MIT)** is a lightweight, native Godot 4.4+ EditorPlugin (`tested on Godot 4.7.2`) that converts `StandardMaterial3D` surfaces into crisp PSX `ShaderMaterial` assets, audits blurry or mipmapped textures in the open scene, and builds a 1-click `320x240` `NEAREST` `SubViewport` camera rig.

## Compatibility

- **Engine:** Godot 4.4+ (tested on Godot 4.7.2)
- **Renderers:** GL Compatibility and Forward+
- **Dependencies:** Pure GDScript 2.0, zero external dependencies, zero autoloads
- **License:** MIT (`LICENSE.txt`)

## Features

1. **Single-Mesh / Single-Material Convert:** Converts the selected `MeshInstance3D`'s `StandardMaterial3D` surface(s) to `ShaderMaterial` using `shaders/psx_lit_lite.gdshader` (`filter_nearest`, `textureLod(..., 0.0)` with zero mipmap blur, configurable vertex snap resolution, configurable `affine_amount` anti-warping, automatic preservation of `albedo_texture`, `albedo_color`, `uv1_scale`, `uv1_offset`, and alpha scissor).
2. **Mipmap & Texture Audit (Read-Only):** Scans the currently open scene and reports every `StandardMaterial3D` using linear or mipmapped filtering and every `.import` texture file still configured with `mipmaps/generate=true`.
3. **1-Click SubViewport `320x240` Rig Helper:** Generates a `SubViewportContainer` (`TEXTURE_FILTER_NEAREST`, `stretch = true`) + `SubViewport` (`320x240`, MSAA/TAA disabled) + `Camera3D` rig wired to the open scene root.

## Installation

1. Copy `addons/kodogeek_psx_converter_lite/` into your Godot 4 project's `addons/` folder.
2. Open **Project -> Project Settings -> Plugins** and enable **KODOGEEK PSX Scene & Material Converter Lite**.
3. Use the **PSX Converter Lite** dock on the right panel of the Godot Editor.

## Core API (`PSXConverterLiteCore`)

- `PSXConverterLiteCore.convert_standard_material(src_mat, snap_res, affine_amount, enable_snap) -> ShaderMaterial`
- `PSXConverterLiteCore.convert_single_mesh_instance(mesh_inst, snap_res, affine_amount, enable_snap) -> Dictionary`
- `PSXConverterLiteCore.audit_scene_textures(scene_root) -> Array[Dictionary]`
- `PSXConverterLiteCore.create_subviewport_rig(scene_root, resolution) -> Dictionary`

## Production & AI Disclosure

All GDScript plugin code, shaders, and procedural test assets were authored locally in Godot 4 and Python without any generative AI image or audio tools. AI coding tools assisted with code and text.
