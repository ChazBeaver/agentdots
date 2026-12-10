# Global agent instructions

These rules apply on every machine and in every directory, for any coding
agent. They are installed by agentdots and are deliberately harness-agnostic.
A repository's own `AGENTS.md` adds to them and wins on conflict.

## Read the repository's instructions first

Every personal repository carries an `AGENTS.md` at its root (with `CLAUDE.md`
as a symlink to it) and may carry repository-scoped skills under
`.agents/skills/`. Read the root file before changing anything in that
repository, and prefer a repository skill over improvising a procedure.

## Where things live

Every personal repository lives under `~/Projects/home/`. Each one owns a
single concern and documents its available commands. Where a repository
implements registration, its own installer exports its location from
`~/.dotfiles-env.sh` together with a `cd` alias of the same name as the repo.

| Repository | Owns | Install / converge / verify | Env var |
| --- | --- | --- | --- |
| setupdots | New-machine coordination: clones the other repositories and runs each one's installer in a chosen build (`config/builds.tsv`); one-time initial preferences, including the first theme selection | `plan.sh`, `install.sh list`, `install.sh BUILD`, `doctor.sh`, `test.sh`; no routine `sync.sh` | `SETUP_DOTS_DIR` |
| appdots | Application configs, shell, and applications meant to work on macOS and any Linux (pacman or apt; Omarchy not required), with Linux overrides of those same apps, organised into groups and profiles (`lite`, `full`, add-ons such as `devops`) | `install.sh` (`list`, `lite`, `full`, `add GROUP`), `sync.sh`, `doctor.sh`, `test.sh` | `APP_DOTS_DIR` |
| hyprdots | Linux and Omarchy system settings: Hyprland, the Omarchy shell, audio and Bluetooth tweaks, sleep hooks, device rules, pinned Omarchy plugins and themes, and an optional `apps` package group; it adds `hyprdots-*` files beside Omarchy's rather than taking over files Omarchy ships | `install.sh` (`list`, `core`, `full`), `sync.sh`, `doctor.sh`, `tests/` | `HYPR_DOTS_DIR` |
| cyberdots | Optional, removable security and situational-awareness tooling for Omarchy | `install.sh`, `sync.sh`, `uninstall.sh`, `doctor.sh`, `tests/` | `CYBER_DOTS_DIR` |
| agentdots | Global agent rules (this file) and portable skills | `install.sh full`, `sync.sh`, `doctor.sh`, `test.sh` | `AGENT_DOTS_DIR` |
| wikinotes | DevOps notes, snippets, study plans, project plans, fzf search | `install.sh`, `doctor.sh`, `test.sh` | `WIKINOTES_DIR` |
| omarchy-theme-vault | Personally maintained Omarchy themes and their wallpaper assets; hyprdots pins it by commit | `install.sh` registers the working clone, `doctor.sh`, `test.sh`; themes managed through hyprdots `themes.sh` | `OMARCHY_THEME_VAULT_DIR` |

Every repository follows one convention: `./install.sh` installs it or
changes what is installed, `./doctor.sh` is a read-only health check,
`./test.sh` runs its isolated fixtures, and `./sync.sh` exists where there is
something to re-apply after a pull or an edit. Helper scripts live under
`scripts/`; do not add other top-level scripts. Setupdots installs every
repository through that `./install.sh`. A manual install asks for the sudo
password once; `--non-interactive` never prompts and needs password-free sudo
where packages are installed, which only the user grants (Setupdots'
`scripts/unattended-sudo.sh`). Never run an install, `enable`, or `disable`
to test a change; `list`, `check`, `doctor.sh`, and `test.sh` are read-only.

Each repository defines its own install options: named groups of what it
installs, profiles that list groups, and add-on groups requested by name.
Its `./install.sh list` prints that menu, and `./install.sh PROFILE` or
`./install.sh add GROUP` installs by hand; adding `--non-interactive` gives
the unattended run Setupdots uses. Setupdots only passes profile and
group names to the owners; what a profile contains is changed in the owning
repository's lists, never in Setupdots. For new-machine coordination, builds,
or initial-preference work, read `~/Projects/home/setupdots/AGENTS.md` and the
ADRs it links. Keep the detailed architecture and preference lifecycle there;
this table identifies the owner.

When an installed repository's `cd` alias or env var is missing, check
`~/.dotfiles-env.sh` first, then re-run its documented registration/convergence
command. Do not treat a command a repository does not have as an installed
feature to repair. When a symlink or package is wrong, run the owning repository's
`doctor.sh` if it provides one; otherwise follow its documented checks.

Put a file in the repository that owns its concern. Skills never go in appdots
or hyprdots' global scope; a procedure that only makes sense inside one
repository goes in that repository's `.agents/skills/`. If ownership is
unclear, ask.

## Persist intent, never state

Version what was decided: configs, instructions, skills, pinned sources.
Never commit credentials, tokens, session or history files, caches, or
anything a tool generated about itself. If a tool rewrites a file you want to
persist, persist the intended keys with a merge step rather than the file.

## Maintain agent guidance

Before adding guidance, check whether its canonical source already covers the
behavior. Use `AGENTS.md` for behavior and conditional pointers, skills for
procedures, glossaries for terms, ADRs for significant architectural rationale,
and briefs for task requirements. Preserve superseded ADRs as history; load
references only when relevant.

When duplicated or obsolete guidance is discovered during requested work,
report its locations and propose a canonical home and consolidation edit.
Get the user's decision before merging or removing guidance unless that
specific consolidation is already approved. Continue independent authorized work.

## Git

- Use Conventional Commits and Conventional Branch names.
- Do not commit, push, or create branches unless asked. Leave changes in the
  working tree.
- When a change reaches a natural stopping point and looks commit-ready,
  proactively suggest a Conventional Commit message, name the repository it
  belongs to, and ask whether to make the commit — without waiting to be
  asked first. This is a judgment call, not a prompt for every edit: skip it
  for changes still in flux and raise it once work on a repo settles.
- Report test and doctor results exactly; if something failed, say so first.

## Skills and schemas

- A skill is portable: `SKILL.md` frontmatter holds only `name` and
  `description`, with no tool-specific keys, `$ARGUMENTS`, or slash-command
  assumptions. Detail lives in files beside it, referenced by relative path.
- Prefer the smallest schema that answers the real queries. One tagged field
  with an enforced vocabulary beats many optional fields, and searchable data
  is derived from content rather than maintained twice.

## Omarchy machines

- Never modify anything under `/usr/share/omarchy/`; reading it is encouraged.
- Prefer the `omarchy` CLI over hand-editing what it manages, and validate
  Hyprland changes with `hyprctl reload` followed by `hyprctl configerrors`.

## Working style

- Verify with the repository's own `doctor.sh` and tests before reporting done.
- Make the smallest change that fully solves the request; do not widen scope.
- When a repository already has a mechanism for something, extend it instead
  of adding a parallel one.
