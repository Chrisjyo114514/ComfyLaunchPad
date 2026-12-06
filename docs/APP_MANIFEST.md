# App manifest (`comfylaunchpad.app.json`)

Any program that runs a local web page, especially one that talks to ComfyUI, can appear in ComfyLaunchPad with its own Start / Stop / Open web buttons.

## For app authors

Add a file named **`comfylaunchpad.app.json`** to the root of your project:

```json
{
  "id": "my-app",
  "name": "My App",
  "type": "command",
  "start": "start.bat",
  "stopScript": "",
  "port": 8790,
  "dependsOn": "comfyui",
  "startTimeout": 120
}
```

Users then click **Add app…** in ComfyLaunchPad and pick your project folder. That's all.

## For users

- If the app has a `comfylaunchpad.app.json` (or `app.json`), **Add app…** just remembers the folder (saved in `appPaths` in `config.json`).
- If it doesn't, **Add app…** asks for the start file, the port, and whether it needs ComfyUI. It then writes a manifest to `apps/<id>/app.json` next to the launcher, so nothing is written into the app's own folder.
- To remove an app, delete its folder under `apps/`, or remove its path from `appPaths`, then click **Reload**.

## Fields

| Field | Required | Meaning |
|---|---|---|
| `id` | yes | Unique, lowercase, no spaces. Used by `dependsOn` and by workflow links. |
| `name` | | Shown in the window. Defaults to `id`. |
| `type` | | `command` (default). `comfyui` is also allowed. |
| `path` | | The app folder. Defaults to the folder containing the manifest. Relative paths are relative to the manifest. |
| `start` | yes | `.bat`, `.cmd`, `.exe` or `.ps1`, relative to `path`. |
| `startArgs` | | Extra arguments for `start`. |
| `stopScript` | | `.ps1` / `.bat` used instead of the built-in stop. |
| `port` | | Port that means "running". Also used for **Open web**. |
| `url` | | Page for **Open web** (default `http://127.0.0.1:<port>`). |
| `dependsOn` | | `id` of a service to wait for, usually `comfyui`. |
| `startTimeout` | | Seconds to show "Starting…" (default 180). |
| `console` | | `minimized` (default), `normal`, or `hidden` (output goes to `logs/`). |

## Built-in stop behaviour

Without a `stopScript`, Stop ends, together with their child processes:

1. the console window ComfyLaunchPad opened;
2. processes whose command line contains the `start` file path;
3. processes whose executable is inside the app folder. This rule is skipped when another service lives inside that same folder.

If your app starts helpers from elsewhere (for example a system-wide Node or Python), ship a `stopScript`.
