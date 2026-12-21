# Development

- Runtime: Python 3 standard library only.
- Entry point: `mcapp.py`.
- Installed command: `~/Documents/bin/mc`.
- Keep all crash effects visual-only. Never implement real device/app crashes, resource exhaustion, or world-file corruption.
- Validate issue descriptions and fixed-version metadata against the Mojang issue tracker before publishing factual claims.

Test locally with:

```sh
python3 mcapp.py --help
python3 mcapp.py bugs
python3 mcapp.py crash 309686 --lang en
```
