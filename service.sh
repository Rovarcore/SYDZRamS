#!/system/bin/sh

#See the LICENSE file for license terms.

BB=/data/adb/magisk/busybox

exec 2>>/data/local/tmp/SYDZramS-service.log
set -x

# Wait until Android finishes booting
while [ "$(getprop sys.boot_completed)" != "1" ]; do
    sleep 1
done

MODDIR=${0%/*}
DESZRAM_FILE="$MODDIR/desired_zram_size_GB.txt"

if [ -f "$DESZRAM_FILE" ] && [ "$(cat $DESZRAM_FILE)" != "" ]; then

DESIRED_SIZE_IN_GB=$(cat $MODDIR/desired_zram_size_GB.txt)
NEW_SIZE=$("$BB" awk -v g="$DESIRED_SIZE_IN_GB" 'BEGIN { printf "%.0f", int(g * 1073741824) }')



# Short delay so OEM boot scripts finish
sleep 2
ZRAM_DEV="/dev/block/zram0"
ZRAM_SYS="/sys/block/zram0"

# Disable current swap and reset zram0
swapoff "$ZRAM_DEV" 2>/dev/null

if [ "$DESIRED_SIZE_IN_GB" != "0" ]; then
echo 1 > "$ZRAM_SYS/reset"

# Apply new size, format as swap, and re-enable
echo "$NEW_SIZE" > "$ZRAM_SYS/disksize"
mkswap "$ZRAM_DEV" >/dev/null
swapon "$ZRAM_DEV"
fi

fi
