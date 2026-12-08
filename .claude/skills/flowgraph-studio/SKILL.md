---
name: flowgraph-studio
description: Opens, navigates, and operates FlowGraph Studio inside Google Flow. Use when launching FlowGraph Studio, wiring or running node pipelines, using Figma-style canvas shortcuts, inspecting or pasting images, browsing execution history stacks, or exporting/importing ZIP archives.
---

# FlowGraph Studio — Google Flow Skill

## 1. Overview & Supported Models
**FlowGraph Studio** is a visual node-based pipeline inside **Google Flow** (`flow.google.com`) that connects inputs, AI generation/processing nodes, and storyboard/media outputs.

- **Text & Prompt Synthesis:** Gemini via `Flow.generate.text()` (modes such as *Cinematic 70mm*, *Fashion & Moodboard*, *Surrealist VFX*, *Architectural Clean*).
- **Image Generation:** `🍌 Nano Banana Pro` (with `🍌 Nano Banana 2.1` and `🍌 Nano Banana 2 Lite` options) via `Flow.generate.image()`, supporting aspect ratios (*16:9 Widescreen*, *1:1 Square*, *9:16 Vertical*, *4:3 Standard*, *3:4 Portrait*) and reference assets.
- **Video Generation (I2V / T2V):** `Omni 1.1 Flash` (with `Veo 3.1 - Lite`, `Veo 3.1 - Fast`, `Veo 3.1 - Quality` options), durations (*4s*, *6s*, *8s*, *10s*), and resolutions (*720p*, *360p (fast)*).
- **Media & Export:** `Flow.upload()`, `Flow.media.select()`, and `Flow.download()`.

## 2. How to Open & Launch
1. Open the target Google Flow project (`https://flow.google.com/project/<project-id>/...`) or select it from the Google Flow project list.
2. Open **FlowGraph Studio** from the project tools list or direct tool URL (`/project/<project-id>/tool/<tool-id>`).
3. Select the workspace mode:
   - **Tool:** Interactive mode for building, wiring, running, and inspecting the graph.
   - **Edit:** Tool Builder editing mode for modifying underlying tool configuration.
4. Confirm the canvas loads with **FlowGraph STUDIO** (`Workspace / Main Graph`, node/wire count), the left **THƯ VIỆN NODE** sidebar, the **Chạy** / **Chạy Pipeline** controls, and zoom controls (`100%`).

## 3. Pipeline Nodes & Wiring
### Node Types (THƯ VIỆN NODE)
- **Prompt Seed (`Creative Prompt Seed`):** Prompt input with character count, quick snippets, and `{variable}` tokens (e.g., `{subject}`, `{lighting}`, `{style}`).
- **Media Ref:** Attaches reference media from the Flow Media Gallery (`Flow.media.select()`) or uploaded/pasted assets (`Flow.upload()`).
- **Ref Parameter (`Reference Parameter`):** Extracts `{variable}` placeholders from upstream prompt seeds, maps replacement values (with optional *Match Case*), and passes resolved values downstream.
- **Prompt Merger:** Combines multiple prompt inputs by priority order and delimiter.
- **Director AI (`Prompt Director AI`):** Expands or refines prompts with Gemini (`✨ Gemini Auto`, `Gemini 2.5 Flash`, `Gemini 2.5 Pro`) and director presets.
- **Style Matrix:** Injects modular style modifiers into downstream generation nodes.
- **Banana Pro Image Lab (`Banana Pro Image Lab`):** Generates images from merged prompts and up to 10 reference sources (`REF SOURCES`).
- **Motion Synthesizer (`Omni Video` / I2V):** Generates video motion from frames, prompts, or reference assets.
- **Storyboard Composite Out (`Compositor`):** Arranges generated images/frames into layouts (*Comparison Split*, *Filmstrip Horizon*, *2x2 Matrix Board*).

### Adding & Running Nodes
- Click a node in **THƯ VIỆN NODE** to add it to the canvas.
- Double-click a node port (`+` or `○`) to quick-add a compatible connected node and auto-wire it, or drag between ports manually.
- Click **Chạy** / **Chạy Pipeline** to execute connected nodes topologically.

## 4. Figma-Consistent Shortcuts & Canvas Controls
- **Pointer (`V`):** Select and move nodes (`CHẾ ĐỘ CHUỘT` -> `Pointer (V)`).
- **Hand (`H`):** Pan mode (`CHẾ ĐỘ CHUỘT` -> `Hand (H)`).
- **Space + Drag** or **Middle-Click + Drag:** Pan across the canvas.
- **Ctrl / ⌘ + Scroll:** Zoom anchored to the pointer.
- **Shift + 1:** Fit all nodes into view.
- **Ctrl / ⌘ + 0:** Reset zoom to `100%`.
- **Ctrl / ⌘ + D:** Duplicate selected node with offset.
- **Ctrl / ⌘ + C / Ctrl / ⌘ + V:** Copy/paste nodes or paste clipboard images (ignored when typing inside prompt textareas).
- **Backspace / Delete:** Delete selected node or wire.
- **Esc:** Clear selection or close dialogs.
- **Arrow Keys / Shift + Arrow Keys:** Nudge selected node by `10px` (`40px` with `Shift`).
- **Ctrl / ⌘ + Enter:** Run the full pipeline topologically.
- **Shift + Enter:** Run only the selected node.
- **?:** Open the shortcuts cheat sheet.

## 5. Image Paste, Inspection Dialog, History Stack & ZIP Archives
- **Direct Image Paste (`Ctrl/⌘ + V`):** Updates a selected input media node, or creates a new pasted image node at the cursor and registers it via `Flow.upload({ base64, mimeType })` to obtain a `mediaId`.
- **Image Details Dialog:** Clicking an image thumbnail opens a larger inspection view showing natural dimensions (`width × height`), MIME type, model, aspect ratio, prompt, media IDs, copy-prompt button, and `Flow.download()` export.
- **Execution History Stack:** Successful runs on process nodes push a snapshot (settings, parameters, timestamp, and output media/ID) onto that node's history stack (`v1`, `v2`, `v3`, ...). Users can click version pills to restore past runs or open the side-by-side comparison view.
- **ZIP Archive Export & Import:** Export and import `.zip` archives containing graph topology, node settings, execution history metadata, and binary media assets (attached references, generated images, videos, and composite boards).