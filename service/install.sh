#!/bin/sh

# TODO
# 1. This logic should be in the Makefiles. The program install should be in the
# program Makefile. The service/user install should be in the service
# Makefile.
# 2. Figure out how to make the user not a login user on Linux.

# Configure the shell to exit when an error occurs. This is not perfect
# but it should be close enough without resorting to a bunch of extra
# messy code that also would likely not be perfect.
set -e

OS=`uname -s`
SELF=`basename "$0"`

msg()
{
    echo $SELF: $*
}

fail()
{
    msg $* 1>&2
    exit 1
}

# Default parameters that can be set by arguments.
OP=install
BUILD_DIR=../ada/build
INSTALL_DIR='/usr/local'

for ARG in "$@"
do
    if [ "$ARG" = "uninstall" ] || [ "$ARG" = "-u" ] || [ "$ARG" = "--uninstall" ]
    then
        OP=uninstall
    elif [ "$ARG" = "install" ] || [ "$ARG" = "-i" ] || [ "$ARG" = "--install" ]
    then
        OP=install
    elif [ "$ARG" = "ada" ]
    then
        BUILD_DIR=../ada/build
    elif [ "$ARG" = "c" ]
    then
        BUILD_DIR=../c
    elif [ "${ARG#/}" != "$ARG" ]
    then
        # Matched slash at beginning, so it is an absolute path, meaning a
        # target install directory.
        INSTALL_DIR="$ARG"
    else
        fail unknown argument $ARG
    fi
done


# Don't prefix PGM/PGMD with the directory name. The directory names are:
# BUILD_DIR and INSTALL_DIR.
PGM=hwaet
PGMD="$PGM"d
DAEMON_NAME='Hostname Responder Daemon'
# DAEMON_USER is system specific: OpenBSD has an underscore prepended

installSystemdService()
(
    DAEMON_USER="$1"
    SVC="$PGMD.service"
    INSTALLED_SVC_DIR=/usr/lib/systemd/system
    if [ "$OP" = "install" ]
    then
        # Copy pre-built service file into the system directory.
        install -p -o root -g root -m u=rwx,g=rx,o=rx "$SVC" \
            "$INSTALLED_SVC_DIR"
        # Recognize the new service file
        systemctl daemon-reload
        systemctl enable "$SVC"
        systemctl start "$SVC"
        systemctl status "$SVC"
    else
        systemctl stop "$SVC" || exit
        systemctl disable "$SVC" || exit
        rm "$INSTALLED_SVC_DIR"/"$SVC" || exit
    fi
)

#########################
#
# Main script starts here
#
#########################

if [ `whoami` != 'root' ]
then
    fail You must be root to run this.
fi

