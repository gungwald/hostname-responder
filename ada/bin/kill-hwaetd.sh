#!/bin/sh
kill `ps | sed -En 's/^ *([[:digit:]]+) .*hwaetd$/\1/gp'`
