// OpenCode v2 project plugin: after an edit, write or patch, run bin/dhms-test
// (lint plus the matching tests) and append the result to the tool output, so
// the model sees it. Documentation and comments are skipped. Same check as .claude/hooks/test-edited.sh.

import { execFile } from "node:child_process";
import { existsSync, realpathSync } from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const repo = realpathSync(fileURLToPath(new URL("../..", import.meta.url)));
const FILE_TOOLS = new Set(["edit", "write"]);
const PATCH_TOOLS = new Set(["patch", "apply_patch", "multiedit"]);

function test(files) {
  return new Promise((resolve) => {
    execFile(path.join(repo, "bin", "dhms-test"), ["--code-only", ...files], { cwd: repo, timeout: 300_000 }, (error, stdout, stderr) => {
      resolve({ failed: Boolean(error), text: `${stdout}${stderr}`.trim() });
    });
  });
}

// The files to test, [] for every changed file, or null when there is nothing to do.
function filesOf(event) {
  if (PATCH_TOOLS.has(event.tool)) return [];
  if (!FILE_TOOLS.has(event.tool)) return null;
  const file = event.input?.path ?? event.input?.filePath;
  if (typeof file !== "string") return [];
  const target = path.resolve(repo, file);
  // Relative to a subdirectory the session was started in.
  if (!existsSync(target)) return [];
  // Resolved, so an edit through a stowed link in ~/.config counts too.
  const real = realpathSync(target);
  return real.startsWith(repo + path.sep) ? [real] : null;
}

export default {
  id: "dhms.test",
  async setup(ctx) {
    await ctx.tool.hook("execute.after", async (event) => {
      if (event.status !== "completed") return;
      const files = filesOf(event);
      if (!files) return;

      const { failed, text } = await test(files);
      if (text.startsWith("Only documentation")) return;
      const note = `[dhms-test ${failed ? "failed" : "passed"}]\n${text}`;
      event.result = {
        ...event.result,
        content: [...(event.result.content ?? []), { type: "text", text: note }],
      };
    });
  },
};
