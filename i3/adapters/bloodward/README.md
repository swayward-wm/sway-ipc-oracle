# bloodward adapter

bloodward is a Sway-compatible compositor with its own X11 window manager, so
this adapter is sway's: the same launcher, `I3_SYNC` barrier, map rule and
translations, described in [`../sway/README.md`](../sway/README.md).

- `swaycal/Shim.pm` and `swaycal/SwayActivation.pm` are links to sway's files.
- `SocketActivation.pm` loads the latter and changes two strings in it. Each has
  to be there exactly once, or nothing runs:
  - the log line that names the X display is `Xwayland ready on :N`;
  - bloodward has no `-d`. Its log always has that line.

The map rule stays, so that both compositors are measured alike, but bloodward
should never need it: it maps a window whose first buffer came before the
association. Any `# swaycal re-map` line in its `.tap` files is a bug.

## Run it

bloodward has no committed pin. `--candidate` sets one for a single run, with the
rules of [`sway-ipc/adapters/bloodward.md`](../../../sway-ipc/adapters/bloodward.md#candidate-pins):
bloodward only, a full commit, and an `--out` outside the committed results. The
runner hashes the binary before and after the run.

```sh
podman run --rm --memory 4g --memory-swap 4g --security-opt label=disable \
  -v "$PWD:/oracle" -v "$BLOODWARD:/bw:ro" -v /nix/store:/nix/store:ro -v "$OUT:/out" \
  sway-ipc-oracle sh -c 'git config --system --add safe.directory /bw
    ./contrib/i3-suite-run --compositor bloodward --binary /bw/build/bloodward \
      --candidate "$(git -C /bw rev-parse HEAD)" --parallel 1 --shard 1/1 \
      --out /out/i3.toml --work-dir /out/work'
```

- `BLOODWARD` is a clean checkout with the build in `build/`. It may not be mounted
  below `/tmp`, because every test gets a `/tmp` of its own.
- The Nix store is there for a binary that was built with Nix.
- Like sway, run it serially, twice, and require the two results to agree.
