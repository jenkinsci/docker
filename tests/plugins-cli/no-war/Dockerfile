FROM bats-jenkins

COPY plugins.txt /usr/share/jenkins/ref/plugins.txt
USER 0
RUN rm -rf /usr/share/jenkins/jenkins.war
USER 1000
RUN jenkins-plugin-cli -f /usr/share/jenkins/ref/plugins.txt
