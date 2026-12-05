# CLAUDE.md — Situs perusahaan ladangpangan.id (PT Ladang Pangan Indonesia)

> **BACA DULU: sesi jenis apa Anda?**
> - **Sesi cloud** (Claude Code di web / claude.ai, repo di-clone ke sandbox, tanpa SSH): baca bagian 4. Anda bisa mengubah `site/` dan membuka PR; merge ke `main` = pasang otomatis (butuh "ya" pemilik).
> - **Sesi lokal** (PC pemilik, bisa `ssh` ke VPS): baca bagian 3 sebelum memasang atau menyentuh VPS.
> - Ragu? Coba `ssh -4 -o BatchMode=yes -o ConnectTimeout=5 root@<vps> true`; kalau gagal, Anda di sesi cloud.
>
> **MENJAGA BERKAS INI TETAP BENAR ADALAH BAGIAN DARI SETIAP TUGAS.** Sebelum selesai, bila sesi ini menemukan hal yang wajib diketahui sesi berikutnya (aturan baru, jebakan, cara pasang yang berubah, pernyataan di sini yang salah), perbarui berkas ini: singkat, tanpa duplikat, hapus yang sudah tidak benar. Lakukan TANPA bertanya ke pemilik dan tanpa mengumumkannya di obrolan; cukup sebut di pesan commit. Jangan pernah menulis rahasia di sini. Satu baris per butir/paragraf; jangan memotong baris (no hard wrapping). Berkas ini dibuat 6 Des 2026 (sebelumnya repo ini tidak punya CLAUDE.md).

Situs statis perusahaan https://ladangpangan.id (beranda, `/kontak`, `/bisnis`). Toko online ada di repo terpisah `landingpage` (https://marketplace.ladangpangan.id). Repo **PUBLIK** `ladangpangan-org/landingpagewebsite`: semua isi repo (termasuk log Actions) bisa dibaca siapa saja, jadi jangan menulis alamat IP VPS, nama kunci, atau rahasia di repo. Berkas yang sudah dihapus tetap ada di riwayat git: cari dengan `git log --diff-filter=D --name-only --oneline`, lihat dengan `git show <commit>^:<path>`, kembalikan dengan `git checkout <commit>^ -- <path>`.

