#!/usr/bin/env bash
exec /home/omar/programming/godot/Godot_v4.7.2-stable_linux.x86_64 --rendering-driver opengl3 --path "$(dirname "$0")" "$@"
