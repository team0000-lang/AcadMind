# AcadMind Website

Static, responsive bilingual (Arabic/English) landing page for AcadMind.

## Cloudflare Pages deployment

- Connect repository: `team0000-lang/AcadMind`
- Production branch: `fix/ai-library-pdf-ingestion` (the repository branches are currently synchronized)
- Framework preset: **None**
- Build command: leave empty
- Build output directory: `website`
- Root directory: leave as `/`

The site is plain HTML/CSS/JS and requires no build step. The download button checks GitHub Releases at runtime and links directly to the newest `.apk` asset when one is published. Until then, it links to the releases page.

## Domain

Live Cloudflare Pages URL: `https://acadmind-7v7.pages.dev`.

The canonical URL, `robots.txt`, and `sitemap.xml` are configured for `https://acadmind-7v7.pages.dev`.
