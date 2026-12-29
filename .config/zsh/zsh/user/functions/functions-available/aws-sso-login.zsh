if command -v aws 2>&1 >/dev/null; then
  aws_sso_login(){
    local profile_input
    profile_input="${1:-${AWS_PROFILE}}"

    if [[ -z "${profile_input}" ]]; then
      printf "\x1B[0;38;5;196mNo profile selected. Please pass in a profile name or set AWS_PROFILE env var\x1B0m\n"
      printf "\x1B[0;38;5;226maws_sso_login <profile>\x1B[0m\n"
      return 1
    fi

    if [[ "${profile_input}" == "-h" || ${profile_input} == "--help" || ${profile_input} == "help" ]]; then
      printf "\x1B[0;38;5;226maws_sso_login <profile>\x1B[0m\n"
      return 0
    fi

    printf "\x1B[0;38;5;226mLogging into AWS profile: \x1B[0;38;5;201m%s\x1B[0m\n" "${profile_input}"
    if aws sso login --no-browser --use-device-code --profile "${profile_input}"; then
      printf "\x1B[0;38;5;46mLogged into profile: \x1B[0;38;5;201m%s\x1B[0m\n" "${profile_input}"
      return 0
    else
      printf "\x1B[0;38;5;196mCould NOT log into profile: \x1B[0;38;5;201m%s\x1B[0m\n"
      return 1
    fi
  }
fi
