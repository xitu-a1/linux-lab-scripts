pipeline {
    agent any

    environment {
        PACKAGE_NAME = 'count-files'
        PACKAGE_VERSION = "2.0.${env.BUILD_NUMBER}"
        DEBIAN_FRONTEND = 'noninteractive'
        DEBEMAIL = 'Jenkins <jenkins@localhost>'
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
                sh 'ls -la'
                script {
                    currentBuild.displayName = "v${env.PACKAGE_VERSION}"
                }
            }
        }

        stage('Test Script') {
            steps {
                sh 'chmod +x count_files.sh'
                sh 'bash -n count_files.sh'
                sh './count_files.sh'
            }
        }

        stage('ShellCheck') {
            agent {
                docker {
                    image 'koalaman/shellcheck-alpine:stable'
                    reuseNode true
                }
            }
            steps {
                sh 'shellcheck count_files.sh'
            }
        }

        stage('Build') {
            parallel {
                stage('Build RPM') {
                    agent {
                        docker {
                            image 'fedora:latest'
                            args '-u root'
                            reuseNode true
                        }
                    }
                    steps {
                        sh '''
                            dnf install -y rpm-build rpmdevtools
                            rpmdev-setuptree
                            mkdir -p ~/rpmbuild/SOURCES/${PACKAGE_NAME}-${PACKAGE_VERSION}
                            cp count_files.sh count_files.1 count-files.conf ~/rpmbuild/SOURCES/${PACKAGE_NAME}-${PACKAGE_VERSION}/
                            cd ~/rpmbuild/SOURCES
                            tar czvf ${PACKAGE_NAME}-${PACKAGE_VERSION}.tar.gz ${PACKAGE_NAME}-${PACKAGE_VERSION}
                            cp ${WORKSPACE}/packaging/rpm/count-files.spec ~/rpmbuild/SPECS/
                            sed -i "s/^Version:.*/Version: ${PACKAGE_VERSION}/" ~/rpmbuild/SPECS/count-files.spec
                            rpmbuild -ba ~/rpmbuild/SPECS/count-files.spec
                            cp ~/rpmbuild/RPMS/noarch/*.rpm ${WORKSPACE}/
                        '''
                    }
                }

                stage('Build DEB') {
                    agent {
                        docker {
                            image 'ubuntu:latest'
                            args '-u root'
                            reuseNode true
                        }
                    }
                    steps {
                        sh '''
                            apt-get update
                            apt-get install -y build-essential debhelper devscripts
                            mkdir -p build/${PACKAGE_NAME}-${PACKAGE_VERSION}
                            cp count_files.sh count_files.1 count-files.conf build/${PACKAGE_NAME}-${PACKAGE_VERSION}/
                            cp -r packaging/deb/debian build/${PACKAGE_NAME}-${PACKAGE_VERSION}/
                            cd build/${PACKAGE_NAME}-${PACKAGE_VERSION}
                            dch -v ${PACKAGE_VERSION} "Jenkins build"
                            dpkg-buildpackage -us -uc -b
                            cp ../*.deb ${WORKSPACE}/
                            rm -rf ${WORKSPACE}/build
                        '''
                    }
                }
            }
        }

        stage('Test RPM Installation') {
            agent {
                docker {
                    image 'oraclelinux:8'
                    args '-u root'
                    reuseNode true
                }
            }
            steps {
                sh '''
                    rpm -ivh ${PACKAGE_NAME}-*.rpm
                    count_files
                    rpm -e ${PACKAGE_NAME}
                '''
            }
        }

        stage('Test DEB Installation') {
            agent {
                docker {
                    image 'ubuntu:latest'
                    args '-u root'
                    reuseNode true
                }
            }
            steps {
                sh '''
                    dpkg -i ${PACKAGE_NAME}_*.deb || apt-get install -f -y
                    count_files
                    apt-get remove -y ${PACKAGE_NAME}
                '''
            }
        }

        stage('Publish') {
            steps {
                sh '''
                    mkdir -p /var/jenkins_home/repo
                    cp *.rpm *.deb /var/jenkins_home/repo/
                '''
            }
        }
    }

    post {
        success {
            archiveArtifacts artifacts: '*.rpm, *.deb'
            echo 'Build completed successfully!'
            mail to: 'radomskyianton@gmail.com', subject: "Build ${currentBuild.displayName} succeeded", body: "${env.BUILD_URL}"
        }
        failure {
            echo 'Build failed!'
            mail to: 'radomskyianton@gmail.com', subject: "Build ${currentBuild.displayName} failed", body: "${env.BUILD_URL}"
        }
        cleanup {
            cleanWs()
        }
    }
}
