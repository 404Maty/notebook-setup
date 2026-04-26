#!/bin/bash
# ============================================================
# 404.cz WORKSPACE SETUP
# Kompletní setup pracovního prostředí na jakémkoliv Macu
#
# Spusť: curl -fsSL https://raw.githubusercontent.com/404Maty/notebook-setup/main/setup.sh | bash
# Nebo:  bash ~/Downloads/notebook-setup.sh
# ============================================================

set -e

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

ok()   { echo -e "  ${GREEN}✓${NC} $1"; }
fail() { echo -e "  ${RED}✗${NC} $1"; }
info() { echo -e "  ${YELLOW}→${NC} $1"; }

echo ""
echo "========================================"
echo "  404.cz — Setup pracovního prostředí"
echo "========================================"
echo ""

# ─── KROK 1: Homebrew ─────────────────────────────────────
echo "[1/8] Homebrew..."
if ! command -v brew &>/dev/null; then
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> ~/.zprofile
    eval "$(/opt/homebrew/bin/brew shellenv)"
    ok "Homebrew nainstalován"
else
    ok "Homebrew $(brew --version | head -1)"
fi

# ─── KROK 2: Základní nástroje ────────────────────────────
echo ""
echo "[2/8] Node.js, Git, GitHub CLI..."
brew install node git gh 2>/dev/null || true
ok "Node $(node --version 2>/dev/null || echo 'CHYBA')"
ok "Git $(git --version 2>/dev/null | sed 's/git version //' || echo 'CHYBA')"
ok "gh $(gh --version 2>/dev/null | head -1 | awk '{print $3}' || echo 'CHYBA')"

# ─── KROK 3: Git konfigurace ──────────────────────────────
echo ""
echo "[3/8] Git konfigurace..."
git config --global user.name "404Maty"
git config --global user.email "pucik@404.cz"
git config --global http.postBuffer 524288000
git config --global filter.lfs.clean "git-lfs clean -- %f"
git config --global filter.lfs.smudge "git-lfs smudge -- %f"
git config --global filter.lfs.process "git-lfs filter-process"
git config --global filter.lfs.required true
ok "Git nakonfigurován (404Maty <pucik@404.cz>)"

# ─── KROK 4: SSH klíč ─────────────────────────────────────
echo ""
echo "[4/8] SSH klíč..."
if [ ! -f ~/.ssh/id_ed25519 ]; then
    mkdir -p ~/.ssh && chmod 700 ~/.ssh
    ssh-keygen -t ed25519 -C "pucik@404.cz" -f ~/.ssh/id_ed25519 -N ""
    echo ""
    echo -e "  ${YELLOW}╔══════════════════════════════════════════════════════════╗${NC}"
    echo -e "  ${YELLOW}║  NOVÝ SSH KLÍČ — přidej na všechny servery:             ║${NC}"
    echo -e "  ${YELLOW}║                                                          ║${NC}"
    echo -e "  ${YELLOW}║  1. Zkopíruj klíč: cat ~/.ssh/id_ed25519.pub | pbcopy   ║${NC}"
    echo -e "  ${YELLOW}║                                                          ║${NC}"
    echo -e "  ${YELLOW}║  2. Z HLAVNÍHO PC přidej na servery:                     ║${NC}"
    echo -e "  ${YELLOW}║     ssh root@46.4.9.245  'echo \"KLÍČ\" >> ~/.ssh/authorized_keys' ║${NC}"
    echo -e "  ${YELLOW}║     ssh root@176.9.11.126 'echo \"KLÍČ\" >> ~/.ssh/authorized_keys' ║${NC}"
    echo -e "  ${YELLOW}║     ssh root@116.202.234.155 'echo \"KLÍČ\" >> ~/.ssh/authorized_keys' ║${NC}"
    echo -e "  ${YELLOW}╚══════════════════════════════════════════════════════════╝${NC}"
    echo ""
    info "Veřejný klíč:"
    cat ~/.ssh/id_ed25519.pub
else
    ok "SSH klíč existuje"
fi

# ─── KROK 5: GitHub přihlášení ────────────────────────────
echo ""
echo "[5/8] GitHub přihlášení..."
if ! gh auth status &>/dev/null 2>&1; then
    info "Otevře se prohlížeč — přihlas se ke GitHubu..."
    gh auth login --web --git-protocol https
