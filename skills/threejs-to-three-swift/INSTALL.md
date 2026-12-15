# Install the threejs-to-three-swift skill

The skill lives in this repository at `skills/threejs-to-three-swift/`. Copy or symlink the whole folder into your agent's skills directory.

## Claude Code

```bash
mkdir -p ~/.claude/skills
cp -R skills/threejs-to-three-swift ~/.claude/skills/
```

## Codex

```bash
mkdir -p ~/.codex/skills
cp -R skills/threejs-to-three-swift ~/.codex/skills/
```

## Hermes

```bash
mkdir -p ~/.hermes/skills
cp -R skills/threejs-to-three-swift ~/.hermes/skills/
```

## Other Agent Skills-compatible agents

Copy the folder into your agent's skills directory so the path is `<agent-skills-directory>/threejs-to-three-swift/SKILL.md`:

```bash
cp -R skills/threejs-to-three-swift <agent-skills-directory>/
```

For project-local use, copy the folder into the repository you are translating (for example `.claude/skills/` or `.codex/skills/`) — those directories are gitignored in this repository.

## Verify

Start a new session in your agent and ask it to translate:

```js
const mesh = new THREE.Mesh(
  new THREE.BoxGeometry(),
  new THREE.MeshNormalMaterial()
);
```

The agent should load this skill and produce `ThreeSwift` code using `Mesh(geometry: BoxGeometry(), material: MeshNormalMaterial())` inside `@MainActor` code.
