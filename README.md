<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/soaig-org/.github/main/assets/soaig-logo-dark.svg">
    <img src="https://raw.githubusercontent.com/soaig-org/.github/main/assets/soaig-logo.svg" width="120" alt="Soaig">
  </picture>
</p>

# soaig-plugin-template

[![Product: Soaig](https://img.shields.io/badge/product-Soaig-1B1F3B)](https://soaig.org)
[![CI](https://github.com/soaig-org/soaig-plugin-template/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/soaig-org/soaig-plugin-template/actions/workflows/ci.yml?query=branch%3Amain)

Start here to write a plugin in Lua for [Soaig](https://github.com/soaig-org/soaig-core), the minimalist API Gateway + APP Gateway + AI Gateway + WAF. The example adds a greeting to every response.

## Try it

Docker is the only requirement.

```bash
./test.sh
```

## Make it yours

1. Click **Use this template** to create your repository. Keep it public if you want to share the plugin.
2. Choose a name, for example `geo-block`, and replace `hello` by it in `plugin/`, `compose.yaml` and `soaig.yaml`.
3. In `plugin/plugin.yaml`, put your own name in `author`, then write the `summary` and the `description`, and choose the `category`. Give in `issues` the address where people report a problem, if you want one.
4. Draw `plugin/logo.svg`. It holds everything that it draws, in 16 KiB at most, and reads well on a light and on a dark background.
5. Write the plugin, then a check in `test.sh` for each of its behaviors.
6. Rewrite this README for the people who will use the plugin: what it does, its options, and every server that it calls.
7. Push, and wait until the CI is green.

| File | Role |
| --- | --- |
| `plugin/handler.lua` | The code, one function per phase |
| `plugin/schema.json` | JSON Schema of the configuration. The Admin API checks it and fills in the defaults |
| `plugin/plugin.yaml` | Name, version, author, description, priority, phases and scopes |
| `plugin/logo.svg` | The logo, that the portal shows as an image from Soaig 0.12.0 |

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

### From the portal

Make the archive of the plugin. This needs no key, no account and no other tool:

```bash
tools/pack.sh    # writes hello-0.1.0.tar.gz
```

In the portal, an administrator opens the page **Marketplace**, clicks **Send a plugin** and chooses this file. If the button is not there, your version of Soaig is too old: put the plugin on the machines instead.

Nobody signs this archive, so the portal marks the plugin as not certified, and a gateway only runs it with `uploaded` in `SOAIG_PLUGINS`, for example `bundled,installed,uploaded`. After a change, make the archive again and click **Replace**, even with the same version.

### On the machines

Mount the folder in `/etc/soaig/plugins/<name>` of the gateway and add the name to `SOAIG_PLUGINS`, for example `bundled,installed,hello`: `installed` keeps the plugins of the marketplace. On the control plane, mount it the same way and set `SOAIG_PLUGINS_DIR=/etc/soaig/plugins`.

A plugin runs inside the gateway, with access to all the traffic. Only install code that you have read.

## Propose it to the marketplace

**Not open yet**: the [marketplace](https://github.com/soaig-org/soaig-marketplace) opens to the plugins of the community with Soaig 1.0. You can prepare yours today.

1. Commit and push, then run the check. It says what is missing, or prints the lines that describe your plugin:

   ```bash
   tools/propose.sh
   ```

2. Fork the marketplace, and add these lines at the end of its `plugins.yaml`.
3. Open a pull request, for example `feat: add geo-block 0.1.0`. A maintainer reads the code, then the marketplace builds and signs the package. You have no package to send.

For a new version, change it in `plugin/plugin.yaml` and in `plugin/handler.lua`, push, and run the check again. Then add the new `version` and its `commit` above the others.

[The guide of the marketplace](https://github.com/soaig-org/soaig-marketplace/blob/main/CONTRIBUTING.md) has the details, with what the review refuses.

## License

[Apache 2.0](LICENSE)
