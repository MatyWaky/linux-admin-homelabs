#!/bin/bash

shopt -s nullglob

for archive in *_????-??-??.zip; do
	hostname="${archive%_????-??-??.zip}"
	destination="archive/$hostname"

	mkdir -p "$destination" || continue

	if unzip -q "$archive" -d "$destination"; then
		echo "[$hostname] Extracted successfully."
	else
		echo "[$hostname] ERROR: Extraction failed."
	fi
done

