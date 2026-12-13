---
book: fpga
chapter: 4
id: 4-13
title: Publishing on GitHub Pages
tier: 200
source: 自作
board: —
device: WEB
ja: d1381463dd72e44d8707c0aa31d072819ffeac8a
---

# 4-13 Publishing on GitHub Pages

This exercise has no wiring diagram and no Analog Discovery 3 figure. It runs inside the browser, so there is nothing to build.

In 4-3 you swapped 01-counter for a divider and ran it on a local web server.
This exercise describes the path to put it on **GitHub Pages**, so that anyone can see it by opening a URL.
GitHub Pages is the GitHub service that serves static files in a repository (HTML, JS, images and so on) as a website, as they are.
The public soft-fpga pages (`https://tommie-jp.github.io/soft-fpga/`) are served this way too.

This exercise does not actually publish anything (no push). It arranges the files in the same layout as Pages and goes as far as checking that they work when opened from a local web server.

## The path

![Block diagram](https://tommie-jp.github.io/tommie-circuit-workbook/en/06-fpga/04-soft-fpga-web/plantuml/13-github-pages.svg)

<details><summary>Figure source (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}

rectangle "examples/01-counter/web/\nindex.html\nsim.js\nsim.wasm\njs/ (5 screen parts)" as SRC #FFF8E1
rectangle "gh-pages branch\n/index.html (contents)\n/divider/index.html\n/divider/sim.js\n/divider/sim.wasm\n/divider/js/" as GH #E8F0FE
rectangle "GitHub Pages\nhttps://<user>.github.io/<repository>/divider/" as PAGES #E6F4EA

SRC --> GH : copy\n(after the build)
GH --> PAGES : on push,\nGitHub serves it
@enduml
```

</details>

## What goes where

The browser reads only the screen, the 2 build outputs, and the `js/` parts the screen loads.

| File | Contents | On Pages? |
| --- | --- | --- |
| `index.html` | the screen. Loads `sim.js` and draws on a canvas | yes |
| `sim.js` | the loader that Emscripten outputs. Fetches `sim.wasm` and initializes it | yes |
| `sim.wasm` | the circuit (Verilator's C++) turned into WebAssembly | yes |
| the 5 files in `js/` | the Logic Analyzer parts (`sft-counter-la-defs.js`, `rtlscope-la.js`, `sft-la-toolbar.js`, `sft-la-ctrl.js`, `sft-la-glue.js`). `index.html` loads them with `<script src="js/…">` | yes |
| `sim-worker.js` | only in examples that run in a Worker (4-9) | if present |
| `verilog/`, `cxx/`, `obj_dir/` | sources and intermediate output | no |

`scripts/doDeployPages.sh` of soft-fpga also copies, for each example, `index.html`, `sim.js`, `sim.wasm`, `sim-worker.js`, `favicon.ico`, images and `js/`.
For `js/`, it copies only what `index.html` loads with `src="js/…"` and deletes earlier copies that are not loaded (since soft-fpga ac6b663).

The source of `js/` is `js/` at the root of the soft-fpga repository. Locally, `examples/01-counter/web/js` is a symbolic link to it (made by `doStartWebServer.sh`, excluded in `.gitignore`).
A link does not get onto Pages, so copy the actual files when publishing.

There are 2 ways to set the source (GitHub documentation).

- **Serve from a branch**: make a branch that holds only the files to serve (by convention `gh-pages`), and in Settings → Pages choose `/ (root)` of that branch. soft-fpga uses this form
- **Serve from GitHub Actions**: build in a workflow and upload the output to Pages. The build needs Verilator and Emscripten, so preparing the workflow is heavy. This exercise does not cover it

When serving from a branch, GitHub runs Jekyll (a site-building tool) by default. Jekyll does not serve files whose names start with `_`. The Emscripten outputs are `sim.js` and `sim.wasm`, so they are not affected, but an empty `.nojekyll` file, placed just in case, turns Jekyll off.

## Points to watch

### 1. Write relative paths

The Pages of your repository appear under `https://<user>.github.io/<repository>/` (a project site).
If `index.html` says `<script src="/sim.js">`, starting from `/`, the browser looks for `https://<user>.github.io/sim.js` and gets 404.
The `index.html` of 01-counter is written with relative paths, `<script src="sim.js">` and `<script src="js/rtlscope-la.js">`, so it can be placed as it is.

`sim.js` fetches `sim.wasm` from "the same directory `sim.js` was loaded from" (Emscripten's `locateFile`). So put the 3 files side by side in the same directory, with `js/` under it.

Opening `…/divider`, without the final `/` of the URL, GitHub Pages redirects to `…/divider/` (301). Checked on the public soft-fpga pages.

### 2. The MIME type of `.wasm`

The MIME type is the header (`Content-Type`) with which a web server says "what this file is".
`sim.js` compiles `sim.wasm` while it is loading, with `WebAssembly.instantiateStreaming()`. This works only with `Content-Type: application/wasm`.
With a different MIME type, `sim.js` prints 2 error lines in the Console and switches to compiling after loading the whole file. It still works, but starts more slowly.

GitHub Pages returns `.wasm` as `application/wasm`. The local `python3 -m http.server` (Python 3.12) also returns `application/wasm`.

### 3. May the build output be committed?

`sim.js` and `sim.wasm` do not go into the main branch, only into the `gh-pages` branch. soft-fpga also excludes them in the `.gitignore` of main and copies them to `gh-pages` when publishing.

## Procedure

### Making the Pages layout locally and opening it (checked by running it)

1. Swap in the divider of 4-3 and build (steps 1–4 of 4-3)
2. Arrange the files in the same layout as Pages. `my-fpga` stands in for the repository name

   ```bash
   # bash on WSL2
   mkdir -p site/my-fpga/divider/js
   cp examples/01-counter/web/{index.html,sim.js,sim.wasm} site/my-fpga/divider/
   cp js/{sft-counter-la-defs,rtlscope-la,sft-la-toolbar,sft-la-ctrl,sft-la-glue}.js site/my-fpga/divider/js/
   touch site/my-fpga/.nojekyll
   ```

   The 5 files copied by the `cp` on the third line are those listed in `<script src="js/…">` of `examples/01-counter/web/index.html`. If even one is missing, the screen does not work.
   In `site/my-fpga/index.html`, write relative links to the examples, such as `<a href="divider/">Divider</a>`

3. Start a web server with `site/` as the root and open `http://localhost:8000/my-fpga/divider/`. This is the same depth as `https://<user>.github.io/my-fpga/divider/` on Pages

   ```bash
   # bash on WSL2
   cd site
   python3 -m http.server 8000
   ```

4. Press Run and watch the waveform flow. Check that no errors appear in the Console

### Putting it on GitHub (not done in this exercise)

Follow on your own repository what `scripts/doDeployPages.sh` of soft-fpga does.

1. Make your own repository on GitHub (Verilog and the harness on main)
2. Check out the `gh-pages` branch into a separate directory. If it does not exist yet, create it as a branch without history (orphan) (`git worktree add --orphan -b gh-pages <directory>`)
3. Copy the contents of `site/my-fpga/`, checked locally, to the root of that directory. The root of `gh-pages` becomes `https://<user>.github.io/<repository>/`
4. Commit and push `gh-pages`
5. In the repository's Settings → Pages, set Source to Deploy from a branch and Branch to `gh-pages` / `/ (root)` (first time only). Section 4 of `docs/05-deploy-gh-pages.md` of soft-fpga also shows how to set this with the `gh` command
6. Wait a few minutes and open `https://<user>.github.io/<repository>/divider/`

Publishing soft-fpga itself is handled by `doDeployAll.sh`. It builds 06-8080 and 09-pdp11, copies them to `gh-pages` with `scripts/doDeployPages.sh --no-build 06 09` and pushes, then checks that the published URLs return 200, that the CP/M `A>` appears, and that no links are broken.
For one example of your own, the 6 steps above are enough.

## What the screen should show

The same screen as 4-3. Press Run, and the divider waveform flows along the Logic Analyzer lanes `count`, `rst` and `b7`–`b0`, with `b0` (`led`) going up and down with a period of 8 clocks. The zoom on opening is 8x.
Nothing appears in the Console. Only with a wrong MIME type do the following 2 lines appear.

```text
wasm streaming compile failed: TypeError: Failed to execute 'compile' on 'WebAssembly': Incorrect response MIME type. Expected 'application/wasm'.
falling back to ArrayBuffer instantiation
```

## Values to check

Placed in the Pages layout on local web servers (Python 3.12's `http.server`, and a small Python server written to change the MIME type), opened and run in Chromium 153 (headless, Playwright 1.63) to check.
Built with Verilator 5.048 and Emscripten 5.0.7 (the soft-fpga `build-wasm` container).
On 2026-10-13 the procedure was run through again on a copy of soft-fpga ac6b663 (2026-10-12). The numbers in the table below were the same as before (19c032a) (the first row, the version without `js/`, was added at that time).

| URL opened | Result | Kind |
| --- | --- | --- |
| version with only the 3 files `index.html`, `sim.js`, `sim.wasm` (no `js/`) | the 5 files of `js/` are 404. The Console shows `setupLa is not defined`, and the screen does not work | checked by running it |
| `/my-fpga/divider/` | Run for 0.5 seconds gave 6600 clocks. The last 8 values of `count` are 192, 192, 194, 197, 197, 197, 199, 200. No errors in the Console | checked by running it |
| `/my-fpga/divider` (no final `/`) | redirected with 301 to `/my-fpga/divider/` and worked the same | checked by running it |
| version rewritten to `<script src="/sim.js">` | `/sim.js` is 404. `Module` is not initialized, and the screen does not work | checked by running it |
| server returning `.wasm` as `application/octet-stream` | the 2 lines above in the Console. It switched to ArrayBuffer and worked (6400 clocks) | checked by running it |
| `Content-Type` of the local `sim.wasm` | `application/wasm` | checked by running it |
| `Content-Type` of the public `https://tommie-jp.github.io/soft-fpga/01-counter/sim.wasm` | `application/wasm` (seen with curl on 2026-10-11 and 2026-10-13) | checked by running it |

In binary, 192 is `ticks` = 48, `tick` = 0, `led` = 0; 194 has `tick` = 1; 197 is `ticks` = 49, `led` = 1. They change in the same direction as the table of 4-3.

The push to GitHub and opening the published URL were not checked (not done).

## Verification by simulation (including items out of scope)

This exercise is about publishing on GitHub Pages and about the MIME types and relative paths of web servers, so there are almost no numbers an HDL simulation can check.
The Emscripten container and the browser were not run, so the results on the local web servers (404, 301, the MIME warning) were not run again.
What was checked is only the statements about the sources and the `count` sequence of the divider.

| Item | Value in the text | Result | Verdict |
| --- | --- | --- | --- |
| the 5 files of `js/` | `sft-counter-la-defs`, `rtlscope-la`, `sft-la-toolbar`, `sft-la-ctrl`, `sft-la-glue` | `<script src="js/…">` in `examples/01-counter/web/index.html` lists the same 5 (the rest is `sim.js`) | Agrees |
| how `doDeployPages.sh` copies | copies only the `js/` files `index.html` refers to | it has code that greps `src="js/…"` and copies those | Agrees |
| last 8 values of `count` after 6600 clocks | 192, 192, 194, 197, 197, 197, 199, 200 | matches the divider of 4-3 run for 6600 `step`s | Agrees |
| contents of 192, 194, 197 | `ticks` = 48 → 49, `tick` = 1 at 194 | 192 = 48 × 4, 194 = 192 + 2, 197 = 49 × 4 + 1 | Agrees |
| MIME types of the local `python3 -m http.server` and Pages, 301 and 404 behavior | as in the table | needs a browser and a web server | Out of scope |

## Sources

Original work. The procedure is based on `docs/05-deploy-gh-pages.md`,
`scripts/doDeployPages.sh` and `doDeployAll.sh` of [tommie-jp/soft-fpga](https://github.com/tommie-jp/soft-fpga). Pages settings: GitHub documentation,
[Configuring a publishing source for your GitHub Pages site (in Japanese)](https://docs.github.com/ja/pages/getting-started-with-github-pages/configuring-a-publishing-source-for-your-github-pages-site).
`instantiateStreaming` and MIME types:
[MDN WebAssembly.instantiateStreaming() (in Japanese)](https://developer.mozilla.org/ja/docs/WebAssembly/Reference/JavaScript_interface/instantiateStreaming_static).
