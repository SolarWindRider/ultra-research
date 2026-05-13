#!/bin/bash
set -e

REPO_URL="${REPO_URL:-https://github.com/YOUR_USERNAME/ultra-research}"
REPO_DIR="${HOME}/.config/ultra-research"
OPENCODE_CONFIG="${HOME}/.config/opencode"
SKILLS_DIR="${OPENCODE_CONFIG}/skills"
TEMPLATE_DIR="${OPENCODE_CONFIG}/templates"
REFS_DIR="${SKILLS_DIR}/shared-references"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
BOLD='\033[1m'
RESET='\033[0m'

FLAG_FULL=false
FLAG_UPDATE=false
FLAG_SKILLS=false
FLAG_TEMPLATES=false
FLAG_REFS=false
FLAG_DRY_RUN=false
FLAG_QUIET=false
FLAG_HELP=false

show_help() {
    cat << 'EOF'
═══════════════════════════════════════════════════════════════════
Ultra Research Installer
═══════════════════════════════════════════════════════════════════

One-click installer for research skills on OpenCode.

OPTIONS:
    --full       Full non-interactive installation
    --update     Pull latest changes from git and reinstall
    --skills     Install skills directory only
    --templates  Install templates directory only
    --refs       Install shared-references only
    --dry-run    Show what would be installed (no changes)
    --quiet      Suppress non-error output
    --help       Show this help message

EXAMPLES:
    ./install.sh --full           # Non-interactive full install
    ./install.sh --update         # Update from git
    ./install.sh --skills         # Skills only
    ./install.sh --dry-run        # Preview full install

EOF
}

parse_args() {
    while [[ $# -gt 0 ]]; do
        case "$1" in
            --full) FLAG_FULL=true; shift ;;
            --update) FLAG_UPDATE=true; shift ;;
            --skills) FLAG_SKILLS=true; shift ;;
            --templates) FLAG_TEMPLATES=true; shift ;;
            --refs) FLAG_REFS=true; shift ;;
            --dry-run) FLAG_DRY_RUN=true; shift ;;
            --quiet) FLAG_QUIET=true; shift ;;
            --help) FLAG_HELP=true; shift ;;
            *) log_error "Unknown option: $1"; exit 1 ;;
        esac
    done

    if [[ "$FLAG_SKILLS" == false && "$FLAG_TEMPLATES" == false && "$FLAG_REFS" == false ]]; then
        FLAG_SKILLS=true
        FLAG_TEMPLATES=true
        FLAG_REFS=true
    fi

    [[ "$FLAG_HELP" == true ]] && { show_help; exit 0; }
}

check_prereqs() {
    local missing=()
    [[ "${BASH_VERSION%%.*}" -lt 4 ]] && missing+=("bash 4.0+")
    command -v rsync &>/dev/null || missing+=("rsync")
    command -v git &>/dev/null || missing+=("git")

    if [[ ${#missing[@]} -gt 0 ]]; then
        log_error "Missing: ${missing[*]}"
        exit 1
    fi
}

log_info()  { [[ "$FLAG_QUIET" == false ]] && echo -e "${BLUE}[INFO]${RESET} $1"; }
log_success(){ [[ "$FLAG_QUIET" == false ]] && echo -e "${GREEN}[OK]${RESET} $1"; }
log_error() { echo -e "${RED}[ERROR]${RESET} $1" >&2; }
log_step()  { [[ "$FLAG_QUIET" == false ]] && echo -e "${CYAN}[STEP]${RESET} $1"; }

sync_repo() {
    log_step "Syncing repository..."
    if [[ -d "${REPO_DIR}/.git" ]]; then
        [[ "$FLAG_UPDATE" == true ]] && { cd "$REPO_DIR" && git pull && log_success "Updated"; }
    else
        git clone "$REPO_URL" "$REPO_DIR"
    fi
}

install_skills() {
    log_step "Installing skills..."
    [[ "$FLAG_DRY_RUN" == true ]] && { log_info "[DRY RUN] skills/* → ${SKILLS_DIR}/"; return; }
    mkdir -p "$SKILLS_DIR"
    rsync -av --delete --exclude='shared-references' "${REPO_DIR}/skills/" "$SKILLS_DIR/"
    log_success "Skills installed"
}

install_templates() {
    log_step "Installing templates..."
    [[ "$FLAG_DRY_RUN" == true ]] && { log_info "[DRY RUN] templates/* → ${TEMPLATE_DIR}/"; return; }
    mkdir -p "$TEMPLATE_DIR"
    rsync -av --delete "${REPO_DIR}/templates/" "$TEMPLATE_DIR/"
    log_success "Templates installed"
}

install_refs() {
    log_step "Installing shared-references..."
    [[ "$FLAG_DRY_RUN" == true ]] && { log_info "[DRY RUN] shared-refs/* → ${REFS_DIR}/"; return; }
    mkdir -p "$REFS_DIR"
    rsync -av --delete "${REPO_DIR}/shared-references/" "$REFS_DIR/"
    log_success "Shared-refs installed"
}

show_summary() {
    echo ""
    echo "─────────────────────────────────────────────"
    echo -e "${BOLD}Installation Summary${RESET}"
    echo "─────────────────────────────────────────────"
    [[ "$FLAG_SKILLS" == true ]] && echo -e "  ${GREEN}✓${RESET} Skills:      $(find "$SKILLS_DIR" -maxdepth 1 -type d ! -name 'shared-references' ! -name 'skills' ! -name '.' ! -name '..' 2>/dev/null | wc -l)"
    [[ "$FLAG_TEMPLATES" == true ]] && echo -e "  ${GREEN}✓${RESET} Templates:   $(find "$TEMPLATE_DIR" -maxdepth 1 -type f -name '*.md' 2>/dev/null | wc -l)"
    [[ "$FLAG_REFS" == true ]] && echo -e "  ${GREEN}✓${RESET} Shared-refs: $(find "$REFS_DIR" -maxdepth 1 -type f -name '*.md' 2>/dev/null | wc -l)"
    echo ""
    echo "Restart OpenCode to load new skills."
    echo "─────────────────────────────────────────────"
}

main() {
    echo ""
    echo -e "${BOLD}${CYAN}═══════════════════════════════════════════════════════════${RESET}"
    echo -e "${BOLD}${CYAN}            OpenCode Skills Installer v1.0${RESET}"
    echo -e "${BOLD}${CYAN}═══════════════════════════════════════════════════════════${RESET}"
    echo ""

    parse_args "$@"
    check_prereqs

    [[ "$FLAG_DRY_RUN" == false ]] && sync_repo
    [[ "$FLAG_SKILLS" == true ]] && install_skills
    [[ "$FLAG_TEMPLATES" == true ]] && install_templates
    [[ "$FLAG_REFS" == true ]] && install_refs

    [[ "$FLAG_DRY_RUN" == false ]] && show_summary
    [[ "$FLAG_DRY_RUN" == true ]] && log_success "Dry run complete"
}

main "$@"