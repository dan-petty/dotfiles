# The image of the dev container: the base image of dan-petty/devtools, with the two programs that the
# settings of this repository need and the base image does not have.
FROM ghcr.io/dan-petty/devtools/base:1.26.1@sha256:ccd42ec37024bca2c38338ad3c4e9511eaea69a56405e89a5f822c339ed7ef83

RUN apt-get update \
    && apt-get install -y --no-install-recommends starship tmux \
    && rm -rf /var/lib/apt/lists/*
