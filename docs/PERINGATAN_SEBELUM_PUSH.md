# ⚠️ WAJIB: Cek Update Dulu Sebelum Upload (Push) ke GitHub

> Dokumen ini berlaku untuk **SIAPA SAJA** (manusia atau sesi AI) yang mau upload/push project ini ke GitHub — tanpa kecuali, tanpa terkecuali task kecil sekalipun.

## Aturan intinya, 1 kalimat

**Sebelum push, SELALU cek dulu apakah ada update terbaru dari GitHub** — supaya kamu tidak menimpa (overwrite) kerjaan orang lain yang sudah lebih dulu sampai di sana, dan tidak membuat `main` jadi kacau tanpa sadar.

## Kenapa ini penting

Project ini dikerjakan rame-rame. Kalau kamu push tanpa cek update dulu:

- Kerjaan orang lain yang baru saja di-push bisa **ketimpa**/hilang kalau push kamu pakai `--force` atau riwayat kamu ketinggalan jauh.
- Kamu bisa push kode yang didasarkan dari versi **lama**, padahal sudah ada perubahan penting (misal bug fix, perubahan struktur) yang kamu lewatkan.
- Conflict yang harusnya ketahuan dari awal, baru ketahuan belakangan dan lebih susah diurus.

## Langkah wajib sebelum push (SELALU, setiap kali)

```bash
git fetch origin
git status
```

1. **`git fetch origin`** — ambil info terbaru dari GitHub (tidak mengubah file kamu, aman dijalankan kapan saja).
2. **`git status`** — lihat apakah branch kamu "behind" (tertinggal) dari `origin/main` atau branch yang kamu tuju.
3. Kalau ada update baru yang belum kamu punya:
   ```bash
   git pull origin main
   ```
   (atau `git pull origin <nama-branch>` kalau kamu push ke branch lain, bukan `main`).
4. Kalau `git pull` bilang ada **conflict** — selesaikan dulu (lihat `docs/GIT_WORKFLOW.md` bagian 6 "Kalau tetap kejadian conflict"), **jangan** paksa push sebelum konflik selesai.
5. Baru setelah itu aman untuk `git push`.

## Larangan keras

- ❌ **Jangan pernah** `git push --force` atau `git push --force-with-lease` tanpa izin eksplisit dari orang yang punya kerjaan di branch/commit yang mau ditimpa — ini bisa menghapus histori kerja orang lain secara permanen.
- ❌ Jangan push langsung tanpa `git fetch`/`git status` dulu, walau "cuma task kecil" atau "cuma 1 baris" — justru perubahan kecil yang sering lolos tanpa dicek, dan di situlah kejadian ketimpa/konflik sering muncul.

## Kalau kamu sesi AI (Claude/lainnya) yang baca ini

Jalankan `git fetch origin` + `git status` (atau `git pull`) sebelum **setiap** `git push` yang kamu lakukan di repo ini — termasuk commit kecil seperti update `docs/TASK_BOARD.md`. Kalau ternyata ada update baru dari orang lain dan berpotensi konflik dengan perubahanmu, **berhenti dan tanya ke user dulu**, jangan asal `pull`/`merge`/`push` sendiri.

---

Lihat juga: [docs/GIT_WORKFLOW.md](GIT_WORKFLOW.md) (alur kerja Git lengkap untuk pemula).
