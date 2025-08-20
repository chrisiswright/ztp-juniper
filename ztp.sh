#!/bin/sh
PROD_VERSION="21.2R3.8"
REPO_SERVER="192.168.1.1"
CONFIG_LOC="/software/junos/"
JUNOS_IMAGE_LOC="/upgrades/junos/"

SERIAL_NUMBER=$(/bin/sh -c "cli show chassis hardware | grep Chassis" | awk '{ print $2; }')
MODEL_NUMBER=$(/bin/sh -c "cli show chassis hardware | grep Chassis" | awk '{ print $3; }')
JUNOS_VERSION=$(/bin/sh -c "cli show version | grep Junos:" | awk '{ print $2 }')
HOST_NAME=$(/bin/sh -c "curl http://$REPO_SERVER$CONFIG_LOC$SERIAL_NUMBER.conf" | grep host-name | awk '{ print $4; }')

# If current Junos version does not match the required version, upgrade it.
if { [ "$MODEL_NUMBER" = "ACX1100" ] || [ "$MODEL_NUMBER" = "ACX2200" ] || [ "$MODEL_NUMBER" = "ACX4000" ]; } && [ "$JUNOS_VERSION" != "$PROD_VERSION" ];
then
     /usr/sbin/cli -c "request message all message \"ZTP-STATUS - $MODEL_NUMBER Junos Version is $JUNOS_VERSION (should be $PROD_VERSION). Needs upgrading/downgrading.\""
#     /usr/sbin/cli -c "request system software add no-validate reboot http://$REPO_SERVER$JUNOS_IMAGE_LOCjinstall-ppc-$PROD_VERSION-signed.tgz"
else
     /usr/sbin/cli -c "request message all message \"ZTP-STATUS - $MODEL_NUMBER is running Junos $JUNOS_VERSION. No upgrade needed.\""
fi

# Load the staged configuration file for this router based on its serial number.
     /usr/sbin/cli -c "configure; delete; load set http://$REPO_SERVER$CONFIG_LOC$SERIAL_NUMBER.conf"


# Commit the configuration.
     /usr/sbin/cli -c "configure; commit comment \"ZTP-STATUS_COMPLETE - Committing Configuration of $HOST_NAME <--If that says anything besides the intended host name then something went wrong! If this message repeats every minute, the config file is failing to commit and needs to be corrected.\""


# Use 'load replace' instead of 'load set' in the above command if your configuration file is hierarchical.

