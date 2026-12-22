# Changelog

All notable changes to TicTacToe are documented here. The app is a Forge thin
shell: this repository holds the crate, packaging and CI metadata, while the
application content lives in the Forge hub (`Schemas`, channel `release`).

## [Unreleased]

### Added
- Release workflow (`.github/workflows/release.yml`) calling the shared
  `TechCraft-Solutions/forge-ci` pipeline `app-release.yml@v1.16` for
  linux, windows, macos and android in hub content mode.
- `ci/pinned-refs.env` pinning the engine commits CI builds against.
- Packaging entry points for every platform: `packaging/launcher/tictactoe-launcher.sh`
  (Linux/macOS), `packaging/launcher/tictactoe.cmd` (Windows) and
  `packaging/tictactoe.desktop`.

### Changed
- Hub `release` content walked end to end through the GUI (every route, bot
  move, shop purchase, daily reward claim, admin catalogue write, maintenance
  toggle, chat send, table create/join): the shop purchase, daily reward
  wallet lookup and admin maintenance writes were fixed in the hub, and
  missing empty-state values were filled so no raw `{{...}}` template renders.
- Screens whose dev-channel revisions only refreshed icons and empty-state
  defaults were promoted from `dev` to `release` (closed, create, tasks,
  tournament, gamepass, admin-gamepass, open, rewards).

### Fixed
- `shop.purchase`: wallet/item lookups now run unscoped so a signed-in
  player's own wallet is found (the purchase used to answer "Not enough
  coins or gems" with a funded wallet).
- `reward.claim`: the same unscoped wallet lookup, so a claim adds to the
  existing wallet instead of creating a second one.
- `admin.maintenance.*`: enable/disable/set-message now upsert the `app`
  maintenance record instead of failing on a fresh install.
- Empty-state text on `/avatar`, `/rewards`, `/gamepass`, `/chat` and the
  `-0% off` discount label on `/shop`.

## Release checklist

First release: the crate is `0.1.0` and no tag exists yet, so the first tag
is `v0.1.0`. Bump `Cargo.toml` (and add a dated section here) before the next
release.

### 1. Verify the checkout

```bash
# The engine pins must be pushed commits, and the app clean on master.
git -C forge log origin/master..HEAD --oneline        # must be empty
git -C nosql_orm log origin/master..HEAD --oneline    # must be empty
git -C TicTacToe status --short                       # must be empty
git -C TicTacToe log origin/master..HEAD --oneline    # must be empty
cat TicTacToe/ci/pinned-refs.env                       # FORGE_REF / NOSQL_REF
```

### 2. Verify the hub `release` content

```bash
# The hub the deployment points at, channel release.
mongosh "$FORGE_HUB_URI/Schemas" --eval '
  for (const c of ["manifest","models","screens","workflows"])
    print(c, db.getCollection(c).countDocuments({app_id:"com.tcs.tictactoe", channel:"release"}))'
# Optional GUI walk against the same hub:
XDG_DATA_HOME=/tmp/opencode/rel-tictactoe \
FORGE_HUB_URI=mongodb://127.0.0.1:27018 FORGE_HUB_DATABASE=Schemas FORGE_CHANNEL=release \
./target/debug/forge-runner --view --view-size 1280x800 com.tcs.tictactoe
```

### 3. Tag and release

```bash
git -C TicTacToe tag v0.1.0
git -C TicTacToe push origin v0.1.0
```

The tag push runs `.github/workflows/release.yml`. To rebuild an existing tag
by hand:

```bash
gh workflow run release.yml -R rusnakdima/TicTacToe -f tag=v0.1.0
```

Workflow inputs: `tag` (only on `workflow_dispatch`). The workflow is
`TechCraft-Solutions/forge-ci/.github/workflows/app-release.yml@v1.16` with
`app_name: TicTacToe`, `app_slug: tictactoe`, `bundle_id: com.tcs.tictactoe`,
`content_mode: hub`, `platforms: linux,windows,macos,android`.

### 4. Secrets (GitHub repository settings)

| Secret | Needed for |
|---|---|
| `FORGE_CHECKOUT_TOKEN` | checking out the private `forge` / `nosql_orm` engine repositories |
| `FORGE_HUB_URI` | the hub address embedded as `hub.env` in every package (must be reachable from players' machines) |
| `FORGE_HUB_DATABASE` | the hub database name (`Schemas`) |
| `ANDROID_KEY_BASE64`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD` | signed Android APK |
| `DISCORD_BOT_TOKEN`, `DISCORD_WEBHOOK_URL` | optional release announcement |

### Missing preconditions

- No tag exists yet; `v0.1.0` is created by step 3.
- The secrets above cannot be verified from this checkout; they must be set
  in the repository before the first run.
- The hub used for the walk was the local authoring hub
  (`mongodb://127.0.0.1:27018`). `FORGE_HUB_URI` for the release must point at
  a hub players can reach; the local address is not a deployment hub.
- `TechCraft-Solutions/forge-ci` must have the `v1.16` tag (it does) and the
  `rusnakdima/TicTacToe` repository must allow Actions to call it.
