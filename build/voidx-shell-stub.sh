#!/bin/bash
# VoidX OS Shell — temporary stub until Rust compositor is ready
# Shows a branded welcome and drops to bash

clear
cat << 'BANNER'

 ██╗   ██╗ ██████╗ ██╗██████╗ ██╗  ██╗
 ██║   ██║██╔═══██╗██║██╔══██╗╚██╗██╔╝
 ╚██╗ ██╔╝██║   ██║██║██║  ██║ ██╔██╗
  ╚████╔╝ ╚██████╔╝██║██████╔╝██╔╝ ██╗
   ╚═══╝   ╚═════╝ ╚═╝╚═════╝╚═╝  ╚═╝

  One OS. Every App. No Limits.
  Version: 0.1.0-dev

  Desktop shell is not yet built.
  Run:  install-voidx    to install VoidX OS to this machine

BANNER

exec bash
