# Steckbrief: L'Espoir

Dieses Repo nutzt den Skill `laconis-frontend` aus dem Plugin `laconis`. Seine Regeln gelten. Hier steht nur, was für dieses Projekt anders oder besonders ist.

## Projekt

- Domain: lespoir.laconis.be; Ziel asbl-espoir.be, noch nicht auf dem VPS
- Technik: Astro SSR
- Sprachen: fr
- Branch: `main`

## ContentCore

- Mandant: 8 (`l-espoir-asbl`, Host lespoir.contentcore.app)
- CC-Modus: Live (abgeleitet am 20.11.2026: Kundin pflegt Inhalte in CC, Seite öffentlich; Test nur bei reiner Vorschau ohne Kundendomain, im Zweifel Live). Keine Testdaten, Formulare nie absenden.
- API-Adresse: aus `.env` (Wert nicht hier eintragen)

## Ausrollen

- Weg: `bash deploy/deploy-vps.sh` vom Mac
- Live-Branch: `main`
- Chat darf: pushen und ausrollen (Skript ruft pm2 als `ccsites` auf; abgeleitet am 20.11.2026)
- Zielordner auf dem VPS: `/var/www/lespoir`
- pm2-App: `lespoir`, Benutzer: `ccsites`, Port: 4325
- Installation: `npm install --omit=dev` im Zielordner

## Texte

- Anrede auf der Website: offen

## Fremde Dienste

Stand 06.12.2026, geprüft an den 13 Live-Seiten und im Code. Kein fremdes Skript, kein iframe, keine Karte, kein Video, keine Statistik, kein Fehlerdienst, kein CDN. Formulare und Zählung gehen nur an ContentCore (eigener Dienst).

Schriften: selbst ausgeliefert (kein Google Fonts)

| Dienst | wofür | was rausgeht | erlaubt |
|---|---|---|---|
| Unsplash (`images.unsplash.com`) | Platzhalter-Foto als `og:image` und `twitter:image` auf allen Seiten, dazu Bildadresse in JSON-LD | beim Laden nichts; nur die Adresse steht im Quelltext, abgerufen wird sie von Vorschau-Programmen (Messenger, soziale Netze) | unklar |
| Google Maps (`maps.google.com`) | Link „Itinéraire“ je Standort auf der Kontaktseite | nichts beim Laden; erst beim Klick | ja, reiner Verweis, freigegeben 06.12.2026 |
| LinkedIn (`www.linkedin.com`) | Teilen-Knopf auf der Artikelseite | nichts beim Laden; erst beim Klick geht die Artikeladresse raus | ja, reiner Verweis, freigegeben 06.12.2026 |
| Facebook (`www.facebook.com`) | Teilen-Knopf auf der Artikelseite | nichts beim Laden; erst beim Klick geht die Artikeladresse raus | ja, reiner Verweis, freigegeben 06.12.2026 |
| Datenschutzbehörde (`www.autoriteprotectiondonnees.be`) | Link in der Datenschutzerklärung | nichts beim Laden | ja, reiner Verweis, freigegeben 06.12.2026 |
| Aide à la jeunesse (`www.aidealajeunesse.cfwb.be`) | nur Adresse in JSON-LD (`sameAs`), kein sichtbarer Link | nichts, wird nicht geladen | ja, reiner Verweis, freigegeben 06.12.2026 |
| Hostinger (`www.hostinger.com`) | Hosting-Hinweis in den Rechtlichen Hinweisen | nichts beim Laden | ja, reiner Verweis, freigegeben 06.12.2026 |
| Magnific (`www.magnific.com`) | Quellenangabe für KI-Bilder in den Rechtlichen Hinweisen | nichts beim Laden | ja, reiner Verweis, freigegeben 06.12.2026 |
| Google Fonts (`fonts.google.com/icons`) | Lizenzhinweis zu Material Symbols (Icon-Schrift liegt selbst im Repo) | nichts beim Laden | ja, reiner Verweis, freigegeben 06.12.2026 |
| Laconis (`laconis.be`) | Rückverweis auf die Agentur im Fuß und in den Rechtlichen Hinweisen | nichts beim Laden | ja, reiner Verweis, freigegeben 06.12.2026 |

Namensräume und Schemas (`www.w3.org`, `schema.org`, `www.sitemaps.org`) sind Kennungen, keine Abrufe.

## Kopfzeilen

- Quelle: `deploy/nginx/lespoir.laconis.be` (gleich wie auf dem Server). Die Datei bindet `snippets/security-headers-embed.conf` ein (nosniff, Referrer-Policy, HSTS, Permissions-Policy, `X-Frame-Options: SAMEORIGIN`). nginx erbt `add_header` nicht in `location`-Blöcke mit eigenem `add_header`: die CSP steht deshalb auf Server-Ebene und in jedem der drei `location`-Blöcke (`/assets/`, Dateiendungen, `@node`). Neue `location`-Blöcke brauchen sie auch.
- Content-Security-Policy, scharf seit 06.12.2026: `default-src 'self'; script-src 'self' 'unsafe-inline'; style-src 'self' 'unsafe-inline'; img-src 'self' data: blob: https://lespoir.contentcore.app; font-src 'self' data:; connect-src 'self' https://lespoir.contentcore.app; frame-src 'none'; object-src 'none'; base-uri 'self'; form-action 'self' https://lespoir.contentcore.app; frame-ancestors 'self'`
- Gemessen mit Playwright über alle 20 Seiten (Sitemap plus gefundene Links, 1440 und 375 Breite), Report-Only und scharf: 0 Verstöße. Formulare nur geladen.
- Kein CC-Feld liefert iframe oder Video (CC-Antworten und Code geprüft, DOMPurify entfernt iframes), darum `frame-src 'none'`. Kommt je ein Video aus CC, braucht es `frame-src` (Anbieter) beziehungsweise `media-src`.
- `unsafe-inline` bei Skripten und Stilen bleibt, weil die Seiten Inline-Skripte (Formulare, Beacons) und Inline-Stile nutzen.
- Hinweis: der nginx-Ratenbegrenzer (`cc_general`, 30 Anfragen je Sekunde) antwortet bei Prüfläufen mit 429; Läufe mit Pause von mehreren Sekunden je Seite fahren.
- Sicherung vor der Änderung: `/var/www/_backups/lespoir/nginx-lespoir.laconis.be.pre-csp-20261206` (Server).

## Besonderheiten

- Französische Typografie: geschütztes Leerzeichen vor Doppelpunkt.
- Altlast: feste Rückfälle im Code. Bleiben, bis das Projekt angefasst wird.
