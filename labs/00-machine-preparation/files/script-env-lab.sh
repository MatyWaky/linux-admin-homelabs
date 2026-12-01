#!/bin/bash

if [ "$LABENV" = "LAB" ]; then
	echo "Variable is set to LAB"
elif [ "$LABENV" = "PROD" ]; then
	echo "Variable is set to PROD"
fi
