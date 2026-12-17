// Alternative Jenkins au workflow GitHub Actions (mêmes contrôles)
pipeline {
  agent any
  environment {
    IMAGE = "secure-notes-api:${env.BUILD_NUMBER}"
  }
  stages {
    stage('Secrets')   { steps { sh 'docker run --rm -v $PWD:/repo zricethezav/gitleaks:latest detect -s /repo --no-banner' } }
    stage('Build/Test'){ steps { sh 'npm ci && npm test' } }
    stage('SAST')      { steps { sh 'docker run --rm -v $PWD:/src semgrep/semgrep semgrep scan --config p/owasp-top-ten --error /src' } }
    stage('SonarQube') {
      steps { withSonarQubeEnv('sonarqube') { sh 'sonar-scanner' } }
    }
    stage('Quality Gate') { steps { timeout(time: 5, unit: 'MINUTES') { waitForQualityGate abortPipeline: true } } }
    stage('SCA')       { steps { sh 'npm audit --audit-level=high' } }
    stage('Image')     { steps { sh 'docker build -t $IMAGE . && trivy image --severity HIGH,CRITICAL --exit-code 1 $IMAGE' } }
    stage('DAST') {
      steps {
        sh '''
          docker run -d --name app-$BUILD_NUMBER -p 3000:3000 -e API_TOKEN=dast-token $IMAGE
          sleep 5
          docker run --rm --network host -v $PWD:/zap/wrk ghcr.io/zaproxy/zaproxy:stable zap-baseline.py -t http://localhost:3000 -r zap.html || true
        '''
      }
      post { always { sh 'docker rm -f app-$BUILD_NUMBER || true'; archiveArtifacts 'zap.html' } }
    }
  }
}
