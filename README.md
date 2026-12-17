# Ferdi

Kumpulan toolkit/skill pihak ketiga yang disimpan di folder `vendor/`:

| Folder | Isi |
|---|---|
| `vendor/graphify` | graphify |
| `vendor/ponytail` | ponytail |
| `vendor/ui-ux-pro-max-skill` | UI/UX Pro Max skill |
| `vendor/ECC` | ECC |
| `vendor/gstack` | gstack |
| `vendor/andrej-karpathy-skills` | Andrej Karpathy skills |
| `vendor/caveman` | caveman |
| `vendor/claude-mem` | claude-mem |
| `vendor/claude-plugins-official` | 5 plugin resmi Anthropic pilihan (security-guidance, feature-dev, plugin-dev, hookify, ralph-loop) |
| `vendor/claude-code` | Repo publik Claude Code (referensi saja; mod-nya sudah bawaan Claude Code, plugin-nya ada di repo lain) |

Setiap folder adalah salinan utuh dari arsip ZIP aslinya. Lihat `README.md` /
`INSTALL.md` di masing-masing folder untuk cara instalasinya.

## Skill yang aktif di Claude Code (`.claude/skills/`)

Salinan dari `vendor/`, otomatis dimuat oleh Claude Code saat bekerja di repo ini:

- **graphify**: `graphify` (otomatis memasang paket Python `graphifyy` saat pertama dipakai)
- **ponytail**: `ponytail`, `ponytail-review`, `ponytail-audit`, `ponytail-task-to-pr`, `ponytail-help`, `ponytail-debt`, `ponytail-gain`
- **ui-ux-pro-max**: `ui-ux-pro-max`, `design`, `design-system`, `brand`, `banner-design`, `slides`, `ui-styling`
- **ECC (pilihan)**: `coding-standards`, `tdd-workflow`, `api-design`, `git-workflow`, `e2e-testing`,
  `frontend-patterns`, `backend-patterns`, `verification-loop`, `search-first`, `codebase-onboarding`,
  `python-patterns`, `typescript-patterns`, `react-patterns`, `database-migrations`, `docker-patterns`, `error-handling`
- **karpathy**: `karpathy-guidelines`
- **caveman** (hanya aktif kalau dipanggil): `caveman`, `caveman-commit`, `caveman-review`, `caveman-compress`,
  `caveman-help`, `cavecrew` (dengan 3 agent di `.claude/agents/`), `investigate-first`, `surgical-patch`,
  `safe-refactor`, `lean-build`, `verify-and-stop`, `migration`.
  Hook bawaan caveman yang membuat setiap balasan selalu bergaya caveman **tidak** dipasang,
  begitu juga `caveman-stats` yang membutuhkan hook itu. `caveman-compress` mengirim isi file ke penyedia model.

## gstack (otomatis terpasang)

`.claude/settings.json` punya hook `SessionStart` yang menjalankan `scripts/install-gstack.sh`.
Script ini menyalin `vendor/gstack` ke `~/.claude/skills/gstack` lalu menjalankan `./setup`
(paket Core-10: `/office-hours`, `/autoplan`, `/plan-ceo-review`, `/plan-eng-review`, `/review`,
`/qa`, `/gstack-ship`, `/careful`, `/freeze`, `/unfreeze`, plus `/gstack-upgrade`).
Kalau versi yang sama sudah terpasang, langkah ini dilewati.

- Butuh [Bun](https://bun.sh/) 1.4.2+. Tanpa Bun, pemasangan dilewati.
- Chromium milik gstack (sekitar 126 MiB) dipasang sesudahnya untuk skill yang memakai browser
  (`/qa`, `/browse`, `/design-review`, ...). Kalau unduhannya gagal, skill lain tetap terpasang,
  sesi menampilkan peringatan, dan pemasangan dicoba lagi di sesi berikutnya.
  Sesi cloud baru butuh sekitar 16 detik untuk semuanya. Log: `~/.claude/gstack-install.log`.
- `setup` gstack menambahkan hook global di `~/.claude/settings.json` (penjaga perintah berbahaya
  seperti `rm -rf`/force-push, dan pembersih timeline). Matikan dengan `./setup --no-destructive-guard`
  atau lihat `vendor/gstack/docs/uninstall.md`.
- Paket tambahan: `~/.claude/skills/gstack/setup --pack design` (atau `--pack full`).

## Plugin resmi Anthropic (aktif)

Diambil dari `anthropics/claude-plugins-official` (lihat `vendor/claude-plugins-official/SOURCE.md`).
Dipasang langsung ke `.claude/` (bukan lewat sistem plugin, yang tidak berjalan otomatis di sesi cloud):

- **feature-dev**: `/feature-dev`, agent `code-explorer`, `code-architect`, `code-reviewer`.
- **plugin-dev**: `/create-plugin`, agent `plugin-validator`, `agent-creator`, `skill-reviewer`, dan 7 skill
  (`plugin-structure`, `hook-development`, `skill-development`, `command-development`, `agent-development`,
  `mcp-integration`, `plugin-settings`).
- **hookify**: `/hookify`, `/hookify-list`, `/hookify-configure`, `/hookify-help`, skill `writing-hookify-rules`,
  agent `conversation-analyzer`. Aturan disimpan di `.claude/hookify.*.local.md`. Hook-nya selalu aktif
  tapi tidak melakukan apa-apa sebelum ada aturan.
- **ralph-loop**: `/ralph-loop`, `/cancel-ralph`, `/ralph-loop-help`. Stop hook-nya hanya bekerja saat loop aktif.
- **security-guidance** (hook, selalu aktif): peringatan pola berbahaya setiap kali file diedit, dan review
  keamanan dengan LLM di latar belakang saat Claude berhenti, commit, atau push. Review ini memakai kuota Claude.

Nama perintah hookify dan ralph-loop diberi awalan (`/hookify-list`, bukan `/hookify:list`) supaya
`help`, `list`, dan `configure` tidak bentrok dengan perintah lain.

## claude-mem (aktif)

Memori lintas sesi: aktivitas di sesi direkam, diringkas oleh Claude (model haiku, memakai
kuota paket Claude Anda), lalu disuntikkan sebagai konteks saat sesi berikutnya dibuka.

- `scripts/install-claude-mem.sh` (hook `SessionStart`) menyalin `vendor/claude-mem/plugin` ke
  `~/.claude/plugins/marketplaces/thedotmack/plugin`, memasang launcher `~/.local/bin/claude-mem`,
  menjalankan worker (port 37700), lalu menyuntikkan memori. Log: `~/.claude/claude-mem-install.log`.
- Hook lain (prompt, pemakaian tool, stop, akhir sesi) terdaftar di `.claude/settings.json`.
- Tool pencarian memori lewat MCP server `claude-mem` di `.mcp.json`, plus skill `mem-search`.
- Telemetri dimatikan (`CLAUDE_MEM_TELEMETRY=0`), tanpa akun cmem.ai (`CLAUDE_MEM_ONLINE_OPTIN=false`).
- Data memori disimpan di `~/.claude-mem`. **Di sesi cloud, data ini hilang saat sesi berakhir**,
  jadi memori hanya bertahan di dalam satu sesi. Di komputer sendiri, memori tetap tersimpan.
- Dipasang langsung, bukan lewat sistem plugin Claude Code, karena sesi cloud tidak memasang
  plugin dari project settings secara otomatis.

Untuk menambah skill lain: salin foldernya (yang berisi `SKILL.md`) ke `.claude/skills/`.
