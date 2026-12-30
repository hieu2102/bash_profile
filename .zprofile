autoload -U +X compinit && compinit
autoload -U +X bashcompinit && bashcompinit
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
zstyle ':completion:*' special-dirs true
eval "$(/opt/homebrew/bin/brew shellenv)"
export JAVA_HOME="$(/usr/libexec/java_home -v 17)"
export CODE=~/work/code
export DOCUMENT=~/Documents

source ~/.antigen.zsh
antigen use oh-my-zsh
antigen apply
alias unrar='unrar x'
unset LC_CTYPE

export PATH=$PATH:~/work/tools/sonar-scanner/bin
export PATH=$PATH:/Applications/Docker.app/Contents/Resources/bin
export PATH=$JAVA_HOME/bin:$PATH
alias k="$(which kubecolor)"

export PATH=$PATH:$HOME/.local/bin

alias systemctl='brew services'
# The following lines have been added by Docker Desktop to enable Docker CLI completions.
fpath=(/Users/hieund/.docker/completions $fpath)
autoload -Uz compinit
compinit
# End of Docker CLI completions
function deploy_test() {
  container_name="${1:-test}"
  shift
  OS="${1:-redhat}"
  shift
  args=("${@}")
  tempfs=(--tmpfs /tmp --tmpfs /run --tmpfs /run/lock)
  case "${OS}" in
  ldap)
    IMAGE="osixia/openldap:latest"
    args+=(-e OPENLDAP_BOOTSTRAP_FRONTEND_PASSWORD_HASH="{CLEARTEXT}")
    args+=(-e OPENLDAP_BOOTSTRAP_SUFFIX="dc=valkey,dc=io")
    args+=(-e OPENLDAP_BOOTSTRAP_ORGANIZATION="valkey")
    args+=(-e OPENLDAP_BOOTSTRAP_DATA_ROOT_PASSWORD_HASHED="hello")
    args+=(-e OPENLDAP_BOOTSTRAP_CONFIG_ROOT_PASSWORD_HASHED="hello")
    tempfs="--tmpfs=/run:uid=911,gid=911,mode=0755"
    ;;
  redhat10)
    IMAGE="valkey:rocky-linux-10"
    ;;
  redhat)
    IMAGE="valkey:rocky-linux-9"
    ;;
  ubuntu)
    IMAGE="valkey:ubuntu-noble"
    ;;
  k8s)
    kind create cluster
    return
    ;;
  shortlist)
    echo redhat ubuntu k8s shortlist
    return
    ;;
  esac
  # shellcheck disable=SC2068
  docker run --name "${container_name}" --hostname "${container_name}" ${args[@]} \
    --platform linux/arm64 \
    -v $HOME/.config/anydbver/secret:/vagrant/secret:Z \
    -v $HOME/.cache/anydbver/data/nfs:/nfs:Z \
    -d --cgroupns=host ${tempfs[@]} \
    --network pmm-net \
    -v /sys/fs/cgroup:/sys/fs/cgroup \
    --privileged --cap-add NET_ADMIN --cap-add SYS_PTRACE --cap-add IPC_LOCK \
    --cap-add DAC_OVERRIDE --cap-add AUDIT_WRITE --security-opt seccomp=unconfined \
    -e PS1='\[\033[32m\]\u@\h:\[\033[01;34m\]\w\[\033[00m\]\$ ' \
    -e color_prompt=yes \
    "${IMAGE}"
}

function kill-docker() {
  docker container ls | awk '{print $1}' | grep -v CONTAINER | xargs docker rm -f
}

function vk-remove-save-logs() {
  logfile="${1:?}"
  cat "${logfile}" | grep -vi 'background saving' | grep -viE '[0-9]+ changes in [0-9]+ second' | grep -viE 'Fork CoW for RDB: current [0-9]+ MB, peak [0-9]+ MB, average [0-9]+ MB' | grep -viE 'DB saved on disk' >"${logfile}.tmp"
  mv "${logfile}.tmp" "${logfile}"
}

function docker() {
  DOCKER_BIN="/Applications/Docker.app/Contents/Resources/bin/docker"
  DOCKER_PS1='\[\033[32m\]\u@\h:\[\033[01;34m\]\w\[\033[00m\]\$ '
  verb="${1}"
  shift
  if [[ "${verb}" == "exec" ]]; then
    "${DOCKER_BIN}" "$verb" -e PS1="${DOCKER_PS1}" $@
  else
    "${DOCKER_BIN}" $verb $@
  fi
}

#export PS1=$'%F{green}%n@%m:%F{blue}%~ %# %f'
export PS1=$'%F{blue}%~ %# %f'

alias go='grc go'
alias vi=nvim
alias ls='ls --color=auto'
alias ll='ls -lrth'
alias grep='grep --color'
alias d='docker'
alias tf='terraform'
