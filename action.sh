#!/system/bin/sh

#See the LICENSE file for license terms.

exec 2>>/data/local/tmp/SYDZramS-action.log
set -x

BB=/data/adb/magisk/busybox
MODDIR=${0%/*}
SESSION=1
COUNTER=0

GREEN='\033[1;32m'
YELLOW='\033[1;33m'
RED='\033[1;31m'
RESET='\033[0m'

TRUNC_MEM=$("$BB" awk '/^MemTotal:/ {printf "%d", $2 / 1048576; exit}' /proc/meminfo)

while [ "$SESSION" != "0" ];
do

clear

echo " §§§§§  SYDZramS: Set Your Desired Zram  §§§§§"
echo ""
echo "                     MENU"
echo ""
printf "Press ${YELLOW}VOL_UP${RESET} to confirm selection\n"
printf "Press ${YELLOW}VOL_DOWN${RESET} to increase amount by 0.5 GB\n"
echo ""
echo "Which is the size you want to assign to zram?"
echo ""
printf "Actual choice = ${GREEN}%s GB${RESET}\n" "$COUNTER"

EVENT=$(timeout 20s getevent -qlc 1 &)
wait
PRESSED_KEY=$(echo "$EVENT" | "$BB" awk 'NR==1 {print $3; exit}')

case "$PRESSED_KEY" in

KEY_VOLUMEUP)
sleep 0.2
echo ""
printf "Your choice is ${GREEN}%s GB${RESET}\n" "$COUNTER"
echo ""
printf "Confirm by pressing ${YELLOW}VOL_UP${RESET}\n"
printf "Abort by pressing ${YELLOW}VOL_DOWN${RESET}\n"
echo ""
EVENT=$(timeout 20s getevent -qlc 1 &)
wait
PRESSED_KEY=$(echo "$EVENT" | "$BB" awk 'NR==1 {print $3; exit}')

if [ "$PRESSED_KEY" = "KEY_VOLUMEUP" ]; then

printf "${GREEN}CONFIRMED${RESET}\n"
echo "Setting desired zram size..."
echo ""
echo "$COUNTER" > "$MODDIR/desired_zram_size_GB.txt"
printf "${GREEN}New size set${RESET}\n"
echo "Reboot to apply new zram size"

break

fi

printf "${RED}Aborted${RESET}\n"

break

;;

KEY_VOLUMEDOWN)
COUNTER=$("$BB" awk -v c="$COUNTER" 'BEGIN { printf "%.1f", c + 0.5 }')
;;

"")
echo "No input received, timed out"
break
;;

*)
;;
esac

if "$BB" awk -v c="$COUNTER" -v m="$TRUNC_MEM" 'BEGIN { exit !(c > m) }'; then
COUNTER=0
fi

sleep 0.2
done

exit 0
