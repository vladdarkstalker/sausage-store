pipeline {
    agent {
        docker {
            image 'maven:3.8.1-openjdk-16' // Maven + JDK внутри контейнера
        }
    }

    triggers {
        pollSCM('H/5 * * * *') // Запускать автоматически каждые 5 минут
    }

    tools {
        // maven 'maven-3.8.1'
        // jdk 'jdk16'
        nodejs 'node-16' // NodeJS нужен для фронта
    }

    stages {
        stage('Build & Test backend') {
            steps {
                dir("backend") { // Переходим в папку backend
                    sh 'mvn package' // Собираем Maven-проект
                }
            }

            post {
                success {
                    junit 'backend/target/surefire-reports/**/*.xml' // Отправляем тесты в Jenkins
                }
            }
        }

        stage('Build frontend') {
            steps {
                dir("frontend") {
                    sh 'npm install' // Ставим зависимости
                    sh 'npm run build' // Сборка фронта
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
                        curl -X POST -H 'Content-type:application/json' \
                        --data '{"chat_id": "-1002540481359", "text": "Владислав Заволженский собрал приложение."}' \
                        https://api.telegram.org/bot5933756043:AAE8JLL5KIzgrNBeTP5e-1bkbJy4YRoeGjs/sendMessage
                    '''
                }
            }
        }
    }
}
