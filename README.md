# Wiring package for Raspberry Pi
Ubuntu provides wiringpi 2.50, this is out of date for the Raspberry Pi 4.

## Instructions
Build with the package script
```
$ ./package.sh
Cloning into 'clone'...
...
ar: creating wiringpi_2.60-e9821ab_arm64.deb
```
The default build is repackaged when creating arm64 version as architecture was marked as armhf.
```
$ ldd /usr/bin/gpio
        linux-vdso.so.1 (0x0000ffff8e15e000)
        libwiringPi.so => /lib/libwiringPi.so (0x0000ffff8e0f0000)
        libwiringPiDev.so => /lib/libwiringPiDev.so (0x0000ffff8e0d7000)
        libpthread.so.0 => /lib/aarch64-linux-gnu/libpthread.so.0 (0x0000ffff8e0a7000)
        librt.so.1 => /lib/aarch64-linux-gnu/librt.so.1 (0x0000ffff8e08f000)
        libm.so.6 => /lib/aarch64-linux-gnu/libm.so.6 (0x0000ffff8dfe4000)
        libcrypt.so.1 => /lib/aarch64-linux-gnu/libcrypt.so.1 (0x0000ffff8df9b000)
        libc.so.6 => /lib/aarch64-linux-gnu/libc.so.6 (0x0000ffff8de28000)
        /lib/ld-linux-aarch64.so.1 (0x0000ffff8e12e000)
```
