#Requires -Version 5.1
<#
    ComfyLaunchPad - one-window launcher for ComfyUI (and companion apps)
    https://github.com/Chrisjyo114514/ComfyLaunchPad
    MIT License

    Usage:
      Double-click the desktop shortcut created by install.bat
      or run:  powershell -NoProfile -ExecutionPolicy Bypass -File ComfyLaunchPad.ps1
      Diagnose without GUI:  ... -File ComfyLaunchPad.ps1 -SelfTest
#>
param(
    [switch]$SelfTest
)

$ErrorActionPreference = 'Continue'
$AppName    = 'ComfyLaunchPad'
$AppVersion = '0.3.1'
$Here        = Split-Path -Parent $PSCommandPath
$ConfigPath  = Join-Path $Here 'config.json'
$ExamplePath = Join-Path $Here 'config.example.json'
$StatePath   = Join-Path $Here 'state.json'
$LogDir      = Join-Path $Here 'logs'
$IconPath    = Join-Path $Here 'icon.ico'
$AppsDir     = Join-Path $Here 'apps'
$BridgeName  = 'ComfyLaunchPad-Bridge'
$BridgeSrc   = Join-Path $Here "comfyui\$BridgeName"
$ManifestNames = @('comfylaunchpad.app.json', 'app.json')