## 1. Pemilik & aturan kerja
- Pemilik bukan programmer: jelaskan dengan bahasa Indonesia sederhana. Minta persetujuan pemilik sebelum mengubah isi situs.
- Kerja di cabang baru lalu PR ke `main` (cabang bawaan sejak 6 Des 2026). **Push/merge ke `main` = situs asli langsung berubah.** `master` dan `claude/great-mendel-ycorcz` adalah sisa cara lama, tidak dipakai lagi.
- **Tidak ada staging.** Sebelum memasang, SELALU tawarkan pratinjau dulu (`cd site && python -m http.server 8089` lalu http://127.0.0.1:8089, atau `docker build -t lpweb . && docker run --rm -p 8080:80 lpweb`; cek juga tampilan HP 375 px). Pratinjau boleh dilewati bila pemilik mengonfirmasi (perubahan teks kecil). Memasang ke situs asli tetap butuh "ya" yang jelas dari pemilik.
- Jangan tulis rahasia di repo. Situs ini tidak memakai variabel environment.

## 2. Isi & tampilan
- Isi: folder `site/` (HTML + CSS + JS biasa, tanpa build): `index.html`, `kontak/index.html`, `bisnis/index.html`, `style.css`, `app.js` (efek gerak + menu HP; bila skrip gagal/diblokir, semua isi tetap tampil lewat penanda `window.__lpOk`: jangan rusak pengaman itu), gambar di `site/img/*.webp`.
- Warna & huruf sama dengan toko: hijau tua `#1E5A3A`, hijau muda `#E3F0E7`, latar `#F5F7F6`, huruf Plus Jakarta Sans (variabel CSS di awal `site/style.css`). DILARANG oranye/krem. HP dulu, tombol besar.
- **Logo & favicon adalah SUMBER untuk toko online** (`site/logo-ayam.svg`, `site/favicon.svg|ico`, `site/icon-512.png`, `site/apple-touch-icon.png`, `site/og-image.png`): bila diubah di sini, toko (`landingpage`) harus menyalinnya juga (lihat CLAUDE.md di repo itu, item "Logo & favicon").
- Sertifikat halal/NKV hanya disebut "memiliki sertifikat"; detail lewat WhatsApp (keputusan 7 Nov 2026). Nomor WhatsApp di halaman = nomor bisnis yang sama dengan toko.
- Setelah mengubah isi: perbarui `lastmod` di `site/sitemap.xml`.
- Server: nginx (`Dockerfile`, `nginx.conf`): `/kontak` dan `/bisnis` tanpa garis miring, alamat tak dikenal diarahkan 301 ke beranda, cache css/js 1 jam dan gambar 7 hari (ganti nama berkas bila gambar diganti). `www.` diarahkan ke `ladangpangan.id` oleh Traefik (label di `docker-compose.yaml`).

## 3. Pemasangan (sejak 6 Des 2026: push ke `main`)
- Berjalan di VPS KVM 2 Hostinger (Traefik memegang 80/443) sebagai proyek Docker `ladang-landingpage-web`, folder `/docker/ladang-landingpage-web` = **checkout git** repo ini (diambil lewat https karena repo publik; bila repo dijadikan privat, pasang kunci baca-saja seperti toko). JANGAN memakai nama proyek `ladang-landing` (itu toko online). JANGAN memakai alat/konektor Hostinger (`vps_docker_create`, dll.): cara lama itu sudah diganti dan akan menimpa checkout. Folder lama hasil alat Hostinger (7 Nov 2026, commit `270a016`) disimpan di `/root/backups/ladang-landingpage-web-hostinger-20261206`.
- **Cara pasang: push/merge ke `main`** yang mengubah `site/`, `Dockerfile`, `nginx.conf`, atau `docker-compose.yaml`. Workflow `.github/workflows/deploy-website.yml` mengecek berkas halaman + `nginx -t`, lalu SSH ke VPS dengan kunci khusus (secret `VPS_SSH_KEY_LANDINGPAGE_WEB`, plus `VPS_HOST`, `VPS_USER`) yang di VPS hanya bisa menjalankan `/root/gh-deploy-landingpage-web.sh` (sumber `deploy/gh-deploy-landingpage-web.sh`; di VPS hanya SALINAN, `scp` lagi setelah diubah). Skrip: kunci bersama `/root/.deploy.lock`, fetch `origin/main`, simpan image lama (tag `rollback`), build + up, cek `/`, `/kontak`, `/bisnis` lewat Traefik, otomatis kembali ke image lama bila gagal. Log: `/root/gh-landingpage-web-deploy.log`. Situs tidak punya data, jadi tanpa backup.
- Kunci Actions terpasang 6 Des 2026 lewat `deploy/setup-actions-key.sh` (baris `github-actions-landingpage-web` di `authorized_keys`; hanya dipasang ulang bila kunci itu dihapus). Uji tanpa push: Actions > Deploy website > Run workflow. Pasang manual dari PC pemilik (mis. Actions mati): `ssh root@<vps> /root/gh-deploy-landingpage-web.sh` (langkah aman yang sama).
- Kembali ke versi lama: `git revert` commit-nya lalu push ke `main` (jangan force-push). Darurat di VPS: `docker tag ladang-landingpage-web-web:rollback ladang-landingpage-web-web:latest && cd /docker/ladang-landingpage-web && docker compose -p ladang-landingpage-web up -d --no-build web`.
- DNS (Hostinger, diurus pemilik): `@` A ke IP VPS dan `www` CNAME `ladangpangan.id`. Jangan ubah MX/SPF/DKIM/DMARC (email) dan subdomain lain.
- SSH: `ssh -4 -o BatchMode=yes root@<vps> '<perintah>'`, periksa baca-saja dulu. Jangan menyentuh proyek lain di VPS (ERP, toko, Productivity, n8n, Traefik). Jangan mencetak isi `.env`/kredensial.

## 4. Sesi cloud
- Ubah `site/`, cek tampilan HP & desktop, buka PR ke `main`. Merge (= pasang) hanya setelah "ya" pemilik. Memeriksa VPS/log butuh sesi lokal (bagian 3); serahkan dengan ringkasan tertulis. Jangan mengubah `.github/workflows/*` atau `deploy/*.sh` dari sesi cloud.
