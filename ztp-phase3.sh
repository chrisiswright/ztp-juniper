#!/bin/sh

PROD_VERSION="21.2R3.8"
REPO_SERVER="192.168.1.1"
CONFIG_LOC="/software/junos/"


SERIAL_NUMBER=$(/bin/sh -c "cli show chassis hardware | grep Chassis" | awk '{ print $2; }')
MODEL_NUMBER=$(/bin/sh -c "cli show chassis hardware | grep Chassis" | awk '{ print $3; }')
JUNOS_VERSION=$(/bin/sh -c "cli show version | grep Junos:" | awk '{ print $2 }')
HOST_NAME=$(/bin/sh -c "curl http://$REPO_SERVER$CONFIG_LOC$SERIAL_NUMBER.conf" | grep host-name | awk '{ print $4; }')

# If current Junos version does not match the required version, upgrade it.
if { [ "$JUNOS_VERSION" = "$PROD_VERSION" ]; }
then
     /usr/sbin/cli -c "request message all message \"ZTP-STATUS: $MODEL_NUMBER is running Junos $JUNOS_VERSION. Installing $SERIAL_NUMBER.conf now.\""

     # Load the staged configuration file for this router based on its serial number.
     /usr/sbin/cli -c "file copy http://$REPO_SERVER$CONFIG_LOC$SERIAL_NUMBER.conf /var/tmp/"
     /usr/sbin/cli -c "configure; delete; load set /var/tmp/$SERIAL_NUMBER.conf ; commit comment \"ZTP-STATUS: COMPLETE! Committing Configuration of $HOST_NAME\""

else
     #Not ready to install yet.
     /usr/sbin/cli -c "request message all message \"ZTP-STATUS: $MODEL_NUMBER is running Junos $JUNOS_VERSION. Will not apply the config until it's been upgraded.\""

fi
