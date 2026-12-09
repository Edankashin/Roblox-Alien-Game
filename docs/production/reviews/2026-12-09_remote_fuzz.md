# Malformed-call run against every remote (2026-12-09)

Method: in Studio Play on the branch head (`build/world1_1209.rbxl`, fresh memory-only profile), a script in the Client datamodel
called every remote under `ReplicatedStorage.Shared.Remotes` with 12 malformed argument sets: nothing, NaN, plus and minus
infinity, negatives, 1e308 and 2^53, a 20,000 character string, empty tables, nested tables, booleans, Instances (Workspace, the
player), a mixed set, and fractional and empty-string values.

- 68 RemoteFunctions and 64 RemoteEvents, 1,584 calls.
- Every RemoteFunction answered within 3 s (no handler hung).
- Server Output: no script error, no stack trace, no warning from the game.
- Profile afterwards: Scrap 0, 0 aliens, storage 0 / 160; the player was not kicked and dev commands still answered.

Limits: one client, one fresh profile, so handlers that return early on "nothing to act on" were not driven past that point with
bad values in later arguments; no valid-then-tampered sequences (a real catch with a forged timing, see AQ-14); no flood test of
the rate limits beyond 12 quick calls per remote. The reading audit is `2026-12-09_remote_security_audit.md`.
