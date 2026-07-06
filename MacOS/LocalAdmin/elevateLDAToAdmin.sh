#!/bin/bash
#Variables to set
ldaUserPrefix="lda-"
ldaUserSuffix=""
expirationTimeMin=60
expirationTimeSec=3600
bundleIdPrefix="com.jisccloud"


# Ensure script is run as root
if [[ $EUID -ne 0 ]]; then
    echo "This script must be run as root."
    exit 1
fi
scriptname="Elevate LDA to Admin"
logandmetadir="/Library/Logs/Microsoft/IntuneScripts/upgradeLDAToAdmin"
log="$logandmetadir/upgradeLDAToAdmin.log"

## Check if the log directory has been created and start logging
if [ -d $logandmetadir ]; then
    ## Already created
    echo "# $(date) | Log directory already exists - $logandmetadir"
else
    ## Creating Metadirectory
    echo "# $(date) | creating log directory - $logandmetadir"
    mkdir -p $logandmetadir
fi

# start logging

exec 1>> $log 2>&1

echo ""
echo "##############################################################"
echo "# $(date) | Starting $scriptname"
echo "############################################################"
echo ""

# Get the currently logged in user
currentUser=$(stat -f "%Su" /dev/console)

# Construct the LDA username
ldaUser="${ldaUserPrefix}${currentUser}${ldaUserSuffix}"

# Check if the LDA user exists
if id "$ldaUser" &>/dev/null; then
    # Add LDA user to admin group
    dseditgroup -o edit -a "$ldaUser" -t user admin
    echo "LDA account ($ldaUser) has been elevated to admin."
    # Display a Swift dialog message
    /usr/bin/osascript <<EOT
display dialog "LDA account ($ldaUser) has been elevated to admin for $expirationTimeMin minutes." buttons {"OK"} default button "OK" with title "LDA Elevated"
EOT
	# Create a receipt to make macOS think $bundleId is installed
	touch /Applications/$bundleId.LDA-Elevator.app
	touch /var/db/receipts/$bundleId.LDA-Elevator.bom
	touch /var/db/receipts/$bundleId.LDA-Elevator.plist
	echo "Created fake receipt for $bundleId.LDA-Elevator"

	# Create a LaunchDaemon to remove admin rights after $expirationTimeSec seconds
	plist="/Library/LaunchDaemons/$bundleId.lda.downgrade.$ldaUser.plist"
	cat <<EOF > "$plist"
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
<key>Label</key>
<string>$bundleId.lda.downgrade.$ldaUser</string>
<key>ProgramArguments</key>
<array>
	<string>/usr/sbin/dseditgroup</string>
	<string>-o</string>
	<string>edit</string>
	<string>-d</string>
	<string>$ldaUser</string>
	<string>-t</string>
	<string>user</string>
	<string>admin</string>
</array>
<key>StartInterval</key>
<integer>$expirationTimeSec</integer>
<key>RunAtLoad</key>
<true/>
<key>AbandonProcessGroup</key>
<true/>
</dict>
</plist>
EOF

	# Set permissions and load the LaunchDaemon
	chmod 644 "$plist"
	chown root:wheel "$plist"
	launchctl load "$plist"
else
    echo "LDA account ($ldaUser) does not exist."
    /usr/bin/osascript <<EOT
display dialog "LDA account ($ldaUser) does not exist." buttons {"OK"} default button "OK" with title "LDA Not Found"
EOT
    exit 2
fi
