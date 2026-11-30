pipeline {
    agent { label 'rootless-docker' }

    options {
        skipDefaultCheckout(true)
        disableConcurrentBuilds()
        timestamps()
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Environment Check') {
            steps {
                sh '''
                    whoami
                    docker context show
                    docker info | grep -i rootless
                    docker compose version
                '''
            }
        }

        stage('Build and Test Backend') {
            steps {
                sh '''
                    docker build \
                      -t cinebook-ci-backend:${BUILD_NUMBER} \
                      ./backend
                '''
            }
        }

        stage('Build Frontend') {
            steps {
                sh '''
                    docker build \
                      -t cinebook-ci-frontend:${BUILD_NUMBER} \
                      .
                '''
            }
        }
    }

    post {
        success {
            echo 'CineBook CI build successful!'
        }

        failure {
            echo 'CineBook CI build failed!'
        }
    }
}
