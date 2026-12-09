pipeline {
    agent any

    parameters {
        choice(name: 'SERVICE', choices: ['ui', 'catalog', 'cart', 'orders', 'checkout'], description: 'Microservice to build and deploy')
    }

    environment {
        AWS_REGION = 'us-east-1'
        AWS_ACCOUNT_ID = '363827762962'
        EKS_CLUSTER = 'shopops-eks'
        NAMESPACE = 'retail'
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Build') {
            steps {
                script {
                    def config = [
                        ui:       [deployment: 'ui',       container: 'ui'],
                        catalog:  [deployment: 'catalog',  container: 'catalog'],
                        cart:     [deployment: 'cart-carts', container: 'carts'],
                        orders:   [deployment: 'orders',    container: 'orders'],
                        checkout: [deployment: 'checkout',  container: 'checkout']
                    ]
                    env.DEPLOYMENT = config[params.SERVICE].deployment
                    env.CONTAINER = config[params.SERVICE].container
                    env.IMAGE = "${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com/retail-${params.SERVICE}:${BUILD_NUMBER}"
                }
                sh 'docker build -t "$IMAGE" -f "src/$SERVICE/Dockerfile" "src/$SERVICE"'
            }
        }

        stage('Trivy Scan') {
    steps {
        sh '''
            export TMPDIR=/var/tmp
            echo "Trivy temporary directory:"
            df -h /var/tmp
            trivy image --severity HIGH,CRITICAL "$IMAGE"
        '''
    }
}

        stage('Push to ECR') {
            steps {
                sh '''
                    aws ecr get-login-password --region "$AWS_REGION" |
                    docker login --username AWS --password-stdin "$AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com"
                    docker push "$IMAGE"
                '''
            }
        }

        stage('Deploy to EKS') {
            steps {
                sh '''
                    aws eks update-kubeconfig --region "$AWS_REGION" --name "$EKS_CLUSTER"
                    kubectl set image deployment/"$DEPLOYMENT" "$CONTAINER"="$IMAGE" -n "$NAMESPACE"
                    kubectl rollout status deployment/"$DEPLOYMENT" -n "$NAMESPACE" --timeout=180s
                '''
            }
        }
    }
}
