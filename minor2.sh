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
show_events() {
    old_epoch_time=$(date -d "10 seconds ago" +"%s")

    # `date` Bash command doesn't work in `gawk`, so the conversion must be done
    # in gawk

    # https://www.gnu.org/software/gawk/manual/html_node/Definition-Syntax.html
    # https://www.gnu.org/software/gawk/manual/html_node/String-Functions.html
    # https://www.gnu.org/software/gawk/manual/html_node/Time-Functions.html
    last -F --since "9 hours ago" | 
    gawk -v old_time="$old_epoch_time" '
        # Convert a month to a number
        function mo_to_num(month) {
#            print "DEBUG: Month to convert: " month

            # Create an array of months, so they can be accessed by index
            months="Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec"
            split(months, mo_array, " ")
            
            # Get the number of the month
            for (i=1; i<=12; i++) {
                if (month==mo_array[i]) {
#                    print "DEBUG: Converted month: " i
                    return i
                }
            }

            # In case the function fails
            return 0
        }

        # Convert time to epoch (seconds since midnight 1-1-1970)
        function to_epoch(yr, mo, day, time) {
            split(time,hms,":")
#            print "DEBUG: yr=" yr " mo=" mo " day=" day " time=" hms[1] ":" hms[2] ":" hms[3]
            time_to_convert=yr " " mo " " day " " hms[1] " " hms[2] " " hms[3]
#            print "DEBUG: time_to_convert=" time_to_convert
            return mktime(time_to_convert)
        }

        $1!="wtmp" && $1!="" {
#            print "DEBUG: Login time to convert: " $8, mo_to_num($5), $6, $7
            login_time=to_epoch($8, mo_to_num($5), $6, $7)
            if ($9!="still") {
#                print "DEBUG: Logout time to convert: " $14, mo_to_num($11), $12, $13
                logout_time=to_epoch($14, mo_to_num($11), $12, $13)
            }

#            print "DEBUG:  User: " $1 "  login: " login_time "  logout: " logout_time "  threshold: " old_time
#            print ""

            if (login_time>=old_time)
                print $1 ": " $4, $5, $6, $7, $8,  "(login)"
            
            if ($9!="still" && logout_time>=old_time)
#            if ($9!="still")
                print $1 ": " $10, $11, $12, $13, $14, "(logout)"
        }
    ' |
    sort -k6,6n -k3,3M -k4,4n -k5,5n |
    gawk -v host="$(hostname)" '
        {
        username=gensub(/:/, "", 1, $1)
        where=""

        if ($7=="(login)")
            where="in to"

        if ($7=="(logout)")
            where="out of"
        
        print username " logged " where, host
        }
    '
}

# Main

echo "Monitoring users logged in to `hostname`"
echo "`date`) Initial # users: `who | wc -l`"

while true; do
    sleep 10
    show_events

    # Print the number of users currently logged into the system
    echo "`date`) # users: `who | wc -l`"
done
