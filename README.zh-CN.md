# ComfyLaunchPad

[English](README.md) · **简体中文** · [日本語](README.ja.md)

> **Early preview / 测试版**：这是早期版本，还没有经过完整测试。遇到问题欢迎在 [Issues](https://github.com/Chrisjyo114514/ComfyLaunchPad/issues) 反馈。

一个给 **Windows 版 ComfyUI** 用的小启动器：桌面上一个图标，就能启动、停止、打开 ComfyUI，**直接进入保存好的工作流**，也能管理依赖 ComfyUI 的其他网页应用。

![ComfyLaunchPad](docs/screenshot.png)

## 功能

- **装在哪里都能用**：自动在所有硬盘里找便携版或手动安装版（git + venv）的 ComfyUI；找不到时只问一次，之后会记住。
- **模型预设**：启动前先选模型（比如 Anima、NoobAI、MOSS、Krea）。选中后只显示这个模型对应的工作流，还可以把工作流里的 checkpoint / 扩散模型 / 文本编码器 / VAE 换成别的文件，一个 SDXL 工作流就能给好几个 checkpoint 共用。
- **工作流**：选一个保存好的工作流，点「用这个工作流启动」。ComfyUI 没开就先启动，打开时工作流已经载入好了。还可以给工作流关联应用，让它们一起启动。
- **应用包**：任何本地网页应用（H3 Motion、你自己的工具……）都能用「添加应用…」加进来。应用作者可以在项目里附带 `comfylaunchpad.app.json`，用户只要选文件夹就行。
- 每个服务都有 **启动 / 停止 / 打开网页 / 输出文件夹** 按钮，并实时显示状态（运行中 / 启动中 / 已停止）。
- **一键启动全部**：按依赖顺序启动，配套应用会等到 ComfyUI 端口真正就绪后再启动。
- **全部停止**：先停依赖 ComfyUI 的应用，再停 ComfyUI。只结束属于该服务的进程，不会把所有 `python.exe` 都杀掉。
- 系统托盘图标，最小化时收进托盘。
- 界面支持 English / 简体中文 / 日本語，默认跟随系统语言。
- 不需要安装，也不需要管理员权限。只用 Windows 10/11 自带的 PowerShell，没有编译过的程序，代码全部可见。

## 安装

1. 在 **Releases** 下载 ZIP（或点 *Code → Download ZIP*），解压到任意位置。
   放在 **ComfyUI 文件夹里面或旁边**，第一次启动能立刻找到。
2. 双击 **`install.bat`**。
   它会解除下载文件的锁定，在桌面和开始菜单创建 **ComfyLaunchPad** 快捷方式，检查 ComfyUI，然后打开启动器。

卸载：运行 `uninstall.bat` 删除快捷方式，再删掉整个文件夹即可。

## 配置

第一次运行会在脚本旁边生成 `config.json`。点 **编辑配置** 修改，改完点 **重新载入**。

| 字段 | 说明 |
|---|---|
| `language` | `auto`、`en`、`zh`、`ja` |
| `minimizeToTray` | 最小化时收进托盘 |
| `type` | `comfyui`（自动识别）或 `command`（任意 `.bat` / `.cmd` / `.exe`） |
| `path` | ComfyUI 文件夹或应用文件夹。留空表示自动查找。相对路径以启动器所在文件夹为基准，支持 `%环境变量%`。保存的路径失效时会自动重新查找。 |
| `args` | ComfyUI 额外参数，例如 `--lowvram`、`--port 8189`、`--listen`。便携版默认 `--windows-standalone-build`；`--port` 和 `--output-directory` 会被自动识别。 |
| `start` | 改用指定文件启动（例如你自己的 `run_xxx.bat`）。`command` 类型必须填写。 |
| `stopScript` | 可选，用你自己的 `.ps1` / `.bat` 来停止，代替内置的停止逻辑 |
| `port` | 端口有监听就算"运行中" |
| `url` | **打开网页** 打开的地址（默认 `http://127.0.0.1:<port>`） |
| `dependsOn` | 需要先启动的服务的 `id`（**一键启动全部** 时使用） |
| `startTimeout` | 显示"启动中…"的秒数（默认 180） |
| `console` | `minimized`（默认，最小化窗口）、`normal`，或 `hidden`（输出写进 `logs/`） |

其他字段：`appPaths`（已添加的应用文件夹）、`workflowApps`（哪个工作流同时启动哪些应用）、`lastWorkflow`。这些都在窗口里操作，一般不用手动改。

## 工作流

列表里是 ComfyUI 保存的所有工作流，也就是按 Ctrl+S 存到 `ComfyUI/user/default/workflows` 里的文件，包括子文件夹。

- **用这个工作流启动**：需要的话先启动 ComfyUI 和关联的应用，然后打开浏览器，工作流已经载入好了。
- **关联应用…**：勾选要和这个工作流一起启动的应用，比如视频工作流 + H3 Motion。
- **导入…**：把 `.json` 工作流文件复制进 ComfyUI 的工作流文件夹。
- **文件夹**：打开工作流文件夹。

从外部载入工作流需要一个很小的 ComfyUI 扩展 **ComfyLaunchPad-Bridge**（在 [`comfyui/`](comfyui/ComfyLaunchPad-Bridge) 里）。它不添加任何节点，只读取工作流文件夹里的 `.json`。启动器会先询问再把它装进 `custom_nodes`；如果 ComfyUI 正在运行，会问你要不要重启。

## 模型预设

工作流列表上面有一行 **模型**。

- 选一个模型，下面就只显示这个模型的工作流；选「不指定模型」则显示全部。
- **新建… / 编辑…** 打开预设编辑窗口：填名称，勾选使用这个模型的工作流，需要的话再选要替换进去的 **主模型**（checkpoint 或扩散模型）、**文本编码器** 和 **VAE**。还可以给这个模型设置 ComfyUI 额外启动参数，由启动器启动 ComfyUI 时生效。
- 文件列表来自 `ComfyUI/models` 和 `extra_model_paths.yaml` 里的路径，所以和 Forge / A1111 共用的模型也会列出来。
- 子图里的加载节点也能替换。文件不存在时，列表里会标出来，启动前也会提醒你。

预设保存在 `config.json` 的 `models` 里：

```json
{ "id": "noob", "name": "NoobAI XL", "workflows": ["SDXL basic.json"], "set": { "ckpt_name": "noobaiXL.safetensors" }, "args": "" }
```

`set` 的键是加载节点的参数名：`ckpt_name`、`unet_name`、`clip_name`、`clip_name1`/`clip_name2`、`vae_name`。

## 应用

点 **添加应用…**，选择应用所在的文件夹。

- 文件夹里有 `comfylaunchpad.app.json` 的，直接添加。
- 没有的话，会问你启动文件、端口、是否需要 ComfyUI，然后在 `apps/<id>/app.json` 生成配置。

给应用作者看的格式说明在 [docs/APP_MANIFEST.md](docs/APP_MANIFEST.md)，模板在 [`examples/comfylaunchpad.app.json`](examples/comfylaunchpad.app.json)。

## "停止"会结束哪些进程

对每个服务，连同子进程一起结束：

1. 启动器自己打开的命令行窗口（同时核对 PID **和** 启动时间）；
2. 命令行里包含该服务 `main.py` 或启动文件路径的进程；
3. `comfyui` 类型：ComfyUI 文件夹内运行 `main.py` 的 Python 进程，或监听 ComfyUI 端口的 Python `main.py` 进程；
4. `command` 类型：可执行文件位于该应用文件夹内的进程。如果其他服务也在同一个文件夹里，这条规则自动跳过。

如果这套逻辑不适合你的应用，设置 `stopScript` 即可。

## 排查问题

不开窗口，只做检查：

```
powershell -NoProfile -ExecutionPolicy Bypass -File ComfyLaunchPad.ps1 -SelfTest
```

会显示找到了哪个 ComfyUI，以及实际要运行的命令。

- **显示"没有找到 ComfyUI"**：点 **ComfyUI 位置…**，选包含 `python_embeded` 的文件夹（便携版）或包含 `main.py` 的文件夹（手动安装版）。
- **双击没反应**：再运行一次 `install.bat`（会解除文件锁定），或用上面的命令运行 `.ps1`，查看报错信息。

## 许可

MIT © 2026 MOICHI
