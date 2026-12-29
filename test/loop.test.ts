import { expect, test } from "bun:test";
import { readFileSync } from "node:fs";
import { join } from "node:path";

test("loop links to the named sections and steps in sibling skills", () => {
  const directory = join(import.meta.dir, "../skills/loop");
  const loop = readFileSync(join(directory, "SKILL.md"), "utf8");
  const links = [
    ...loop.matchAll(/\[([^\]]+)\]\((\.\.\/\w+\/SKILL\.md)(?:#([\w-]+))?\)/g),
  ];
  expect(links.length).toBeGreaterThan(0);

  for (const [, title = "", file = "", anchor] of links) {
    const skill = readFileSync(join(directory, file), "utf8");
    const number = anchor?.split("-")[0];
    const heading = number ? `## ${number}. ${title}` : `# ${title}`;
    expect(skill.split("\n")).toContain(heading);
    if (file === "../land/SKILL.md") {
      for (const [, step] of loop.matchAll(/\*\*(Branch|Close)\*\*/g)) {
        expect(skill).toContain(`**${step}**`);
      }
    }
    if (anchor) {
      expect(anchor).toBe(
        `${number}-${title.toLowerCase().replaceAll(" ", "-")}`,
      );
    }
  }
});
