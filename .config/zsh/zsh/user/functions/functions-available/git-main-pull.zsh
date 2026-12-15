if command -v git &>/dev/null; then
  git_main_pull() {
    local branch_input current_branch

    branch_input="${1:-main}"

    # Verify we're inside a Git working tree.
    if ! git rev-parse --is-inside-work-tree &>/dev/null; then
      printf "\x1B[0;38;5;196mNot inside a Git repository\x1B[0m\n"
      return 1
    fi

    # Get the currently checked-out branch.
    current_branch="$(git branch --show-current)"

    if [[ "${current_branch}" == "${branch_input}" ]]; then
      printf "\x1B[0;38;5;46mCurrently on branch: \x1B[0;38;5;226m%s\x1B[0;38;5;46m ... Pulling ...\x1B[0m\n" "${branch_input}"
    else
      printf "\x1B[0;38;5;46mSwitching to branch: \x1B[0;38;5;226m%s\x1B[0m\n" "${branch_input}"

      if ! git checkout "${branch_input}"; then
        printf "\x1B[0;38;5;196mFailed to checkout branch: %s\x1B[0m\n" "${branch_input}"
        return 1
      fi
    fi

    # Pull latest changes.
    git pull -v
  }
fi
