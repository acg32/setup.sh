import { Plugin } from "@opencode/plugin/tui"
import { BoxRenderable, RGBA } from "@opentui/core"

interface TabPalette {
  barBg: RGBA
  inactiveBg: RGBA
  inactiveFg: RGBA
  hoverBg: RGBA
  hoverFg: RGBA
  activeBg: RGBA
  activeFg: RGBA
  plusFg: RGBA
}

const makePalette = (spec: Record<keyof TabPalette, string>): TabPalette => ({
  barBg: RGBA.fromHex(spec.barBg),
  inactiveBg: RGBA.fromHex(spec.inactiveBg),
  inactiveFg: RGBA.fromHex(spec.inactiveFg),
  hoverBg: RGBA.fromHex(spec.hoverBg),
  hoverFg: RGBA.fromHex(spec.hoverFg),
  activeBg: RGBA.fromHex(spec.activeBg),
  activeFg: RGBA.fromHex(spec.activeFg),
  plusFg: RGBA.fromHex(spec.plusFg),
})

const PRESETS: Record<string, TabPalette> = {
  cyan: makePalette({
    barBg: "#0E0F14",
    inactiveBg: "#0E0F14",
    inactiveFg: "#8A94A8",
    hoverBg: "#1B3540",
    hoverFg: "#E6FAFF",
    activeBg: "#005F73",
    activeFg: "#FFFFFF",
    plusFg: "#00E5FF",
  }),
  magenta: makePalette({
    barBg: "#0E0F14",
    inactiveBg: "#0E0F14",
    inactiveFg: "#8A94A8",
    hoverBg: "#3D1420",
    hoverFg: "#FFE6EC",
    activeBg: "#991533",
    activeFg: "#FFFFFF",
    plusFg: "#FF2D55",
  }),
  purple: makePalette({
    barBg: "#0E0F14",
    inactiveBg: "#0E0F14",
    inactiveFg: "#8A94A8",
    hoverBg: "#331845",
    hoverFg: "#F8E6FF",
    activeBg: "#6E1A8A",
    activeFg: "#FFFFFF",
    plusFg: "#FF5CE1",
  }),
  lime: makePalette({
    barBg: "#0E0F14",
    inactiveBg: "#0E0F14",
    inactiveFg: "#8A94A8",
    hoverBg: "#1E3310",
    hoverFg: "#E8FFD6",
    activeBg: "#2E6600",
    activeFg: "#FFFFFF",
    plusFg: "#8CFF00",
  }),
  amber: makePalette({
    barBg: "#0E0F14",
    inactiveBg: "#0E0F14",
    inactiveFg: "#8A94A8",
    hoverBg: "#38250A",
    hoverFg: "#FFF0D6",
    activeBg: "#8F5300",
    activeFg: "#FFFFFF",
    plusFg: "#FFA31A",
  }),
}

const PRESET_NAMES = Object.keys(PRESETS)

const sameColor = (a: any, b: RGBA) =>
  a != null &&
  typeof a.r === "number" &&
  Math.abs(a.r - b.r) < 0.002 &&
  Math.abs(a.g - b.g) < 0.002 &&
  Math.abs(a.b - b.b) < 0.002 &&
  Math.abs(a.a - b.a) < 0.002

const isTitleShimmer = (node: any) =>
  node != null && typeof node === "object" && "backdrop" in node && "rename" in node

const findTabShimmer = (tabBox: any): { shimmer: any; closeBtn: any; pulse: any } | null => {
  const children = tabBox?.getChildren?.()
  if (!Array.isArray(children) || children.length === 0) return null
  let pulse: any = null
  for (const child of children) {
    if ("glowColor" in child || "completionColor" in child) {
      pulse = child
      continue
    }
    const grand = child?.getChildren?.()
    if (!Array.isArray(grand)) continue
    const shimmer = grand.find(isTitleShimmer)
    if (shimmer) {
      const closeBtn = grand[grand.length - 1] !== shimmer ? grand[grand.length - 1] : null
      return { shimmer, closeBtn, pulse }
    }
  }
  return null
}

