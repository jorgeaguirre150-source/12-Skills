#!/bin/bash
# 12-Skills Pro — Automated installer
# Usage: curl -sSL https://12skills.pro/install.sh | bash
#    or: bash install.sh
set -e

CLAUDE_DIR="$HOME/.claude/plugins"
PLUGINS=(
  "ai-agent-builder"
  "automation-forge"
  "brand-identity-lab"
  "customer-voice"
  "funnel-copy-architect"
  "landing-page-pro"
  "mvp-blueprint"
  "pitch-deck-master"
  "saas-starter-kit"
  "seo-content-machine"
  "ship-it"
  "viral-growth-lab"
)

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m'

echo ""
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${BLUE}      12-Skills Pro — Claude Code installer${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

# Check dependencies
if ! command -v git &> /dev/null; then
  echo "❌ git not found. Install git first: https://git-scm.com/"
  exit 1
fi

# Create plugins directory if needed
mkdir -p "$CLAUDE_DIR"

# Source — adjust for production
SOURCE_DIR="${SOURCE_DIR:-$(pwd)}"
if [ ! -d "$SOURCE_DIR/ai-agent-builder" ]; then
  # Fallback: try cloning from GitHub when published
  echo "Source not found locally. Cloning from GitHub..."
  TEMP_DIR=$(mktemp -d)
  git clone --depth=1 https://github.com/jorgeaguirre/12-skills-pro.git "$TEMP_DIR"
  SOURCE_DIR="$TEMP_DIR"
fi

# Copy each plugin
INSTALLED=0
SKIPPED=0
for plugin in "${PLUGINS[@]}"; do
  if [ -d "$CLAUDE_DIR/$plugin" ]; then
    echo -e "  ${BLUE}⚠${NC}  $plugin already exists, skipping (delete to reinstall)"
    SKIPPED=$((SKIPPED+1))
  else
    if [ -d "$SOURCE_DIR/$plugin" ]; then
      cp -r "$SOURCE_DIR/$plugin" "$CLAUDE_DIR/"
      echo -e "  ${GREEN}✓${NC}  $plugin"
      INSTALLED=$((INSTALLED+1))
    else
      echo -e "  ❌ $plugin not found in source"
    fi
  fi
done

echo ""
echo -e "${GREEN}✅ Installed: $INSTALLED plugins${NC}"
echo -e "   Skipped: $SKIPPED (already existed)"
echo ""
echo "━━━ NEXT STEPS ━━━"
echo ""
echo "1. Close Claude Code COMPLETELY (cmd-q on Mac, fully close on Windows)"
echo "2. Re-open Claude Code"
echo "3. Open a new conversation"
echo "4. Try one of these prompts:"
echo "   • 'Help me build an MVP for [your idea]'"
echo "   • 'Need a landing page for my product'"
echo "   • 'Create a pitch deck for my startup'"
echo "   • 'Investiga a mi cliente ideal'"
echo ""
echo "Docs: https://12skills.pro/docs"
echo "Support: Aguirre_coslada@hotmail.com"
echo ""
