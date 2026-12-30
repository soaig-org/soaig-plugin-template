# Soaig plugin template, instructions for coding agents

A template repository: people copy it to write a plugin for the [Soaig](https://github.com/soaig-org/soaig-core) gateway, in Lua. The example, `hello`, must stay short enough to read in a minute.

## Structure

| File | Role |
| --- | --- |
| `plugin/handler.lua` | The code, one function per phase |
| `plugin/schema.json` | JSON Schema of the configuration, with its defaults |
| `plugin/plugin.yaml` | Name, version, description, priority, phases and scopes |
| `plugin/logo.svg` | The logo, that the portal shows |
| `soaig.yaml`, `compose.yaml` | A gateway that runs the plugin |
| `test.sh` | Starts it and checks its answers |
| `tools/propose.sh` | Checks that a commit can go to the marketplace, and prints its entry. `propose_test.sh` tests it |
| `tools/pack.sh` | Makes the archive to send from the portal, without a key. `pack_test.sh` tests it |
| `tools/plugin-fields.sh` | What these two read in the plugin |

## Commands

```bash
./test.sh                 # needs Docker only
luacheck plugin
tools/propose_test.sh     # needs git only
tools/pack_test.sh
```

## Rules of this repository

- A plugin only uses the SDK, `require "soaig"`, documented in [its source](https://github.com/soaig-org/soaig-core/blob/main/dataplane/soaig/init.lua). It never calls the internal modules of the gateway.
- Name, version, priority and phases are the same in `handler.lua` and `plugin.yaml`.
- `prepare` does the costly work once. The other phases run for every request: they never block, and `header_filter`, `body_filter` and `log` cannot call the network.
- Every option has a description in the schema, and a default whenever one makes sense.
- Each behavior of the plugin has a check in `test.sh`.

## Rules of every Soaig repository

- **Commits** follow [Conventional Commits](https://www.conventionalcommits.org/): `type: subject` or `type(scope): subject`, 72 characters at most. Types: feat, fix, docs, test, refactor, perf, build, ci, chore. One subject for each commit.
- **Branches**: `main` only changes through a pull request whose checks pass. Never force push to it.
- **One issue for each branch**: open an issue in the repository first, or take an open one, then name the branch `type/issue-description`, with the types of the commits, in lowercase: `feat/123-short-description`. A name given by a tool, such as `claude/…`, is not one: create the right branch before the first push. The pull request says `Closes #123`. A change in several repositories has an issue and a branch in each.
- **Hooks**: run `lefthook install` once. Do not bypass them with `--no-verify`.
- **Clean code**: small functions with one purpose, names that explain, no dead code. A comment says why, not what.
- **Tests** come with the code, and a bug fix comes with a test that fails without it.
- **Original work**: never start from the code, the schemas or the documentation of a competing product. Start from the need, from a standard or from the documentation of the tools that we use. A table or an algorithm that comes from a standard names it in a comment.
- **Minimalism**: prefer less code, and add a dependency only when there is no reasonable way without it.
- **Security**: never commit a secret, not even for tests. Certificates and development tokens are generated on the machine, and [gitleaks](https://github.com/gitleaks/gitleaks) checks every commit. GitHub Actions are pinned by commit SHA, with the smallest permissions.
- **Documentation** is in simple English, changes with the code, and never announces what does not exist or a number that was not measured.
- **License**: Apache 2.0. Do not add code under an incompatible one.
