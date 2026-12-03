pipeline {
    agent { label 'rootless-docker' }

    options {
        skipDefaultCheckout(true)
        disableConcurrentBuilds()
        timestamps()
    }

    environment {
        BACKEND_IMAGE = 'mnalindu/cinebook-backend'
        FRONTEND_IMAGE = 'mnalindu/cinebook-frontend'
        IMAGE_TAG = "build-${BUILD_NUMBER}"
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
                    test "$(docker context show)" = rootless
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

        stage('Tag Docker Images') {
            steps {
                sh '''
                    docker tag \
                      cinebook-ci-backend:${BUILD_NUMBER} \
                      ${BACKEND_IMAGE}:${IMAGE_TAG}

                    docker tag \
                      cinebook-ci-frontend:${BUILD_NUMBER} \
                      ${FRONTEND_IMAGE}:${IMAGE_TAG}
                '''
            }
        }

        stage('Push Images to Docker Hub') {
            steps {
                withCredentials([usernamePassword(
                    credentialsId: 'dockerhub-cinebook',
                    usernameVariable: 'DOCKER_USER',
                    passwordVariable: 'DOCKER_TOKEN'
                )]) {
                    sh '''
                        set +x

                        export DOCKER_HOST="$(docker context inspect rootless --format '{{.Endpoints.docker.Host}}')"
                        unset DOCKER_CONTEXT

                        export DOCKER_CONFIG="$(mktemp -d)"
                        trap 'rm -rf -- "$DOCKER_CONFIG"' EXIT

                        printf '%s' '{"auths":{"https://index.docker.io/v1/":{}}}' > "$DOCKER_CONFIG/config.json"

                        printf '%s' "$DOCKER_TOKEN" | docker login \
                          -u "$DOCKER_USER" \
                          --password-stdin

                        docker push ${BACKEND_IMAGE}:${IMAGE_TAG}
                        docker push ${FRONTEND_IMAGE}:${IMAGE_TAG}

                        docker logout
                    '''
                }
            }
        }
    }

    post {
        success {
            echo 'CineBook CI and Docker Hub push successful!'
        }

        failure {
            echo 'CineBook pipeline failed!'
        }
    }
}