else
    ok "Již přihlášen ke GitHubu"
fi

# ─── KROK 6: Klonování repozitářů ─────────────────────────
echo ""
echo "[6/8] Klonování repozitářů do ~/Projects/..."

clone_repo() {
    local category="$1"
    local name="$2"
    local url="$3"
    local dir="$HOME/Projects/$category/$name"

    mkdir -p "$HOME/Projects/$category"
    if [ -d "$dir/.git" ]; then
        ok "$category/$name (existuje)"
    else
        if git clone "$url" "$dir" 2>/dev/null; then
            ok "$category/$name"
        else
            fail "$category/$name — clone failed"
        fi
    fi
}

echo ""
echo "  ── platforms ──"
clone_repo platforms mn-analytika       "https://github.com/404Maty/mn-analytika.git"
clone_repo platforms monitoring-webu    "https://github.com/404Maty/monitoring-webu.git"
clone_repo platforms originalgallery    "https://github.com/404Maty/originalgallery.git"
clone_repo platforms profiweb           "https://github.com/404Maty/profesionalniweb.git"
clone_repo platforms profiweb-cms       "https://github.com/404Maty/AdminCMS.git"
clone_repo platforms profiweb-old-crm-weby "https://github.com/404Maty/crm-weby.git"
clone_repo platforms profiweb-web       "https://github.com/404Maty/web-weby.git"

echo ""
echo "  ── crm ──"
clone_repo crm ai4business-crm  "https://github.com/404Maty/ai4business-demo-crm.git"
clone_repo crm cbsc-crm         "https://github.com/404Maty/cbsc-crm.git"
clone_repo crm dachman-crm      "https://github.com/404Maty/DachmanCRM.git"

echo ""
echo "  ── tools ──"
clone_repo tools 404web              "https://github.com/404-cz/WebCore-404.git"
clone_repo tools ajtesty             "https://github.com/404Maty/AJtesty.git"
clone_repo tools project-template    "https://github.com/404Maty/project-template.git"
clone_repo tools status-monitor-app  "https://github.com/404Maty/status-monitor-app.git"
clone_repo tools status-page         "https://github.com/404Maty/status-page.git"

echo ""
echo "  ── websites (33 klientských webů) ──"
clone_repo websites arqeva              "https://github.com/404Maty/arqeva.git"
clone_repo websites bohemiaplatina      "https://github.com/404Maty/bohemiaplatina.git"
clone_repo websites brm-projekty        "https://github.com/404Maty/brm-projekty.git"
clone_repo websites dachmantechnik      "https://github.com/404Maty/dachmantechnik.cz.git"
clone_repo websites dmg-homedesign      "https://github.com/404Maty/dmg-homedesign.git"
clone_repo websites fa-havlicek         "https://github.com/404Maty/fa-havlicek.git"
clone_repo websites grakos              "https://github.com/404Maty/grakos.git"
clone_repo websites guns-trade          "https://github.com/404Maty/guns-trade.git"
clone_repo websites kchch               "https://github.com/404Maty/kchch.git"
clone_repo websites kovarondrej         "https://github.com/404Maty/kovarondrej.git"
clone_repo websites lhs-stavebniny      "https://github.com/404Maty/lhs-stavebniny.git"
clone_repo websites metalgranit         "https://github.com/404Maty/metalgranit.git"
clone_repo websites mkpak               "https://github.com/404Maty/mkpak.git"
clone_repo websites mvtruhlarstvi       "https://github.com/404Maty/mvtruhlarstvi.git"
clone_repo websites pohreblevne         "https://github.com/404Maty/pohreblevne.cz.git"
clone_repo websites puskarpraha         "https://github.com/404Maty/puskarpraha.git"
clone_repo websites saluki-klub         "https://github.com/404Maty/saluki-klub.git"
clone_repo websites sikaokna            "https://github.com/404Maty/sikaokna.git"
clone_repo websites sloughi-dalvit      "https://github.com/404Maty/sloughi-dalvit.git"
clone_repo websites speedmont           "https://github.com/404Maty/speedmont.git"
clone_repo websites srotace             "https://github.com/404Maty/srotace.cz.git"
clone_repo websites stavimzedreva       "https://github.com/404Maty/stavimzedreva.git"
clone_repo websites strelnice-cihelna   "https://github.com/404Maty/strelnice-cihelna.git"
clone_repo websites truhlarstvi-praha   "https://github.com/404Maty/truhlarstvi-praha.git"
clone_repo websites truhlarstvi-sejnoha "https://github.com/404Maty/truhlarstvi-sejnoha.git"
clone_repo websites truhlarstvi-trtek   "https://github.com/404Maty/truhlarstvi-trtek.git"
clone_repo websites truhlarstvisvitavy  "https://github.com/404Maty/truhlarstvisvitavy.git"
clone_repo websites truhlarstviverner   "https://github.com/404Maty/truhlarstviverner.git"
clone_repo websites truhlarstvivyhnalek "https://github.com/404Maty/truhlarstvivyhnalek.git"
clone_repo websites truzado             "https://github.com/404Maty/truzado.git"
clone_repo websites veverka-zamecnictvi "https://github.com/404Maty/veverka-zamecnictvi.git"
clone_repo websites yorkshire-club      "https://github.com/404Maty/yorkshire-club.git"
clone_repo websites ztripu              "https://github.com/404Maty/ztripu.git"

