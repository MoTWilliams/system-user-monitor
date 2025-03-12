# Morgan Williams - mtw0067
# CSCE 3600.001
# Minor Assignment 2: Writing Bash Scripts
# A Bash script to monitor users logging in and out on a Cell machine

#!/bin/bash

# If user enters Ctrl+C to terminate, prompt them to re-enter to confirm
# termination.
trap "confirm_exit" SIGINT

# Function to confirm termination of program and exit on second Ctrl+C
confirm_exit() {
    echo " (SIGINT) ignored. Enter Ctrl+C again to terminate the program."
    trap "echo ' Exiting...'; exit 0" SIGINT
}

# Prints the users that have logged in and out since last iteration
show_current_users() {
    # Store the list of current users as a single string, separated my newlines.
    # Items in the string must be sorted to use the `comm` command later on.
    curr_users=$(who | gawk '{ print $1, $3, $4 }' | sort -k1)
    
    # Assign the value if curr_users to old_users if old_users is empty. This
    # is to initialize old_users in the first iteration. Double quotes ensure
    # that newlines are preserved during assignment.
    if [ -z "$old_users" ]; then
        old_users="$curr_users"
    fi
    
    log_outs=$(comm -23 <(echo "$old_users") <(echo "$curr_users"))

    if [ -n "$log_outs" ]; then
        echo "$log_outs" | gawk '{ print $1 " logged out of " $(hostname) }'
    fi

    log_ins=$(comm -13 <(echo "$old_users") <(echo "$curr_users"))

    if [ -n "$log_ins" ]; then
        echo "$log_ins" | gawk '{ print $1 " logged in to " $(hostname) }'
    fi

    # Wait ten seconds
    sleep 10

    # Store the current users in a variable for comparison in the next iteration
    old_users="$curr_users" 
}

# Main
echo "Monitoring users logged in to `hostname`"
echo "`date`) Initial # users: `who | wc -l`"

while true; do
    show_current_users

    # Print the number of users currently logged into the system
    echo "`date`) # users: `who | wc -l`"
done
