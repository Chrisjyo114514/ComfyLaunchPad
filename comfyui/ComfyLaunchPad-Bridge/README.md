# ComfyLaunchPad Bridge

A tiny ComfyUI extension used by [ComfyLaunchPad](../../README.md). It adds no nodes.

Open ComfyUI with a saved workflow already loaded:

```
http://127.0.0.1:8188/?clp_workflow=my%20folder/my%20workflow.json
```

The path is relative to `ComfyUI/user/default/workflows` (where ComfyUI saves workflows when you press Ctrl+S).
Only `.json` files inside that folder can be read.

Optionally swap model files in the loader nodes (also inside subgraphs):

```
&clp_set={"ckpt_name":"other.safetensors"}
```

Keys are loader widget names (`ckpt_name`, `unet_name`, `clip_name`, `clip_name1`, `clip_name2`, `vae_name`). A file that ComfyUI can't find is skipped and shown as a warning.

ComfyLaunchPad installs this folder into `ComfyUI/custom_nodes/` for you the first time you start a workflow.
To install it by hand, copy the `ComfyLaunchPad-Bridge` folder into `custom_nodes` and restart ComfyUI.