case $OS in

    OpenBSD)
        DAEMON_USER="_$PGMD"
        if [ "$OP" = "install" ]
        then
            install -sp -o root -g bin "$BUILD_DIR"/$PGM $INSTALL_DIR/bin
            install -sp -o root -g bin "$BUILD_DIR"/$PGMD $INSTALL_DIR/sbin
            install -p -o root -g wheel -m a=rx $PGMD.rc.sh /etc/rc.d/$PGMD
            # The script will fail if the user is added when it already exists.
            # So, check if it exists first.
            if grep "$DAEMON_USER" /etc/passwd > /dev/null
            then
                echo User $DAEMON_USER already exists. Skipping user add.
            else
                useradd -g =uid -c "$DAEMON_NAME" -L daemon -d /var/empty -s \
                    /sbin/nologin "$DAEMON_USER"
            fi
            # 'rcctl enable' must be done before 'rcctl set'.
            echo Enabling $PGMD.
            rcctl enable $PGMD
            echo Setting user $DAEMON_USER for $PGMD.
            rcctl set $PGMD user $DAEMON_USER
            echo Starting $PGMD.
            rcctl start $PGMD
            echo Started $PGMD.
        else
            echo Stopping $PGMD.
            rcctl stop $PGMD
            echo Disabling $PGMD.
            rcctl disable $PGMD
            echo Removing $PGM programs.
            rm $INSTALL_DIR/bin/$PGM $INSTALL_DIR/sbin/$PGMD /etc/rc.d/$PGMD
            echo Deleting user $DAEMON_USER.
            userdel $DAEMON_USER
        fi
        ;;
        
    FreeBSD | NetBSD)
        fail Cannot install/uninstall on $OS. Please write this code.
        ;;
    
    # Mac
    Darwin)
        fail Cannot install/uninstall on $OS. Please write this code.
        # This won't work. It needs to be modified for Mac.
        if [ "$OP" = "install" ]
        then
            install -sp -o root -g bin "$BUILD_DIR"/$PGM $INSTALL_DIR/bin
            install -sp -o root -g bin "$BUILD_DIR"/$PGMD $INSTALL_DIR/sbin
            install -p -o root -g wheel -m a=rx $PGMD.rc.sh /etc/rc.d/$PGMD
            if grep -q $DAEMON_USER /etc/passwd
            then
                useradd -g =uid -c "$DAEMON_NAME" -L daemon -d /var/empty -s \
                    /sbin/nologin "$DAEMON_USER"
            fi
            rcctl set $PGMD user $DAEMON_USER
            rcctl enable $PGMD
            rcctl start $PGMD
        else
            rcctl stop $PGMD
            rcctl disable $PGMD
            rm $INSTALL_DIR/bin/$PGM $INSTALL_DIR/sbin/$PGMD /etc/rc.d/$PGMD
            userdel $DAEMON_USER
        fi
        ;;

    Linux)
        msg Recognized Linux. Will try systemd, rc, and SysVinit.
        DAEMON_USER="$PGMD"
        if [ "$OP" = "install" ]
        then
            install -sp -o root -g root "$BUILD_DIR"/$PGM $INSTALL_DIR/bin
            install -sp -o root -g root "$BUILD_DIR"/$PGMD $INSTALL_DIR/sbin
            # If no group is given, it should create a group for the user.
            useradd --comment "$DAEMON_NAME" --no-create-home \
                --home-dir /var/empty \
                --shell /sbin/nologin "$DAEMON_USER" 
        fi
        
        if type systemctl >/dev/null 2>&1
        then
            installSystemdService "$DAEMON_USER"
        elif type rcctl >/dev/null 2>&1
        then
            if [ "$OP" = "install" ]
            then
                install -p -o root -g wheel -m a=rx $PGMD.rc.sh /etc/rc.d/$PGMD
                rcctl set $PGMD user $DAEMON_USER
                rcctl enable $PGMD
                rcctl start $PGMD
            else
                rcctl stop $PGMD
                rcctl disable $PGMD
                rm /etc/rc.d/$PGMD
            fi
        elif [ -d /etc/init.d ] && type service >/dev/null
        then
            msg Recognized System V Init
            if [ "$OP" = "install" ]
            then
                msg Installing init.d script
                install -p -o root -g root -m u=rwx,g=rx,o=rx $PGMD.sysVinit \
                    /etc/init.d/$PGMD
                update-rc.d $PGMD defaults
                service $PGMD start
            else
                if [ -f /etc/init.d/$PGMD ]
                then
                    service $PGMD stop
                    msg Removing init.d script
                    update-rc.d $PGMD defaults-disabled
                    rm /etc/init.d/$PGMD
                else
                    msg Service already uninstalled.
                fi
            fi
        else
            fail Unrecognized Linux init system. Write me.
        fi
        
        if [ "$OP" = "uninstall" ]
        then
            if [ -f "$INSTALL_DIR/bin/$PGM" ]
            then
                rm "$INSTALL_DIR/bin/$PGM"
            else
                msg Client program already removed.
            fi

            if [ -f "$INSTALL_DIR/bin/$PGMD" ]
            then
                rm "$INSTALL_DIR/bin/$PGMD"
            else
                msg Daemon program already removed.
            fi

            if grep "$DAEMON_USER" /etc/passwd >/dev/null
            then
                userdel $DAEMON_USER
            else
                msg Daemon user already removed.
            fi
            # Remove mail spool file but not home directory. Doing this with
            # "userdel --remove" would remove the home directory also, but
            # it is a shared directory in this case. So don't do that.
            # Awk is needed rather than cut. Cut can use spaces or tabs as
            # delimiters but not both.
            MAIL_DIR=`grep '^MAIL_DIR' /etc/login.defs | awk '{print $2}'`
            MAIL_SPOOL="$MAIL_DIR/$DAEMON_USER"
            if [ -f "$MAIL_SPOOL" ]
            then
                rm "$MAIL_SPOOL"
            else
                msg Daemon mail spool file already removed.
            fi
        fi
        ;;
        
    *Win* | *win*)
        # Scoop could be used here.
        fail $OS, seriously? Stop being a looser. Get a real OS: http://getfedora.org.
        ;;

    *)
        fail Unknown OS: $OS
        ;;
esac
