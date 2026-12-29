#!/bin/ksh

daemon="/usr/local/sbin/hwaetd"
daemon_user="_hwaetd"

. /etc/rc.d/rc.subr

# Must tell it to background because it doesn't fork.
rc_bg=YES
rc_reload=NO

rc_start()
{
  rc_exec "${daemon} 2>&1 | logger -t hwaetd -p daemon.info"
}

rc_cmd $1