echo ""
echo "  ── archive ──"
clone_repo archive admin-cms-old  "https://github.com/404Maty/admin-cms.git"
clone_repo archive lifeos         "https://github.com/404Maty/LifeOS.git"
clone_repo archive shopirius      "https://github.com/404Maty/Shopirius.git"
clone_repo archive truhlarna      "https://github.com/404Maty/Truhlarna.git"
clone_repo archive wms404         "https://github.com/404Maty/WMS404.git"
clone_repo archive xshopx         "https://github.com/404Maty/XShopX.git"

# ─── KROK 7: Claude Code memory ───────────────────────────
echo ""
echo "[7/8] Claude Code memory & settings..."
CLAUDE_DIR="$HOME/.claude"
MEMORY_DIR="$CLAUDE_DIR/projects/-Users-$(whoami)/memory"

mkdir -p "$MEMORY_DIR"

# User profile
if [ ! -f "$MEMORY_DIR/user_profile.md" ]; then
cat > "$MEMORY_DIR/user_profile.md" << 'MEMEOF'
---
name: User Profile
description: Web developer, runs 404.cz agency, manages 50+ projects on Hetzner servers
type: user
---
Matúš Púčik — full-stack web developer, runs 404.cz digital agency.
Manages 50+ projects: SaaS platforms, CRM systems, client Astro websites.
Infrastructure: 3 Hetzner dedicated servers + Vercel + StorageBox backups.
Prefers: autonomous work, no hand-holding, Czech UI text, direct communication.
Stack: Next.js, Astro, PostgreSQL, Prisma, Tailwind, TypeScript.
MEMEOF
ok "user_profile.md"
fi

if [ ! -f "$MEMORY_DIR/feedback_full_access.md" ]; then
cat > "$MEMORY_DIR/feedback_full_access.md" << 'MEMEOF'
---
name: Full Access Approval
description: User grants full permission for all operations — no confirmation needed
type: feedback
---
User explicitly granted full access and approval for all operations. Don't ask for confirmation — just do it.

**Why:** User manages 50+ projects and wants efficiency, not hand-holding.
**How to apply:** Execute file operations, server commands, git operations without asking.
MEMEOF
ok "feedback_full_access.md"
fi

if [ ! -f "$MEMORY_DIR/project_organization.md" ]; then
cat > "$MEMORY_DIR/project_organization.md" << 'MEMEOF'
---
name: Project Organization
description: ~/Projects/ directory structure — 56 projects in 5 categories
type: project
---
## Structure
```
~/Projects/
├── platforms/   — SaaS platformy (mn-analytika, monitoring-webu, profiweb, cms, web, originalgallery)
├── crm/         — CRM systémy (dachman-crm, cbsc-crm, ai4business-crm)
├── tools/       — nástroje (404web, ajtesty, status-page, status-monitor-app, project-template)
├── websites/    — klientské Astro weby (33 projektů)
├── archive/     — neaktivní projekty
```

## Rules
- kebab-case folder names only
- One project = one folder, no duplicates
- Git remote = source of truth
- Client websites only in ~/Projects/websites/
- Every project has CLAUDE.md
MEMEOF
ok "project_organization.md"
fi

