#!/bin/bash
#
# Gradle start up script for UN*X
#
# Important for running:
# (1) You need a POSIX-compliant shell. If your /bin/sh is not POSIX compliant, you can set the GRADLE_SHELL environment variable to point to a POSIX compliant shell.
# (2) You need a JDK installed. The script will try to find it via JAVA_HOME, the `java` command in PATH, or standard install locations.
# (3) You may need to set GRADLE_OPTS, JAVA_OPTS, or JAVA_HOME in your environment.

# Use the maximum available, or set MAX_FD != -1 to use that value.
MAX_FD="maximum"

# For Cygwin, ensure paths are in UNIX format before anything is touched
cygwin=false
msys=false
darwin=false
case "$(uname -s)" in
  CYGWIN*) cygwin=true ;;
  MINGW*) msys=true ;;
  Darwin*) darwin=true ;;
esac

# Determine the Java command to use to start the JVM
if [ -n "$JAVA_HOME" ] ; then
    if [ -x "$JAVA_HOME/jre/sh/java" ] ; then
        JAVACMD="$JAVA_HOME/jre/sh/java"
    else
        JAVACMD="$JAVA_HOME/bin/java"
    fi
    if [ ! -x "$JAVACMD" ] ; then
        die "ERROR: JAVA_HOME is set to an invalid directory: $JAVA_HOME\nPlease set the JAVA_HOME variable in your environment to match the location of your Java installation."
    fi
else
    JAVACMD="java"
    which java >/dev/null 2>&1 || die "ERROR: JAVA_HOME is not set and no 'java' command could be found in your PATH.\nPlease set the JAVA_HOME variable in your environment to match the location of your Java installation."
fi

# Determine the script location
SOURCE="${BASH_SOURCE[0]}"
while [ -h "$SOURCE" ]; do
    DIR="$( cd -P "$( dirname "$SOURCE" )" && pwd )"
    SOURCE="$(readlink "$SOURCE")"
    [[ $SOURCE != /* ]] && SOURCE="$DIR/$SOURCE"
done
DIR="$( cd -P "$( dirname "$SOURCE" )" && pwd )"
APP_HOME="$DIR"

# Add default JVM options here. You can also use JAVA_OPTS and GRADLE_OPTS to pass JVM options to this script.
# Use array to avoid quoting issues
DEFAULT_JVM_OPTS=("-Xmx64m" "-Xms64m")

# Use the wrapper jar
CLASSPATH="$APP_HOME/gradle/wrapper/gradle-wrapper.jar"

# Determine the main class
MAIN_CLASS="org.gradle.wrapper.GradleWrapperMain"

# Execute Gradle
exec "$JAVACMD" "${DEFAULT_JVM_OPTS[@]}" $JAVA_OPTS $GRADLE_OPTS -classpath "$CLASSPATH" $MAIN_CLASS "$@"