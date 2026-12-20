#!/bin/bash
quotes=(
    "If it works, don't touch it"
    "Keep It Simple Stupid"
    "There is no place like home"
    "Code hard or go home"
    "Silence is golden packet loss is worse"
    "Stay calm and read the man page"
    "Less bloat more speed"
    "Coffee to code converter"
    "Unix is simple it just takes a genius"
)
echo "${quotes[$RANDOM % ${#quotes[@]}]}"
