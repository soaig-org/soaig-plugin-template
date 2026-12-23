<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/soaig-org/.github/main/assets/soaig-logo-dark.svg">
    <img src="https://raw.githubusercontent.com/soaig-org/.github/main/assets/soaig-logo.svg" width="120" alt="Soaig">
  </picture>
</p>

# soaig-plugin-template

[![Product: Soaig](https://img.shields.io/badge/product-Soaig-1B1F3B)](https://soaig.org)
[![CI](https://github.com/soaig-org/soaig-plugin-template/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/soaig-org/soaig-plugin-template/actions/workflows/ci.yml?query=branch%3Amain)

Start here to write a [Soaig](https://github.com/soaig-org/soaig-core) plugin in Lua. The example adds a greeting to every response.

## Try it

Docker is the only requirement.

```bash
./test.sh
```

## Make it yours

1. Click **Use this template** to create your repository.
2. Choose a name, for example `geo-block`, and replace `hello` by it in `plugin/`, `compose.yaml` and `soaig.yaml`.
   Put your own name in `author`, in `plugin/plugin.yaml`.
3. Write the plugin, then the checks of `test.sh`.

| File | Role |
| --- | --- |
| `plugin/handler.lua` | The code, one function per phase |
| `plugin/schema.json` | JSON Schema of the configuration. The Admin API checks it and fills in the defaults |
| `plugin/plugin.yaml` | Name, version, author, priority, phases and scopes |

The checks run in CI. To run them before each commit and push too, install [lefthook](https://github.com/evilmartians/lefthook), then `lefthook install`. It uses `gitleaks`, `luacheck` and `shellcheck` when they are on your machine.

## Phases

| Function | When | It can |
| --- | --- | --- |
| `prepare(config)` | The configuration is loaded | Compute things once, refuse the configuration |
| `rewrite(conf)` | Before routing, for plugins without scope | Answer, read the request |
| `access(conf)` | Before the request goes upstream | Answer, change the request, call the network |
| `header_filter(conf)` | The response headers are known | Change them |
| `body_filter(conf)` | For each part of the body | Read or change `ngx.arg[1]` |
| `log(conf)` | After the response | Count, log |

An error in `rewrite` or `access` blocks the request with a 500: a broken plugin never opens the door.

The functions of `require "soaig"` are documented in [its source](https://github.com/soaig-org/soaig-core/blob/main/dataplane/soaig/init.lua). The [official plugins](https://github.com/soaig-org/soaig-core/tree/main/plugins) are good examples. If you are stuck, ask on [Discord](https://discord.gg/WNWESv4jex).

## Install it

Mount the folder in `/etc/soaig/plugins/<name>` of the gateway and add the name to `SOAIG_PLUGINS`, for example `bundled,hello`. On the control plane, mount it the same way and set `SOAIG_PLUGINS_DIR=/etc/soaig/plugins`.

A plugin runs inside the gateway, with access to all the traffic. Only install code that you have read.

## Share it

The [marketplace](https://github.com/soaig-org/soaig-marketplace) opens to the plugins of the community with Soaig 1.0. [Its guide](https://github.com/soaig-org/soaig-marketplace/blob/main/CONTRIBUTING.md) describes the steps and what the review refuses, so that you can prepare yours.

## License

[Apache 2.0](LICENSE)
