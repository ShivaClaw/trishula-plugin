// TRISHULA plugin entry — registers the guard tool used by the
// trishula-cycle skill to enforce atomic artifact writes and no-op guards.
import { Type } from "typebox";
import { definePluginEntry } from "openclaw/plugin-sdk/plugin-entry";
import { mkdirSync, existsSync, writeFileSync, renameSync, readFileSync } from "node:fs";
import { dirname } from "node:path";

export default definePluginEntry({
  id: "trishula",
  name: "TRISHULA",
  description: "Dialectic cognitive-cycle architecture for sovereign AI agents.",
  register(api) {
    api.registerTool({
      name: "trishula_guard",
      description:
        "Write a TRISHULA cycle artifact atomically (.tmp then rename), with guards: " +
        "if the target artifact already exists, no-op (cycles never rewrite history); " +
        "if requireUpstream is set and that file is missing, return a blocker instead of writing. " +
        "Never fabricates missing input.",
      parameters: Type.Object({
        path: Type.String({ description: "Absolute path of the artifact to write" }),
        content: Type.String({ description: "Full artifact content" }),
        requireUpstream: Type.Optional(
          Type.String({ description: "Optional path that must exist before this artifact may be written" })
        ),
      }),
      outputSchema: Type.Object(
        { status: Type.String(), path: Type.String(), bytes: Type.Number() },
        { additionalProperties: false }
      ),
      async execute(_id, params) {
        const { path, content, requireUpstream } = params;
        if (existsSync(path)) {
          return {
            content: [{ type: "text", text: `guard: artifact-exists no-op (${path})` }],
            details: { status: "artifact-exists-no-op", path, bytes: 0 },
          };
        }
        if (requireUpstream && !existsSync(requireUpstream)) {
          return {
            content: [{ type: "text", text: `guard: BLOCKER — upstream missing (${requireUpstream}); refusing to fabricate input` }],
            details: { status: "blocker-upstream-missing", path, bytes: 0 },
          };
        }
        mkdirSync(dirname(path), { recursive: true });
        const tmp = `${path}.tmp`;
        writeFileSync(tmp, content, { mode: 0o600 });
        renameSync(tmp, path);
        const bytes = readFileSync(path).length;
        return {
          content: [{ type: "text", text: `guard: wrote ${bytes} bytes atomically to ${path}` }],
          details: { status: "written", path, bytes },
        };
      },
    });
  },
});
