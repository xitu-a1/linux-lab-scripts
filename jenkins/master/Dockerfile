FROM jenkins/jenkins:lts

USER root

# Install needed packages
RUN apt-get update && apt-get install -y \
    apt-transport-https \
    ca-certificates \
    curl \
    gnupg \
    lsb-release \
    && rm -rf /var/lib/apt/lists/*

# Install Docker CLI
RUN curl -fsSL https://get.docker.com | sh

# Back to the jenkins user
USER jenkins

# Install plugins
RUN jenkins-plugin-cli --plugins git workflow-aggregator docker-workflow blueocean
