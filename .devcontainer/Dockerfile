FROM mcr.microsoft.com/devcontainers/base:ubuntu-24.04

ENV DEBIAN_FRONTEND=noninteractive
ENV ANDROID_HOME=/opt/android-sdk
ENV ANDROID_SDK_ROOT=/opt/android-sdk
ENV PATH=${ANDROID_HOME}/cmdline-tools/latest/bin:${ANDROID_HOME}/platform-tools:${ANDROID_HOME}/emulator:${PATH}

USER root

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates curl unzip wget \
    openjdk-17-jre-headless \
    xvfb x11vnc novnc websockify \
    ttyd glances \
    libgl1 libnss3 libpulse0 libxcomposite1 libxcursor1 \
    libxi6 libxrender1 libxtst6 libasound2t64 \
    libdbus-1-3 libxkbcommon0 libxcb-cursor0 \
    && rm -rf /var/lib/apt/lists/*

# Android command-line tools
RUN mkdir -p ${ANDROID_HOME}/cmdline-tools \
    && curl -fsSL https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip -o /tmp/cmdline-tools.zip \
    && mkdir -p /tmp/android-tools \
    && unzip -q /tmp/cmdline-tools.zip -d /tmp/android-tools \
    && mv /tmp/android-tools/cmdline-tools ${ANDROID_HOME}/cmdline-tools/latest \
    && rm -rf /tmp/android-tools /tmp/cmdline-tools.zip \
    && chown -R vscode:vscode ${ANDROID_HOME}

USER vscode
WORKDIR /workspaces/MyAFK
