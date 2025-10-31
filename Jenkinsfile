pipeline {
    agent {
        label 'ci'
    }
    
    environment {
        HELM_VERSION = '3.17.3'
        CHART_PATH = 'charts/dremio'
        HELM_UNITTEST_VERSION = '0.8.2'
        GOOGLE_APPLICATION_CREDENTIALS = credentials('jenkins-builder')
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

        stage('Update Dependencies to use GAR Repositories') {
            steps {
                script {
                   sh '''
                       echo "Updating dependencies to use GAR repositories..."
                       ./scripts/update_dependencies.sh
                   '''
                }
            }
        }
        
        stage('Update Dependencies') {
            steps {
                script {
                    dir(env.CHART_PATH) {
                        sh label: 'activate service account', script: 'gcloud auth activate-service-account --key-file "${GOOGLE_APPLICATION_CREDENTIALS}"'
                        sh '''
                            echo "Updating chart dependencies..."
                            export PATH=$HOME/bin:$PATH
                            export HELM_EXPERIMENTAL_OCI=1
                            echo "Logging into registry..."
                            gcloud auth print-access-token | helm registry login -u oauth2accesstoken --password-stdin us-west1-docker.pkg.dev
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
                            helm lint . --strict --set distStorage.type=aws --set distStorage.aws.bucketName='test' --set distStorage.aws.region='test'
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

        stage('Forbidden URL Check') {
            steps {
                script {
                    dir(env.CHART_PATH) {
                        sh '''
                            echo "Checking for forbidden URLs in helm template output..."
                            export PATH=$HOME/bin:$PATH
                            # Use a variable to capture grep output and prevent grep's exit code from failing the step
                            FORBIDDEN_URLS=$(helm template test-release . --set distStorage.type=gcp --set distStorage.gcp.bucketName=test | grep "docker.pkg.dev" || true)

                            if [ -n "$FORBIDDEN_URLS" ]; then
                                echo "Error: Forbidden URL containing 'docker.pkg.dev' found in the chart template output:"
                                echo "$FORBIDDEN_URLS"
                                echo "Please use a different registry like quay.io."
                                exit 1
                            else
                                echo "No forbidden URLs found in template output."
                            fi
                        '''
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

        stage('Package and Push Chart') {
            steps {
                script {
                    // Construct version suffix based on branch type and build number
                    def branchName = env.BRANCH_NAME ?: 'unknown'
                    def buildNumber = env.BUILD_NUMBER ?: '1'
                    def changeId = env.CHANGE_ID // This is set for PR builds in multibranch pipelines

                    def versionSuffix
                    if (changeId) {
                        // This is a PR build - use the PR number
                        versionSuffix = "pr-${changeId}-${buildNumber}"
                    } else {
                        // For all other branches (including main), use the branch name
                        versionSuffix = "${branchName}-${buildNumber}"
                    }

                    echo "Packaging and pushing chart with version suffix: ${versionSuffix}"

                        sh label: 'authenticate with google cloud', script: '''
                            gcloud auth activate-service-account --key-file "${GOOGLE_APPLICATION_CREDENTIALS}"
                            gcloud auth configure-docker us-west1-docker.pkg.dev
                        '''

                        sh label: 'package and push helm chart', script: """
                            # Make script executable
                            chmod +x scripts/package-and-push-chart.sh

                            # Add Helm to PATH (from Setup Tools stage)
                            export PATH=\$HOME/bin:\$PATH

                            # Run the package and push script
                            ./scripts/package-and-push-chart.sh "${versionSuffix}"
                        """
                    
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
