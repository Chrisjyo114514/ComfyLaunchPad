"""
ComfyLaunchPad Bridge
Lets ComfyLaunchPad open ComfyUI with a chosen workflow:
    http://127.0.0.1:8188/?clp_workflow=<path relative to user/default/workflows>
    optional: &clp_set={"ckpt_name": "other.safetensors"}  (swap model files in loader nodes)
It adds no nodes. MIT License.
"""
import json
import logging
import os
import urllib.parse

from aiohttp import web

import folder_paths
from server import PromptServer

WEB_DIRECTORY = "./web"
NODE_CLASS_MAPPINGS = {}
NODE_DISPLAY_NAME_MAPPINGS = {}
__all__ = ["WEB_DIRECTORY", "NODE_CLASS_MAPPINGS", "NODE_DISPLAY_NAME_MAPPINGS"]


# widget name -> ComfyUI model folder used to check that the file exists
WIDGET_FOLDERS = {
    "ckpt_name": "checkpoints",
    "unet_name": "diffusion_models",
    "clip_name": "text_encoders",
    "clip_name1": "text_encoders",
    "clip_name2": "text_encoders",
    "clip_name3": "text_encoders",
    "vae_name": "vae",
}


def _widget_names(node):
    """Names of a node's widgets, in widgets_values order (as far as the saved JSON tells us)."""
    return [i["widget"]["name"] for i in node.get("inputs", []) if isinstance(i, dict) and isinstance(i.get("widget"), dict) and "name" in i["widget"]]


def _all_node_lists(wf):
    yield wf.get("nodes", [])
    defs = wf.get("definitions")
    if isinstance(defs, dict):
        for sg in defs.get("subgraphs", []) or []:
            yield sg.get("nodes", [])


def resolve_model_name(widget, value, list_files):
    """Return the exact name ComfyUI uses for this file (handles sub-folders), or None if missing.
    list_files(folder) -> list of names as ComfyUI lists them."""
    folder = WIDGET_FOLDERS.get(widget)
    if not folder:
        return value
    try:
        names = list_files(folder)
    except Exception:  # noqa: BLE001
        return value
    if value in names:
        return value
    norm = value.replace("/", "\\").lower()
    base = os.path.basename(norm.replace("\\", "/"))
    for n in names:
        if n.replace("/", "\\").lower() == norm:
            return n
    for n in names:
        if os.path.basename(n.replace("\\", "/")).lower() == base:
            return n
    return None


def apply_overrides(wf, overrides, list_files=None):
    """Set model widgets (e.g. {"ckpt_name": "noob.safetensors"}) everywhere in a UI-format workflow,
    including inside subgraphs and in promoted widget values on subgraph nodes.
    Returns (changed_count, warnings)."""
    warnings = []
    if not overrides or not isinstance(wf, dict) or not isinstance(wf.get("nodes"), list):
        return 0, warnings

    resolved = {}
    for widget, value in overrides.items():
        if not value:
            continue
        name = resolve_model_name(widget, value, list_files) if list_files else value
        if name is None:
            warnings.append(f"model file not found: {value} ({WIDGET_FOLDERS.get(widget, widget)})")
            continue
        resolved[widget] = name

    replaced = {}  # old value -> new value
    changed = 0
    for nodes in _all_node_lists(wf):
        for node in nodes:
            vals = node.get("widgets_values")
            if not isinstance(vals, list):
                continue
            names = _widget_names(node)
            for widget, new in resolved.items():
                if widget in names:
                    idx = names.index(widget)
                    if idx < len(vals) and isinstance(vals[idx], str) and vals[idx] != new:
                        replaced[vals[idx]] = new
                        vals[idx] = new
                        changed += 1

    # Subgraph nodes keep copies of promoted widget values: replace the same old file names there too
    if replaced:
        for nodes in _all_node_lists(wf):
            for node in nodes:
                vals = node.get("widgets_values")
                if isinstance(vals, list):
                    for i, v in enumerate(vals):
                        if isinstance(v, str) and v in replaced:
                            vals[i] = replaced[v]
                            changed += 1

    missing_widgets = [w for w in resolved if not any(
        w in _widget_names(n) for nodes in _all_node_lists(wf) for n in nodes)]
    for w in missing_widgets:
        warnings.append(f"this workflow has no '{w}' loader; skipped")
    return changed, warnings


def _list_models(folder):
    return folder_paths.get_filename_list(folder)


def _workflows_dir() -> str:
    get_user_dir = getattr(folder_paths, "get_user_directory", None)
    user_dir = get_user_dir() if get_user_dir else os.path.join(os.path.dirname(folder_paths.__file__), "user")
    return os.path.realpath(os.path.join(user_dir, "default", "workflows"))


@PromptServer.instance.routes.get("/comfylaunchpad/workflow")
async def clp_get_workflow(request):
    rel = request.query.get("path", "").replace("\\", "/").lstrip("/")
    base = _workflows_dir()
    full = os.path.realpath(os.path.join(base, rel))
    # only .json files inside the workflows folder
    if (not rel or not full.lower().endswith(".json")
            or not full.startswith(base + os.sep) or not os.path.isfile(full)):
        return web.json_response({"error": "workflow not found", "path": rel}, status=404)
    try:
        with open(full, "r", encoding="utf-8") as f:
            data = json.load(f)
    except Exception as e:  # noqa: BLE001
        logging.warning("[ComfyLaunchPad] could not read %s: %s", full, e)
        return web.json_response({"error": str(e)}, status=500)

    headers = {}
    raw_set = request.query.get("set", "")
    if raw_set:
        warnings = []
        try:
            overrides = json.loads(raw_set)
            if not isinstance(overrides, dict):
                raise ValueError("set must be a JSON object")
            _, warnings = apply_overrides(data, {str(k): str(v) for k, v in overrides.items()}, _list_models)
        except Exception as e:  # noqa: BLE001
            warnings.append(f"could not apply model settings: {e}")
        if warnings:
            headers["X-CLP-Warnings"] = urllib.parse.quote(json.dumps(warnings, ensure_ascii=False))
    return web.json_response(data, headers=headers)


@PromptServer.instance.routes.get("/comfylaunchpad/ping")
async def clp_ping(request):
    version = "unknown"
    try:
        with open(os.path.join(os.path.dirname(__file__), "VERSION"), encoding="utf-8") as f:
            version = f.read().strip()
    except OSError:
        pass
    return web.json_response({"ok": True, "version": version})
