#!/system/bin/sh

#See the LICENSE file for license terms.

exec 2>>/data/local/tmp/SYDZramS-action.log
set -x

MODDIR=${0%/*}
SESSION=1
COUNTER=0

TRUNC_MEM=$(awk '/^MemTotal:/ {printf "%d", $2 / 1048576; exit}' /proc/meminfo)

while [ "$SESSION" != "0" ];
do

clear

echo "   §§§§§  SYDZram: Set Your Desired Zram  §§§§§"
echo ""
echo "                      MENU"
echo "Press VOL_UP to confirm selection"
echo "Press VOL_DOWN to increase amount by 0.5 GB"
echo ""
echo "Which is the size you want to assign to zram?"
echo ""
echo "Actual choice = $COUNTER GB"

EVENT=$(timeout 20s getevent -qlc 1 &)
wait
PRESSED_KEY=$(echo "$EVENT" | awk 'NR==1 {print $3; exit}')

case "$PRESSED_KEY" in

KEY_VOLUMEUP)
sleep 0.2
echo ""
echo "Your choice is $COUNTER GB"
echo ""
echo "Confirm by pressing VOL_UP"
echo "Abort by pressing VOL_DOWN"
echo ""
EVENT=$(timeout 20s getevent -qlc 1 &)
wait
PRESSED_KEY=$(echo "$EVENT" | awk 'NR==1 {print $3; exit}')

if [ "$PRESSED_KEY" = "KEY_VOLUMEUP" ]; then

echo "CONFIRMED"
echo "Setting desired zram size"
echo ""
echo "$COUNTER" > "$MODDIR/desired_zram_size_GB.txt"
echo "New size set"
echo "Reboot to apply new zram size"

break

fi

echo "ABORTED"
break

;;

KEY_VOLUMEDOWN)
COUNTER=$(echo "scale=1; ($COUNTER + 0.5)/1" | bc)
;;

"")
echo "No input received, timed out"
break
;;

*)
;;
esac

if [ $(echo "$COUNTER > $TRUNC_MEM" | bc) -eq 1 ]; then
COUNTER=0
fi

sleep 0.2
done

exit 0
