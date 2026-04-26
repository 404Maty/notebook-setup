# 404.cz Workspace Setup

Kompletní setup pracovního prostředí na jakémkoliv Macu.

## Spuštění

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/404Maty/notebook-setup/main/setup.sh)
```

## Co to udělá

1. Nainstaluje Homebrew, Node.js, Git, GitHub CLI
2. Nakonfiguruje Git (404Maty)
3. Vygeneruje SSH klíč (pokud chybí)
4. Přihlásí se ke GitHubu
5. Naklonuje všech 55 repozitářů do ~/Projects/ (správná struktura)
6. Nastaví Claude Code memory (user profil, infrastruktura, pravidla)
7. Nainstaluje VS Code + Claude Code extension + CLI

## Struktura po setup

```
~/Projects/
├── platforms/   — SaaS platformy (7)
├── crm/         — CRM systémy (3)
├── tools/       — nástroje (5)
├── websites/    — klientské weby (33)
├── archive/     — neaktivní (7)
```

## Po prvním spuštění

1. Přidej SSH klíč na servery (46.4.9.245, 176.9.11.126, 116.202.234.155)
2. Přihlas se do Claude Code ve VS Code
3. `cd ~/Projects/platforms/monitoring-webu && npm install`
