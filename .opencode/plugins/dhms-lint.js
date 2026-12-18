// OpenCode project plugin: after an edit, write or patch, run bin/dhms-lint
// and append any failure to the tool output so the model sees and fixes it.
// Same check as the Claude Code hook in .claude/hooks/lint-edited.sh.

import { execFile } from "node:child_process";
import path from "node:path";

const FILE_TOOLS = new Set(["edit", "write"]);
const PATCH_TOOLS = new Set(["patch", "apply_patch", "multiedit"]);

function lint(lintBin, cwd, files) {
  return new Promise((resolve) => {
    execFile(lintBin, files, { cwd, timeout: 60_000 }, (error, stdout, stderr) => {
      resolve({ failed: Boolean(error), text: `${stdout}${stderr}`.trim() });
    });
  });
}

export const DhmsLint = async ({ worktree, directory }) => {
  const repo = worktree || directory;
  const lintBin = path.join(repo, "bin", "dhms-lint");

  return {
    "tool.execute.after": async (input, output) => {
      let files;
      if (FILE_TOOLS.has(input.tool)) {
        const file = input.args?.filePath;
        if (typeof file !== "string") return;
        const abs = path.resolve(repo, file);
        if (!abs.startsWith(repo + path.sep)) return;
        files = [abs];
      } else if (PATCH_TOOLS.has(input.tool)) {
        files = []; // dhms-lint falls back to every changed file
      } else {
        return;
      }

      const result = await lint(lintBin, repo, files);
      if (result.failed) {
        output.output = `${output.output ?? ""}\n\n[dhms-lint failed]\n${result.text}`;
      }
    },
  };
};

// OpenCode v2 loads only a default definition with an id and setup(); the v1
// tool hooks above run through its `server` compatibility key (same shape as
// the herdr integration plugin).
export default {
  id: "dhms.lint",
  server: DhmsLint,
  setup() {},
};
