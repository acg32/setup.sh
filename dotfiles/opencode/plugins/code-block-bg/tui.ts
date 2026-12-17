import { Plugin } from "@opencode/plugin/tui"
import { BoxRenderable, RGBA } from "@opentui/core"

// Common fenced code-block language tags. Aliases that normalize to the same
// language (e.g. py -> python, ts -> typescript, sh -> bash) are skipped safely.
// Built-in custom renderers ("mermaid", "latex", "math") are intentionally omitted.
const LANGUAGES = [
  "python",
  "py",
  "typescript",
  "ts",
  "tsx",
  "javascript",
  "js",
  "jsx",
  "mjs",
  "cjs",
  "bash",
  "sh",
  "shell",
  "zsh",
  "fish",
  "json",
  "jsonc",
  "json5",
  "yaml",
  "yml",
  "toml",
  "ini",
  "cfg",
  "conf",
  "env",
  "dotenv",
  "diff",
  "patch",
  "rust",
  "rs",
  "go",
  "golang",
  "c",
  "h",
  "cpp",
  "cxx",
  "cc",
  "hpp",
  "csharp",
  "cs",
  "java",
  "kotlin",
  "kt",
  "swift",
  "objc",
  "ruby",
  "rb",
  "php",
  "perl",
  "pl",
  "lua",
  "zig",
  "nim",
  "elixir",
  "ex",
  "exs",
  "erlang",
  "haskell",
  "hs",
  "ocaml",
  "ml",
  "scala",
  "groovy",
  "clojure",
  "clj",
  "r",
  "julia",
  "jl",
  "dart",
  "sql",
  "graphql",
  "gql",
  "html",
  "htm",
  "xml",
  "svg",
  "css",
  "scss",
  "sass",
  "less",
  "markdown",
  "md",
  "mdx",
  "rst",
  "dockerfile",
  "docker",
  "makefile",
  "make",
  "cmake",
  "nix",
  "hcl",
  "terraform",
  "tf",
  "protobuf",
  "proto",
  "thrift",
  "avro",
  "cuda",
  "cu",
  "wgsl",
  "glsl",
  "hlsl",
  "asm",
  "nasm",
  "llvm",
  "vim",
  "vimscript",
  "powershell",
  "ps1",
  "bat",
  "cmd",
  "http",
  "regex",
  "regexp",
  "csv",
  "tsv",
  "log",
  "console",
  "text",
  "txt",
  "plaintext",
  "plain",
  "sshconfig",
  "ssh_config",
  "nginx",
  "apache",
  "gitignore",
  "gitattributes",
  "gitconfig",
  "prisma",
  "svelte",
  "vue",
  "astro",
  "solidity",
  "sol",
]

const WRAPPER_TAG = Symbol.for("local.code-block-bg.wrapper")

const DEFAULT_CODE_BG = "#0E0F14"
const DEFAULT_BORDER_COLOR = "#008DA3"
const MAX_CODE_WIDTH = 80
const WIDTH_PADDING = 8

const computeWidth = (text: string, lang: string) => {
  const lines = text.replace(/\n$/, "").split("\n")
  let longest = 0
  for (const line of lines) {
    if (line.length > longest) longest = line.length
  }
  const minForTitle = lang ? lang.length + 6 : 0
  return Math.min(MAX_CODE_WIDTH, Math.max(1, longest + WIDTH_PADDING, minForTitle))
}

export default Plugin.define({
  id: "local.code-block-bg",
  setup(context) {
    const cleanups: Array<() => void> = []

    const getBg = () =>
      RGBA.fromHex(
        typeof context.options.background === "string"
          ? context.options.background
          : DEFAULT_CODE_BG,
      )

    const getBorderColor = () =>
      typeof context.options.borderColor === "string"
        ? context.options.borderColor
        : DEFAULT_BORDER_COLOR

    const applyChunkBg = (chunks: any[]) => {
      const bg = getBg()
      return chunks.map((chunk) => (chunk.bg ? chunk : { ...chunk, bg }))
    }

    const renderCodeBlock = (
      token: { text?: string; lang?: string },
      render: { defaultRender(): any },
    ) => {
      const code = render.defaultRender()
      if (!code) return null

      const bg = getBg()
      const borderColor = getBorderColor()
      const lang = token?.lang ?? ""
      const width = computeWidth(token?.text ?? code.content ?? "", lang)
      code.bg = bg
      code.onChunks = applyChunkBg

      const parent = code.parent as (BoxRenderable & { [WRAPPER_TAG]?: boolean }) | null
      if (parent && parent[WRAPPER_TAG]) {
        parent.backgroundColor = bg
        parent.borderColor = borderColor
        parent.width = width
        return parent
      }

      const box = new BoxRenderable(context.renderer, {
        id: `${code.id}-bg`,
        width,
        maxWidth: "100%",
        flexDirection: "column",
        flexShrink: 0,
        border: true,
        borderStyle: "single",
        borderColor,
        title: lang ? ` ${lang} ` : undefined,
        titleAlignment: "left",
        paddingTop: 1,
        paddingBottom: 1,
        paddingLeft: 2,
        paddingRight: 2,
        backgroundColor: bg,
      }) as BoxRenderable & { [WRAPPER_TAG]?: boolean }
      box[WRAPPER_TAG] = true

      let lastTop = 0
      let lastBottom = 0
      box.onLifecyclePass = () => {
        const container = box.parent as any
        if (!container || box.isDestroyed) return
        if (typeof container.id === "string" && container.id.endsWith("-content")) return
        const siblings = container.getChildren() as any[]
        const idx = siblings.indexOf(box)
        if (idx === -1) return
        const prev = idx > 0 ? siblings[idx - 1] : null
        const next = idx < siblings.length - 1 ? siblings[idx + 1] : null
        const wantTop = prev && !prev[WRAPPER_TAG] ? -1 : 0
        const wantBottom = next && !next[WRAPPER_TAG] ? -1 : 0
        if (wantTop !== lastTop) {
          lastTop = wantTop
          box.marginTop = wantTop
        }
        if (wantBottom !== lastBottom) {
          lastBottom = wantBottom
          box.marginBottom = wantBottom
        }
      }

      box.add(code)
      return box
    }

    for (const lang of LANGUAGES) {
      try {
        cleanups.push(context.markdown.registerCodeBlockRenderer(lang, renderCodeBlock))
      } catch {
        // Alias normalized to an already-registered language or a built-in renderer.
      }
    }

    return () => {
      for (const unregister of cleanups) {
        try {
          unregister()
        } catch {
          // Ignore cleanup errors during reload.
        }
      }
    }
  },
})
