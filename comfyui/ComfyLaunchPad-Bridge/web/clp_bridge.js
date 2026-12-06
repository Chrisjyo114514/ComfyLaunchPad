// ComfyLaunchPad Bridge: open the workflow named in ?clp_workflow=... once the page has loaded.
import { app } from "../../scripts/app.js";
import { api } from "../../scripts/api.js";

const PARAM = "clp_workflow";
const SET_PARAM = "clp_set";
let target = null;
let overrides = null;
let done = false;
let fallbackTimer = null;

function toast(severity, detail) {
  try {
    app.extensionManager?.toast?.add({ severity, summary: "ComfyLaunchPad", detail, life: 4000 });
  } catch (_) { /* older frontends have no toast */ }
}

async function openTarget() {
  if (done || !target) return;
  done = true;
  clearTimeout(fallbackTimer);
  // remove the parameter so a page reload does not load it again
  const url = new URL(window.location.href);
  url.searchParams.delete(PARAM);
  url.searchParams.delete(SET_PARAM);
  window.history.replaceState(null, "", url.pathname + url.search + url.hash);

  try {
    let query = `path=${encodeURIComponent(target)}`;
    if (overrides) query += `&set=${encodeURIComponent(overrides)}`;
    const res = await api.fetchApi(`/comfylaunchpad/workflow?${query}`);
    if (!res.ok) throw new Error(`HTTP ${res.status}`);
    const warnHeader = res.headers.get("X-CLP-Warnings");
    if (warnHeader) {
      try {
        for (const w of JSON.parse(decodeURIComponent(warnHeader))) toast("warn", w);
      } catch (_) { /* ignore malformed header */ }
    }
    const data = await res.json();
    const name = target.split("/").pop().replace(/\.json$/i, "");
    const isUiFormat = Array.isArray(data?.nodes);
    if (isUiFormat) {
      await app.loadGraphData(data, true, true, name);
    } else if (typeof app.loadApiJson === "function") {
      await app.loadApiJson(data, name);
    } else {
      throw new Error("API-format workflow is not supported by this ComfyUI version");
    }
    toast("success", `Loaded: ${name}`);
  } catch (err) {
    console.error("[ComfyLaunchPad] could not load workflow", target, err);
    toast("error", `Could not load ${target}: ${err.message}`);
  }
}

app.registerExtension({
  name: "ComfyLaunchPad.Bridge",
  setup() {
    const params = new URLSearchParams(window.location.search);
    target = params.get(PARAM);
    overrides = params.get(SET_PARAM);
    if (!target) { done = true; return; }
    // ComfyUI restores the last-open workflow right after setup. Load ours after that,
    // or after 4 s if nothing gets restored.
    fallbackTimer = setTimeout(openTarget, 4000);
  },
  afterConfigureGraph() {
    if (!done && target) setTimeout(openTarget, 300);
  },
});
