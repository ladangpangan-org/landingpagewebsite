# Situs perusahaan ladangpangan.id

Situs statis PT Ladang Pangan Indonesia (beranda, `/kontak`, `/bisnis`). Toko online ada di repo terpisah (`landingpage`, marketplace.ladangpangan.id).

- Isi situs: folder `site/` (HTML + CSS biasa, tanpa build).
- Server: nginx di Docker (`Dockerfile`, `nginx.conf`), HTTPS lewat Traefik (label di `docker-compose.yaml`).
- Alamat yang tidak dikenal diarahkan ke beranda (301); `www.` diarahkan ke `ladangpangan.id`.
- Favicon dan logo HARUS sama dengan toko online (`site/favicon.*`, `site/logo-ayam.svg`).

## Pasang di VPS
Push/merge ke `main` memasang otomatis lewat GitHub Actions (`.github/workflows/deploy-website.yml` -> `deploy/gh-deploy-landingpage-web.sh`
di VPS). Detail: `CLAUDE.md` bagian 3. Alat Hostinger (`vps_docker_create`) tidak dipakai lagi.

## DNS (Hostinger)
`@` A ke IP VPS dan `www` CNAME ladangpangan.id. Jangan ubah MX/SPF/DKIM/DMARC (email) dan subdomain lain.

## Mengubah isi
Edit file di `site/`, perbarui `lastmod` di `site/sitemap.xml`, lalu push/merge ke `main`.
