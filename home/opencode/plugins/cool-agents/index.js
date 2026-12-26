import { readFileSync } from "node:fs"

const agentIDs = ["cool-design", "cool-dev"]

export default {
  id: "cool-agents",
  async setup(ctx) {
    const instructions = agentIDs.map((id) => [
      id,
      readFileSync(new URL(`./${id}.md`, import.meta.url), "utf8").trim(),
    ])

    await ctx.agent.transform((editor) => {
      // A Markdown agent body sets system and bypasses OpenCode's model prompt.
      // OpenCode loads agent frontmatter after this transform, merging it into these entries.
      for (const [id, text] of instructions) {
        editor.update(id, (agent) => {
          agent.instructions = text
        })
      }
    })
  },
}
