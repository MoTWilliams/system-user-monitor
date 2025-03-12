# Morgan Williams - mtw0067
# CSCE 3600.001
# Minor Assignment 2: Writing Bash Scripts
# A Bash script to monitor users logging in and out of a Cell machine

# `who | wc -l` returns the number of users currently logged in

#!/bin/bash

# If user enters Ctrl+C to terminate, prompt them to re-enter to confirm
# termination.
trap "confirm_exit" SIGINT

# Function to confirm termination of program
confirm_exit() {
    echo " (SIGINT) ignored. Enter Ctrl+C again to terminate the program."
    trap "echo ' Exiting...'; exit 0" SIGINT
}

echo "Press Ctrl+C to terminate."

while true; do
    sleep 1
done

echo "You did it!"