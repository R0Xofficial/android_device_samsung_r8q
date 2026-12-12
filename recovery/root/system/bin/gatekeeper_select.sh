#!/system/bin/sh
# Pick the gatekeeper that matches the installed ROM:
#   One UI enrolls the lock screen credential through the QTI gatekeeper,
#   AOSP based ROMs go through Samsung's mdfpp gatekeeper.
TAG="gatekeeper_select"
M=/tmp/gksel
GK=mdfpp

mkdir -p $M
if mount -o ro /dev/block/mapper/system $M; then
    grep -q '^ro.build.version.oneui=' $M/system/build.prop && GK=qti
    umount $M
fi

if [ "$GK" = "qti" ]; then
    # The QTI path expects the stock vendor release, not the recovery's fake one
    if mount -o ro /dev/block/mapper/vendor $M; then
        REL=$(grep '^ro.vendor.build.version.release=' $M/build.prop | cut -d= -f2)
        umount $M
        [ -n "$REL" ] && resetprop ro.build.version.release "$REL"
    fi
fi

log -t "$TAG" "selected gatekeeper: $GK"
setprop recovery.gatekeeper $GK
