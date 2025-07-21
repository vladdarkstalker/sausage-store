pipeline {
    agent any

    triggers {
        pollSCM('H/5 * * * *')
    }

    tools {
        // maven 'maven-3.8.1'
        // jdk 'jdk16'
        nodejs 'node-16'
    }

    stages {
        stage('Check Maven and NodeJS') {
            steps {
                sh '''
                    echo "Установка Maven..."
                    MAVEN_VERSION=3.8.1
                    wget -q https://dlcdn.apache.org/maven/maven-3/${MAVEN_VERSION}/binaries/apache-maven-${MAVEN_VERSION}-bin.tar.gz
                    tar -xzf apache-maven-${MAVEN_VERSION}-bin.tar.gz
                    export PATH=$PWD/apache-maven-${MAVEN_VERSION}/bin:$PATH
                    mvn -v
                '''
            }
        }

        stage('Build & Test backend') {
            steps {
                dir("backend") {
                    sh '''
                        export PATH=$WORKSPACE/apache-maven-3.8.1/bin:$PATH
                        mvn package
                    '''
                }
            }

            post {
                success {
                    junit 'backend/target/surefire-reports/**/*.xml'
                }
            }
        }

        stage('Build frontend') {
            steps {
                dir("frontend") {
                    sh 'npm install'
                    sh 'npm run build'
                }
            }
        }

        stage('Save artifacts') {
            steps {
                archiveArtifacts(artifacts: 'backend/target/sausage-store-0.0.1-SNAPSHOT.jar')
                archiveArtifacts(artifacts: 'frontend/dist/frontend/*')
            }
            post {
                success {
                    sh '''
                        curl -X POST -H 'Content-type: application/json' \
                        --data '{"chat_id": "-1002540481359", "text": "Владислав Заволженский собрал приложение."}' \
                        https://api.telegram.org/bot5933756043:AAE8JLL5KIzgrNBeTP5e-1bkbJy4YRoeGjs/sendMessage
                    '''
                }
            }
        }
    }
}
