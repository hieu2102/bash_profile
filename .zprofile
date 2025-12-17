autoload -U +X compinit && compinit
autoload -U +X bashcompinit && bashcompinit 

eval "$(/opt/homebrew/bin/brew shellenv)"
export JAVA_HOME="$(/usr/libexec/java_home -v 17)"
export CODE=~/work/code
export DOCUMENT=~/Documents

source ~/.antigen.zsh
antigen use oh-my-zsh
antigen apply
alias unrar='unrar x'
unset LC_CTYPE
alias go='grc go'

export PATH=$PATH:~/work/tools/sonar-scanner/bin

PATH="/Library/Frameworks/Python.framework/Versions/2.7/bin:${PATH}"
export PATH=$JAVA_HOME/bin:$PATH
alias k=$(which kubectl)
alias ghidra=/Users/hieund/work/tools/ghidra/ghidraRun

export PATH=$PATH:/Users/hieund/.local/bin

alias systemctl='brew services'
source /Users/hieund/.local/scripts/anydbver-autocompletion.sh

deploy_test() {
    container_name="${1:-test}"
    shift
    OS="${1:-redhat}"
    case "${OS}" in 
      redhat)
    #	IMAGE="ihanick/rockylinux:8-sshd-systemd-0.1.21-arm64"
#	IMAGE="ihanick/rockylinux:9-sshd-systemd-0.1.22-arm64"
	IMAGE="valkey:rocky-linux-9"
	  ;;
      ubuntu)
	    #IMAGE="ihanick/ubuntu:jammy-sshd-systemd-0.1.21-arm64"
	    #IMAGE="ihanick/ubuntu:noble-sshd-systemd-0.1.21-arm64"
	    IMAGE="valkey:ubuntu-noble"
	  ;;
      k8s)
            k3d cluster create $USER-k3d --network $USER-k3d --servers=3 --servers-memory=4G
            return
          ;;
    esac
    shift
    docker run --name "${container_name}" --hostname "${container_name}" $@ --platform linux/arm64 -v /Users/hieund/.config/anydbver/secret:/vagrant/secret:Z \
    -v /Users/hieund/.cache/anydbver/data/nfs:/nfs:Z -d --cgroupns=host --tmpfs /tmp --network pmm-net --tmpfs /run --tmpfs /run/lock -v /sys/fs/cgroup:/sys/fs/cgroup \
    --privileged --cap-add NET_ADMIN --cap-add SYS_PTRACE --cap-add IPC_LOCK \
    --cap-add DAC_OVERRIDE --cap-add AUDIT_WRITE --security-opt seccomp=unconfined \
    "${IMAGE}"
}