const findTopTabBar = (root: any): any | null => {
  if (!root || root.isDestroyed) return null
  const stack: any[] = [root]
  while (stack.length > 0) {
    const node = stack.pop()
    if (!node || node.isDestroyed) continue
    const children = node.getChildren?.()
    if (!Array.isArray(children) || children.length === 0) continue

    if (node.height === 1 && node.screenY === 0) {
      for (const ch of children) {
        if (findTabShimmer(ch)) return node
      }
    }

    for (let i = children.length - 1; i >= 0; i--) {
      stack.push(children[i])
    }
  }
  return null
}

export default Plugin.define({
  id: "local.tab-bar-style",
  setup(context) {
    const [settings, updateSettings] = context.storage.store("tab-bar-style", {
      initial: { preset: "cyan" },
    })

    const getPresetName = () => {
      const name = settings.preset
      return typeof name === "string" && name in PRESETS ? name : "cyan"
    }

    let cachedBar: any = null

    const styleBar = () => {
      if (!cachedBar || cachedBar.isDestroyed || cachedBar.screenY !== 0) {
        cachedBar = findTopTabBar((context.renderer as any).root)
      }
      if (!cachedBar) return

      const palette = PRESETS[getPresetName()]
      if (!sameColor(cachedBar.backgroundColor, palette.barBg)) {
        cachedBar.backgroundColor = palette.barBg
      }

      const children = cachedBar.getChildren?.() ?? []
      for (const child of children) {
        if (!child || child.isDestroyed) continue
        const info = findTabShimmer(child)
        if (info) {
          const { shimmer, closeBtn, pulse } = info
          const isActive = typeof shimmer.attributes === "number" && (shimmer.attributes & 1) === 1
          const closeText = typeof closeBtn?.content === "string" ? closeBtn.content : ""
          const isHovered = !isActive && closeText.includes("\u2715")

          const targetBg = isActive
            ? palette.activeBg
            : isHovered
              ? palette.hoverBg
              : palette.inactiveBg
          const targetFg = isActive
            ? palette.activeFg
            : isHovered
              ? palette.hoverFg
              : palette.inactiveFg

          if (!sameColor(child.backgroundColor, targetBg)) {
            child.backgroundColor = targetBg
          }
          if (pulse && !sameColor(pulse.backgroundColor, targetBg)) {
            pulse.backgroundColor = targetBg
          }
          if (!sameColor(shimmer.backdrop, targetBg)) {
            shimmer.backdrop = targetBg
          }
          if (!sameColor(shimmer.fg, targetFg)) {
            shimmer.fg = targetFg
          }
          continue
        }

        // Style the "+" button and overflow markers on the bar
        if (child.width === 3 && "fg" in child) {
          if (!sameColor(child.fg, palette.plusFg)) {
            child.fg = palette.plusFg
          }
          if (!sameColor(child.bg, palette.barBg)) {
            child.bg = palette.barBg
          }
        }
      }
    }

    const watcher = new BoxRenderable(context.renderer, {
      id: "local-tab-bar-style-watcher",
      width: 0,
      height: 0,
      position: "absolute",
    })
    watcher.onLifecyclePass = styleBar
    ;(context.renderer as any).registerLifecyclePass(watcher)

    // Run once right away on next microtask so the bar updates immediately on hot-reload
    queueMicrotask(() => {
      styleBar()
      ;(context.renderer as any).requestRender?.()
    })

    context.keymap.layer(() => ({
      mode: "global",
      commands: [
        {
          id: "local.tab-bar-style.set",
          title: "Switch top tab bar color",
          group: "Appearance",
          palette: true,
          slash: { name: "tab-style", arguments: true },
          run: async (input?: string) => {
            const arg = input?.trim().toLowerCase()
            let next: string
            if (arg && arg in PRESETS) {
              next = arg
            } else {
              const cur = getPresetName()
              const idx = PRESET_NAMES.indexOf(cur)
              next = PRESET_NAMES[(idx + 1) % PRESET_NAMES.length]
            }
            await updateSettings((draft) => {
              draft.preset = next
            })
            styleBar()
            ;(context.renderer as any).requestRender?.()
            context.ui.toast.show({
              message: `Tab bar color: ${next} (${PRESET_NAMES.join(" / ")})`,
              variant: "info",
              duration: 2500,
            })
          },
        },
      ],
    }))

    return () => {
      try {
        ;(context.renderer as any).unregisterLifecyclePass(watcher)
      } catch {
        // Ignore cleanup errors during reload.
      }
      if (!watcher.isDestroyed) {
        watcher.destroyRecursively()
      }
    }
  },
})
