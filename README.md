# Music Assistant — iTunes-parity custom build (Home Assistant add-on)

An experimental, community-maintained build of [Music Assistant](https://music-assistant.io)
that adds the library-management features long-time iTunes users expect, on top of a
current upstream sync. It runs as a Home Assistant add-on side-by-side with the stable
add-on: **installing it does not touch your stable Music Assistant data until you copy it
yourself** (see *Data and rollback* below).

> Status: experimental test build. It tracks upstream `dev`/`main` closely and is synced
> regularly. Features land upstream one at a time via ordinary pull requests; this add-on
> lets you try the complete set today.

## What is added

All of these work in the web UI unless marked API-only:

| Feature | Where |
|---|---|
| **Star ratings** — display the rating your files/sources carry, and set your own per-user stars (half-star steps; clicking again or ✕ clears back to the source rating) | ★★★★☆ widget beside the heart on track/album/artist pages; optional **Rating** column in track listings |
| **Play counts** — the counter the library already maintains is now visible, including on provider copies that have a library twin; album/artist/playlist pages show theirs too | “N plays” in hero facts; optional **Plays** column; sortable via *Play count* |
| **Favourite date** — when you liked an item | hero facts line; optional **Favorited** column; sortable via *Date favorited* |
| **“In your playlists”** — open any playlist containing the track you are viewing | track page detail rows (enable via the edit-rows pencil if hidden) |
| **Playlist folders** — file Music Assistant's own playlists under folder names | playlist page folder button + “Filed in …” line; **Folder** filter (incl. *Unfiled*) in Library → Playlists |
| **File-tag extras** — work title (→ grouping), composer (→ performers), tempo tag parsing | track metadata via API (not yet stored for BPM) |
| **Smart-playlist metadata rules** — rating ≥, play-count bounds, BPM range, Camelot musical key, energy ≥, favourited-within period | smart-playlist builder form |

Source ratings are imported from local-file tags and from Plex/OpenSubsonic (upstream
#6805 / #9463); your own stars are stored per user beside your like/dislike and always win
over the source value until cleared. Provider playlists follow their source's filing —
folders only organize Music Assistant's own playlists.

## Installation (Home Assistant)

1. Add this repository in **Settings → Add-ons → Add-on store → ⋮ → Repositories**:
   `https://github.com/kiwipaulrob/ha-music-assistant-custom`
2. Install **Music Assistant Custom (iTunes-parity test build)**. This builds the server
   and frontend from the branches below; first start takes several minutes.
3. The add-on starts empty. To bring your existing library across, stop the stable add-on
   and copy its data directory into this add-on's data directory (or use a backup/restore),
   then start this add-on. See *Data and rollback* — read it before copying anything.
4. Configuration options are the same as the upstream dev add-on (`server_repo`,
   `frontend_repo`, `log_level`, `safe_mode`, Spotify client id, …). Defaults already point
   at this build's branches:
   - Server: `kiwipaulrob/server@feat/all-local`
   - Frontend: `kiwipaulrob/frontend@feat/all-local-frontend`
   - Models (server dependency): `kiwipaulrob/models@feat/all-models`

Running both add-ons at once is fine (disjoint ports/data), but only one can *serve* your
library at a time — whichever you copy data into and start is the live one.

## Installation (from source, non-Home-Assistant)

Clone the three repositories and check out the `feat/all-*` branches; the server's
`pyproject.toml` already points its `music-assistant-models` dependency at the models fork
branch by git URL. Run the server and frontend exactly as upstream documents for `dev`
(server: `uv run mass`; frontend: `pnpm dev` / build as upstream). The frontend wheel pin in
the server's `pyproject.toml`/`requirements_all.txt` is the upstream release wheel — for a
combined install, build and install the frontend from the fork branch instead, or run it
separately during development.

## Data and rollback (important)

This build adds two library schema migrations on top of upstream (folders, then per-user
ratings). **Schema migrations are one-way**: a database migrated by this custom build cannot
be opened by the stable add-on. The safe pattern:

- Keep the stable add-on and its data untouched while testing (this add-on starts with its
  own empty data directory).
- When you are ready, stop stable, copy its data over, start custom. Stable's copy stays
  pristine at its schema version.
- To roll back: stop custom, start stable (its untouched database still opens). Your custom
  copy — including any stars/folders set while testing — is simply left behind.
- Always keep a Home Assistant/backup snapshot before copying data between add-ons.

## Known limitations

- **Deezer-only tracks do not play** in this source build (“media not available”): the
  upstream DeezKeeper decryption key is not present in a from-source install. Mixed-source
  tracks fall back to another mapping and play normally; Spotify/local playback is unaffected.
- **BPM/key/energy** only exist where audio analysis has run on the track (same as upstream);
  file-tag tempo is parsed but not persisted (analysis owns those fields upstream).
- **Work/composer tags** appear after the files source next re-reads a file (unchanged files
  are not re-parsed automatically).
- **“In your playlists”** takes a few seconds on large libraries (it scans library playlist
  membership), and only covers Music Assistant's own playlists.
- Energy level is the analyser's perceived-energy score (1–10, from brightness + arousal +
  integrated loudness); tracks without analysis have none.

## Syncing to newer upstream

The combined branches are rebased onto upstream (`server:dev`, `frontend:main`,
`models:main`) rather than merged, keeping the feature commits on top in order. To refresh:
fetch upstream, rebase `feat/all-*`, resolve the usual pin conflicts (models dependency and
frontend wheel move together), run the test suites, then push with `--force-with-lease`.
Pin-holder commits in the server branch exist solely so the entrypoint installs the fork
models build instead of the published PyPI wheel overwriting it.

## Development / contributing

Each feature also exists as a single-purpose branch off upstream, intended to land upstream
one at a time (models first, then server, then frontend where applicable):

- Models: `feat/playlist-folder`, `feat/favorite-date`, `feat/track-play-count`,
  `feat/user-rating`
- Server: `feat/playlist-folders-server`, `feat/favorite-date-server`,
  `feat/track-play-count-server`, `feat/user-rating-server`, `feat/pr2-playlists-upstream`
  (track_playlists), `feat/pr4-tags-upstream` (work/composer/tempo tags),
  `feat/smart-metadata-server`
- Frontend: `feat/playlist-folders`, `feat/favorite-date-display`,
  `feat/track-play-count-row`, `feat/star-rating`, `feat/track-playlists-row`,
  `feat/smart-metadata-rules`

Bug reports about *these features* belong on this fork; upstream Music Assistant bugs belong
upstream as usual. Code here is a fork of Music Assistant (Apache-2.0) — see the upstream
repositories for licensing and contribution guidelines. Not affiliated with the Music
Assistant project; “iTunes” is used descriptively for feature parity.