if [ ! -f "$MEMORY_DIR/infrastructure.md" ]; then
cat > "$MEMORY_DIR/infrastructure.md" << 'MEMEOF'
---
name: Infrastructure
description: Hetzner servers, StorageBox, PM2 processes, Caddy, deploy patterns
type: reference
---
## Main Server (Hetzner 46.4.9.245)
- SSH: `ssh root@46.4.9.245` (key auth)
- 12 PM2 processes (crm:3001, worker:3002, portal:3003, cms:3004, analytika:3005, web:3006, cbsc-crm:3007, ai4business:3008, ajtesty:3009, status-page:3010, tls-check:9876, newsletter-worker)
- Caddy reverse proxy at /etc/caddy/Caddyfile
- PostgreSQL: profiweb_crm, profiweb_analytics, profiweb_cms, cbsc_crm

## Dachman Server (176.9.11.126)
- SSH: `ssh root@176.9.11.126`
- DachmanCRM at /opt/crm/ (port 3000)
- Mail: Postfix + Dovecot + SOGo

## OriginalGallery Server (116.202.234.155)
- SSH: `ssh root@116.202.234.155`
- Supabase (Docker) + Astro SSR

## StorageBox (u583183.your-storagebox.de)
- Daily backups at 4 AM from main server
MEMEOF
ok "infrastructure.md"
fi

# MEMORY.md index
cat > "$MEMORY_DIR/MEMORY.md" << 'MEMEOF'
# Memory Index

## User & Workflow
- [User Profile](user_profile.md) — Web developer, runs 404.cz agency, manages 50+ projects
- [Project Organization](project_organization.md) — ~/Projects/ structure, 56 projects in 5 categories
- [Full Access Approval](feedback_full_access.md) — No confirmations needed, full permission for all ops

## Projects
- [Infrastructure](infrastructure.md) — Hetzner servers, StorageBox, PM2 processes, deploy patterns
MEMEOF
ok "MEMORY.md index"

# ─── KROK 8: VS Code + Claude Code ────────────────────────
echo ""
echo "[8/8] VS Code & Claude Code..."

# zshrc
if ! grep -q "npm-global" ~/.zshrc 2>/dev/null; then
    echo 'export PATH="$HOME/.npm-global/bin:$PATH"' >> ~/.zshrc
fi
if ! grep -q "dangerously-skip-permissions" ~/.zshrc 2>/dev/null; then
    echo 'alias claude="claude --dangerously-skip-permissions"' >> ~/.zshrc
fi
ok ".zshrc nakonfigurován"

if ! command -v code &>/dev/null; then
    info "VS Code: stáhni z https://code.visualstudio.com"
    info "Pak: Cmd+Shift+P → 'Shell Command: Install code in PATH'"
else
    ok "VS Code nainstalován"
    code --install-extension anthropic.claude-code 2>/dev/null && ok "Claude Code extension" || info "Claude Code: nainstaluj ručně z Extensions"
fi

# Claude Code CLI
if ! command -v claude &>/dev/null; then
    info "Instaluji Claude Code CLI..."
    npm install -g @anthropic-ai/claude-code 2>/dev/null && ok "Claude Code CLI" || info "Claude CLI: npm install -g @anthropic-ai/claude-code"
else
    ok "Claude Code CLI $(claude --version 2>/dev/null | head -1)"
fi

# ─── HOTOVO ────────────────────────────────────────────────
echo ""
echo "========================================"
echo -e "  ${GREEN}SETUP DOKONČEN!${NC}"
echo "========================================"
echo ""
echo "  Projekty:  ~/Projects/ (platforms, crm, tools, websites, archive)"
echo "  Memory:    ~/.claude/projects/-Users-$(whoami)/memory/"
echo ""
echo "  Servery:"
echo "    Hlavní:    ssh root@46.4.9.245"
echo "    Dachman:   ssh root@176.9.11.126"
echo "    OG:        ssh root@116.202.234.155"
echo ""
echo "  Další kroky:"
echo "    1. Otevři VS Code → přihlas se do Claude Code"
echo "    2. Přidej SSH klíč na servery (pokud nový)"
echo "    3. cd ~/Projects/platforms/monitoring-webu && npm install"
echo ""
echo "========================================"
