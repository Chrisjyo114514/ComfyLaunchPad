# ComfyLaunchPad

**English** · [简体中文](README.zh-CN.md) · [日本語](README.ja.md)

> **Early preview / 测试版** — this is an early release that has not been fully tested yet. Please report problems in [Issues](https://github.com/Chrisjyo114514/ComfyLaunchPad/issues).

A small one-window launcher for **ComfyUI on Windows**. One desktop icon to start, stop and open ComfyUI, **jump straight into a saved workflow**, and run the companion web apps that depend on ComfyUI.

![ComfyLaunchPad](docs/screenshot.png)

## Features

- **Works wherever ComfyUI is installed**: it finds the portable build or a manual (git + venv) install by itself, on any drive. If it can't, it asks you once and remembers your answer.
- **Model presets**: choose the model before launching (e.g. Anima, NoobAI, MOSS, Krea). A preset shows only the workflows made for that model, and can swap a different checkpoint / diffusion model / text encoder / VAE into them, so one SDXL workflow can serve several checkpoints.
- **Workflows**: pick a saved workflow and click *Start with this workflow*. ComfyUI starts if needed and opens with that workflow already loaded. You can link apps to a workflow so they start with it.
- **App packages**: any local web app (H3 Motion, your own tools…) can be added with *Add app…*. App authors can ship a `comfylaunchpad.app.json` so users only pick the folder.
- **Start / Stop / Open web / Outputs folder** for each service, with live status (Running / Starting / Stopped).
- **Start all** starts services in dependency order. A companion app waits until ComfyUI is actually listening on its port.
- **Stop all** stops dependents first, then ComfyUI. Stopping is targeted: it only ends processes that belong to that service, never every `python.exe`.
- Tray icon and minimize-to-tray.
- English / 简体中文 / 日本語 UI (follows your Windows language).
- No install or admin rights needed. It's plain PowerShell (built into Windows 10/11), with nothing to compile and nothing hidden.

## Install

1. Download the ZIP from **Releases** (or *Code → Download ZIP*) and unzip it anywhere.
   Putting it **inside or next to your ComfyUI folder** makes detection instant.
2. Double-click **`install.bat`**.
   It unblocks the downloaded files, creates a **ComfyLaunchPad** shortcut on the Desktop and in the Start Menu, checks your ComfyUI, and opens the launcher.

To remove it, run `uninstall.bat` (it removes the shortcuts) and delete the folder.

## Configuration

The first run creates `config.json` next to the script. Click **Edit config** to change it, then **Reload**.

```json
{
  "language": "auto",
  "minimizeToTray": true,
  "services": [
    {
      "id": "comfyui",
      "name": "ComfyUI",
      "type": "comfyui",
      "path": "",
      "args": "",
      "port": 8188,
      "console": "minimized"
    }
  ]
}
```

| Key | Meaning |
|---|---|
| `language` | `auto`, `en`, `zh`, `ja` |
| `minimizeToTray` | Hide to the tray when minimized |
| `type` | `comfyui` (auto-detected) or `command` (any `.bat` / `.cmd` / `.exe`) |
| `path` | ComfyUI folder, or the app's folder. Empty = auto-detect. Relative paths are relative to the launcher folder; `%ENV%` variables work. If the saved path stops working, it auto-detects again. |
| `args` | Extra ComfyUI arguments, e.g. `--lowvram`, `--port 8189`, `--listen`. Portable builds default to `--windows-standalone-build`. `--port` and `--output-directory` are picked up automatically. |
| `start` | Run this file instead of building the command (e.g. your own `run_xxx.bat`). Required for `command` services. |
| `stopScript` | Optional `.ps1` / `.bat` to run instead of the built-in stop logic |
| `port` | Port that means "running" |
| `url` | Page opened by **Open web** (default `http://127.0.0.1:<port>`) |
| `dependsOn` | `id` of a service that must be up first (used by **Start all**) |
| `startTimeout` | Seconds to show "Starting…" (default 180) |
| `console` | `minimized` (default), `normal`, or `hidden` (output goes to `logs/`) |

Other keys: `appPaths` (folders of added apps), `workflowApps` (which apps start with which workflow), `lastWorkflow`. These are managed from the window.

## Workflows

The list shows every workflow saved in ComfyUI (`ComfyUI/user/default/workflows`, the place Ctrl+S saves to), including subfolders.

- **Start with this workflow**: starts ComfyUI (and linked apps) if needed, then opens the browser with that workflow loaded.
- **Linked apps…**: tick the apps that should start together with this workflow (e.g. a video workflow + H3 Motion).
- **Import…**: copy `.json` workflow files into ComfyUI's workflows folder.
- **Folder**: open the workflows folder.

Loading a workflow from outside needs a tiny ComfyUI extension, **ComfyLaunchPad-Bridge** (in [`comfyui/`](comfyui/ComfyLaunchPad-Bridge)). It adds no nodes and only reads `.json` files inside the workflows folder. The launcher asks before installing it into `custom_nodes`, and offers to restart ComfyUI if it is running.

## Model presets

The **Model** row sits above the workflow list.

- Picking a model shows only that model's workflows. *(no model preset)* shows all of them.
- **New… / Edit…** opens the preset editor. You give it a name, tick the workflows that use the model, and optionally choose files to swap in for the **main model** (checkpoint or diffusion model), **text encoder** and **VAE**. You can also add extra ComfyUI arguments for this model; they are applied when the launcher starts ComfyUI.
- The file lists come from `ComfyUI/models` and from the paths in `extra_model_paths.yaml`, so models shared with Forge / A1111 show up too.
- Swapping works inside subgraphs as well. If a file is missing, the preset is marked in the list and the launcher tells you before starting.

Presets are stored in `config.json` under `models`:

```json
{ "id": "noob", "name": "NoobAI XL", "workflows": ["SDXL basic.json"], "set": { "ckpt_name": "noobaiXL.safetensors" }, "args": "" }
```

`set` keys are loader widget names: `ckpt_name`, `unet_name`, `clip_name`, `clip_name1`/`clip_name2`, `vae_name`.

## Apps

Click **Add app…** and choose the app's folder.

- If the folder contains `comfylaunchpad.app.json`, it is added as-is.
- Otherwise you're asked for the start file, the port and whether it needs ComfyUI, and a manifest is written to `apps/<id>/app.json`.

The manifest format, for app authors, is in [docs/APP_MANIFEST.md](docs/APP_MANIFEST.md). A template is in [`examples/comfylaunchpad.app.json`](examples/comfylaunchpad.app.json).

## How "Stop" decides what to end

For each service it ends, with its child processes:

1. the console window this launcher opened (checked by PID **and** start time);
2. processes whose command line contains that service's `main.py` or start file;
3. for `comfyui`: a Python process inside the ComfyUI folder that runs `main.py`, or the Python `main.py` process listening on the ComfyUI port;
4. for `command`: processes whose executable lives inside the app's folder. This rule is skipped if another service lives inside the same folder.

If that isn't right for your app, set `stopScript`.

## Troubleshooting

Run the check without the window:

```
powershell -NoProfile -ExecutionPolicy Bypass -File ComfyLaunchPad.ps1 -SelfTest
```

It prints which ComfyUI was found and the exact command that will run.

- **"ComfyUI not found"**: click **ComfyUI folder…** and pick the folder that contains `python_embeded` (portable) or `main.py` (manual install).
- **Nothing happens on double-click**: run `install.bat` again (it unblocks the files), or start the `.ps1` with the command above to see errors.

## License

MIT © 2026 MOICHI
