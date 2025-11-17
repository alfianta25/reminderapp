#!/bin/bash
# Set Java 21 runtime with Java 17 project compatibility
export JAVA_HOME=~/java/jdk-21.0.1.jdk/Contents/Home
export PATH=$JAVA_HOME/bin:$PATH
echo "Java 21 runtime with Java 17 compatibility + core library desugaring"
java -version