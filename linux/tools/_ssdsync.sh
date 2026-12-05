#!/bin/bash

#
# Sync /home across drives
#

BKPPART=sda5
MNTPART=/tmp/${BKPPART}


RED='\033[1;31m'
GREEN='\033[1;32m'
NC='\033[0m' # No Color

function print()
{
    color=$1
    text=$2
    printf "${color}${text}${NC}\n"
}


# ------------------------------------------------------------------------

if [ "$EUID" -ne 0 ]
  then echo "Must run as root"
  exit 1
fi

dmres=`/usr/sbin/dmraid -s -s`
retval=$?
if [[ $? != 0 || ! $dmres =~ "status : ok" ]]; then
  print "${RED}" "FAIL WITH: ${retval}\n${dmres}\n"
  exit 1
fi
echo "Last successful run:"
ls -l "$0"


mkdir ${MNTPART} || exit 1
mount -t auto /dev/${BKPPART} ${MNTPART} || exit 1
if [ ! -d "${MNTPART}/home" ]; then
  echo "${MNTPART}/home does not exist."
  exit 1
fi

rsync -avzuxHAX --delete /home/ ${MNTPART}/home/

umount ${MNTPART}

# timestamp last good run
if [ -f "$0" ]; then
  touch "$0"
  ls -l "$0"
  echo "Done"
fi
