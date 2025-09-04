#!/bin/bash

SINK_ANALOG="alsa_output.pci-0000_00_1f.3.analog-stereo"
SINK_USB="alsa_output.usb-C-Media_Electronics_Inc._USB_Audio_Device-00.analog-stereo"

CURRENT_SINK=$(pactl info | grep "Default Sink" | awk '{print $3}')

if ! pactl list sinks | grep -q "$SINK_ANALOG"; then
    echo "Error: Analog sink '$SINK_ANALOG' not found. Check 'pactl list sinks'."
    exit 1
fi
if ! pactl list sinks | grep -q "$SINK_USB"; then
    echo "Error: USB sink '$SINK_USB' not found. Check 'pactl list sinks'."
    exit 1
fi

if [ "$CURRENT_SINK" = "$SINK_ANALOG" ]; then
    pactl set-default-sink "$SINK_USB"
    echo "Switched to USB Audio (Unitek Y-247A)"
else
    pactl set-default-sink "$SINK_ANALOG"
    echo "Switched to Built-in Audio Analog Stereo"
fi

NEW_SINK=$(pactl info | grep 'Default Sink' | awk '{print $3}')
SINK_INPUTS=$(pactl list sink-inputs | grep "Sink Input" | awk '{print $3}' | sed 's/#//')
if [ -n "$SINK_INPUTS" ]; then
    for stream in $SINK_INPUTS; do
        if pactl list sink-inputs | grep -q "Sink Input #$stream"; then
            pactl move-sink-input "$stream" "$NEW_SINK"
            if [ $? -eq 0 ]; then
                echo "Moved stream $stream to $NEW_SINK"
            else
                echo "Failed to move stream $stream (error occurred)"
            fi
        else
            echo "Stream $stream no longer exists, skipping"
        fi
    done
else
    echo "No active audio streams to move"
fi
