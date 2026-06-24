#!/bin/sh -e
#
#  Copyright 2020, Roger Brown
#
#  This file is part of rhubarb pi.
#
#  This program is free software: you can redistribute it and/or modify it
#  under the terms of the GNU General Public License as published by the
#  Free Software Foundation, either version 3 of the License, or (at your
#  option) any later version.
# 
#  This program is distributed in the hope that it will be useful, but WITHOUT
#  ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or
#  FITNESS FOR A PARTICULAR PURPOSE.  See the GNU General Public License for
#  more details.
#
#  You should have received a copy of the GNU General Public License
#  along with this program.  If not, see <http://www.gnu.org/licenses/>
#
# $Id: package.sh 23 2021-01-19 23:03:21Z rhubarb-geek-nz $
#

cleanup()
{
	rm -rf control control.tar.* data data.tar.* debian-binary clone
}

controlValue()
{
	while read N M
	do
		if test "$N" = "$1"
		then
			echo "$M"
		fi
	done < control/control
}

gitVers()
{
	set -e
	cd clone
	git rev-parse --short HEAD
}

cleanup

trap cleanup 0

git clone https://github.com/WiringPi/WiringPi.git clone

(
	set -e
	cd clone
	WIRINGPI_SUDO=do-not-do-this ./build debian
)

find clone -name "*.deb" | while read N
do
	ar t "$N" | while read M
	do
		case "$M" in
			control.tar.xz )
				mkdir control
				ar p "$N" "$M" | (
					cd control
					tar xfJ -
				)
				;;
			debian-binary | data.tar.xz )
				ar x  "$N" "$M" 
				;;
			* )
				;;
		esac
	done
done

# update both architecture and version

ORIG_ARCH=`controlValue Architecture:`
ORIG_VERS=`controlValue Version:`
ORIG_NAME=`controlValue Package:`
DPKG_ARCH=`dpkg --print-architecture`
DATE_VERS=`gitVers`
DPKG_VERS="$ORIG_VERS-$DATE_VERS"

if test "$DPKG_ARCH" != "$ORIG_ARCH"
then
	sed "s/Architecture: $ORIG_ARCH/Architecture: $DPKG_ARCH/" < control/control > control/control.arch
	mv control/control.arch control/control
fi

sed "s/Version: $ORIG_VERS/Version: $DPKG_VERS/" < control/control > control/control.vers
mv control/control.vers control/control

cat control/control

(
	cd control
	 tar --owner=0 --group=0 --create --xz --file - . 
) > control.tar.xz

ar r "$ORIG_NAME"_"$DPKG_VERS"_"$DPKG_ARCH".deb debian-binary control.tar.* data.tar.*
