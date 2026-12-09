# Roadmap

## Récompenses automatiques
- [x] Passer le solde de Marco à 2 et actualiser sa carte.
- [x] Attribuer automatiquement la récompense au palier des programmes par passages.
- [x] Tester le dixième point, les dépassements et les scans répétés, sans laisser de client fictif.

## App iOS (Capacitor) — fait
- [x] Build mobile statique -> dist/mobile (npm run build:mobile)
- [x] Capacitor core/cli/ios + camera, push, barcode, haptics, share
- [x] capacitor.config.ts (app.fideoloyalty.card / Fidéo / dist/mobile)
- [x] Scan QR natif avec repli web
- [x] Notifications natives iOS avec repli Web Push
- [x] Instructions Xcode / App Store (IOS_APP_STORE.md)

## Reste à faire (côté vous)
- [ ] Clé APNs pour app.fideoloyalty.card, à brancher côté serveur pour l'envoi réel
