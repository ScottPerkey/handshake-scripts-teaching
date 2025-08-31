#!/bin/bash
set -x

destination="/home/kali/Desktop/files"

for file in *.pcap; do
    # Check if the file is readable by tshark
    if tshark -v -r "$file" >/dev/null 2>&1; then
        # Extract EAPOL packets
        eapol_packets=$(tshark -r "$file" -Y "eapol")

        # Get the number of EAPOL messages
        num_messages=$(echo "$eapol_packets" | grep -o "Message [0-9]* of 4" | sort -u | wc -l)
        
        # Check for corrupt files and messages (assuming they have byte packets larger than 262144)
        if [ $num_messages -gt 3 ]; then
            mv "$file" "$destination"
            echo "Moved file: $file with $num_messages EAPOL messages"
        fi
    else
        echo "Error reading file: $file"
    fi
done

