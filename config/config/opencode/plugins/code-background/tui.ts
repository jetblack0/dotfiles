// Puts fenced code on the panel color. A theme can't: it has no such setting.
// opencode asks per language, so a block without one stays plain.
import { Plugin } from "@opencode/plugin/tui"
import { BoxRenderable, basenameToFiletype, extensionToFiletype, infoStringToFiletype } from "@opentui/core"

const names = [...extensionToFiletype.values(), ...basenameToFiletype.values(), "text", "console"]
const languages = new Set(names.map(infoStringToFiletype).filter((name) => name && name !== "mermaid"))

export default Plugin.define({
  id: "dotfiles.code-background",
  setup(context) {
    const boxes = new WeakSet()
    for (const language of languages)
      context.markdown.registerCodeBlockRenderer(language, (_block, render) => {
        const code = render.defaultRender()
        if (!code) return
        // the same box while the answer streams in, or it flickers
        if (code.parent && boxes.has(code.parent)) return code.parent
        const box = new BoxRenderable(context.renderer, {
          width: "100%",
          flexShrink: 0,
          paddingX: 2,
          paddingY: 1,
          backgroundColor: context.theme.background.raised.base,
        })
        box.add(code)
        boxes.add(box)
        return box
      })
  },
})
