#!/bin/bash
# save data to archive with today's date
mkdir -p ~/jenkins_backups
tar czf ~/jenkins_backups/jenkins-"$(date +%F)".tar.gz -C ~ jenkins_home
# delete older than 7 days
find ~/jenkins_backups -name "*.tar.gz" -mtime +7 -delete
