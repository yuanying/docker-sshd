FROM ubuntu:26.04@sha256:a8417def3fc37c2d8cf513fe69ef871d415a45a27847779fae461c5047710edd

RUN apt-get update && \
    apt-get install -y sudo \
        language-pack-en \
        login.defs \
        passwd \
        openssh-server \
        curl \
        vim \
        dnsutils \
        jq \
        rsync \
        git \
        dbus \
        dbus-bin \
        dbus-daemon \
        dbus-session-bus-common \
        dbus-system-bus-common \
        dbus-user-session \
        libdbus-1-3 \
        libc-bin \
        libc-gconv-modules-extra \
        libc6 \
        locales && \
    rm -f /etc/ssh/ssh_host_*_key /etc/ssh/ssh_host_*_key.pub && \
    for package in dbus dbus-bin dbus-daemon dbus-session-bus-common dbus-system-bus-common dbus-user-session libdbus-1-3; do \
        test "$(dpkg-query -W -f='${Status}' "$package")" = 'install ok installed' && \
        dpkg --compare-versions "$(dpkg-query -W -f='${Version}' "$package")" ge '1.16.2-2ubuntu4.1' || exit 1; \
    done && \
    for package in libc-bin libc-gconv-modules-extra libc6 locales; do \
        test "$(dpkg-query -W -f='${Status}' "$package")" = 'install ok installed' && \
        dpkg --compare-versions "$(dpkg-query -W -f='${Version}' "$package")" ge '2.43-2ubuntu2.8' || exit 1; \
    done && \
    for package in login.defs passwd; do \
        test "$(dpkg-query -W -f='${Status}' "$package")" = 'install ok installed' && \
        dpkg --compare-versions "$(dpkg-query -W -f='${Version}' "$package")" ge '1:4.17.4-2ubuntu3.2' || exit 1; \
    done && \
    apt-get clean && \
    mkdir -p /var/run/sshd && \
    mkdir -p /root/.ssh

# SSH login fix. Otherwise user is kicked off after login
RUN sed 's@session\s*required\s*pam_loginuid.so@session optional pam_loginuid.so@g' -i /etc/pam.d/sshd
ENV NOTVISIBLE "in users profile"
RUN echo "export VISIBLE=now" >> /etc/profile

EXPOSE 22

ENV SSH_USER="dev"
ENV SSH_USER_ID="501"
ENV SSH_USER_GID="50"
ENV GITHUB_USER="yuanying"

COPY entrypoint.sh /
ENTRYPOINT ["/entrypoint.sh"]
CMD ["/usr/sbin/sshd", "-D"]
