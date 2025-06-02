pipeline {
    agent {
        label 'ci'
    }
    
    environment {
        HELM_VERSION = '3.17.3'
        CHART_PATH = 'charts/dremio'
        HELM_UNITTEST_VERSION = '0.8.2'
    }
    
    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }
        
        stage('Setup Tools') {
            steps {
                script {
                    // Always install the specified version of Helm
                    sh '''
                        echo "Installing Helm v${HELM_VERSION}..."

                        # Create local bin directory
                        mkdir -p $HOME/bin

                        # Download and extract Helm
                        curl -fsSL -o helm.tar.gz "https://get.helm.sh/helm-v${HELM_VERSION}-linux-amd64.tar.gz"
                        tar -zxvf helm.tar.gz

                        # Move helm binary to local bin and make it executable
                        mv linux-amd64/helm $HOME/bin/helm
                        chmod +x $HOME/bin/helm

                        # Add to PATH for this session
                        export PATH=$HOME/bin:$PATH

                        # Cleanup
                        rm -rf helm.tar.gz linux-amd64

                        echo "Helm installation completed"
                        $HOME/bin/helm version
                    '''

                    // Install helm-unittest plugin
                    sh '''
                        echo "Installing helm-unittest plugin v${HELM_UNITTEST_VERSION}..."
                        export PATH=$HOME/bin:$PATH
                        helm plugin install https://github.com/helm-unittest/helm-unittest --version v${HELM_UNITTEST_VERSION}
                        helm plugin list
                    '''
                }
            }
        }
        
        stage('Update Dependencies') {
            steps {
                script {
                    dir(env.CHART_PATH) {
                        sh '''
                            echo "Updating chart dependencies..."
                            export PATH=$HOME/bin:$PATH
                            helm dependency update
                        '''
                    }
                }
            }
        }
        
        stage('Helm Lint') {
            steps {
                script {
                    dir(env.CHART_PATH) {
                        sh '''
                            echo "Running helm lint..."
                            export PATH=$HOME/bin:$PATH
                            helm lint . --strict --set distStorage.type=aws --set distStorage.aws.bucketName='test'
                        '''
                    }
                }
            }
            post {
                always {
                    // Archive lint results if needed
                    script {
                        if (fileExists("${env.CHART_PATH}/lint-results.txt")) {
                            archiveArtifacts artifacts: "${env.CHART_PATH}/lint-results.txt", allowEmptyArchive: true
                        }
                    }
                }
            }
        }

        stage('Copyright Validation') {
            steps {
                script {
                    sh '''
                        echo "Validating copyright headers..."
                        chmod +x scripts/validate-copyright.sh
                        ./scripts/validate-copyright.sh
                    '''
                }
            }
            post {
                always {
                    // Archive copyright validation results if needed
                    script {
                        if (fileExists("copyright-validation.log")) {
                            archiveArtifacts artifacts: "copyright-validation.log", allowEmptyArchive: true
                        }
                    }
                }
            }
        }

        stage('Helm Unit Tests') {
            steps {
                script {
                    dir(env.CHART_PATH) {
                        sh '''
                            echo "Running helm unit tests..."
                            export PATH=$HOME/bin:$PATH
                            helm unittest . \
                                --color \
                                --output-type JUnit \
                                --output-file test-results.xml \
                                --with-subchart=false
                        '''
                    }
                }
            }
            post {
                always {
                    // Publish JUnit test results - fail if file doesn't exist
                    junit testResults: "${env.CHART_PATH}/test-results.xml", allowEmptyResults: false
                }
            }
        }
        
        stage('Template Validation') {
            steps {
                script {
                    dir(env.CHART_PATH) {
                        sh '''
                            echo "Validating chart templates..."
                            export PATH=$HOME/bin:$PATH
                            # Test with minimal values
                            helm template test-release . \
                                --values tests/values-minimal.yaml \
                                --dry-run > /dev/null

                            helm template test-release . \
                                --values ./values-minikube.yaml \
                                --dry-run > /dev/null

                            echo "Template validation completed successfully"
                        '''
                    }
                }
            }
        }
        

    }
    
    post {
        always {
            // Clean up workspace - using deleteDir() which is available by default
            script {
                try {
                    deleteDir()
                } catch (Exception e) {
                    echo "Workspace cleanup failed: ${e.getMessage()}"
                }
            }
        }
        success {
            echo 'Helm chart validation completed successfully!'
        }
        failure {
            echo 'Helm chart validation failed. Please check the logs for details.'
        }
        unstable {
            echo 'Helm chart validation completed with warnings.'
        }
    }
}
