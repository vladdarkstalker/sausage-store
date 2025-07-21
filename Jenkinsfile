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
        stage('Install Maven') {
            steps {
                sh """
                    mkdir -p "${WORKSPACE}/.maven"
                    curl -L --retry 3 --retry-delay 5 https://repo.maven.apache.org/maven2/org/apache/maven/apache-maven/3.8.1/apache-maven-3.8.1-bin.tar.gz -o "${WORKSPACE}/maven.tar.gz"
                    tar -xzf "${WORKSPACE}/maven.tar.gz" -C "${WORKSPACE}/.maven"
                    rm -f "${WORKSPACE}/maven.tar.gz"
                """
            }
        }

        stage('Build') {
            steps {
                sh "${WORKSPACE}/.maven/apache-maven-3.8.1/bin/mvn -s settings.xml package"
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
                    		curl -X POST -H 'Content-type:application/json' \
				--data '{"chat_id": "-1002540481359", "text": "Владислав Заволженский собрал приложение."}' \
				https://api.telegram.org/5933756043:AAE8JLL5KIzgrNBeTP5e-1bkbJy4YRoeGjs/sendMessage 
                	'''
                }
			}
		}
	}
}