# =====================================================================
#  Language
# =====================================================================
$Strings = @{
    en = @{
        StartAll = 'Start all'; StopAll = 'Stop all'
        Start = 'Start'; Stop = 'Stop'; Web = 'Open web'; Output = 'Outputs'
        Config = 'Edit config'; Reload = 'Reload'; Folder = 'ComfyUI folder…'; Logs = 'Logs'
        Running = 'Running'; Starting = 'Starting…'; Stopped = 'Stopped'; Missing = 'Not found'
        Ready = 'Ready. Closing this window does not stop running services.'
        AlreadyRunning = '{0} is already running.'
        StillStarting = '{0} is still starting, please wait…'
        Started = 'Started {0}.'
        Stopping = 'Stopping {0}…'
        StoppedOk = '{0} stopped.'
        NothingToStop = '{0} is not running.'
        StopTimeout = '{0}: port {1} is still in use. Something else may be using it.'
        WaitDep = 'Will start {0} once {1} is ready…'
        DepReady = '{0} is ready.'
        DepTimeout = '{1} was not ready in time; {0} was not started.'
        DepWarn = 'Note: {0} needs {1}, which is not running yet.'
        DependentWarn = 'Note: {0} is still running and will lose its connection to {1}.'
        AllStopped = 'All services stopped.'
        NotFoundTitle = 'ComfyUI not found'
        NotFoundMsg = "ComfyUI could not be found automatically.`n`nPlease choose your ComfyUI folder (the portable folder that contains python_embeded, or the folder that contains main.py)."
        PickFolder = 'Choose your ComfyUI folder'
        InvalidFolder = 'This folder does not look like a ComfyUI installation:'
        FoundComfy = 'ComfyUI found: {0} ({1})'
        ServiceInvalid = '{0}: {1}'
        StartMissing = 'start file not found: {0}'
        ConfigError = 'Could not read config.json: {0}'
        NoOutput = 'Output folder not found: {0}'
        Show = 'Show window'; Exit = 'Exit'
        TrayHint = 'Still running in the tray. Double-click the icon to reopen.'
        Workflow = 'Workflow'; RunWorkflow = '▶  Start with this workflow'; Links = 'Linked apps…'
        Import = 'Import…'; WfFolder = 'Folder'; AddApp = 'Add app…'
        NoWorkflows = '(no saved workflows yet: save one in ComfyUI with Ctrl+S)'
        AlsoStarts = 'Also starts: {0}'; NoLinks = 'Starts ComfyUI only'
        NoComfy = 'No ComfyUI is configured, so workflows are unavailable.'
        BridgeAskInstall = "To open a workflow directly, ComfyLaunchPad needs to add a small extension to ComfyUI:`n`n{0}`n`nIt adds no nodes and only reads files in your workflows folder. Install it now?"
        BridgeAskUpdate = "A newer version of the ComfyLaunchPad extension is available. Update it now?`n`n{0}"
        BridgeInstalled = 'Extension installed: {0}'
        BridgeRestartAsk = "ComfyUI is running. The extension only works after ComfyUI restarts.`n`nRestart ComfyUI now?"
        BridgeMissingSrc = 'The extension files are missing: {0}'
        BridgeDeclined = 'Opening ComfyUI without loading the workflow (extension not installed).'
        OpeningWorkflow = 'Opening workflow: {0}'
        WaitOpen = 'Will open "{0}" when ComfyUI is ready…'
        OpenTimeout = 'ComfyUI did not become ready in time; the workflow was not opened.'
        Imported = 'Imported workflow: {0}'
        LinksTitle = 'Apps to start together with "{0}"'
        NoApps = 'No other apps yet. Use "Add app…" to add one.'
        Ok = 'OK'; Cancel = 'Cancel'
        AppAdded = 'App added: {0}'
        AppPickFolder = 'Choose the folder of the app to add'
        AppAskStart = 'Choose the file that starts this app (.bat / .cmd / .exe / .ps1)'
        AppAskPort = 'Which port does this app open in the browser? (leave empty if none)'
        AppAskDep = 'Does this app need ComfyUI to be running?'
        AppExists = 'This app is already added: {0}'
        ManifestError = 'Could not read {0}: {1}'
        DuplicateId = 'Skipped app with duplicate id "{0}" ({1})'
        LinkMissing = 'Linked app not found: {0}'
        Model = 'Model'; NoModel = '(no model preset: show all workflows)'; NewModel = 'New…'; EditModel = 'Edit…'
        ModelUnset = ' (model file not set)'; ModelMissing = ' (model file missing)'; ModelSwap = 'Model: {0}'
        ModelMissingAsk = "The model preset `"{0}`" is not ready:`n`n{1}`n`nEdit it now?"
        ModelNoWorkflows = '(none of the workflows of this model exist any more)'
        ArgsIgnored = 'ComfyUI is already running, so the extra arguments of "{0}" were not applied.'
        ModelDlgTitle = 'Model preset'; ModelName = 'Name'
        ModelWorkflows = 'Workflows that use this model'
        ModelMain = 'Main model'; ModelClip = 'Text encoder'; ModelVae = 'VAE'; ModelArgs = 'Extra ComfyUI arguments (optional)'
        KeepOriginal = '(keep what the workflow uses)'; NotSet = 'not set'
        Save = 'Save'; Delete = 'Delete'; DeleteAsk = 'Delete the model preset "{0}"?'
        NameRequired = 'Please enter a name.'; ModelSaved = 'Model preset saved: {0}'; ModelDeleted = 'Model preset deleted: {0}'
        MissingTag = '[missing] '
        Error = 'Error: {0}'
    }
    zh = @{
        StartAll = '一键启动全部'; StopAll = '全部停止'
        Start = '启动'; Stop = '停止'; Web = '打开网页'; Output = '输出文件夹'
        Config = '编辑配置'; Reload = '重新载入'; Folder = 'ComfyUI 位置…'; Logs = '日志'
        Running = '运行中'; Starting = '启动中…'; Stopped = '已停止'; Missing = '未找到'
        Ready = '就绪。关闭本窗口不会停止已运行的服务。'
        AlreadyRunning = '{0} 已经在运行。'
        StillStarting = '{0} 正在启动中，请稍等…'
        Started = '已启动 {0}。'
        Stopping = '正在停止 {0}…'
        StoppedOk = '{0} 已停止。'
        NothingToStop = '{0} 没有在运行。'
        StopTimeout = '{0}：端口 {1} 仍被占用，可能是其他程序在使用。'
        WaitDep = '等 {1} 就绪后自动启动 {0}…'
        DepReady = '{0} 已就绪。'
        DepTimeout = '{1} 没有按时就绪，已取消启动 {0}。'
        DepWarn = '提示：{0} 需要 {1}，但 {1} 还没运行。'
        DependentWarn = '注意：{0} 仍在运行，会失去与 {1} 的连接。'
        AllStopped = '全部已停止。'
        NotFoundTitle = '没有找到 ComfyUI'
        NotFoundMsg = "没能自动找到 ComfyUI。`n`n请选择你的 ComfyUI 文件夹（便携版选包含 python_embeded 的那一层；手动安装版选包含 main.py 的文件夹）。"
        PickFolder = '选择 ComfyUI 文件夹'
        InvalidFolder = '这个文件夹看起来不是 ComfyUI：'
        FoundComfy = '找到 ComfyUI：{0}（{1}）'
        ServiceInvalid = '{0}：{1}'
        StartMissing = '找不到启动文件：{0}'
        ConfigError = '无法读取 config.json：{0}'
        NoOutput = '找不到输出文件夹：{0}'
        Show = '显示窗口'; Exit = '退出'
        TrayHint = '仍在托盘中运行，双击图标重新打开。'
        Workflow = '工作流'; RunWorkflow = '▶  用这个工作流启动'; Links = '关联应用…'
        Import = '导入…'; WfFolder = '文件夹'; AddApp = '添加应用…'
        NoWorkflows = '（还没有保存的工作流：在 ComfyUI 里按 Ctrl+S 保存一个）'
        AlsoStarts = '同时启动：{0}'; NoLinks = '只启动 ComfyUI'
        NoComfy = '没有配置 ComfyUI，工作流功能不可用。'
        BridgeAskInstall = "要直接打开工作流，需要给 ComfyUI 安装一个小扩展：`n`n{0}`n`n它不会添加任何节点，只读取你的工作流文件夹。现在安装吗？"
        BridgeAskUpdate = "ComfyLaunchPad 扩展有新版本，现在更新吗？`n`n{0}"
        BridgeInstalled = '扩展已安装：{0}'
        BridgeRestartAsk = "ComfyUI 正在运行，扩展要在 ComfyUI 重启后才生效。`n`n现在重启 ComfyUI 吗？"
        BridgeMissingSrc = '找不到扩展文件：{0}'
        BridgeDeclined = '未安装扩展，只打开 ComfyUI，不载入工作流。'
        OpeningWorkflow = '正在打开工作流：{0}'
        WaitOpen = 'ComfyUI 就绪后会打开「{0}」…'
        OpenTimeout = 'ComfyUI 没有按时就绪，工作流没有打开。'
        Imported = '已导入工作流：{0}'
        LinksTitle = '和「{0}」一起启动的应用'
        NoApps = '还没有其他应用，可以用「添加应用…」添加。'
        Ok = '确定'; Cancel = '取消'
        AppAdded = '已添加应用：{0}'
        AppPickFolder = '选择要添加的应用所在的文件夹'
        AppAskStart = '选择启动这个应用的文件（.bat / .cmd / .exe / .ps1）'
        AppAskPort = '这个应用在浏览器里用哪个端口？（没有就留空）'
        AppAskDep = '这个应用需要 ComfyUI 先运行吗？'
        AppExists = '这个应用已经添加过了：{0}'
        ManifestError = '无法读取 {0}：{1}'
        DuplicateId = '跳过了 id 重复的应用「{0}」（{1}）'
        LinkMissing = '找不到关联的应用：{0}'
        Model = '模型'; NoModel = '（不指定模型：显示全部工作流）'; NewModel = '新建…'; EditModel = '编辑…'
        ModelUnset = '（未设置模型文件）'; ModelMissing = '（缺少模型文件）'; ModelSwap = '模型：{0}'
        ModelMissingAsk = "模型预设「{0}」还不能用：`n`n{1}`n`n现在编辑它吗？"
        ModelNoWorkflows = '（这个模型关联的工作流都不存在了）'
        ArgsIgnored = 'ComfyUI 已经在运行，「{0}」的额外启动参数没有生效。'
        ModelDlgTitle = '模型预设'; ModelName = '名称'
        ModelWorkflows = '使用这个模型的工作流'
        ModelMain = '主模型'; ModelClip = '文本编码器'; ModelVae = 'VAE'; ModelArgs = 'ComfyUI 额外启动参数（可不填）'
        KeepOriginal = '（保持工作流原来的）'; NotSet = '未设置'
        Save = '保存'; Delete = '删除'; DeleteAsk = '删除模型预设「{0}」吗？'
        NameRequired = '请填写名称。'; ModelSaved = '已保存模型预设：{0}'; ModelDeleted = '已删除模型预设：{0}'
        MissingTag = '[缺失] '
        Error = '出错：{0}'
    }
    ja = @{
        StartAll = 'すべて起動'; StopAll = 'すべて停止'
        Start = '起動'; Stop = '停止'; Web = 'Webを開く'; Output = '出力フォルダ'
        Config = '設定を編集'; Reload = '再読み込み'; Folder = 'ComfyUIの場所…'; Logs = 'ログ'
        Running = '実行中'; Starting = '起動中…'; Stopped = '停止中'; Missing = '見つかりません'
        Ready = '準備完了。このウィンドウを閉じても実行中のサービスは止まりません。'
        AlreadyRunning = '{0} はすでに実行中です。'
        StillStarting = '{0} は起動中です。少しお待ちください…'
        Started = '{0} を起動しました。'
        Stopping = '{0} を停止しています…'
        StoppedOk = '{0} を停止しました。'
        NothingToStop = '{0} は実行されていません。'
        StopTimeout = '{0}：ポート {1} がまだ使用中です。別のプログラムが使っている可能性があります。'
        WaitDep = '{1} の準備ができ次第 {0} を起動します…'
        DepReady = '{0} の準備ができました。'
        DepTimeout = '{1} が時間内に準備できなかったため、{0} の起動を中止しました。'
        DepWarn = '注意：{0} には {1} が必要ですが、まだ起動していません。'
        DependentWarn = '注意：{0} は実行中のため、{1} との接続が切れます。'
        AllStopped = 'すべて停止しました。'
        NotFoundTitle = 'ComfyUI が見つかりません'
        NotFoundMsg = "ComfyUI を自動で見つけられませんでした。`n`nComfyUI フォルダを選んでください（ポータブル版は python_embeded がある階層、手動インストール版は main.py があるフォルダ）。"
        PickFolder = 'ComfyUI フォルダを選択'
        InvalidFolder = 'このフォルダは ComfyUI ではないようです：'
        FoundComfy = 'ComfyUI を検出：{0}（{1}）'
        ServiceInvalid = '{0}：{1}'
        StartMissing = '起動ファイルが見つかりません：{0}'
        ConfigError = 'config.json を読み込めません：{0}'
        NoOutput = '出力フォルダが見つかりません：{0}'
        Show = 'ウィンドウを表示'; Exit = '終了'
        TrayHint = 'トレイで実行中です。アイコンをダブルクリックで再表示します。'
        Workflow = 'ワークフロー'; RunWorkflow = '▶  このワークフローで起動'; Links = '連携アプリ…'
        Import = '読み込み…'; WfFolder = 'フォルダ'; AddApp = 'アプリを追加…'
        NoWorkflows = '（保存済みのワークフローがありません。ComfyUI で Ctrl+S で保存してください）'
        AlsoStarts = '同時に起動：{0}'; NoLinks = 'ComfyUI のみ起動'
        NoComfy = 'ComfyUI が設定されていないため、ワークフロー機能は使えません。'
        BridgeAskInstall = "ワークフローを直接開くには、ComfyUI に小さな拡張機能を追加する必要があります：`n`n{0}`n`nノードは追加せず、ワークフローフォルダのファイルを読むだけです。今すぐインストールしますか？"
        BridgeAskUpdate = "ComfyLaunchPad 拡張機能の新しいバージョンがあります。更新しますか？`n`n{0}"
        BridgeInstalled = '拡張機能をインストールしました：{0}'
        BridgeRestartAsk = "ComfyUI が実行中です。拡張機能は ComfyUI の再起動後に有効になります。`n`n今すぐ ComfyUI を再起動しますか？"
        BridgeMissingSrc = '拡張機能のファイルが見つかりません：{0}'
        BridgeDeclined = '拡張機能が未インストールのため、ワークフローを読み込まずに ComfyUI を開きます。'
        OpeningWorkflow = 'ワークフローを開いています：{0}'
        WaitOpen = 'ComfyUI の準備ができたら「{0}」を開きます…'
        OpenTimeout = 'ComfyUI が時間内に準備できなかったため、ワークフローを開けませんでした。'
        Imported = 'ワークフローを読み込みました：{0}'
        LinksTitle = '「{0}」と一緒に起動するアプリ'
        NoApps = '他のアプリはまだありません。「アプリを追加…」で追加できます。'
        Ok = 'OK'; Cancel = 'キャンセル'
        AppAdded = 'アプリを追加しました：{0}'
        AppPickFolder = '追加するアプリのフォルダを選択'
        AppAskStart = 'このアプリを起動するファイルを選択（.bat / .cmd / .exe / .ps1）'
        AppAskPort = 'このアプリがブラウザで使うポートは？（なければ空欄）'
        AppAskDep = 'このアプリは ComfyUI の起動が必要ですか？'
        AppExists = 'このアプリはすでに追加されています：{0}'
        ManifestError = '{0} を読み込めません：{1}'
        DuplicateId = 'id が重複しているアプリ「{0}」をスキップしました（{1}）'
        LinkMissing = '連携アプリが見つかりません：{0}'
        Model = 'モデル'; NoModel = '（モデル指定なし：すべてのワークフローを表示）'; NewModel = '新規…'; EditModel = '編集…'
        ModelUnset = '（モデルファイル未設定）'; ModelMissing = '（モデルファイルがありません）'; ModelSwap = 'モデル：{0}'
        ModelMissingAsk = "モデルプリセット「{0}」はまだ使えません：`n`n{1}`n`n今すぐ編集しますか？"
        ModelNoWorkflows = '（このモデルに関連付けたワークフローが見つかりません）'
        ArgsIgnored = 'ComfyUI はすでに実行中のため、「{0}」の追加引数は適用されませんでした。'
        ModelDlgTitle = 'モデルプリセット'; ModelName = '名前'
        ModelWorkflows = 'このモデルを使うワークフロー'
        ModelMain = 'メインモデル'; ModelClip = 'テキストエンコーダー'; ModelVae = 'VAE'; ModelArgs = 'ComfyUI の追加引数（任意）'
        KeepOriginal = '（ワークフローのまま）'; NotSet = '未設定'
        Save = '保存'; Delete = '削除'; DeleteAsk = 'モデルプリセット「{0}」を削除しますか？'
        NameRequired = '名前を入力してください。'; ModelSaved = 'モデルプリセットを保存しました：{0}'; ModelDeleted = 'モデルプリセットを削除しました：{0}'
        MissingTag = '[なし] '
        Error = 'エラー：{0}'
    }
}
$script:L = $Strings.en

function T([string]$key) {
    $v = $script:L[$key]
    if (-not $v) { $v = $Strings.en[$key] }
    if (-not $v) { $v = $key }
    return $v
}

function Set-Language([string]$lang) {
    if (-not $lang -or $lang -eq 'auto') {
        $lang = [System.Globalization.CultureInfo]::CurrentUICulture.Name
    }
    $lang = $lang.ToLowerInvariant()
    if ($lang.StartsWith('zh')) { $script:L = $Strings.zh }
    elseif ($lang.StartsWith('ja')) { $script:L = $Strings.ja }
    else { $script:L = $Strings.en }
}

# =====================================================================
#  Logging (GUI log box when available, console otherwise)
# =====================================================================
$script:LogBox = $null
function Write-Log([string]$msg) {
    if ($null -eq $msg) { return }
    $msg = $msg.Trim()
    if (-not $msg) { return }
    $line = (Get-Date -Format 'HH:mm:ss') + '  ' + $msg
    if ($script:LogBox) { $script:LogBox.AppendText($line + "`r`n") }
    else { Write-Host $line }
}

function Invoke-Safe([scriptblock]$Action) {
    try { & $Action }
    catch { Write-Log ((T 'Error') -f $_.Exception.Message) }
}

# =====================================================================
#  Config
# =====================================================================
function Get-DefaultConfig {
    return [pscustomobject]@{
        language       = 'auto'
        minimizeToTray = $true
        appPaths       = @()
        lastWorkflow   = ''
        workflowApps   = [pscustomobject]@{}
        lastModel      = ''
        models         = @()
        services       = @(
            [pscustomobject]@{
                id      = 'comfyui'
                name    = 'ComfyUI'
                type    = 'comfyui'
                path    = ''
                args    = ''
                port    = 8188
                console = 'minimized'
            }
        )
    }
}

function Read-Config {
    if (-not (Test-Path -LiteralPath $ConfigPath)) {
        if (Test-Path -LiteralPath $ExamplePath) {
            Copy-Item -LiteralPath $ExamplePath -Destination $ConfigPath
        }
        else {
            Save-Config (Get-DefaultConfig)
        }
    }
    try {
        $raw = Get-Content -LiteralPath $ConfigPath -Raw -Encoding UTF8
        $cfg = $raw | ConvertFrom-Json
        if (-not $cfg.services) { throw 'no "services" in config' }
        return $cfg
    }
    catch {
        $script:ConfigLoadError = $_.Exception.Message
        return Get-DefaultConfig
    }
}

function Save-Config($cfg) {
    $json = $cfg | ConvertTo-Json -Depth 6
    [System.IO.File]::WriteAllText($ConfigPath, $json, (New-Object System.Text.UTF8Encoding($false)))
}

function Get-Prop($obj, [string]$name, $default = $null) {
    if ($null -ne $obj -and $obj.PSObject.Properties[$name] -and $null -ne $obj.$name -and "$($obj.$name)" -ne '') {
        return $obj.$name
    }
    return $default
}

function Set-Prop($obj, [string]$name, $value) {
    if ($obj.PSObject.Properties[$name]) { $obj.$name = $value }
    else { $obj | Add-Member -NotePropertyName $name -NotePropertyValue $value }
}

function Resolve-PathEx([string]$p, [string]$base = $Here) {
    if ([string]::IsNullOrWhiteSpace($p)) { return $null }
    $p = [Environment]::ExpandEnvironmentVariables($p.Trim())
    if (-not [System.IO.Path]::IsPathRooted($p)) { $p = Join-Path $base $p }
    try { return [System.IO.Path]::GetFullPath($p).TrimEnd('\') }
    catch { return $p }
}

# =====================================================================
#  ComfyUI detection
# =====================================================================
function Test-ComfyRoot([string]$dir) {
    if (-not $dir) { return $null }
    if (-not (Test-Path -LiteralPath $dir -PathType Container)) { return $null }

    # Portable build: <root>\python_embeded\python.exe + <root>\ComfyUI\main.py
    $pe = Join-Path $dir 'python_embeded\python.exe'
    $mn = Join-Path $dir 'ComfyUI\main.py'
    if ((Test-Path -LiteralPath $pe) -and (Test-Path -LiteralPath $mn)) {
        return @{ Root = $dir; Python = $pe; Main = $mn; App = (Join-Path $dir 'ComfyUI'); WorkDir = $dir; Kind = 'portable' }
    }

    # A folder that directly contains ComfyUI's main.py
    $mn = Join-Path $dir 'main.py'
    if ((Test-Path -LiteralPath $mn) -and (Test-Path -LiteralPath (Join-Path $dir 'comfy') -PathType Container)) {
        $parent = Split-Path $dir -Parent
        if ($parent) {
            $pe = Join-Path $parent 'python_embeded\python.exe'
            if (Test-Path -LiteralPath $pe) {
                return @{ Root = $parent; Python = $pe; Main = $mn; App = $dir; WorkDir = $parent; Kind = 'portable' }
            }
        }
        foreach ($venv in @('venv', '.venv', 'env')) {
            $py = Join-Path $dir "$venv\Scripts\python.exe"
            if (Test-Path -LiteralPath $py) {
                return @{ Root = $dir; Python = $py; Main = $mn; App = $dir; WorkDir = $dir; Kind = "manual ($venv)" }
            }
        }
        $sys = Get-Command python.exe -ErrorAction SilentlyContinue | Select-Object -First 1
        $py = if ($sys) { $sys.Source } else { 'python' }
        return @{ Root = $dir; Python = $py; Main = $mn; App = $dir; WorkDir = $dir; Kind = 'manual (system python)' }
    }
    return $null
}

function Find-ComfyUI {
    $seen = New-Object 'System.Collections.Generic.HashSet[string]' ([StringComparer]::OrdinalIgnoreCase)
    $cands = New-Object 'System.Collections.Generic.List[string]'
    function Add-Cand([string]$d) {
        if ($d -and $seen.Add($d)) { $cands.Add($d) }
    }
    function Get-SubDirs([string]$d, [string]$filter = '*') {
        try { Get-ChildItem -LiteralPath $d -Directory -Filter $filter -Force -ErrorAction SilentlyContinue | ForEach-Object { $_.FullName } }
        catch { @() }
    }

    # 1. Around the launcher (recommended: put the launcher inside or next to ComfyUI)
    $d = $Here
    for ($i = 0; $i -lt 3 -and $d; $i++) {
        Add-Cand $d
        foreach ($s in (Get-SubDirs $d)) { Add-Cand $s }
        $d = Split-Path $d -Parent
    }

    # 2. Common user folders
    foreach ($u in @($env:USERPROFILE,
                     (Join-Path $env:USERPROFILE 'Desktop'),
                     (Join-Path $env:USERPROFILE 'Documents'),
                     (Join-Path $env:USERPROFILE 'Downloads'))) {
        if ($u -and (Test-Path -LiteralPath $u)) {
            foreach ($s in (Get-SubDirs $u '*comfy*')) { Add-Cand $s; foreach ($t in (Get-SubDirs $s '*comfy*')) { Add-Cand $t } }
        }
    }

    # 3. Every fixed drive: X:\*comfy*  and  X:\<any>\*comfy*
    $skip = @('Windows', '$Recycle.Bin', 'System Volume Information', 'ProgramData', 'Recovery', 'PerfLogs')
    foreach ($drv in [System.IO.DriveInfo]::GetDrives()) {
        if ($drv.DriveType -ne 'Fixed' -or -not $drv.IsReady) { continue }
        $root = $drv.RootDirectory.FullName
        foreach ($top in (Get-SubDirs $root)) {
            if ($skip -contains (Split-Path $top -Leaf)) { continue }
            if ((Split-Path $top -Leaf) -like '*comfy*') {
                Add-Cand $top
                foreach ($t in (Get-SubDirs $top '*comfy*')) { Add-Cand $t }
            }
            foreach ($s in (Get-SubDirs $top '*comfy*')) {
                Add-Cand $s
                foreach ($t in (Get-SubDirs $s '*comfy*')) { Add-Cand $t }
            }
        }
    }

    foreach ($c in $cands) {
        $info = Test-ComfyRoot $c
        if ($info) { return $info }
    }
    return $null
}

# =====================================================================
#  Services
# =====================================================================
function Get-ArgValue([string]$argLine, [string]$name) {
    if (-not $argLine) { return $null }
    $m = [regex]::Match($argLine, '(?:^|\s)' + [regex]::Escape($name) + '(?:\s+|=)("([^"]+)"|(\S+))')
    if ($m.Success) { if ($m.Groups[2].Success) { return $m.Groups[2].Value } else { return $m.Groups[3].Value } }
    return $null
}

$script:LoadWarnings = New-Object 'System.Collections.Generic.List[string]'

function Read-Manifest([string]$file) {
    try { return (Get-Content -LiteralPath $file -Raw -Encoding UTF8 | ConvertFrom-Json) }
    catch {
        $script:LoadWarnings.Add(((T 'ManifestError') -f $file, $_.Exception.Message))
        return $null
    }
}

function Find-Manifest([string]$dir) {
    if (-not $dir) { return $null }
    foreach ($name in $ManifestNames) {
        $mf = Join-Path $dir $name
        if (Test-Path -LiteralPath $mf -PathType Leaf) { return $mf }
    }
    return $null
}

# Services come from three places:
#   1. "services" in config.json
#   2. apps\<name>\app.json next to the launcher
#   3. folders listed in "appPaths" that contain comfylaunchpad.app.json (or app.json)
# Relative paths in an app manifest are relative to the manifest's folder.
function Get-ServiceDefs($cfg) {
    $defs = New-Object 'System.Collections.Generic.List[object]'
    foreach ($s in @($cfg.services)) {
        if ($s) { $defs.Add(@{ Raw = $s; Base = $Here; Source = 'config' }) }
    }
    if (Test-Path -LiteralPath $AppsDir) {
        foreach ($d in @(Get-ChildItem -LiteralPath $AppsDir -Directory -ErrorAction SilentlyContinue | Sort-Object Name)) {
            $mf = Find-Manifest $d.FullName
            if ($mf) { $m = Read-Manifest $mf; if ($m) { $defs.Add(@{ Raw = $m; Base = $d.FullName; Source = $mf }) } }
        }
    }
    foreach ($p in @(Get-Prop $cfg 'appPaths' @())) {
        $d = Resolve-PathEx ([string]$p)
        $mf = Find-Manifest $d
        if ($mf) { $m = Read-Manifest $mf; if ($m) { $defs.Add(@{ Raw = $m; Base = $d; Source = $mf }) } }
        elseif ($d) { $script:LoadWarnings.Add(((T 'ManifestError') -f $d, 'no comfylaunchpad.app.json / app.json')) }
    }
    return , $defs
}

function Build-Services($cfg) {
    $list = New-Object 'System.Collections.Generic.List[object]'
    $seenIds = New-Object 'System.Collections.Generic.HashSet[string]' ([StringComparer]::OrdinalIgnoreCase)
    $script:ConfigDirty = $false
    $i = 0
    foreach ($def in (Get-ServiceDefs $cfg)) {
        $s = $def.Raw
        $base = $def.Base
        $i++
        $type = ([string](Get-Prop $s 'type' 'command')).ToLowerInvariant()
        $id = [string](Get-Prop $s 'id' "service$i")
        if (-not $seenIds.Add($id)) {
            $script:LoadWarnings.Add(((T 'DuplicateId') -f $id, $def.Source))
            continue
        }
        $svc = @{
            Source       = $def.Source
            StartArgs    = [string](Get-Prop $s 'startArgs' '')
            Id           = $id
            Name         = [string](Get-Prop $s 'name' $id)
            Type         = $type
            Port         = [int](Get-Prop $s 'port' 0)
            Url          = [string](Get-Prop $s 'url' '')
            DependsOn    = [string](Get-Prop $s 'dependsOn' '')
            StartTimeout = [int](Get-Prop $s 'startTimeout' 180)
            Console      = ([string](Get-Prop $s 'console' 'minimized')).ToLowerInvariant()
            Args         = [string](Get-Prop $s 'args' '')
            Root         = $null
            Info         = $null
            StartFile    = $null
            StopScript   = $null
            OutputDir    = $null
            Valid        = $true
            Problem      = $null
            StartedAt    = $null
            Raw          = $s
        }

        if ($type -eq 'comfyui') {
            $info = Test-ComfyRoot (Resolve-PathEx ([string](Get-Prop $s 'path' '')) $base)
            if (-not $info) {
                $info = Find-ComfyUI
                if ($info -and $def.Source -eq 'config') {
                    Set-Prop $s 'path' $info.Root
                    $script:ConfigDirty = $true
                }
            }
            if (-not $info) {
                $svc.Valid = $false
                $svc.Problem = 'notfound'
            }
            else {
                $svc.Info = $info
                $svc.Root = $info.Root
                if (-not $svc.Args -and $info.Kind -eq 'portable') { $svc.Args = '--windows-standalone-build' }
                $p = Get-ArgValue $svc.Args '--port'
                if ($p) { $svc.Port = [int]$p }
                if (-not $svc.Port) { $svc.Port = 8188 }
                $out = Get-ArgValue $svc.Args '--output-directory'
                $svc.OutputDir = if ($out) { Resolve-PathEx $out $info.App } else { Join-Path $info.App 'output' }
                $start = [string](Get-Prop $s 'start' '')
                if ($start) { $svc.StartFile = Resolve-PathEx $start $info.Root }
            }
        }
        else {
            $pathVal = [string](Get-Prop $s 'path' '')
            if ($pathVal) { $svc.Root = Resolve-PathEx $pathVal $base }
            elseif ($def.Source -ne 'config') { $svc.Root = $base }
            $startBase = if ($svc.Root) { $svc.Root } else { $base }
            $svc.StartFile = Resolve-PathEx ([string](Get-Prop $s 'start' '')) $startBase
            if (-not $svc.Root -and $svc.StartFile) { $svc.Root = Split-Path $svc.StartFile -Parent }
            if (-not $svc.StartFile -or -not (Test-Path -LiteralPath $svc.StartFile)) {
                $svc.Valid = $false
                $svc.Problem = (T 'StartMissing') -f $svc.StartFile
            }
        }

        $stop = [string](Get-Prop $s 'stopScript' '')
        if ($stop) {
            $stopBase = if ($svc.Root) { $svc.Root } else { $base }
            $svc.StopScript = Resolve-PathEx $stop $stopBase
        }
        if ($svc.StartFile -and -not (Test-Path -LiteralPath $svc.StartFile)) {
            $svc.Valid = $false
            $svc.Problem = (T 'StartMissing') -f $svc.StartFile
        }
        if (-not $svc.Url -and $svc.Port) { $svc.Url = "http://127.0.0.1:$($svc.Port)" }
        $list.Add($svc)
    }
    return , $list
}

function Get-Svc([string]$id) {
    foreach ($s in $script:Services) { if ($s.Id -eq $id) { return $s } }
    return $null
}

function Get-Dependents($svc) {
    @($script:Services | Where-Object { $_.DependsOn -eq $svc.Id })
}

# ---------- state (launcher PIDs survive a restart of the launcher) ----------
$script:State = @{}
function Read-State {
    $script:State = @{}
    if (Test-Path -LiteralPath $StatePath) {
        try {
            $obj = Get-Content -LiteralPath $StatePath -Raw -Encoding UTF8 | ConvertFrom-Json
            foreach ($p in $obj.PSObject.Properties) {
                $script:State[$p.Name] = @{ Pid = [int]$p.Value.Pid; StartUtc = [long]$p.Value.StartUtc }
            }
        }
        catch { }
    }
}
function Save-State {
    try {
        $json = ($script:State | ConvertTo-Json -Depth 3)
        [System.IO.File]::WriteAllText($StatePath, $json, (New-Object System.Text.UTF8Encoding($false)))
    }
    catch { }
}

# ---------- status ----------
$script:Ports = @()
function Update-Ports {
    try {
        $script:Ports = @([System.Net.NetworkInformation.IPGlobalProperties]::GetIPGlobalProperties().GetActiveTcpListeners() | ForEach-Object { $_.Port })
    }
    catch { $script:Ports = @() }
}
function Test-Up($svc) { return ($svc.Port -gt 0 -and ($script:Ports -contains $svc.Port)) }
function Test-Starting($svc) {
    return ($svc.StartedAt -and ((Get-Date) - $svc.StartedAt).TotalSeconds -lt $svc.StartTimeout -and -not (Test-Up $svc))
}

# ---------- start ----------
function Get-StartCommand($svc, [string]$logFile) {
    $safeName = ($svc.Name -replace '[&|<>^%"]', '')
    if ($svc.StartFile) {
        $wd = Split-Path $svc.StartFile -Parent
        if ($svc.StartFile -match '\.ps1$') {
            $cmd = 'powershell.exe -NoProfile -ExecutionPolicy Bypass -File "' + $svc.StartFile + '"'
        }
        else {
            $cmd = '"' + $svc.StartFile + '"'
        }
        if ($svc.StartArgs) { $cmd += ' ' + $svc.StartArgs }
    }
    else {
        $wd = $svc.Info.WorkDir
        $cmd = ('"' + $svc.Info.Python + '" -s "' + $svc.Info.Main + '" ' + $svc.Args + ' ' + $svc.ExtraArgs).Trim()
    }
    $inner = "title $AppName - $safeName & cd /d `"$wd`" & $cmd"
    if ($logFile) { $inner += " >> `"$logFile`" 2>&1" }
    return @{ Inner = $inner; WorkDir = $wd }
}

function Start-Svc($svc) {
    if (-not $svc) { return }
    if (-not $svc.Valid) {
        $why = if ($svc.Problem -eq 'notfound') { T 'NotFoundTitle' } else { $svc.Problem }
        Write-Log ((T 'ServiceInvalid') -f $svc.Name, $why)
        return
    }
    Update-Ports
    if (Test-Up $svc) { Write-Log ((T 'AlreadyRunning') -f $svc.Name); return }
    if (Test-Starting $svc) { Write-Log ((T 'StillStarting') -f $svc.Name); return }
    if ($svc.DependsOn) {
        $dep = Get-Svc $svc.DependsOn
        if ($dep -and -not (Test-Up $dep)) { Write-Log ((T 'DepWarn') -f $svc.Name, $dep.Name) }
    }

    $logFile = $null
    $style = 'Minimized'
    switch ($svc.Console) {
        'hidden' {
            $style = 'Hidden'
            if (-not (Test-Path -LiteralPath $LogDir)) { New-Item -ItemType Directory -Path $LogDir | Out-Null }
            $logFile = Join-Path $LogDir ('{0}_{1}.log' -f $svc.Id, (Get-Date -Format 'yyyyMMdd_HHmmss'))
        }
        'normal' { $style = 'Normal' }
    }
    $c = Get-StartCommand $svc $logFile
    $proc = Start-Process -FilePath 'cmd.exe' -ArgumentList ('/s /c "' + $c.Inner + '"') `
                          -WorkingDirectory $c.WorkDir -WindowStyle $style -PassThru
    $svc.StartedAt = Get-Date
    try {
        $script:State[$svc.Id] = @{ Pid = $proc.Id; StartUtc = $proc.StartTime.ToUniversalTime().Ticks }
        Save-State
    }
    catch { }
    Write-Log ((T 'Started') -f $svc.Name)
}

# ---------- stop ----------
function Test-UnderDir([string]$path, [string]$dir) {
    if (-not $path -or -not $dir) { return $false }
    $d = $dir.TrimEnd('\')
    if ($d.Length -le 3) { return $false }   # never treat a whole drive as "inside the service"
    return $path.StartsWith($d + '\', [StringComparison]::OrdinalIgnoreCase)
}

function Invoke-StopScript([string]$ps1) {
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    if ($ps1 -match '\.(bat|cmd)$') {
        $psi.FileName = 'cmd.exe'
        $psi.Arguments = '/s /c "echo.| "' + $ps1 + '""'
    }
    else {
        $psi.FileName = 'powershell.exe'
        $psi.Arguments = '-NoProfile -NonInteractive -ExecutionPolicy Bypass -File "' + $ps1 + '"'
    }
    $psi.WorkingDirectory = Split-Path $ps1 -Parent
    $psi.UseShellExecute = $false
    $psi.CreateNoWindow = $true
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    $p = [System.Diagnostics.Process]::Start($psi)
    $errTask = $p.StandardError.ReadToEndAsync()
    $out = $p.StandardOutput.ReadToEnd()
    $p.WaitForExit()
    return ($out + $errTask.Result)
}

function Get-SvcProcessIds($svc) {
    $ids = New-Object 'System.Collections.Generic.HashSet[int]'

    # 1. The cmd.exe window this launcher opened
    $st = $script:State[$svc.Id]
    if ($st) {
        $p = Get-Process -Id $st.Pid -ErrorAction SilentlyContinue
        if ($p) {
            try { if ($p.StartTime.ToUniversalTime().Ticks -eq $st.StartUtc) { [void]$ids.Add($st.Pid) } } catch { }
        }
    }

    # 2. Processes that reference this service's files
    $markers = @()
    if ($svc.StartFile) { $markers += $svc.StartFile }
    if ($svc.Info) { $markers += $svc.Info.Main }
    $procs = @(Get-CimInstance Win32_Process -ErrorAction SilentlyContinue)
    # Do not match "everything inside the folder" when another service lives inside it too
    $folderRule = $true
    foreach ($o in $script:Services) {
        if ($o.Id -ne $svc.Id -and $o.Root -and $svc.Root -and
            (($o.Root -eq $svc.Root) -or (Test-UnderDir $o.Root $svc.Root))) { $folderRule = $false }
    }
    foreach ($pr in $procs) {
        if ($pr.ProcessId -eq $PID) { continue }
        $cl = [string]$pr.CommandLine
        $ex = [string]$pr.ExecutablePath
        $hit = $false
        foreach ($m in $markers) {
            if ($m -and $cl.IndexOf($m, [StringComparison]::OrdinalIgnoreCase) -ge 0) { $hit = $true; break }
        }
        if (-not $hit -and $folderRule -and (Test-UnderDir $ex $svc.Root)) {
            if ($svc.Type -eq 'comfyui') { $hit = ($ex -match '\\pythonw?\.exe$') -and ($cl -match 'main\.py') }
            else { $hit = $true }
        }
        if ($hit) { [void]$ids.Add([int]$pr.ProcessId) }
    }

    # 3. Whoever listens on the ComfyUI port, if it is clearly ComfyUI
    if ($svc.Type -eq 'comfyui' -and $svc.Port) {
        try {
            $owners = Get-NetTCPConnection -LocalPort $svc.Port -State Listen -ErrorAction Stop | Select-Object -ExpandProperty OwningProcess -Unique
            foreach ($o in $owners) {
                $pr = $procs | Where-Object { $_.ProcessId -eq $o } | Select-Object -First 1
                if ($pr -and ([string]$pr.CommandLine -match 'main\.py') -and ([string]$pr.ExecutablePath -match '\\pythonw?\.exe$')) {
                    [void]$ids.Add([int]$o)
                }
            }
        }
        catch { }
    }
    return , $ids
}

function Wait-PortFree($svc, [int]$seconds = 10) {
    if (-not $svc.Port) { return $true }
    $deadline = (Get-Date).AddSeconds($seconds)
    while ((Get-Date) -lt $deadline) {
        Update-Ports
        if (-not (Test-Up $svc)) { return $true }
        if ($script:Form) { [System.Windows.Forms.Application]::DoEvents() }
        Start-Sleep -Milliseconds 300
    }
    return $false
}

function Stop-Svc($svc) {
    if (-not $svc) { return }
    $script:Pending = @($script:Pending | Where-Object { $_.Id -ne $svc.Id })
    if ($script:PendingOpen -and $script:PendingOpen.SvcId -eq $svc.Id) { $script:PendingOpen = $null }
    Write-Log ((T 'Stopping') -f $svc.Name)
    if ($script:Form) { $script:Form.Cursor = [System.Windows.Forms.Cursors]::WaitCursor; [System.Windows.Forms.Application]::DoEvents() }
    try {
        if ($svc.StopScript -and (Test-Path -LiteralPath $svc.StopScript)) {
            Write-Log (Invoke-StopScript $svc.StopScript)
        }
        else {
            $ids = Get-SvcProcessIds $svc
            if ($ids.Count -eq 0) {
                Write-Log ((T 'NothingToStop') -f $svc.Name)
            }
            else {
                foreach ($id in $ids) {
                    & taskkill.exe /PID $id /T /F 2>&1 | Out-Null
                }
                if (Wait-PortFree $svc 10) { Write-Log ((T 'StoppedOk') -f $svc.Name) }
                else { Write-Log ((T 'StopTimeout') -f $svc.Name, $svc.Port) }
            }
        }
    }
    finally {
        $svc.StartedAt = $null
        if ($script:State.ContainsKey($svc.Id)) { $script:State.Remove($svc.Id); Save-State }
        if ($script:Form) { $script:Form.Cursor = [System.Windows.Forms.Cursors]::Default }
    }
}

# ---------- start all / stop all ----------
$script:Pending = @()
# Start now, or queue until the service it depends on is listening
function Request-Start($svc) {
    if (-not $svc) { return }
    Update-Ports
    $dep = if ($svc.DependsOn) { Get-Svc $svc.DependsOn } else { $null }
    if ($svc.Valid -and $dep -and -not (Test-Up $dep)) {
        if (-not ($script:Pending | Where-Object { $_.Id -eq $svc.Id })) {
            $script:Pending += [pscustomobject]@{ Id = $svc.Id; Since = (Get-Date) }
            Write-Log ((T 'WaitDep') -f $svc.Name, $dep.Name)
        }
    }
    else { Start-Svc $svc }
}

function Start-All {
    foreach ($svc in $script:Services) { Request-Start $svc }
}

function Stop-All {
    $script:Pending = @()
    # dependents first, then the services they depend on
    $ordered = @($script:Services | Where-Object { $_.DependsOn }) + @($script:Services | Where-Object { -not $_.DependsOn })
    foreach ($svc in $ordered) {
        Update-Ports
        if ((Test-Up $svc) -or (Test-Starting $svc) -or $script:State.ContainsKey($svc.Id)) { Stop-Svc $svc }
    }
    Write-Log (T 'AllStopped')
}

function Invoke-PendingStarts {
    if (-not $script:Pending -or $script:Pending.Count -eq 0) { return }
    $keep = @()
    foreach ($p in $script:Pending) {
        $svc = Get-Svc $p.Id
        if (-not $svc) { continue }
        $dep = Get-Svc $svc.DependsOn
        if (-not $dep -or (Test-Up $dep)) {
            if ($dep) { Write-Log ((T 'DepReady') -f $dep.Name) }
            Start-Svc $svc
        }
        elseif (((Get-Date) - $p.Since).TotalSeconds -gt [Math]::Max(60, $dep.StartTimeout + 60)) {
            Write-Log ((T 'DepTimeout') -f $svc.Name, $dep.Name)
        }
        else { $keep += $p }
    }
    $script:Pending = $keep
}

# =====================================================================
#  Workflows
# =====================================================================
$script:PendingOpen = $null

function Get-ComfySvc {
    foreach ($s in $script:Services) { if ($s.Type -eq 'comfyui' -and $s.Valid) { return $s } }
    return $null
}

function Get-WorkflowDir($svc) {
    if (-not $svc -or -not $svc.Info) { return $null }
    $ud = Get-ArgValue $svc.Args '--user-directory'
    $userDir = if ($ud) { Resolve-PathEx $ud $svc.Info.App } else { Join-Path $svc.Info.App 'user' }
    return (Join-Path $userDir 'default\workflows')
}

# Workflow paths relative to ComfyUI's workflows folder, with "/" separators (e.g. "video/anim.json")
function Get-Workflows($svc) {
    $dir = Get-WorkflowDir $svc
    if (-not $dir -or -not (Test-Path -LiteralPath $dir)) { return @() }
    $full = (Resolve-Path -LiteralPath $dir).Path.TrimEnd('\')
    return @(Get-ChildItem -LiteralPath $full -Recurse -File -Filter '*.json' -ErrorAction SilentlyContinue |
        Where-Object { -not $_.Name.StartsWith('.') } |
        ForEach-Object { $_.FullName.Substring($full.Length + 1).Replace('\', '/') } |
        Sort-Object)
}

function Get-WorkflowLinks([string]$rel) {
    if (-not $rel) { return @() }
    $map = $null
    if ($script:Config.PSObject.Properties['workflowApps']) { $map = $script:Config.workflowApps }
    if (-not $map) { return @() }
    $p = $map.PSObject.Properties[$rel]
    if ($p -and $p.Value) { return @($p.Value | ForEach-Object { [string]$_ }) }
    return @()
}

function Set-WorkflowLinks([string]$rel, [string[]]$ids) {
    $map = $null
    if ($script:Config.PSObject.Properties['workflowApps']) { $map = $script:Config.workflowApps }
    if (-not ($map -is [System.Management.Automation.PSCustomObject])) {
        $map = [pscustomobject]@{}
        Set-Prop $script:Config 'workflowApps' $map
    }
    if ($map.PSObject.Properties[$rel]) { $map.PSObject.Properties.Remove($rel) }
    if ($ids -and $ids.Count -gt 0) { $map | Add-Member -NotePropertyName $rel -NotePropertyValue @($ids) }
    Save-Config $script:Config
}

# ---------- the small ComfyUI extension that loads ?clp_workflow= ----------
function Get-BridgeVersion([string]$dir) {
    $f = Join-Path $dir 'VERSION'
    if (Test-Path -LiteralPath $f) { return ([string](Get-Content -LiteralPath $f -Raw)).Trim() }
    return $null
}

# Returns 'ok' (ready), 'restart' (just installed: ComfyUI must restart) or 'declined'
function Confirm-Bridge($svc) {
    $dst = Join-Path $svc.Info.App "custom_nodes\$BridgeName"
    $srcVer = Get-BridgeVersion $BridgeSrc
    $dstVer = Get-BridgeVersion $dst
    if (-not $srcVer) {
        Write-Log ((T 'BridgeMissingSrc') -f $BridgeSrc)
        if ($dstVer) { return 'ok' } else { return 'declined' }
    }
    if ($dstVer -eq $srcVer) { return 'ok' }
    $question = if ($dstVer) { (T 'BridgeAskUpdate') -f $dst } else { (T 'BridgeAskInstall') -f $dst }
    $ans = [System.Windows.Forms.MessageBox]::Show($question, $AppName, 'YesNo', 'Question')
    if ($ans -ne [System.Windows.Forms.DialogResult]::Yes) {
        if ($dstVer) { return 'ok' } else { return 'declined' }
    }
    if (Test-Path -LiteralPath $dst) { Remove-Item -LiteralPath $dst -Recurse -Force }
    Copy-Item -LiteralPath $BridgeSrc -Destination $dst -Recurse -Force
    Write-Log ((T 'BridgeInstalled') -f $dst)
    return 'restart'
}

function Start-Workflow([string]$rel, $model = $null) {
    $svc = Get-ComfySvc
    if (-not $svc) { Write-Log (T 'NoComfy'); return }

    $setJson = $null
    if ($model) {
        $problems = @(Get-ProfileProblems $model (Get-ModelFiles $svc -Refresh))
        if ($problems.Count -gt 0) {
            $ans = [System.Windows.Forms.MessageBox]::Show(((T 'ModelMissingAsk') -f $model.name, ($problems -join "`n")), $AppName, 'YesNo', 'Warning')
            if ($ans -eq [System.Windows.Forms.DialogResult]::Yes) { Show-ModelDialog $model }
            return
        }
        $setJson = Get-ProfileSetJson $model
        Set-Prop $script:Config 'lastModel' ([string]$model.id)
    }

    $bridge = if ($rel) { Confirm-Bridge $svc } else { 'none' }
    Update-Ports
    if ($bridge -eq 'restart' -and (Test-Up $svc)) {
        $ans = [System.Windows.Forms.MessageBox]::Show((T 'BridgeRestartAsk'), $AppName, 'YesNo', 'Question')
        if ($ans -eq [System.Windows.Forms.DialogResult]::Yes) { Stop-Svc $svc; Update-Ports }
    }
    if ($rel) {
        Set-Prop $script:Config 'lastWorkflow' $rel
        if (-not $script:ConfigLoadError) { Save-Config $script:Config }
    }

    $extraArgs = if ($model -and $model.PSObject.Properties['args']) { [string]$model.args } else { '' }
    if (-not (Test-Up $svc)) {
        $svc.ExtraArgs = $extraArgs
        try { Start-Svc $svc } finally { $svc.ExtraArgs = '' }
    }
    elseif ($extraArgs) { Write-Log ((T 'ArgsIgnored') -f $model.name) }
    foreach ($id in (Get-WorkflowLinks $rel)) {
        $app = Get-Svc $id
        if ($app) { Request-Start $app } else { Write-Log ((T 'LinkMissing') -f $id) }
    }

    $url = $svc.Url.TrimEnd('/') + '/'
    if ($bridge -eq 'declined') { Write-Log (T 'BridgeDeclined') }
    elseif ($rel) {
        $url += '?clp_workflow=' + [Uri]::EscapeDataString($rel)
        if ($setJson) { $url += '&clp_set=' + [Uri]::EscapeDataString($setJson) }
    }
    $label = if ($rel) { $rel } else { $svc.Name }
    if ($model) { $label = "$($model.name) · $label" }

    Update-Ports
    if (Test-Up $svc) {
        Write-Log ((T 'OpeningWorkflow') -f $label)
        Start-Process $url
    }
    else {
        $script:PendingOpen = @{ Url = $url; Since = (Get-Date); SvcId = $svc.Id; Name = $label }
        Write-Log ((T 'WaitOpen') -f $label)
    }
}

function Invoke-PendingOpen {
    $po = $script:PendingOpen
    if (-not $po) { return }
    $svc = Get-Svc $po.SvcId
    if ($svc -and (Test-Up $svc)) {
        $script:PendingOpen = $null
        Write-Log ((T 'OpeningWorkflow') -f $po.Name)
        Start-Process $po.Url
    }
    elseif (((Get-Date) - $po.Since).TotalSeconds -gt 600) {
        $script:PendingOpen = $null
        Write-Log (T 'OpenTimeout')
    }
}

function Import-Workflows {
    $svc = Get-ComfySvc
    if (-not $svc) { Write-Log (T 'NoComfy'); return $null }
    $dlg = New-Object System.Windows.Forms.OpenFileDialog
    $dlg.Filter = 'ComfyUI workflow (*.json)|*.json'
    $dlg.Multiselect = $true
    if ($dlg.ShowDialog($script:Form) -ne [System.Windows.Forms.DialogResult]::OK) { return $null }
    $dir = Get-WorkflowDir $svc
    if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    $last = $null
    foreach ($f in $dlg.FileNames) {
        try { Get-Content -LiteralPath $f -Raw -Encoding UTF8 | ConvertFrom-Json | Out-Null }
        catch { Write-Log ((T 'ManifestError') -f $f, $_.Exception.Message); continue }
        $stem = [System.IO.Path]::GetFileNameWithoutExtension($f)
        $dst = Join-Path $dir ($stem + '.json')
        $n = 2
        while (Test-Path -LiteralPath $dst) { $dst = Join-Path $dir ('{0} ({1}).json' -f $stem, $n); $n++ }
        Copy-Item -LiteralPath $f -Destination $dst
        $last = Split-Path $dst -Leaf
        Write-Log ((T 'Imported') -f $last)
    }
    return $last
}

# =====================================================================
#  Model presets
# =====================================================================
# A preset = a name, the workflows that use it, and optional model files to swap into those
# workflows' loader nodes ("set": {"ckpt_name": "...", "unet_name": "...", "clip_name": "...", "vae_name": "..."}).
$ModelExts = @('.safetensors', '.ckpt', '.pt', '.pth', '.bin', '.gguf', '.sft')
$WidgetCategory = @{
    ckpt_name = 'checkpoints'; unet_name = 'diffusion_models'
    clip_name = 'text_encoders'; clip_name1 = 'text_encoders'; clip_name2 = 'text_encoders'; clip_name3 = 'text_encoders'
    vae_name = 'vae'
}
# ComfyUI folder names (and their legacy aliases) for each category
$CategoryFolders = @{
    checkpoints      = @('checkpoints')
    diffusion_models = @('diffusion_models', 'unet')
    text_encoders    = @('text_encoders', 'clip')
    vae              = @('vae')
}

# Minimal reader for ComfyUI's extra_model_paths.yaml -> @{ category = @(dirs) }
function Read-ExtraModelPaths($svc) {
    $result = @{}
    if (-not $svc -or -not $svc.Info) { return $result }
    $file = Join-Path $svc.Info.App 'extra_model_paths.yaml'
    if (-not (Test-Path -LiteralPath $file)) { return $result }
    $yamlDir = Split-Path $file -Parent
    $sections = New-Object 'System.Collections.Generic.List[object]'
    $cur = $null; $pendingKey = $null; $pendingIndent = -1
    foreach ($rawLine in (Get-Content -LiteralPath $file -Encoding UTF8)) {
        $line = $rawLine -replace '\s+#.*$', ''
        if ($line -match '^\s*#' -or -not $line.Trim()) { continue }
        $indent = $line.Length - $line.TrimStart().Length
        if ($pendingKey -and $indent -gt $pendingIndent) {
            $cur.Entries.Add(@($pendingKey, $line.Trim())); continue
        }
        $pendingKey = $null
        if ($indent -eq 0 -and $line -match '^([^:]+):\s*$') {
            $cur = @{ Base = ''; Entries = (New-Object 'System.Collections.Generic.List[object]') }
            $sections.Add($cur); continue
        }
        if ($cur -and $line -match '^\s+([A-Za-z0-9_]+):\s*(.*)$') {
            $k = $Matches[1]; $v = $Matches[2].Trim().Trim('"').Trim("'")
            if ($k -eq 'base_path') { $cur.Base = $v }
            elseif ($k -eq 'is_default') { }
            elseif ($v -eq '|' -or $v -eq '') { $pendingKey = $k; $pendingIndent = $indent }
            else { $cur.Entries.Add(@($k, $v)) }
        }
    }
    foreach ($sec in $sections) {
        $base = if ($sec.Base) { Resolve-PathEx ($sec.Base -replace '/', '\') $yamlDir } else { $yamlDir }
        foreach ($e in $sec.Entries) {
            $dir = Resolve-PathEx ($e[1] -replace '/', '\') $base
            if (-not $result.ContainsKey($e[0])) { $result[$e[0]] = New-Object 'System.Collections.Generic.List[string]' }
            $result[$e[0]].Add($dir)
        }
    }
    return $result
}

$script:ModelFileCache = $null
# @{ category = @(relative names as ComfyUI lists them, e.g. "Anima\model.safetensors") }
function Get-ModelFiles($svc, [switch]$Refresh) {
    if ($script:ModelFileCache -and -not $Refresh) { return $script:ModelFileCache }
    $out = @{}
    foreach ($cat in $CategoryFolders.Keys) { $out[$cat] = New-Object 'System.Collections.Generic.List[string]' }
    if (-not $svc -or -not $svc.Info) { $script:ModelFileCache = $out; return $out }
    $extra = Read-ExtraModelPaths $svc
    foreach ($cat in $CategoryFolders.Keys) {
        $dirs = New-Object 'System.Collections.Generic.List[string]'
        foreach ($f in $CategoryFolders[$cat]) {
            $dirs.Add((Join-Path $svc.Info.App "models\$f"))
            if ($extra.ContainsKey($f)) { foreach ($d in $extra[$f]) { $dirs.Add($d) } }
        }
        $seen = New-Object 'System.Collections.Generic.HashSet[string]' ([StringComparer]::OrdinalIgnoreCase)
        foreach ($d in $dirs) {
            if (-not (Test-Path -LiteralPath $d -PathType Container)) { continue }
            $root = (Resolve-Path -LiteralPath $d).Path.TrimEnd('\')
            foreach ($file in @(Get-ChildItem -LiteralPath $root -Recurse -File -ErrorAction SilentlyContinue)) {
                if ($ModelExts -notcontains $file.Extension.ToLowerInvariant()) { continue }
                $rel = $file.FullName.Substring($root.Length + 1)
                if ($seen.Add($rel)) { $out[$cat].Add($rel) }
            }
        }
        $out[$cat].Sort([StringComparer]::OrdinalIgnoreCase)
    }
    $script:ModelFileCache = $out
    return $out
}

function Test-ModelFile($files, [string]$widget, [string]$value) {
    $cat = $WidgetCategory[$widget]
    if (-not $cat) { return $true }
    $leaf = Split-Path ($value -replace '/', '\') -Leaf
    foreach ($f in $files[$cat]) {
        if ($f -ieq $value -or (Split-Path $f -Leaf) -ieq $leaf) { return $true }
    }
    return $false
}

function Get-ModelProfiles {
    if ($script:Config.PSObject.Properties['models'] -and $script:Config.models) { return @($script:Config.models | Where-Object { $_ }) }
    return @()
}

function Get-ProfileSet($profile) {
    $h = [ordered]@{}
    if ($profile -and $profile.PSObject.Properties['set'] -and $profile.set) {
        foreach ($p in $profile.set.PSObject.Properties) { $h[$p.Name] = [string]$p.Value }
    }
    return $h
}

function Get-ProfileWorkflows($profile) {
    if ($profile -and $profile.PSObject.Properties['workflows'] -and $profile.workflows) {
        return @($profile.workflows | ForEach-Object { ([string]$_).Replace('\', '/') })
    }
    return @()
}

# Problems that stop a preset from being used: "" when ready
function Get-ProfileProblems($profile, $files) {
    $problems = @()
    $set = Get-ProfileSet $profile
    foreach ($k in $set.Keys) {
        if (-not $set[$k]) { $problems += ('{0}: {1}' -f $k, (T 'NotSet')) }
        elseif (-not (Test-ModelFile $files $k $set[$k])) { $problems += ('{0}: {1}{2}' -f $k, (T 'MissingTag'), $set[$k]) }
    }
    return $problems
}

function Get-ProfileSuffix($profile, $files) {
    $set = Get-ProfileSet $profile
    foreach ($k in $set.Keys) { if (-not $set[$k]) { return (T 'ModelUnset') } }
    if (@(Get-ProfileProblems $profile $files).Count -gt 0) { return (T 'ModelMissing') }
    return ''
}

function Get-ProfileSetJson($profile) {
    $set = Get-ProfileSet $profile
    $o = [ordered]@{}
    foreach ($k in $set.Keys) { if ($set[$k]) { $o[$k] = $set[$k] } }
    if ($o.Count -eq 0) { return $null }
    return ([pscustomobject]$o | ConvertTo-Json -Compress)
}

function New-ProfileId([string]$name) {
    $id = ($name.ToLowerInvariant() -replace '[^a-z0-9]+', '-').Trim('-')
    if (-not $id) { $id = 'model' }
    $baseId = $id; $n = 2
    while (@(Get-ModelProfiles | Where-Object { [string]$_.id -eq $id }).Count -gt 0) { $id = "$baseId-$n"; $n++ }
    return $id
}

# =====================================================================
#  Adding apps
# =====================================================================
function Add-App {
    $fb = New-Object System.Windows.Forms.FolderBrowserDialog
    $fb.Description = T 'AppPickFolder'
    $fb.ShowNewFolderButton = $false
    if ($fb.ShowDialog($script:Form) -ne [System.Windows.Forms.DialogResult]::OK) { return }
    $dir = $fb.SelectedPath.TrimEnd('\')
    $leaf = Split-Path $dir -Leaf

    # The app ships its own manifest: just remember the folder
    $mf = Find-Manifest $dir
    if ($mf) {
        $paths = @(Get-Prop $script:Config 'appPaths' @())
        foreach ($p in $paths) {
            if ((Resolve-PathEx ([string]$p)) -eq $dir) { Write-Log ((T 'AppExists') -f $dir); return }
        }
        Set-Prop $script:Config 'appPaths' (@($paths) + @($dir))
        Save-Config $script:Config
        Write-Log ((T 'AppAdded') -f $leaf)
        Reload-App
        return
    }

    # No manifest: ask a few questions and write apps\<id>\app.json
    $ofd = New-Object System.Windows.Forms.OpenFileDialog
    $ofd.Title = T 'AppAskStart'
    $ofd.InitialDirectory = $dir
    $ofd.Filter = 'Start file (*.bat;*.cmd;*.exe;*.ps1)|*.bat;*.cmd;*.exe;*.ps1'
    if ($ofd.ShowDialog($script:Form) -ne [System.Windows.Forms.DialogResult]::OK) { return }

    Add-Type -AssemblyName Microsoft.VisualBasic
    $portText = [Microsoft.VisualBasic.Interaction]::InputBox((T 'AppAskPort'), $AppName, '')
    $port = 0
    [void][int]::TryParse(([string]$portText).Trim(), [ref]$port)

    $comfy = Get-ComfySvc
    $dependsOn = ''
    if ($comfy) {
        $ans = [System.Windows.Forms.MessageBox]::Show((T 'AppAskDep'), $AppName, 'YesNo', 'Question')
        if ($ans -eq [System.Windows.Forms.DialogResult]::Yes) { $dependsOn = $comfy.Id }
    }

    $id = ($leaf.ToLowerInvariant() -replace '[^a-z0-9]+', '-').Trim('-')
    if (-not $id) { $id = 'app' }
    $baseId = $id
    $n = 2
    while ((Get-Svc $id) -or (Test-Path -LiteralPath (Join-Path $AppsDir $id))) { $id = "$baseId-$n"; $n++ }

    $manifest = [pscustomobject][ordered]@{
        id           = $id
        name         = $leaf
        type         = 'command'
        path         = $dir
        start        = $ofd.FileName
        port         = $port
        dependsOn    = $dependsOn
        startTimeout = 120
        console      = 'minimized'
    }
    $target = Join-Path $AppsDir $id
    New-Item -ItemType Directory -Path $target -Force | Out-Null
    [System.IO.File]::WriteAllText((Join-Path $target 'app.json'), ($manifest | ConvertTo-Json -Depth 4), (New-Object System.Text.UTF8Encoding($false)))
    Write-Log ((T 'AppAdded') -f $leaf)
    Reload-App
}

function Show-LinksDialog([string]$rel) {
    if (-not $rel) { return }
    $apps = @($script:Services | Where-Object { $_.Type -ne 'comfyui' })
    if ($apps.Count -eq 0) {
        [System.Windows.Forms.MessageBox]::Show((T 'NoApps'), $AppName, 'OK', 'Information') | Out-Null
        return
    }
    $dlg = New-Object System.Windows.Forms.Form
    $dlg.Text = (T 'LinksTitle') -f $rel
    $dlg.FormBorderStyle = 'FixedDialog'
    $dlg.MaximizeBox = $false
    $dlg.MinimizeBox = $false
    $dlg.StartPosition = 'CenterParent'
    $dlg.BackColor = $C.Bg
    $dlg.ForeColor = $C.Fg
    $dlg.Font = $UiFont
    $listH = [Math]::Min(260, 26 * $apps.Count + 8)
    $dlg.ClientSize = New-Object System.Drawing.Size(380, ($listH + 70))

    $clb = New-Object System.Windows.Forms.CheckedListBox
    $clb.SetBounds(16, 14, 348, $listH)
    $clb.CheckOnClick = $true
    $clb.BackColor = $C.Panel
    $clb.ForeColor = $C.Fg
    $clb.BorderStyle = 'None'
    $dlg.Controls.Add($clb)
    $current = @(Get-WorkflowLinks $rel)
    foreach ($a in $apps) {
        $idx = $clb.Items.Add($a.Name)
        if ($current -contains $a.Id) { $clb.SetItemChecked($idx, $true) }
    }

    $ok = New-FlatButton (T 'Ok') $C.Green $dlg
    $ok.SetBounds(180, ($listH + 26), 88, 30)
    $ok.DialogResult = [System.Windows.Forms.DialogResult]::OK
    $cancel = New-FlatButton (T 'Cancel') $C.Gray $dlg
    $cancel.SetBounds(276, ($listH + 26), 88, 30)
    $cancel.DialogResult = [System.Windows.Forms.DialogResult]::Cancel
    $dlg.AcceptButton = $ok
    $dlg.CancelButton = $cancel

    if ($dlg.ShowDialog($script:Form) -eq [System.Windows.Forms.DialogResult]::OK) {
        $ids = @()
        foreach ($i in $clb.CheckedIndices) { $ids += $apps[[int]$i].Id }
        Set-WorkflowLinks $rel ([string[]]$ids)
    }
    $dlg.Dispose()
}

# =====================================================================
#  Load
# =====================================================================
function Initialize-App {
    $script:ConfigLoadError = $null
    $script:LoadWarnings.Clear()
    $script:Config = Read-Config
    Set-Language ([string](Get-Prop $script:Config 'language' 'auto'))
    $script:Services = Build-Services $script:Config
    if ($script:ConfigDirty -and -not $script:ConfigLoadError) { Save-Config $script:Config }
    Read-State
}

Initialize-App

if ($SelfTest) {
    Write-Host "$AppName $AppVersion  self-test"
    Write-Host "Folder : $Here"
    Write-Host "Config : $ConfigPath"
    if ($script:ConfigLoadError) { Write-Host ((T 'ConfigError') -f $script:ConfigLoadError) -ForegroundColor Red }
    foreach ($w in $script:LoadWarnings) { Write-Host $w -ForegroundColor Yellow }
    foreach ($svc in $script:Services) {
        Write-Host ''
        if ($svc.Source -ne 'config') { Write-Host ("  (from {0})" -f $svc.Source) }
        Write-Host ("[{0}] {1}  type={2}  port={3}" -f $svc.Id, $svc.Name, $svc.Type, $svc.Port)
        if (-not $svc.Valid) { Write-Host ("  INVALID: {0}" -f $svc.Problem) -ForegroundColor Red; continue }
        if ($svc.Info) { Write-Host ("  ComfyUI : {0}  ({1})" -f $svc.Info.Root, $svc.Info.Kind) }
        Write-Host ("  Command : cmd.exe /s /c `"{0}`"" -f (Get-StartCommand $svc $null).Inner)
        if ($svc.StopScript) { Write-Host ("  Stop    : {0}" -f $svc.StopScript) }
        if ($svc.DependsOn) { Write-Host ("  Needs   : {0}" -f $svc.DependsOn) }
        if ($svc.Type -eq 'comfyui') {
            $wfDir = Get-WorkflowDir $svc
            Write-Host ("  Workflows: {0}  ({1} found)" -f $wfDir, @(Get-Workflows $svc).Count)
            $bv = Get-BridgeVersion (Join-Path $svc.Info.App "custom_nodes\$BridgeName")
            Write-Host ("  Bridge   : {0}" -f $(if ($bv) { "installed v$bv" } else { 'not installed' }))
            $mf = Get-ModelFiles $svc
            Write-Host ("  Models   : {0} checkpoints, {1} diffusion models, {2} text encoders, {3} VAE" -f $mf.checkpoints.Count, $mf.diffusion_models.Count, $mf.text_encoders.Count, $mf.vae.Count)
            foreach ($pr in (Get-ModelProfiles)) {
                $probs = @(Get-ProfileProblems $pr $mf)
                Write-Host ("    preset {0,-22} {1}" -f $pr.name, $(if ($probs.Count) { $probs -join '; ' } else { 'ready' }))
            }
        }
    }
    exit 0
}

# =====================================================================
#  GUI
# =====================================================================
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()

$created = $false
$mutex = New-Object System.Threading.Mutex($true, "Local\$AppName", [ref]$created)
if (-not $created) {
    [System.Windows.Forms.MessageBox]::Show("$AppName is already open (check the system tray).", $AppName) | Out-Null
    exit
}

$C = @{
    Bg     = [System.Drawing.Color]::FromArgb(30, 28, 48)
    Panel  = [System.Drawing.Color]::FromArgb(44, 41, 70)
    Fg     = [System.Drawing.Color]::FromArgb(235, 235, 245)
    Dim    = [System.Drawing.Color]::FromArgb(150, 150, 170)
    Green  = [System.Drawing.Color]::FromArgb(46, 140, 90)
    Red    = [System.Drawing.Color]::FromArgb(170, 60, 70)
    Gray   = [System.Drawing.Color]::FromArgb(70, 66, 105)
    Ok     = [System.Drawing.Color]::FromArgb(90, 220, 140)
    Warn   = [System.Drawing.Color]::FromArgb(240, 200, 80)
    Bad    = [System.Drawing.Color]::FromArgb(240, 100, 100)
    LogBg  = [System.Drawing.Color]::FromArgb(22, 20, 36)
}
$UiFont   = New-Object System.Drawing.Font('Microsoft YaHei UI', 9.5)
$UiFontB  = New-Object System.Drawing.Font('Microsoft YaHei UI', 11, [System.Drawing.FontStyle]::Bold)
$UiFontS  = New-Object System.Drawing.Font('Microsoft YaHei UI', 8.5)

function New-FlatButton([string]$text, $color, $parent) {
    $b = New-Object System.Windows.Forms.Button
    $b.Text = $text
    $b.FlatStyle = 'Flat'
    $b.FlatAppearance.BorderSize = 0
    $b.BackColor = $color
    $b.ForeColor = $C.Fg
    $b.Cursor = [System.Windows.Forms.Cursors]::Hand
    $b.UseVisualStyleBackColor = $false
    $parent.Controls.Add($b)
    return $b
}

$W = 520
$Form = New-Object System.Windows.Forms.Form
$script:Form = $Form
$Form.Text = "$AppName  v$AppVersion"
$Form.FormBorderStyle = 'FixedSingle'
$Form.MaximizeBox = $false
$Form.StartPosition = 'CenterScreen'
$Form.BackColor = $C.Bg
$Form.ForeColor = $C.Fg
$Form.Font = $UiFont
$AppIcon = $null
if (Test-Path -LiteralPath $IconPath) {
    try { $AppIcon = New-Object System.Drawing.Icon($IconPath); $Form.Icon = $AppIcon } catch { }
}

$btnStartAll = New-FlatButton ('▶  ' + (T 'StartAll')) $C.Green $Form
$btnStopAll  = New-FlatButton ('■  ' + (T 'StopAll'))  $C.Red   $Form
$btnStartAll.SetBounds(16, 14, 238, 46); $btnStartAll.Font = $UiFontB
$btnStopAll.SetBounds(266, 14, 238, 46); $btnStopAll.Font = $UiFontB

# ---------- workflow panel ----------
$WfPanel = New-Object System.Windows.Forms.Panel
$WfPanel.SetBounds(16, 72, 488, 136)
$WfPanel.BackColor = $C.Panel
$Form.Controls.Add($WfPanel)

function New-DarkCombo($parent) {
    $cb = New-Object System.Windows.Forms.ComboBox
    $cb.DropDownStyle = 'DropDownList'
    $cb.FlatStyle = 'Flat'
    $cb.BackColor = $C.LogBg
    $cb.ForeColor = $C.Fg
    $cb.MaxDropDownItems = 20
    $parent.Controls.Add($cb)
    return $cb
}
function New-DarkLabel([string]$text, $parent) {
    $l = New-Object System.Windows.Forms.Label
    $l.Text = $text
    $l.ForeColor = $C.Fg
    $l.TextAlign = 'MiddleLeft'
    $parent.Controls.Add($l)
    return $l
}

$lblModel = New-DarkLabel (T 'Model') $WfPanel
$lblModel.SetBounds(14, 10, 64, 22)
$cbModel = New-DarkCombo $WfPanel
$cbModel.SetBounds(80, 8, 258, 26)
$btnModelNew  = New-FlatButton (T 'NewModel')  $C.Gray $WfPanel
$btnModelEdit = New-FlatButton (T 'EditModel') $C.Gray $WfPanel
$btnModelNew.SetBounds(346, 8, 60, 26)
$btnModelEdit.SetBounds(414, 8, 60, 26)
$btnModelNew.Font = $UiFontS; $btnModelEdit.Font = $UiFontS

$wfTitle = New-DarkLabel (T 'Workflow') $WfPanel
$wfTitle.SetBounds(14, 44, 64, 22)
$wfCombo = New-DarkCombo $WfPanel
$wfCombo.SetBounds(80, 42, 394, 26)

$wfLinks = New-Object System.Windows.Forms.Label
$wfLinks.Font = $UiFontS
$wfLinks.ForeColor = $C.Dim
$wfLinks.TextAlign = 'MiddleLeft'
$wfLinks.SetBounds(14, 110, 460, 20)
$WfPanel.Controls.Add($wfLinks)

$btnRunWf    = New-FlatButton (T 'RunWorkflow') $C.Green $WfPanel
$btnLinks    = New-FlatButton (T 'Links')       $C.Gray  $WfPanel
$btnImport   = New-FlatButton (T 'Import')      $C.Gray  $WfPanel
$btnWfFolder = New-FlatButton (T 'WfFolder')    $C.Gray  $WfPanel
$btnRunWf.SetBounds(14, 76, 170, 28)
$btnLinks.SetBounds(192, 76, 96, 28)
$btnImport.SetBounds(296, 76, 86, 28)
$btnWfFolder.SetBounds(390, 76, 84, 28)
foreach ($b in @($btnLinks, $btnImport, $btnWfFolder)) { $b.Font = $UiFontS }
$RowsTop = 72 + 136 + 12

$RowsPanel = New-Object System.Windows.Forms.Panel
$RowsPanel.BackColor = $C.Bg
$Form.Controls.Add($RowsPanel)

$ToolPanel = New-Object System.Windows.Forms.Panel
$ToolPanel.BackColor = $C.Bg
$Form.Controls.Add($ToolPanel)
$btnFolder = New-FlatButton (T 'Folder') $C.Gray $ToolPanel
$btnAddApp = New-FlatButton (T 'AddApp') $C.Gray $ToolPanel
$btnConfig = New-FlatButton (T 'Config') $C.Gray $ToolPanel
$btnReload = New-FlatButton (T 'Reload') $C.Gray $ToolPanel
$btnLogs   = New-FlatButton (T 'Logs')   $C.Gray $ToolPanel
$toolButtons = @($btnFolder, $btnAddApp, $btnConfig, $btnReload, $btnLogs)
# the first button ("ComfyUI folder…") has the longest label, so it gets more room
$firstW = 116
$tw = [int]((488 - $firstW - ($toolButtons.Count - 1) * 8) / ($toolButtons.Count - 1))
$tx = 0
for ($k = 0; $k -lt $toolButtons.Count; $k++) {
    $w = if ($k -eq 0) { $firstW } else { $tw }
    $toolButtons[$k].SetBounds($tx, 0, $w, 30)
    $toolButtons[$k].Font = $UiFontS
    $toolButtons[$k].AutoEllipsis = $true
    $tx += $w + 8
}

$LogBox = New-Object System.Windows.Forms.TextBox
$script:LogBox = $LogBox
$LogBox.Multiline = $true
$LogBox.ReadOnly = $true
$LogBox.ScrollBars = 'Vertical'
$LogBox.BackColor = $C.LogBg
$LogBox.ForeColor = [System.Drawing.Color]::FromArgb(190, 190, 210)
$LogBox.BorderStyle = 'None'
$LogBox.Font = New-Object System.Drawing.Font('Consolas', 9)
$Form.Controls.Add($LogBox)

$script:Rows = @{}

function Build-Rows {
    $RowsPanel.SuspendLayout()
    foreach ($ctl in @($RowsPanel.Controls)) { $ctl.Dispose() }
    $RowsPanel.Controls.Clear()
    $script:Rows = @{}
    $y = 0
    foreach ($svc in $script:Services) {
        $box = New-Object System.Windows.Forms.Panel
        $box.SetBounds(0, $y, 488, 92)
        $box.BackColor = $C.Panel
        $RowsPanel.Controls.Add($box)

        $title = New-Object System.Windows.Forms.Label
        $title.Text = if ($svc.Port) { "$($svc.Name)   :$($svc.Port)" } else { $svc.Name }
        $title.Font = $UiFontB
        $title.ForeColor = $C.Fg
        $title.SetBounds(14, 10, 300, 26)
        $box.Controls.Add($title)

        $status = New-Object System.Windows.Forms.Label
        $status.Text = '●'
        $status.TextAlign = 'MiddleRight'
        $status.SetBounds(300, 12, 174, 24)
        $box.Controls.Add($status)

        $tip = New-Object System.Windows.Forms.ToolTip
        if ($svc.Info) { $tip.SetToolTip($title, "$($svc.Info.Root)  ($($svc.Info.Kind))") }
        elseif ($svc.StartFile) { $tip.SetToolTip($title, $svc.StartFile) }

        $buttons = @(
            @{ Key = 'Start'; Color = $C.Green },
            @{ Key = 'Stop';  Color = $C.Red },
            @{ Key = 'Web';   Color = $C.Gray }
        )
        if ($svc.Type -eq 'comfyui') { $buttons += @{ Key = 'Output'; Color = $C.Gray } }
        $n = $buttons.Count
        $bw = [int]((460 - ($n - 1) * 8) / $n)
        $x = 14
        $made = @{}
        foreach ($bd in $buttons) {
            $b = New-FlatButton (T $bd.Key) $bd.Color $box
            $b.SetBounds($x, 46, $bw, 34)
            $b.Tag = $svc.Id
            $x += $bw + 8
            $made[$bd.Key] = $b
        }
        $made.Start.Add_Click({ $id = $this.Tag; Invoke-Safe { Start-Svc (Get-Svc $id) } })
        $made.Stop.Add_Click({
            $id = $this.Tag
            Invoke-Safe {
                $svc = Get-Svc $id
                Update-Ports
                foreach ($d in (Get-Dependents $svc)) { if (Test-Up $d) { Write-Log ((T 'DependentWarn') -f $d.Name, $svc.Name) } }
                Stop-Svc $svc
            }
        })
        $made.Web.Add_Click({ $id = $this.Tag; Invoke-Safe { $s = Get-Svc $id; if ($s.Url) { Start-Process $s.Url } } })
        if ($made.Output) {
            $made.Output.Add_Click({
                $id = $this.Tag
                Invoke-Safe {
                    $s = Get-Svc $id
                    if ($s.OutputDir -and (Test-Path -LiteralPath $s.OutputDir)) { Start-Process explorer.exe -ArgumentList ('"' + $s.OutputDir + '"') }
                    else { Write-Log ((T 'NoOutput') -f $s.OutputDir) }
                }
            })
        }
        if (-not $svc.Valid) { $made.Start.Enabled = $false; $made.Stop.Enabled = $false }

        $script:Rows[$svc.Id] = @{ Status = $status }
        $y += 100
    }
    $RowsPanel.SetBounds(16, $RowsTop, 488, [Math]::Max(0, $y - 8))
    $RowsPanel.ResumeLayout()

    $top = $RowsTop + [Math]::Max(0, $y - 8) + 12
    $ToolPanel.SetBounds(16, $top, 488, 30)
    $LogBox.SetBounds(16, ($top + 42), 488, 140)
    $Form.ClientSize = New-Object System.Drawing.Size($W, ($top + 42 + 140 + 16))
}

function Update-StatusLabels {
    Update-Ports
    foreach ($svc in $script:Services) {
        $row = $script:Rows[$svc.Id]
        if (-not $row) { continue }
        if (-not $svc.Valid) { $row.Status.Text = '● ' + (T 'Missing'); $row.Status.ForeColor = $C.Bad }
        elseif (Test-Up $svc) { $row.Status.Text = '● ' + (T 'Running'); $row.Status.ForeColor = $C.Ok }
        elseif (Test-Starting $svc) { $row.Status.Text = '● ' + (T 'Starting'); $row.Status.ForeColor = $C.Warn }
        else { $row.Status.Text = '● ' + (T 'Stopped'); $row.Status.ForeColor = $C.Dim }
    }
}

$script:WfItems = @()
$script:Populating = $false

function Get-SelectedWorkflow {
    $i = $wfCombo.SelectedIndex
    if ($script:WfItems.Count -gt 0 -and $i -ge 0 -and $i -lt $script:WfItems.Count) { return [string]$script:WfItems[$i] }
    return $null
}

$script:ModelItems = @()

function Get-SelectedModel {
    $i = $cbModel.SelectedIndex - 1
    if ($i -ge 0 -and $i -lt $script:ModelItems.Count) { return $script:ModelItems[$i] }
    return $null
}

function Update-LinksLabel {
    $names = @()
    foreach ($id in (Get-WorkflowLinks (Get-SelectedWorkflow))) {
        $a = Get-Svc $id
        if ($a) { $names += $a.Name }
    }
    $parts = @()
    if ($names.Count -gt 0) { $parts += (T 'AlsoStarts') -f ($names -join ', ') }
    else { $parts += T 'NoLinks' }
    $model = Get-SelectedModel
    if ($model) {
        $set = Get-ProfileSet $model
        $files = @($set.Values | Where-Object { $_ } | ForEach-Object { Split-Path ($_ -replace '/', '\') -Leaf })
        if ($files.Count -gt 0) { $parts += (T 'ModelSwap') -f ($files -join ', ') }
    }
    $wfLinks.Text = $parts -join '   ·   '
}

function Update-ModelList([string]$selectId) {
    $script:Populating = $true
    try {
        if (-not $PSBoundParameters.ContainsKey('selectId')) {
            $cur = Get-SelectedModel
            $selectId = if ($cur) { [string]$cur.id } else { [string](Get-Prop $script:Config 'lastModel' '') }
        }
        $svc = Get-ComfySvc
        $files = Get-ModelFiles $svc -Refresh
        $cbModel.Items.Clear()
        [void]$cbModel.Items.Add((T 'NoModel'))
        $script:ModelItems = @(Get-ModelProfiles)
        $sel = 0
        for ($k = 0; $k -lt $script:ModelItems.Count; $k++) {
            $pr = $script:ModelItems[$k]
            [void]$cbModel.Items.Add(([string]$pr.name + (Get-ProfileSuffix $pr $files)))
            if ($selectId -and [string]$pr.id -eq $selectId) { $sel = $k + 1 }
        }
        $cbModel.SelectedIndex = $sel
        $cbModel.Enabled = [bool]$svc
        $btnModelNew.Enabled = [bool]$svc
        $btnModelEdit.Enabled = [bool]$svc -and $sel -gt 0
    }
    finally { $script:Populating = $false }
    Update-WorkflowList (Get-SelectedWorkflow)
}

function Update-WorkflowList([string]$select) {
    $script:Populating = $true
    try {
        $wfCombo.Items.Clear()
        $script:WfItems = @()
        $svc = Get-ComfySvc
        if (-not $svc) {
            [void]$wfCombo.Items.Add((T 'NoComfy'))
            $wfCombo.SelectedIndex = 0
            foreach ($b in @($btnRunWf, $btnLinks, $btnImport, $btnWfFolder)) { $b.Enabled = $false }
            return
        }
        foreach ($b in @($btnRunWf, $btnLinks, $btnImport, $btnWfFolder)) { $b.Enabled = $true }
        $all = @(Get-Workflows $svc)
        $model = Get-SelectedModel
        $wanted = @(Get-ProfileWorkflows $model)
        if ($model -and $wanted.Count -gt 0) {
            $script:WfItems = @($wanted | Where-Object { $all -contains $_ })
        }
        else { $script:WfItems = $all }
        if ($script:WfItems.Count -eq 0) {
            $emptyText = if ($model -and $wanted.Count -gt 0) { T 'ModelNoWorkflows' } else { T 'NoWorkflows' }
            [void]$wfCombo.Items.Add($emptyText)
            $wfCombo.SelectedIndex = 0
            $btnLinks.Enabled = $false
        }
        else {
            foreach ($w in $script:WfItems) { [void]$wfCombo.Items.Add($w) }
            if (-not $select) { $select = [string](Get-Prop $script:Config 'lastWorkflow' '') }
            $idx = [Array]::IndexOf([string[]]$script:WfItems, $select)
            if ($idx -lt 0) { $idx = 0 }
            $wfCombo.SelectedIndex = $idx
        }
    }
    finally {
        $script:Populating = $false
    }
    Update-LinksLabel
}

function Show-ModelDialog($profile) {
    $svc = Get-ComfySvc
    if (-not $svc) { Write-Log (T 'NoComfy'); return }
    $files = Get-ModelFiles $svc -Refresh
    $allWf = @(Get-Workflows $svc)
    $set = Get-ProfileSet $profile

    $dlg = New-Object System.Windows.Forms.Form
    $dlg.Text = T 'ModelDlgTitle'
    $dlg.FormBorderStyle = 'FixedDialog'
    $dlg.MaximizeBox = $false; $dlg.MinimizeBox = $false
    $dlg.StartPosition = 'CenterParent'
    $dlg.BackColor = $C.Bg; $dlg.ForeColor = $C.Fg; $dlg.Font = $UiFont
    $dlg.ClientSize = New-Object System.Drawing.Size(480, 560)

    $y = 14
    (New-DarkLabel (T 'ModelName') $dlg).SetBounds(16, $y, 440, 20); $y += 22
    $tbName = New-Object System.Windows.Forms.TextBox
    $tbName.SetBounds(16, $y, 448, 26); $tbName.BackColor = $C.LogBg; $tbName.ForeColor = $C.Fg; $tbName.BorderStyle = 'FixedSingle'
    if ($profile) { $tbName.Text = [string]$profile.name }
    $dlg.Controls.Add($tbName); $y += 36

    (New-DarkLabel (T 'ModelWorkflows') $dlg).SetBounds(16, $y, 440, 20); $y += 22
    $clb = New-Object System.Windows.Forms.CheckedListBox
    $clb.SetBounds(16, $y, 448, 170); $clb.CheckOnClick = $true
    $clb.BackColor = $C.Panel; $clb.ForeColor = $C.Fg; $clb.BorderStyle = 'None'
    $dlg.Controls.Add($clb); $y += 180
    $checkedWf = @(Get-ProfileWorkflows $profile)
    foreach ($w in $allWf) {
        $idx = $clb.Items.Add($w)
        if ($checkedWf -contains $w) { $clb.SetItemChecked($idx, $true) }
    }

    # model combos: each item maps to @{ Widget; Value }
    function Add-ModelCombo([string]$label, [string[]]$widgets, [string[]]$cats, [string[]]$tags) {
        (New-DarkLabel $label $dlg).SetBounds(16, $script:dlgY, 440, 20); $script:dlgY += 22
        $cb = New-DarkCombo $dlg
        $cb.SetBounds(16, $script:dlgY, 448, 26); $script:dlgY += 36
        $map = New-Object 'System.Collections.Generic.List[object]'
        [void]$cb.Items.Add((T 'KeepOriginal')); $map.Add($null)
        $sel = 0
        $current = $null; $currentWidget = $null
        foreach ($wd in $widgets) { if ($set.Contains($wd)) { $current = $set[$wd]; $currentWidget = $wd } }
        for ($c = 0; $c -lt $cats.Count; $c++) {
            foreach ($f in $files[$cats[$c]]) {
                [void]$cb.Items.Add(($tags[$c] + $f)); $map.Add(@{ Widget = $widgets[$c]; Value = $f })
                if ($current -and $currentWidget -eq $widgets[$c] -and ((Split-Path $f -Leaf) -ieq (Split-Path ($current -replace '/', '\') -Leaf))) { $sel = $map.Count - 1 }
            }
        }
        if ($currentWidget -and $sel -eq 0) {
            $shown = if ($current) { $current } else { T 'NotSet' }
            [void]$cb.Items.Add(((T 'MissingTag') + $shown)); $map.Add(@{ Widget = $currentWidget; Value = $current })
            $sel = $map.Count - 1
        }
        $cb.SelectedIndex = $sel
        return @{ Combo = $cb; Map = $map; Widgets = $widgets }
    }
    $script:dlgY = $y
    $mainSel = Add-ModelCombo (T 'ModelMain') @('ckpt_name', 'unet_name') @('checkpoints', 'diffusion_models') @('[Checkpoint] ', '[Diffusion] ')
    $clipSel = Add-ModelCombo (T 'ModelClip') @('clip_name') @('text_encoders') @('')
    $vaeSel  = Add-ModelCombo (T 'ModelVae')  @('vae_name') @('vae') @('')
    $y = $script:dlgY

    (New-DarkLabel (T 'ModelArgs') $dlg).SetBounds(16, $y, 440, 20); $y += 22
    $tbArgs = New-Object System.Windows.Forms.TextBox
    $tbArgs.SetBounds(16, $y, 448, 26); $tbArgs.BackColor = $C.LogBg; $tbArgs.ForeColor = $C.Fg; $tbArgs.BorderStyle = 'FixedSingle'
    if ($profile -and $profile.PSObject.Properties['args']) { $tbArgs.Text = [string]$profile.args }
    $dlg.Controls.Add($tbArgs); $y += 40

    $btnSave = New-FlatButton (T 'Save') $C.Green $dlg
    $btnSave.SetBounds(280, $y, 88, 30)
    $btnCancel = New-FlatButton (T 'Cancel') $C.Gray $dlg
    $btnCancel.SetBounds(376, $y, 88, 30)
    $btnCancel.DialogResult = [System.Windows.Forms.DialogResult]::Cancel
    $dlg.CancelButton = $btnCancel
    $btnDelete = $null
    if ($profile) {
        $btnDelete = New-FlatButton (T 'Delete') $C.Red $dlg
        $btnDelete.SetBounds(16, $y, 88, 30)
        $btnDelete.DialogResult = [System.Windows.Forms.DialogResult]::Abort
    }
    $dlg.ClientSize = New-Object System.Drawing.Size(480, ($y + 46))
    $btnSave.Add_Click({
        if (-not $tbName.Text.Trim()) {
            [System.Windows.Forms.MessageBox]::Show((T 'NameRequired'), $AppName, 'OK', 'Warning') | Out-Null
            return
        }
        $dlg.DialogResult = [System.Windows.Forms.DialogResult]::OK
    })

    $result = $dlg.ShowDialog($script:Form)
    $models = @(Get-ModelProfiles)
    $keepId = $null
    if ($result -eq [System.Windows.Forms.DialogResult]::Abort -and $profile) {
        $ans = [System.Windows.Forms.MessageBox]::Show(((T 'DeleteAsk') -f $profile.name), $AppName, 'YesNo', 'Question')
        if ($ans -eq [System.Windows.Forms.DialogResult]::Yes) {
            Set-Prop $script:Config 'models' @($models | Where-Object { [string]$_.id -ne [string]$profile.id })
            Save-Config $script:Config
            Write-Log ((T 'ModelDeleted') -f $profile.name)
        }
        else { $keepId = [string]$profile.id }
    }
    elseif ($result -eq [System.Windows.Forms.DialogResult]::OK) {
        $newSet = [ordered]@{}
        $managed = @('ckpt_name', 'unet_name', 'clip_name', 'vae_name')
        foreach ($k in $set.Keys) { if ($managed -notcontains $k) { $newSet[$k] = $set[$k] } }
        foreach ($sel in @($mainSel, $clipSel, $vaeSel)) {
            $item = $sel.Map[$sel.Combo.SelectedIndex]
            if ($item) { $newSet[$item.Widget] = [string]$item.Value }
        }
        $wfs = @(); foreach ($w in $clb.CheckedItems) { $wfs += [string]$w }
        $id = if ($profile) { [string]$profile.id } else { New-ProfileId $tbName.Text.Trim() }
        $obj = [pscustomobject][ordered]@{
            id        = $id
            name      = $tbName.Text.Trim()
            workflows = @($wfs)
            set       = [pscustomobject]$newSet
            args      = $tbArgs.Text.Trim()
        }
        $replaced = $false
        $newList = @()
        foreach ($m in $models) {
            if ([string]$m.id -eq $id) { $newList += $obj; $replaced = $true } else { $newList += $m }
        }
        if (-not $replaced) { $newList += $obj }
        Set-Prop $script:Config 'models' @($newList)
        Set-Prop $script:Config 'lastModel' $id
        Save-Config $script:Config
        Write-Log ((T 'ModelSaved') -f $obj.name)
        $keepId = $id
    }
    else { if ($profile) { $keepId = [string]$profile.id } }
    $dlg.Dispose()
    Update-ModelList $keepId
}

function Select-ComfyFolder {
    $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
    $dlg.Description = T 'PickFolder'
    $dlg.ShowNewFolderButton = $false
    if ($dlg.ShowDialog($script:Form) -ne [System.Windows.Forms.DialogResult]::OK) { return }
    $info = Test-ComfyRoot ($dlg.SelectedPath.TrimEnd('\'))
    if (-not $info) {
        [System.Windows.Forms.MessageBox]::Show(((T 'InvalidFolder') + "`n" + $dlg.SelectedPath), $AppName, 'OK', 'Warning') | Out-Null
        return
    }
    $target = @($script:Config.services) | Where-Object { [string](Get-Prop $_ 'type' '') -eq 'comfyui' } | Select-Object -First 1
    if (-not $target) {
        $target = (Get-DefaultConfig).services[0]
        $script:Config.services = @($target) + @($script:Config.services)
    }
    Set-Prop $target 'path' $info.Root
    Save-Config $script:Config
    Write-Log ((T 'FoundComfy') -f $info.Root, $info.Kind)
    Reload-App
}

function Reload-App {
    Initialize-App
    if ($script:ConfigLoadError) { Write-Log ((T 'ConfigError') -f $script:ConfigLoadError) }
    foreach ($w in $script:LoadWarnings) { Write-Log $w }
    Build-Rows
    Update-ModelList
    Update-StatusLabels
}

# ---------- events ----------
$btnStartAll.Add_Click({ Invoke-Safe { Start-All } })
$btnStopAll.Add_Click({ Invoke-Safe { Stop-All } })
$btnFolder.Add_Click({ Invoke-Safe { Select-ComfyFolder } })
$btnAddApp.Add_Click({ Invoke-Safe { Add-App } })
$btnRunWf.Add_Click({ Invoke-Safe { Start-Workflow (Get-SelectedWorkflow) (Get-SelectedModel) } })
$btnModelNew.Add_Click({ Invoke-Safe { Show-ModelDialog $null } })
$btnModelEdit.Add_Click({ Invoke-Safe { $m = Get-SelectedModel; if ($m) { Show-ModelDialog $m } } })
$cbModel.Add_SelectedIndexChanged({
    if (-not $script:Populating) {
        Invoke-Safe {
            $m = Get-SelectedModel
            $btnModelEdit.Enabled = [bool]$m
            Set-Prop $script:Config 'lastModel' $(if ($m) { [string]$m.id } else { '' })
            if (-not $script:ConfigLoadError) { Save-Config $script:Config }
            Update-WorkflowList $null
        }
    }
})
$btnLinks.Add_Click({ Invoke-Safe { Show-LinksDialog (Get-SelectedWorkflow); Update-LinksLabel } })
$btnImport.Add_Click({
    Invoke-Safe {
        $name = Import-Workflows
        if ($name) { Update-WorkflowList $name }
    }
})
$btnWfFolder.Add_Click({
    Invoke-Safe {
        $dir = Get-WorkflowDir (Get-ComfySvc)
        if ($dir) {
            if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
            Start-Process explorer.exe -ArgumentList ('"' + $dir + '"')
        }
    }
})
$wfCombo.Add_DropDown({ Invoke-Safe { Update-WorkflowList (Get-SelectedWorkflow) } })
$wfCombo.Add_SelectedIndexChanged({
    if (-not $script:Populating) {
        Invoke-Safe {
            $w = Get-SelectedWorkflow
            if ($w) { Set-Prop $script:Config 'lastWorkflow' $w }
            Update-LinksLabel
        }
    }
})
$btnConfig.Add_Click({ Invoke-Safe { Start-Process notepad.exe -ArgumentList ('"' + $ConfigPath + '"') } })
$btnReload.Add_Click({ Invoke-Safe { Reload-App } })
$btnLogs.Add_Click({
    Invoke-Safe {
        if (-not (Test-Path -LiteralPath $LogDir)) { New-Item -ItemType Directory -Path $LogDir | Out-Null }
        Start-Process explorer.exe -ArgumentList ('"' + $LogDir + '"')
    }
})

# ---------- tray ----------
$Tray = New-Object System.Windows.Forms.NotifyIcon
$Tray.Text = $AppName
$Tray.Icon = if ($AppIcon) { $AppIcon } else { [System.Drawing.SystemIcons]::Application }
$Tray.Visible = $true
$menu = New-Object System.Windows.Forms.ContextMenuStrip
$miShow = $menu.Items.Add((T 'Show'))
$miStartAll = $menu.Items.Add((T 'StartAll'))
$miStopAll = $menu.Items.Add((T 'StopAll'))
[void]$menu.Items.Add('-')
$miExit = $menu.Items.Add((T 'Exit'))
$Tray.ContextMenuStrip = $menu

function Show-MainWindow {
    $script:Form.Show()
    $script:Form.WindowState = 'Normal'
    $script:Form.Activate()
}
$Tray.Add_DoubleClick({ Show-MainWindow })
$miShow.Add_Click({ Show-MainWindow })
$miStartAll.Add_Click({ Invoke-Safe { Start-All } })
$miStopAll.Add_Click({ Invoke-Safe { Stop-All } })
$miExit.Add_Click({ $script:Form.Close() })

$script:TrayHintShown = $false
$Form.Add_Resize({
    if ($script:Form.WindowState -eq 'Minimized' -and [bool](Get-Prop $script:Config 'minimizeToTray' $true)) {
        $script:Form.Hide()
        if (-not $script:TrayHintShown) {
            $Tray.ShowBalloonTip(3000, $AppName, (T 'TrayHint'), 'Info')
            $script:TrayHintShown = $true
        }
    }
})

# ---------- timer ----------
$Timer = New-Object System.Windows.Forms.Timer
$Timer.Interval = 1000
$Timer.Add_Tick({
    Invoke-Safe {
        Update-StatusLabels
        Invoke-PendingStarts
        Invoke-PendingOpen
    }
})

$Form.Add_Shown({
    Invoke-Safe {
        if ($script:ConfigLoadError) { Write-Log ((T 'ConfigError') -f $script:ConfigLoadError) }
        foreach ($w in $script:LoadWarnings) { Write-Log $w }
        Update-ModelList
        foreach ($svc in $script:Services) {
            if ($svc.Info) { Write-Log ((T 'FoundComfy') -f $svc.Info.Root, $svc.Info.Kind) }
            elseif (-not $svc.Valid -and $svc.Problem -ne 'notfound') { Write-Log ((T 'ServiceInvalid') -f $svc.Name, $svc.Problem) }
        }
        Write-Log (T 'Ready')
        Update-StatusLabels
        $Timer.Start()
        if (@($script:Services | Where-Object { $_.Problem -eq 'notfound' }).Count -gt 0) {
            [System.Windows.Forms.MessageBox]::Show((T 'NotFoundMsg'), (T 'NotFoundTitle'), 'OK', 'Information') | Out-Null
            Select-ComfyFolder
        }
    }
})

Build-Rows
[System.Windows.Forms.Application]::Run($Form)

$Timer.Stop()
$Tray.Visible = $false
$Tray.Dispose()
$mutex.ReleaseMutex()
