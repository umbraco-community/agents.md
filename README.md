# Umbraco community agents

A catalogue of plugins that give AI coding agents (Claude Code, GitHub Copilot, Codex and others) guidance for Umbraco projects. Each plugin is a folder under [plugins/](plugins/). It can hold skills (guidance an agent loads when a task needs it), agents, and an optional always-on rules file.

## Plugins

| Plugin | What it does |
|---|---|
| [umbraco-sustainability](plugins/umbraco-sustainability/) | Sustainability rules and six skills: core rules, page weight, backend efficiency, hosting, editor content, and review. |

More plugins can be added. See [AGENTS.md](AGENTS.md) for how.

## Install

### Claude Code

Add this repo as a marketplace, then install a plugin:

```bash
claude plugin marketplace add umbraco-community/agents.md
claude plugin install umbraco-sustainability@umbraco-community
```

A Claude Code plugin cannot load an always-on rules file. The `umbraco-sustainability` plugin includes a `sustainability-core-rules` skill that carries the same rules and loads when the work matches. If you want the rules always loaded, also use the install script.

### Other tools, or always-on rules (install script)

Clone this repo and run the script. It copies the plugin's `AGENTS.md` and skills into your project, in the folders each tool reads. It never overwrites an existing `AGENTS.md` or `CLAUDE.md`.

```bash
./scripts/install.sh --list
./scripts/install.sh --plugin umbraco-sustainability --target /path/to/your-project --tools claude,codex
```

```powershell
.\scripts\install.ps1 -List
.\scripts\install.ps1 -Plugin umbraco-sustainability -Target C:\Projects\YourProject -Tools claude,codex
```

Each plugin's README has the folders and notes for every tool.

## Related repos

These repos use the same plugin layout and cover other parts of Umbraco work:

- [Umbraco-CMS-Backoffice-Skills](https://github.com/umbraco/Umbraco-CMS-Backoffice-Skills): skills for building backoffice extensions.
- [Umbraco-CMS-Implementation-Skills](https://github.com/umbraco/Umbraco-CMS-Implementation-Skills): skills for content modelling and site build-out. It is early: at the time of writing it has a few implementation skills and no content modelling skills yet.

The plugins here do not replace them. For example, the sustainability review skill can check work that those skills help you build.

## Contribute

Read [AGENTS.md](AGENTS.md). It explains the layout, the rule format, and how to add a skill or a plugin. Run `node scripts/validate.mjs` before you open a pull request.

## Licence

MIT. See [LICENSE](LICENSE).
