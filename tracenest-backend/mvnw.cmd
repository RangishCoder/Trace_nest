@echo off
setlocal

set JAVA_HOME=C:\Program Files\Java\latest\jdk-25
set MVN=C:\Users\rangi\.m2\wrapper\dists\apache-maven-3.9.8-bin\337e6d14\apache-maven-3.9.8\bin\mvn.cmd

if not exist "%MVN%" (
    echo ERROR: Maven not found at %MVN%
    echo Please run the mvnw.cmd once via PowerShell to bootstrap the wrapper.
    exit /b 1
)

"%MVN%" %*
endlocal
