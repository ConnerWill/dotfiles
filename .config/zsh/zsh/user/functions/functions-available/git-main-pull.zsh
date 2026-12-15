if command -v git 2>&1 >/dev/null; then
  git_main_pull(){
    local branch_input current_branch
    branch_input="${1:-main}"
    if git rev-parse --is-inside-work-tree &>/dev/null; then
      current_branch="$(git branch --show-current)"
      if [[ "${current_branch}" == "${branch_input}" ]]; then
        printf "\x1B[0;38;5;46mCurrently on branch: \x1B[0;38;5;226m%s\x1B[0;38;5;46m ... Pulling ...\x1B[0m\n" "${branch_input}"
        git pull -v
      else
        git checkout "${branch_input}" && git pull -v
      fi
    else
      printf "\x1B[0;38;5;196mNot inside a git repository\x1B[0m\n"
    fi

  }
fi
