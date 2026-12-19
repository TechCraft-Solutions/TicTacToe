# Tic Tac Toe

A playable Tic Tac Toe game with accounts, a shop and rewards.

Bundle id: `com.tcs.tictactoe` · Platforms: Linux, Windows, macOS

## Features

- 3x3 board with a bot opponent
- Accounts: registration, login, profile, password change and reset
- Per-account wallet, game stats and daily claims
- Shop, inventory and avatars
- Rewards, tasks and game pass screens
- Local chat
- Admin screens for categories, items, tasks, news and game pass

Online rooms and tournaments are not complete yet; the game is playable
locally against the bot.

## Install

- **KomiStore** - <https://komistore.app/>
- **GitHub Releases** - download the asset for your platform from this repository's Releases page.

## Build from source

Tic Tac Toe is a Forge thin shell: the crate holds no application logic, it
only calls `forge::start("com.tcs.tictactoe")`. Building it needs the `forge`
and `nosql_orm` checkouts beside it (private repositories; CI checks them out
with the organization's `FORGE_CHECKOUT_TOKEN`).

From the Forge workspace root:

```bash
cargo run -p tictactoe
cargo run -p forge-runner -- com.tcs.tictactoe
```

## License

MIT - see [LICENSE](LICENSE).
