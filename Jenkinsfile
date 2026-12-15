pipeline {
    agent any

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Verify Repository') {
            steps {
                sh 'pwd'
                sh 'ls -la'
                sh 'git log -1 --oneline'
            }
        }

        stage('Check Java') {
            steps {
                sh 'java -version'
            }
        }

        stage('Check Maven') {
            steps {
                sh 'mvn -version || echo "Maven unavailable"'
            }
        }

        stage('Check Docker') {
            steps {
                sh 'docker --version || echo "Docker unavailable"'
            }
        }
    }

    post {
        success {
            echo 'GitHub repository checkout successful'
        }
        failure {
            echo 'Pipeline failed'
        }
    }
}
