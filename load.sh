#!/usr/bin/env sh

# the folder structure is .shell/SHELL/bin, .shell/SHELL/lib, .shell/SHELL/conf
# each .shell/SHELL/bin gets added to path and the .shell/SHELL/conf for the current shell gets sourced
# .shell/SHELL/lib is for scripts of the same shell to source when needed

__dotshell_base_path="${HOME}/.shell"

__dotshell_detect_shell() {
    if [ -n "${ZSH_VERSION-}" ]; then
        printf "zsh"
        return 0
    fi
    
    if [ -n "${BASH_VERSION-}" ]; then
        printf "bash"
        return 0
    fi

    # fallback
    if [ -n "${SHELL-}" ]; then
        printf '%s' "${SHELL##*/}"
        return 0
    fi

    return 1
}

__dotshell_current_shell="$(__dotshell_detect_shell)"

__dotshell_load() {
    # load bin paths
    __dotshell_path="${PATH}"
    for shell in $__dotshell_base_path/*; do 
        if [ -d "${shell}" ]; then
            __dotshell_bin_path="${shell}/bin"
            __dotshell_bin_path="${__dotshell_bin_path%/}"
            if [ -d "${__dotshell_bin_path}" ]; then
                case ":${__dotshell_path}:" in
                    *":${__dotshell_bin_path}:"*) ;; # already in PATH
                    *) __dotshell_path="${__dotshell_bin_path}:${__dotshell_path}" ;;
                esac
            fi
        fi
    done
    PATH="${__dotshell_path}"
    export PATH

    if [ -z "${__dotshell_current_shell}" ]; then
        return 0
    fi

    # load configs for current shell
    __dotshell_conf_path="${__dotshell_base_path}/${__dotshell_current_shell}/conf"
    if [ -d "${__dotshell_conf_path}" ]; then
        for conf in "${__dotshell_conf_path}"/*."${__dotshell_current_shell}"; do
            if [ -e "${conf}" ] && [ -r "${conf}" ]; then
                . "${conf}"
            fi
        done
    fi
}

__dotshell_load