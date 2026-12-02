FROM jenkins/inbound-agent:latest

USER root

# Install tools for DEB packages
RUN apt-get update && apt-get install -y \
    build-essential \
    debhelper \
    && rm -rf /var/lib/apt/lists/*

USER jenkins
