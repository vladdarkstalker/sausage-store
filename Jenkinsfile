pipeline {
    agent any // Выбираем Jenkins агента, на котором будет происходить сборка: нам нужен любой

    triggers {
        pollSCM('H/5 * * * *') // Запускать будем автоматически по крону примерно раз в 5 минут
    }

    tools {
        // maven 'maven-3.8.1'
        // jdk 'jdk16'
        nodejs 'node-16' // А NodeJS нужен для фронта
    }

    stages {
        stage('Check Maven and NodeJS') {
            steps {
                sh '''
                    mvn -v || echo "❌ Maven НЕ найден"
                    node -v || echo "❌ NodeJS НЕ найден"
                '''
            }
        }

        stage('Build & Test backend') {
            steps {
                dir("backend") { // Переходим в папку backend
                    sh 'mvn package' // Собираем Maven-проект
                }
            }

            post {
                success {
                    junit 'backend/target/surefire-reports/**/*.xml' // Передадим результаты тестов в Jenkins
                }
            }
        }

        stage('Build frontend') {
            steps {
                dir("frontend") {
                    sh 'npm install' // Для фронта загружаем зависимости
                    sh 'npm run build' // Запускаем сборку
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
