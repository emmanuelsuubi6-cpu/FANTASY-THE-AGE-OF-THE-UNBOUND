# ELYNDRA — Visual Fidelity Upgrade

This pass raises the First Frontier's visual baseline without introducing external asset downloads or runtime network dependencies.

## Procedural PBR material library

The native Godot chapter now generates five deterministic, tileable PBR material sets at startup: 1024 × 1024 on desktop and 512 × 512 on mobile:

- Weathered path earth
- Mossy architectural stone
- Oak timber
- Slate roof tile
- Deep teal cloth

Each set includes albedo, tangent-space normal, and roughness textures. The maps are generated from seeded layered grain, broad variation, fine surface noise, and material-specific masks. The same seed produces the same result on every launch. The materials use mipmapped engine texture sampling and repeatable UVs, so the same library can be reused across props and structures.

The terrain also retains its world-space procedural color variation, while the new PBR surfaces add close-range microdetail to the path, stone, wood, roof, and cloth.

## Geometry and silhouette pass

The village houses now include exposed timber framing, a stone footing, paired emissive windows, a chimney and cap, and additional structural trim.

The forest trees now use five overlapping canopy masses, visible angled limbs, and spreading roots rather than a trunk with only three identical foliage clumps.

Humanoid characters now include layered tabards, a leather belt and buckle, a mantle collar, bracers, boots, and facial eye details. These are modular mesh pieces attached to the existing character rig root, preserving the current gameplay and interaction architecture.

## Quality and performance notes

- The material maps are 1024 × 1024 on desktop and 512 × 512 on mobile, generated locally; they are not downloaded or stored as imported texture files.
- Geometry remains procedurally authored Godot mesh primitives and mesh assemblies. This is a stylized vertical-slice art pass, not a finished AAA photogrammetry or sculpted asset library.
- The increased foliage and trim add draw calls. Profile on representative Android hardware before raising shadow resolution, foliage density, or mesh subdivision further.
- Use GPU instancing / MultiMesh for repeated foliage and prop families before scaling the forest substantially.
- Keep a mobile quality tier with reduced shadow distance, volumetric fog, glow, and foliage density; retain the high tier for desktop.
- Final production art still needs authored, UV-unwrapped hero assets, consistent PBR texture sets, LOD chains, collision proxies, animation rigs, and platform-specific texture compression.

## Validation

The project is validated through the repository's GitHub Actions pipeline. The platform export workflow imports the Godot project and exports Windows x64 and Android ARM64 builds. A successful export confirms project import and packaging, not physical-device performance or artistic acceptance.

## Mobile performance tier

Android and iOS builds detect the mobile platform and use a conservative rendering budget: 256 × 256 procedural PBR maps, lower terrain tessellation, fewer forest trees, fewer rain particles, shorter directional shadow distance, and no volumetric fog. Desktop keeps the full 512 × 512 maps, denser forest, heavier rain and volumetric fog. Both tiers share the same gameplay and save format.

## PBR sampling quality and profession content

Desktop PBR maps are 1024 × 1024; mobile maps are 512 × 512. Albedo, tangent-space normal and roughness maps receive mip chains and anisotropic filtering, improving oblique surface sampling and reducing distant texture shimmer. These remain deterministic procedural materials, not hand-authored 4K scans or replacement sculpted meshes.
