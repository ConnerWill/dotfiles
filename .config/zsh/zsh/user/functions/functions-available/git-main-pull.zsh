if command -v git &>/dev/null; then
  # Usage: git_main_pull [new_branch] [base_branch]
  #   base_branch defaults to "main".
  #   Checks out base_branch, pulls (ff-only), then, if new_branch is given,
  #   creates and checks out new_branch from the updated base.
  git_main_pull() {
    local new_branch base_branch current_branch

    case "${1:-}" in
      -h|--help|help)
        cat <<'EOF'
Usage: git_main_pull [new_branch] [base_branch]
       git_main_pull -h | --help

Check out the base branch, pull the latest changes, and optionally start a
new branch from it.

Arguments:
  new_branch   Optional. Branch to create and check out after pulling.
  base_branch  Optional. Branch to check out and pull. Default: main

Behavior:
  - Checks out base_branch (skipped if already on it).
  - Runs 'git pull --ff-only'. If the pull fails, no branch is created.
  - If new_branch is given, runs 'git checkout -b new_branch'.
  - Fails early if new_branch already exists locally.

Examples:
  git_main_pull                      # checkout main and pull
  git_main_pull INVENT-3705          # checkout main, pull, create INVENT-3705
  git_main_pull INVENT-3705 develop  # same, using develop as the base
EOF
        return 0
        ;;
    esac

    new_branch="${1:-}"
    base_branch="${2:-main}"

    # Verify we're inside a Git working tree.
    if ! git rev-parse --is-inside-work-tree &>/dev/null; then
      printf "\x1B[0;38;5;196mNot inside a Git repository\x1B[0m\n"
      return 1
    fi

    # Refuse early if the new branch already exists.
    if [[ -n "${new_branch}" ]] && git show-ref --verify --quiet "refs/heads/${new_branch}"; then
      printf "\x1B[0;38;5;196mBranch already exists: %s\x1B[0m\n" "${new_branch}"
      return 1
    fi

    # Get the currently checked-out branch.
    current_branch="$(git branch --show-current)"

    if [[ "${current_branch}" == "${base_branch}" ]]; then
      printf "\x1B[0;38;5;46mCurrently on branch: \x1B[0;38;5;226m%s\x1B[0;38;5;46m ... Pulling ...\x1B[0m\n" "${base_branch}"
    else
      if ! git checkout "${base_branch}"; then
        printf "\x1B[0;38;5;196mFailed to checkout branch: %s\x1B[0m\n" "${base_branch}"
        return 1
      fi
    fi

    # Pull latest changes.
    if ! git pull --verbose --ff-only; then
      printf "\x1B[0;38;5;196mPull failed on %s\x1B[0m\n" "${base_branch}"
      return 1
    fi

    # Start the next piece of work.
    if [[ -n "${new_branch}" ]]; then
      if ! git checkout -b "${new_branch}"; then
        printf "\x1B[0;38;5;196mFailed to create branch: %s\x1B[0m\n" "${new_branch}"
        return 1
      fi
    fi
  }
fi
