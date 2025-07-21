pipeline {
    agent any

    triggers {
        pollSCM('H/5 * * * *') // Запуск каждые 5 минут
    }

    tools {
        nodejs 'node-16'
    }

    stages {
        stage('Setup Maven') {
            steps {
                sh '''
                    MAVEN_VERSION=3.8.1
                    if [ ! -d "$WORKSPACE/.maven/apache-maven-${MAVEN_VERSION}" ]; then
                        echo "Download Maven..."
                        mkdir -p $WORKSPACE/.maven
                        curl -fsSL https://archive.apache.org/dist/maven/maven-3/${MAVEN_VERSION}/binaries/apache-maven-${MAVEN_VERSION}-bin.tar.gz -o $WORKSPACE/.maven/maven.tar.gz
                        tar -xzf $WORKSPACE/.maven/maven.tar.gz -C $WORKSPACE/.maven
                        rm $WORKSPACE/.maven/maven.tar.gz
                    else
                        echo "Maven found..."
                    fi
                    export PATH=$WORKSPACE/.maven/apache-maven-${MAVEN_VERSION}/bin:$PATH
                    mvn -v
                '''
            }
        }

        stage('Build & Test backend') {
            steps {
                dir("backend") {
                    sh '''
                        mkdir -p $WORKSPACE/.m2
                        cat <<EOF > $WORKSPACE/.m2/settings.xml
<settings xmlns="http://maven.apache.org/SETTINGS/1.0.0"
          xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
          xsi:schemaLocation="http://maven.apache.org/SETTINGS/1.0.0
                              http://maven.apache.org/xsd/settings-1.0.0.xsd">
  <mirrors>
    <mirror>
      <id>aliyunmaven</id>
      <mirrorOf>*</mirrorOf>
      <name>Aliyun Maven Mirror</name>
      <url>https://maven.aliyun.com/repository/public</url>
    </mirror>
  </mirrors>
</settings>
EOF

                        export PATH=$WORKSPACE/.maven/apache-maven-3.8.1/bin:$PATH
                        mvn -s $WORKSPACE/.m2/settings.xml clean package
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
                archiveArtifacts artifacts: 'backend/target/sausage-store-0.0.1-SNAPSHOT.jar'
                archiveArtifacts artifacts: 'frontend/dist/frontend/*'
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
