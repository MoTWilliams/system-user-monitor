# Morgan Williams - mtw0067
# CSCE 3600.001
# Minor Assignment 2: Writing Bash Scripts
# A Bash script to monitor users logging in and out on a Cell machine

#!/bin/bash

# If user enters Ctrl+C to terminate, prompt them to re-enter to confirm
# termination. This allows them to cancel termination, if desired.
trap "confirm_exit" SIGINT

# Function to confirm termination of program and exit on second Ctrl+C
confirm_exit() {
    echo " (SIGINT) ignored. Enter Ctrl+C again to terminate the program."
    trap "echo ' Exiting...'; exit 0" SIGINT
}

# Lists the users currently in the system, along with their login times
show_current_users() {
    echo "Current users: "

    who | gawk -v host="$(hostname)" \
        '{print "  " $1 " logged in to " host " on " $3 " at " $4}'
}

# Lists the users that have logged in and out since last iteration
show_events() {
    # Store a timestamp for ten seconds ago, in epoch time for easy date
    # comparison
    old_epoch_time=$(date -d "10 seconds ago" +"%s")    
    
    # Retrieve recent login/logout times from the wtmp log. `-F` tells last to
    # print the full date/time for logout events, so that formatting is
    # consistent for all entries.
    last -F |  

    # Date/time conversion is handled in gawk since it cannot use the Bash
    # `date` command. The following links were referenced while writing the gawk
    # statement.
    #
    # https://www.gnu.org/software/gawk/manual/html_node/Definition-Syntax.html
    # https://www.gnu.org/software/gawk/manual/html_node/String-Functions.html
    # https://www.gnu.org/software/gawk/manual/html_node/Time-Functions.html

    # `-v` stores old_epoch_time in a variable that can be accessed by gawk
    gawk -v old_time="$old_epoch_time" '
        
        # Convert a month to a number
        function mo_to_num(month) {

            # Create an array of months, so they can be accessed by index. Array
            # indices in gawk begin at 1.
            months="Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec"
            split(months, mo_array, " ")
            
            # Get the number of the month
            for (i=1; i<=12; i++) {
                if (month==mo_array[i]) {
                    return i
                }
            }

            # In case the function fails
            return 0
        }

        # Convert time to epoch for comparison with old_epoch_time
        function to_epoch(yr, mo, day, time) {
            # Split HH:MM:SS into separate fields at the ":"
            split(time,hms,":")

            # Format imput for the mktime() function: YYYY MM DD HH MM SS
            time_to_convert=yr " " mo " " day " " hms[1] " " hms[2] " " hms[3]

            # Return the timestamp in epoch time
            return mktime(time_to_convert)
        }

        # The wtmp log ends with some blank lines and a line beginning with
        # "wtmp". The condition on this block excludes those lines from
        # processing.
        $1!="wtmp" && $1!="" {
            # Store the login timestamp. Login times in the wtmp log have year
            # in field $8, month at $5, day at $6, and HH:MM:SS time at $7.
            login_time=to_epoch($8, mo_to_num($5), $6, $7)

            # Store the logout timestamp, if it exists. Logout times are
            # displayed similarly to login times in wtmp in fields $14, $11,
            # $12, and $13, respectively. $9 is the field between login and
            # logout times in the wtmp log. It will contain the character "-" if
            # the user has logged out, and the word "still", if they are still
            # logged in.
            if ($9!="still") {
                logout_time=to_epoch($14, mo_to_num($11), $12, $13)
            }

            # If event occurred in the last ten seconds, output the username,
            # followed by the timestamp as it appears in the wtmp log and the
            # type of event (login/logout)
            if (login_time>=old_time)
                print $1 ": " $4, $5, $6, $7, $8,  "(login)"
            
            if (logout_time>=old_time)
                print $1 ": " $10, $11, $12, $13, $14, "(logout)"
        }
    ' |

    # Sort the results of the previous gawk statement first by year, then month,
    # day, and time
    sort -k6,6n -k3,3M -k4,4n -k5,5n |

    # Format output to match the example in the assignment document. Output is
    # formatted line-by-line
    gawk -v host="$(hostname)" '
        {
        # Store the username with ":" trimmed from the end
        username=gensub(/:/, "", 1, $1)

        # Store the type of event
        where=""

        if ($7=="(login)")
            where="in to"

        if ($7=="(logout)")
            where="out of"
        
        # Display the event in the log
        print username " logged " where, host
        }
    '
}

# Main

echo "Monitoring users logged in to $(hostname)"
show_current_users
echo "$(date)) Initial # users: $(who | wc -l)"

while true; do
    # Wait ten seconds
    sleep 10

    # Check status again
    show_events

    # Print the number of users currently logged into the system
    echo "$(date)) # users: $(who | wc -l)"
done
