pipeline {
    agent any
    options {
        disableConcurrentBuilds()
        timeout(time: 15, unit: 'MINUTES')
        buildDiscarder(logRotator(numToKeepStr: '5'))
    }
    triggers { pollSCM('H/5 * * * *') }
    stages {
        stage('Package website') {
            steps {
                sh '''
                    set -eu
                    test -s index.html
                    mvn -B -ntp clean package
                    cmp index.html target/site/index.html
                '''
                archiveArtifacts artifacts: 'target/site/index.html', fingerprint: true
            }
        }
        stage('Build Docker image') {
            steps {
                sh '''
                    set -eu
                    docker --version
                    docker version
                    docker build -t "ciet-web:$BUILD_NUMBER" .
                '''
            }
        }
        stage('Test and deploy') {
            steps {
                sh '''
                    set -eu
                    image="ciet-web:$BUILD_NUMBER"
                    probe=$(docker run -d --rm -p 127.0.0.1::8080 "$image")
                    trap 'docker stop "$probe" >/dev/null || true' EXIT
                    check() {
                        curl -fsS --retry 5 --retry-connrefused --retry-delay 1 --max-time 5 "http://$1/" -o target/response.html &&
                        cmp target/site/index.html target/response.html
                    }
                    check "$(docker port "$probe" 8080/tcp)"
                    name=ciet-web-ci
                    old=$(docker ps -aq --filter "name=^/$name$" --filter label=ci.owner=ciet-web)
                    if [ -n "$old" ]; then
                        docker rename "$old" "$name-old-$BUILD_NUMBER"
                        docker stop "$old"
                    fi
                    if id=$(docker run -d --name "$name" --label ci.owner=ciet-web --restart unless-stopped -p 127.0.0.1:8081:8080 "$image") && check 127.0.0.1:8081; then
                        if [ -n "$old" ]; then docker rm "$old"; fi
                    else
                        if [ -n "$id" ]; then docker rm -f "$id"; fi
                        if [ -n "$old" ]; then docker rename "$old" "$name"; docker start "$old"; fi
                        exit 1
                    fi
                '''
            }
        }
    }
}
