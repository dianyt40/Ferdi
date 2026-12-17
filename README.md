# Ferdi

Kumpulan toolkit/skill pihak ketiga yang disimpan di folder `vendor/`:

| Folder | Isi |
|---|---|
| `vendor/graphify` | graphify |
| `vendor/ponytail` | ponytail |
| `vendor/ui-ux-pro-max-skill` | UI/UX Pro Max skill |
| `vendor/ECC` | ECC |
| `vendor/gstack` | gstack |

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

gstack belum diaktifkan: skill-nya butuh `./setup` (build dengan Bun) dan memanggil binary di
`~/.claude/skills/gstack/bin`, jadi tidak jalan kalau hanya disalin. Lihat `vendor/gstack/README.md`.

Untuk menambah skill lain: salin foldernya (yang berisi `SKILL.md`) ke `.claude/skills/`.
