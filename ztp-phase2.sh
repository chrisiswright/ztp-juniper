#!/bin/sh

PROD_VERSION="21.2R3.8"
REPO_SERVER="192.168.1.1"
CONFIG_LOC="/software/junos/"
JUNOS_IMAGE_LOC="/upgrades/junos/"
SYSLOG_SERVER="10.0.0.1"

SERIAL_NUMBER=$(/bin/sh -c "cli show chassis hardware | grep Chassis" | awk '{ print $2; }')
MODEL_NUMBER=$(/bin/sh -c "cli show chassis hardware | grep Chassis" | awk '{ print $3; }')
JUNOS_VERSION=$(/bin/sh -c "cli show version | grep Junos:" | awk '{ print $2 }')
HOST_NAME=$(/bin/sh -c "curl http://$REPO_SERVER$CONFIG_LOC$SERIAL_NUMBER.conf" | grep host-name | awk '{ print $4; }')


# If the proper version of Junos is already running, stop this process from running.
if [ "$JUNOS_VERSION" = "$PROD_VERSION" ]; then
     /usr/sbin/cli -c "configure ;
     deactivate event-options generate-event ztp-phase2 ;
     activate event-options generate-event ztp-phase3 ;
     set system host-name ZTP-PHASE-2 ;
     set system syslog host $SYSLOG_SERVER log-prefix ZTP-PHASE-2 ;
     commit comment \"Verified running Junos version $PROD_VERSION. Deactivating ztp-phase2, activating ztp-phase3.\""

# If current Junos version does not match the required version, upgrade it.
elif [ "$MODEL_NUMBER" = "ACX1100" ] || [ "$MODEL_NUMBER" = "ACX2200" ] || [ "$MODEL_NUMBER" = "ACX4000" ] && [ "$JUNOS_VERSION" != "$PROD_VERSION" ]; then
     /usr/sbin/cli -c "configure ;
     set system host-name ZTP-PHASE-2 ;
     set system syslog host $SYSLOG_SERVER log-prefix ZTP-PHASE-2 ;
     commit comment \"Starting Phase 2.\"" ;

     /usr/sbin/cli -c "request message all message \"ZTP-STATUS: $MODEL_NUMBER Junos Version is $JUNOS_VERSION (should be $PROD_VERSION). Upgrading/downgrading Junos. This will take 30 minutes.\" ;
     request message all message \"Initiating installation of http://$REPO_SERVER$JUNOS_IMAGE_LOCjinstall-ppc-$PROD_VERSION-signed.tgz.\" ;
     request system software add no-validate reboot http://$REPO_SERVER$JUNOS_IMAGE_LOCjinstall-ppc-$PROD_VERSION-signed.tgz"

elif [ "$MODEL_NUMBER" = "ACX710" ] && [ "$JUNOS_VERSION" != "$PROD_VERSION" ]; then
     /usr/sbin/cli -c "configure ;
     set system host-name ZTP-PHASE-2 ;
     set system syslog host $SYSLOG_SERVER log-prefix ZTP-PHASE-2 ;
     commit comment \"Starting Phase 2.\"" ;

     /usr/sbin/cli -c "request message all message \"ZTP-STATUS: $MODEL_NUMBER Junos Version is $JUNOS_VERSION (should be $PROD_VERSION). Upgrading/downgrading Junos. This will take 30 minutes.\" ;
     request message all message \"Initiating installation of http://$REPO_SERVER$JUNOS_IMAGE_LOCjunos-install-acx-arm-64-$PROD_VERSION.tgz.\" ;
     request system software add no-validate reboot http://$REPO_SERVER$JUNOS_IMAGE_LOCjunos-install-acx-arm-64-$PROD_VERSION.tgz"

elif [ "$MODEL_NUMBER" = "MX204" ] && [ "$JUNOS_VERSION" != "$PROD_VERSION" ]; then
     /usr/sbin/cli -c "configure ;
     set system host-name ZTP-PHASE-2 ;
     set system syslog host $SYSLOG_SERVER log-prefix ZTP-PHASE-2 ;
     commit comment \"Starting Phase 2.\"" ;

     /usr/sbin/cli -c "request message all message \"ZTP-STATUS: $MODEL_NUMBER Junos Version is $JUNOS_VERSION (should be $PROD_VERSION). Upgrading/downgrading Junos. This will take 30 minutes.\" ;
     request message all message \"Initiating installation of http://$REPO_SERVER$JUNOS_IMAGE_LOCjunos-vmhost-install-mx-x86-64-$PROD_VERSION.tgz.\" ;
     request system software add no-validate reboot http://$REPO_SERVER$JUNOS_IMAGE_LOCjunos-vmhost-install-mx-x86-64-$PROD_VERSION.tgz"

elif [ "$MODEL_NUMBER" = "EX4600" ] && [ "$JUNOS_VERSION" != "$PROD_VERSION" ]; then
     /usr/sbin/cli -c "configure ;
     set system host-name ZTP-PHASE-2 ;
     set system syslog host $SYSLOG_SERVER log-prefix ZTP-PHASE-2 ;
     commit comment \"Starting Phase 2.\"" ;

     /usr/sbin/cli -c "request message all message \"ZTP-STATUS: $MODEL_NUMBER Junos Version is $JUNOS_VERSION (should be $PROD_VERSION). Upgrading/downgrading Junos. This will take 30 minutes.\" ;
     request message all message \"Initiating installation of http://$REPO_SERVER$JUNOS_IMAGE_LOCjinstall-host-ex-4600-$PROD_VERSION-signed.tgz.\" ;
     request system software add no-validate reboot http://$REPO_SERVER$JUNOS_IMAGE_LOCjinstall-host-ex-4600-$PROD_VERSION-signed.tgz"

elif [ "$MODEL_NUMBER" = "QFX5120" ] || [ "$MODEL_NUMBER" = "QFX5200" ] && [ "$JUNOS_VERSION" != "$PROD_VERSION" ]; then
     /usr/sbin/cli -c "configure ;
     set system host-name ZTP-PHASE-2 ;
     set system syslog host $SYSLOG_SERVER log-prefix ZTP-PHASE-2 ;
     commit comment \"Starting Phase 2.\"" ;

     /usr/sbin/cli -c "request message all message \"ZTP-STATUS: $MODEL_NUMBER Junos Version is $JUNOS_VERSION (should be $PROD_VERSION). Upgrading/downgrading Junos. This will take 30 minutes.\" ;
     request message all message \"Initiating installation of http://$REPO_SERVER$JUNOS_IMAGE_LOCjinstall-host-qfx-5e-x86-64-$PROD_VERSION-secure-signed.tgz.\" ;
     request system software add no-validate reboot http://$REPO_SERVER$JUNOS_IMAGE_LOCjinstall-host-qfx-5e-x86-64-$PROD_VERSION-secure-signed.tgz"

else
    /usr/sbin/cli -c "request message all message \"ZTP-STATUS: Phase2 skipped step 2 of 2. No conditions met\""
fi

