---
name: mmdc
description: Guide for converting Mermaid diagrams to images using mermaid-cli. Use this when asked to render, convert, or export a Mermaid diagram to PNG, SVG, or other image formats.
---

# Mermaid Diagram Conversion (mmdc)

## Setup

`mmdc` is installed via Homebrew (`brew install mermaid-cli`). It requires a Chromium-based browser to render diagrams.

**Puppeteer config** — point it at the system Chrome to avoid downloading a separate browser:

```json
// /tmp/puppeteer-config.json
{"executablePath":"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"}
```

Create it before running:
```bash
echo '{"executablePath":"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"}' > /tmp/puppeteer-config.json
```

## Input Preparation

If the Mermaid diagram is inside a Markdown file (fenced with ` ```mermaid `), extract it first:

```bash
sed -n '/^```mermaid/,/^```$/p' input.md | sed '1d;$d' > /tmp/diagram.mmd
```

If the input is already a `.mmd` file, use it directly.

## Conversion Commands

### PNG (default)
```bash
mmdc -i /tmp/diagram.mmd -o output.png -w 1600 --puppeteerConfigFile /tmp/puppeteer-config.json
```

### SVG
```bash
mmdc -i /tmp/diagram.mmd -o output.svg --puppeteerConfigFile /tmp/puppeteer-config.json
```

### PDF
```bash
mmdc -i /tmp/diagram.mmd -o output.pdf --puppeteerConfigFile /tmp/puppeteer-config.json
```

## Output Location

- Unless the user specifies otherwise, output the image to the **same directory as the input file**.
- Name the output file the same as the input (e.g. `mermaid.md` → `mermaid.png`).

## Common Options

| Flag | Purpose |
|------|---------|
| `-w <px>` | Set width in pixels (default: 800; use 1600 for wider sequence diagrams) |
| `-H <px>` | Set height in pixels |
| `-b <color>` | Background color (e.g. `white`, `transparent`) |
| `-t <theme>` | Theme: `default`, `dark`, `forest`, `neutral` |
| `-s <scale>` | Device scale factor (e.g. `2` for retina) |

## Troubleshooting

- **Chrome not found**: Create the puppeteer config file pointing to `/Applications/Google Chrome.app/Contents/MacOS/Google Chrome`.
- **Diagram renders blank**: Check the `.mmd` file was correctly extracted (no leading/trailing fences).
- **Text clipped**: Increase `-w` (try 2000+ for complex sequence diagrams).
