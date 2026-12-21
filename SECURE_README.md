# Secure build files

## build.sh — required environment
- KEYSTORE_PASSWORD
- GITHUB_TOKEN
- AZURE_TTS_KEY
- ASSET_XOR_KEY
- optional: KEY_ALIAS, GH_OWNER, GH_REPO

All secrets are read from env at build time and injected into a generated `Secrets.kt`.
No hardcoded PAT / Azure key / XOR key / keystore password remains in the script.

## admin.html
- CSP + no-referrer
- token cleared from input after login and from memory on unload
- token field autocomplete off
- dynamic values HTML-escaped

## Note
Any secret that ships inside an APK can be extracted in principle. For real secrecy, put GitHub/TTS calls behind a server proxy. No integrity checks were added, as requested.

## GUCCI Voice — how it works / fix
Flow: text-to-speech (Azure, key from env) or recorded voice -> decode to PCM -> `AudioRouter.injectAudio()` -> `ShellInjector` -> AudioTrack:
- **Root**: injector runs via `su`, uses `AudioPolicy` loopback (RULE_MATCH_ATTRIBUTE_CAPTURE_PRESET) so voice is captured into the voice path; fallback is a direct `USAGE_VOICE_COMMUNICATION` AudioTrack.
- **Shizuku (non-root)**: injector runs as shell via `Shizuku.newProcess` (direct API call + reflection fallback), same AudioPolicy/fallback path; PCM temp files are written under `/data/local/tmp` and deleted after play.
- **No root + no Shizuku**: new local mode — a normal in-process `DualAudioOutput` AudioTrack plays the voice directly, so the feature still works (speaker output) instead of failing.

Security: all keys still from env (`AZURE_TTS_KEY`, `ASSET_XOR_KEY`, etc.), random temp filenames, temp files deleted, no hardcoded secrets, no integrity checks added.
