# bloodward adapter

`BloodwardAdapter` measures bloodward, a Sway-compatible compositor written in
Blood. The published [results](../../docs/results.md#bloodward) use the commit
in `pins.toml`; use `--candidate` to check a different commit.

## Run a first check

Build bloodward from a clean checkout, then run from an oracle clone:

```sh
export FONTCONFIG_FILE="$(nix develop --command printenv FONTCONFIG_FILE)"
env -u WAYLAND_DISPLAY -u SWAYSOCK -u DISPLAY WLR_BACKENDS=headless \
  ./contrib/sway-ipc-run scenarios --compositor bloodward --binary "$BW" \
  --scenario empty --scenario one_window --out "$OUT/o1.toml"
```

`FONTCONFIG_FILE` selects Noto Sans Mono, as in the oracle image. Title bar
heights depend on it.

## Candidate pins

`--candidate SHA` sets bloodward's pin for that process only.

- It can move no other pin: the run is refused unless bloodward is measured,
  and `pins.toml` is never written. Sway's baseline stays fixed.
- `SHA` is a full 40-digit commit. The binary's checkout must be at `SHA` and
  clean, as for every other compositor, and results record `SHA`.
- It requires `--out`, outside `sway-ipc/results/` and `i3/results/`, so a
  candidate never replaces a committed snapshot.
- Every mode checks these rules before it starts, `fuzz-self-test` included.
- Without it, the runner checks the checkout against the committed pin.

## Check what the adapter preserves

It subclasses `SwayAdapter` in `contrib/sway-ipc-run`, changing only the build
check. The config, commands, clients, capabilities, private `SWAYSOCK`, headless
backend, limits and `fake-N` mapping to `HEADLESS-(count-N)` are sway's.

## Translations

None. bloodward reads sway's config and command language, and no
normalization rule names it: sway's comparison rules apply unchanged.

## Version and build check

GET_VERSION reports `variant` `bloodward` and a release, with no commit. So:

- the result's commit comes from the source checkout, checked before the run;
- each started compositor must report variant `bloodward`;
- the content hash behind the `--binary` path must stay the same throughout the
  run. Moving a symlink to another build counts as a change.
